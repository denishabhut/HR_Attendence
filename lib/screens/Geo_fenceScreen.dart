import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GeoFenceMultiOfficeScreen extends StatefulWidget {
  const GeoFenceMultiOfficeScreen({super.key});

  @override
  State<GeoFenceMultiOfficeScreen> createState() =>
      _GeoFenceMultiOfficeScreenState();
}

class _GeoFenceMultiOfficeScreenState
    extends State<GeoFenceMultiOfficeScreen> {

  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  final List<LatLng> _currentPolygon = [];


  Future<void> _searchAddress(String query) async {
    if (query.isEmpty) return;

    setState(() => _isSearching = true);

    final url = Uri.parse(
        'https://nominatim.openstreetmap.org/search?q=$query&format=json&limit=1');

    final response = await http.get(url, headers: {
      "User-Agent": "FlutterApp"
    });

    setState(() => _isSearching = false);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data.isNotEmpty) {
        final lat = double.parse(data[0]['lat']);
        final lon = double.parse(data[0]['lon']);

        _mapController.move(LatLng(lat, lon), 16);
      }
    }
  }

  Future<void> _saveOffice() async {
    if (_currentPolygon.length < 3) return;

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('office_geo_fences');
    List offices = raw != null ? jsonDecode(raw) : [];

    offices.add({
      "polygon": _currentPolygon
          .map((e) => {"lat": e.latitude, "lng": e.longitude})
          .toList()
    });
print("????????????$offices???????????????");
    await prefs.setString('office_geo_fences', jsonEncode(offices));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Office Geo Fence"),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveOffice,
          )
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: LatLng(22.263785, 70.766469),
              initialZoom: 16,
              onTap: (_, latLng) {
                setState(() => _currentPolygon.add(latLng));
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              ),
              if (_currentPolygon.isNotEmpty)
                PolygonLayer(
                  polygons: [
                    Polygon(
                      points: _currentPolygon,
                      color: Colors.purple.withOpacity(0.4),
                      borderColor: Colors.deepPurple,
                      borderStrokeWidth: 3,
                    )
                  ],
                ),
              MarkerLayer(
                markers: _currentPolygon
                    .map(
                      (e) => Marker(
                    point: e,
                    width: 40,
                    height: 40,
                    child: const Icon(
                      Icons.location_pin,
                      color: Colors.blue,
                    ),
                  ),
                )
                    .toList(),
              ),
            ],
          ),

          /// 🔍 Search Box
          Positioned(
            top: 10,
            left: 10,
            right: 10,
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(8),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: "Search address...",
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _isSearching
                      ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: () =>
                        _searchAddress(_searchController.text),
                  ),
                  border: InputBorder.none,
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12),
                ),
                onSubmitted: _searchAddress,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
