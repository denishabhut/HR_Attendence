import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hr_attendence/utiliti/AppColor.dart';
import 'package:hr_attendence/widgets/AppDrawer.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_attendence/widgets/Widgest.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart' as path_provider;
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import '../model/AppConstant.dart';
import 'package:http_parser/http_parser.dart';
import 'package:hr_attendence/screens/Geo_fenceScreen.dart';
import 'package:latlong2/latlong.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  String? userName;
  File? _imageFile;
  double? latitude;
  double? longitude;
  bool hasCheckedIn = false;
  bool isLoading = false; // 🔹 added for circular loader
  var time = DateFormat('hh:mm a').format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // load user name
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString('name') ?? "User";
    });
  }

  // pick and compress image
  Future<void> _pickAndCompressImage() async {
    final picker = ImagePicker();
    final pickedImage = await picker.pickImage(source: ImageSource.camera);
    if (pickedImage == null) return;

    final dir = await path_provider.getTemporaryDirectory();
    final targetPath =
        '${dir.absolute.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';

    final compressedImage = await FlutterImageCompress.compressAndGetFile(
      pickedImage.path,
      targetPath,
      minHeight: 1080,
      minWidth: 1080,
      quality: 90,
    );

    if (compressedImage != null) {
      setState(() => _imageFile = File(compressedImage.path));
    }
  }

  void _removeImage() => setState(() => _imageFile = null);

  // get location
  Future<bool> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showLocationDisabledDialog();
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Location denied")));
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Location permanently denied. Enable in settings."),
      ));
      return false;
    }

    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    setState(() {
      latitude = position.latitude;
      longitude = position.longitude;
    });
    return true;
  }

  void _showLocationDisabledDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Location Disabled"),
        content: const Text("Please enable GPS to continue."),
        actions: [
          TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await Geolocator.openLocationSettings();
              },
              child: const Text("Open Settings")),
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
        ],
      ),
    );
  }

  // get office geo polygons
  Future<List<List<LatLng>>> _getAllOfficePolygons() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('office_geo_fences');
    if (raw == null) return [];
    final List offices = jsonDecode(raw);
    return offices
        .map<List<LatLng>>((office) => (office['polygon'] as List)
        .map<LatLng>((p) => LatLng(p['lat'], p['lng']))
        .toList())
        .toList();
  }

  bool isPointInsidePolygon(LatLng point, List<LatLng> polygon) {
    int intersectCount = 0;
    for (int i = 0; i < polygon.length; i++) {
      final a = polygon[i];
      final b = polygon[(i + 1) % polygon.length];
      if (_rayCast(point, a, b)) intersectCount++;
    }
    return intersectCount % 2 == 1;
  }

  bool _rayCast(LatLng p, LatLng a, LatLng b) {
    if ((a.latitude > p.latitude && b.latitude > p.latitude) ||
        (a.latitude < p.latitude && b.latitude < p.latitude)) return false;
    double m = (a.latitude - b.latitude) / (a.longitude - b.longitude);
    double c = a.latitude - m * a.longitude;
    double x = (p.latitude - c) / m;
    return x > p.longitude;
  }

  // upload attendance
  Future<void> _uploadAttendanceMultipart({
    required bool isCheckIn,
    required bool isInsideOffice,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final int employeeId = prefs.getInt('employeeId') ?? 0;
    final String? token = prefs.getString('accessToken');

    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please capture a photo first.")));
      return;
    }

    final url = Uri.parse('${AppConstant.apiUrl}EmpGeoAttendance/create');
    final request = http.MultipartRequest('POST', url)
      ..headers['Authorization'] = 'Bearer $token';

    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd').format(now);
    final formattedTime = DateFormat("HH:mm:ss").format(now);

    request.fields.addAll({
      'employeeId': employeeId.toString(),
      'attendanceDate': formattedDate,
      'isFromOffice': isInsideOffice.toString(),
      'isCheckingIn': isCheckIn.toString(),
      if (isCheckIn) ...{
        'checkInDateTime': formattedTime,
        'checkInLatitude': latitude.toString(),
        'checkInLongitude': longitude.toString(),
      } else ...{
        'checkOutDateTime': formattedTime,
        'checkOutLatitude': latitude.toString(),
        'checkOutLongitude': longitude.toString(),
      },
    });

    final file = await http.MultipartFile.fromPath(
      'image',
      _imageFile!.path,
      contentType: MediaType('image', 'jpeg'),
    );
    request.files.add(file);

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    final data = jsonDecode(response.body);
    debugPrint("📤 Upload Status: ${response.statusCode}");
    debugPrint("📥 Body: ${response.body}");

    if (response.statusCode == 200 || response.statusCode == 201) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content:
        Text(isCheckIn ? "Check-In successful" : "Check-Out successful"),
        backgroundColor: Colors.green,
      ));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Upload failed: ${data['message'] ?? response.statusCode}"),
        backgroundColor: Colors.redAccent,
      ));
    }
  }

  // main check-in process
  Future<void> _onCheckIn() async {
    setState(() => isLoading = true);

    if (_imageFile == null) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Please take a photo before Check-In"),
        backgroundColor: Colors.redAccent,
      ));
      return;
    }

    bool gotLocation = await _getCurrentLocation();
    if (!gotLocation) {
      setState(() => isLoading = false);
      return;
    }

    final allPolygons = await _getAllOfficePolygons();
    bool inside = false;
    for (final polygon in allPolygons) {
      if (isPointInsidePolygon(LatLng(latitude!, longitude!), polygon)) {
        inside = true;
        break;
      }
    }

    await _uploadAttendanceMultipart(
        isCheckIn: true, isInsideOffice: inside);

    setState(() {
      hasCheckedIn = true;
      _imageFile = null;
      isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
          inside ? "Checked In (From Office)" : "Checked In (Outside Office)"),
      backgroundColor: inside ? Colors.green : Colors.redAccent,
    ));
  }

  // main check-out process
  Future<void> _onCheckOut() async {
    setState(() => isLoading = true);

    if (_imageFile == null) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Please take a photo before Check-Out"),
        backgroundColor: Colors.redAccent,
      ));
      return;
    }

    bool gotLocation = await _getCurrentLocation();
    if (!gotLocation) {
      setState(() => isLoading = false);
      return;
    }

    final allPolygons = await _getAllOfficePolygons();
    bool inside = false;
    for (final polygon in allPolygons) {
      if (isPointInsidePolygon(LatLng(latitude!, longitude!), polygon)) {
        inside = true;
        break;
      }
    }

    await _uploadAttendanceMultipart(
        isCheckIn: false, isInsideOffice: inside);

    setState(() {
      hasCheckedIn = false;
      _imageFile = null;
      isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
          inside ? "Checked Out (From Office)" : "Checked Out (Outside Office)"),
      backgroundColor: inside ? Colors.green : Colors.redAccent,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
        const Center(child: Text("Dashboard", style: TextStyle(color: Colors.white))),
        backgroundColor: AppColor.primary,
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, color: Colors.white),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),
      endDrawer: const Appdrawer(),

      // 🔹 Loading Overlay
      body: Stack(
        children: [
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Welcome, $userName!",
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                  Gap(g: 20.h),
                  hasCheckedIn
                      ? Text("Checked In : $time")
                      : Text("Checked Out : $time"),
                  Gap(g: 20.h),

                  // Capture Image Section
                  if (_imageFile == null)
                    ElevatedButton.icon(
                      onPressed: isLoading ? null : _pickAndCompressImage,
                      icon: const Icon(Icons.camera_alt),
                      label: const Text("Take Picture"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  if (_imageFile != null)
                    Stack(
                      alignment: Alignment.topRight,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            _imageFile!,
                            width: 200,
                            height: 200,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 6,
                          right: 6,
                          child: InkWell(
                            onTap: _removeImage,
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              padding: const EdgeInsets.all(6),
                              child: const Icon(Icons.close,
                                  color: Colors.white, size: 20),
                            ),
                          ),
                        ),
                      ],
                    ),
                  Gap(g: 30.h),

                  // Add Office Button
                  ElevatedButton.icon(
                    onPressed: isLoading
                        ? null
                        : () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                            const GeoFenceMultiOfficeScreen()),
                      );
                    },
                    icon: const Icon(Icons.location_city),
                    label: const Text("Add Office Geo Fence"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),

                  Gap(g: 30.h),

                  // Check In / Check Out Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed:
                        (hasCheckedIn || isLoading) ? null : _onCheckIn,
                        icon: const Icon(Icons.login),
                        label: const Text("Check In"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: hasCheckedIn
                              ? Colors.grey
                              : Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 20),
                      ElevatedButton.icon(
                        onPressed:
                        (!hasCheckedIn || isLoading) ? null : _onCheckOut,
                        icon: const Icon(Icons.logout),
                        label: const Text("Check Out"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                          hasCheckedIn ? Colors.red : Colors.grey,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 🔵 Circular Loader Overlay
          if (isLoading)
            Container(
              color: Colors.black45,
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
