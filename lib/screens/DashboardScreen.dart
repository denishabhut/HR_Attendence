import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/AppConstant.dart';
import '../utiliti/AppColor.dart';
import '../widgets/AppDrawer.dart';
import '../widgets/ImageConstant.dart';
import '../widgets/Widgest.dart';
import 'AttendanceHistoryScreen.dart';
import 'LeaveHistoryScreen.dart';
import 'LeaveApplyScreen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

enum AttendanceStatus { checkedIn, checkedOut }

AttendanceStatus attendanceStatus = AttendanceStatus.checkedOut;

class _DashboardScreenState extends State<DashboardScreen> {
  late Timer _timer;
  String _currentTime = "";

  String userName = "User";
  int _currentIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  File? _imageFile;
  bool isSubmitting = false;
  bool isCheckInAction = true;

  bool isInsideOffice = false;
  double latitude = 0.0;
  double longitude = 0.0;

  static const double officeLat = 23.022505;
  static const double officeLng = 72.571362;
  static const double officeRadius = 100;

  final DateTime now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _detectOfficeLocation();
    _fetchTodayAttendance();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _updateTime() {
    final now = DateTime.now();
    setState(() {
      _currentTime =
          "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";
    });
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    userName = prefs.getString('name') ?? "User";
    setState(() {});
  }

  Future<void> _fetchTodayAttendance() async {
    final prefs = await SharedPreferences.getInstance();
    final employeeId = prefs.getInt('employeeId') ?? 0;
    final token = prefs.getString('accessToken');

    final response = await http.get(
      Uri.parse('${AppConstant.apiUrl}EmpGeoAttendance/History/$employeeId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      if (data.isNotEmpty) {
        setState(() {
          attendanceStatus = data[0]['isCheckingIn'] == true
              ? AttendanceStatus.checkedIn
              : AttendanceStatus.checkedOut;
        });
      }
    }
  }

  Future<void> _detectOfficeLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever)
      return;

    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    latitude = pos.latitude;
    longitude = pos.longitude;

    final distance = Geolocator.distanceBetween(
      latitude,
      longitude,
      officeLat,
      officeLng,
    );

    setState(() {
      isInsideOffice = distance <= officeRadius;
    });
  }

  Future<void> _captureImage(bool isCheckIn) async {
    await _detectOfficeLocation();
    final picked = await ImagePicker().pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );

    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
        isCheckInAction = isCheckIn;
      });
    }
  }

  Future<void> _removeAndRetakeImage() async {
    setState(() {
      _imageFile = null;
    });
    await Future.delayed(const Duration(milliseconds: 200));
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<void> _submitAttendance() async {
    if (_imageFile == null) return;
    setState(() => isSubmitting = true);

    try {
      await _uploadAttendanceMultipart(
        isCheckIn: isCheckInAction,
        isInsideOffice: isInsideOffice,
      );

      setState(() {
        attendanceStatus = isCheckInAction
            ? AttendanceStatus.checkedIn
            : AttendanceStatus.checkedOut;
        _imageFile = null;
      });
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  Future<void> _uploadAttendanceMultipart({
    required bool isCheckIn,
    required bool isInsideOffice,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final employeeId = prefs.getInt('employeeId') ?? 0;
    final token = prefs.getString('accessToken');

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${AppConstant.apiUrl}EmpGeoAttendance/create'),
    );

    request.headers['Authorization'] = 'Bearer $token';

    final now = DateTime.now();

    request.fields.addAll({
      'employeeId': employeeId.toString(),
      'attendanceDate': DateFormat('yyyy-MM-dd').format(now),
      'isFromOffice': isInsideOffice.toString(),
      'isCheckingIn': isCheckIn.toString(),
      if (isCheckIn) ...{
        'checkInDateTime': DateFormat('HH:mm:ss').format(now),
        'checkInLatitude': latitude.toString(),
        'checkInLongitude': longitude.toString(),
      } else ...{
        'checkOutDateTime': DateFormat('HH:mm:ss').format(now),
        'checkOutLatitude': latitude.toString(),
        'checkOutLongitude': longitude.toString(),
      },
    });

    request.files.add(
      await http.MultipartFile.fromPath(
        'image',
        _imageFile!.path,
        contentType: MediaType('image', 'jpeg'),
      ),
    );

    final response = await http.Response.fromStream(await request.send());

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception("Attendance upload failed");
    }

    _showSnack(
      isCheckIn ? "Check-In Successful" : "Check-Out Successful",
      Colors.green,
    );
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColor.primary,
      endDrawer: const Appdrawer(),
      bottomNavigationBar: _bottomNavigation(),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 1:
        return AttendanceHistoryScreen();
      case 2:
        return Leaveapplyscreen();
      default:
        return _homeBody();
    }
  }

  Widget _homeBody() {
    int gridCount = ScreenUtil().screenWidth < 600 ? 2 : 4;

    return SafeArea(
      child: Column(
        children: [

          _header(),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.all(30.w),
                child: Column(
                  children: [

                    _attendanceCard(),

                    Gap(g: 40.h),

                    GridView.count(
                      crossAxisCount: gridCount,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12.w,
                      mainAxisSpacing: 12.h,
                      childAspectRatio: 1.1,
                      children: [
                        PercentCard(
                          title: "My Tasks",
                          count: "6",
                          percent: 0.8,
                        ),
                        PercentCard(
                          title: "Approvals",
                          count: "4",
                          percent: 0.6,
                        ),
                        PercentCard(
                          title: "Leave\nHistory",
                          count: "3",
                          percent: 0.3,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LeaveHistoryScreen(),
                            ),
                          ),
                        ),
                        PercentCard(
                          title: "Expenses",
                          count: "2",
                          percent: 0.5,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header() => Padding(
    padding: EdgeInsets.all(40.w),
    child: Row(
      children: [
        Container(
          height: 57,
          width: 57,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(ImageConstant.profile),
              fit: BoxFit.cover,
            ),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(width: 4.w),
          ),
        ),
        Gap(g: 16.w),
        Text(
          userName,
          style: TextStyle(
            color: Colors.white,
            fontSize:20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );

  Widget _attendanceCard() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),
      child: Column(
        children: [
          Text(
            "Attendance",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColor.primary,
            ),
          ),
          Gap(g: 16.h),
          Row(
            children: [
              Icon(Icons.access_time, size: 28, color: AppColor.primary),
              Gap(g: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentTime,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColor.primary,
                      ),
                    ),
                    Text(
                      attendanceStatus == AttendanceStatus.checkedIn
                          ? "You are checked in"
                          : "You are checked out",
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    DateFormat('EEEE').format(now),
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  Text(
                    DateFormat('dd MMM yyyy').format(now),
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
          Gap(g: 20.h),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: attendanceStatus == AttendanceStatus.checkedOut
                      ? () => _captureImage(true)
                      : null,
                  child: Text("CHECK IN", style: TextStyle(fontSize: 15)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        attendanceStatus == AttendanceStatus.checkedIn
                        ? Colors.grey
                        : Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              Gap(g: 16.w),
              Expanded(
                child: ElevatedButton(
                  onPressed: attendanceStatus == AttendanceStatus.checkedIn
                      ? () => _captureImage(false)
                      : null,
                  child: Text("CHECK OUT", style: TextStyle(fontSize: 15)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        attendanceStatus == AttendanceStatus.checkedOut
                        ? Colors.grey
                        : Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          if (_imageFile != null) ...[
            Gap(g: 20.h),
            Stack(
              alignment: Alignment.topRight,
              children: [
                Image.file(
                  _imageFile!,
                  height: 250.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.grey),
                  onPressed: _removeAndRetakeImage,
                ),
              ],
            ),
            Gap(g: 10.h),
            ElevatedButton(
              onPressed: isSubmitting ? null : _submitAttendance,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primary,
                foregroundColor: Colors.white,
              ),
              child: isSubmitting
                  ?  SizedBox(
                      height: 20.h,
                      width: 20.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.w,
                        color: Colors.white,
                      ),
                    )
                  : const Text("SUBMIT"),
            ),
          ],
        ],
      ),
    );
  }

  Widget _bottomNavigation() => BottomNavigationBar(
    currentIndex: _currentIndex,
    selectedItemColor: AppColor.primary,
    unselectedItemColor: Colors.grey,
    selectedFontSize: 20.sp,
    unselectedFontSize: 16.sp,
    iconSize: 25,
    onTap: (i) {
      if (i == 3) _scaffoldKey.currentState?.openEndDrawer();
      setState(() => _currentIndex = i);
    },
    items: const [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home",),
      BottomNavigationBarItem(icon: Icon(Icons.history), label: "History"),
      BottomNavigationBarItem(icon: Icon(Icons.library_books), label: "Leave"),
      BottomNavigationBarItem(icon: Icon(Icons.menu), label: "Menu"),
    ],
  );
}

class PercentCard extends StatelessWidget {
  final String title;
  final String count;
  final double percent;
  final VoidCallback? onTap;

  const PercentCard({
    super.key,
    required this.title,
    required this.count,
    required this.percent,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        margin: EdgeInsets.all(1),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColor.primarylight,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  count,
                  style: TextStyle(fontSize: 50.sp, fontWeight: FontWeight.bold),
                ),
                Text(
                  title,
                  style: TextStyle(fontSize: 25.sp, color: AppColor.primary),
                ),
              ],
            ),
            Stack(
              alignment: Alignment.center,
              children:[ SizedBox(
                height: 120.r,
                width: 120.r,
                child: CircularProgressIndicator(
                  value: percent,
                  strokeWidth: 9.r,
                  backgroundColor: Colors.grey.shade300,
                  color: AppColor.primary,
                ),
              ),
                Text("${(percent * 100).toInt()}%"),
        ]
            ),
          ],
        ),
      ),
    );
  }
}
