import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/AppConstant.dart';
import '../model/HolidayModel.dart';
import '../utiliti/AppColor.dart';

class HolidayScreen extends StatefulWidget {
  const HolidayScreen({super.key});

  @override
  State<HolidayScreen> createState() => _HolidayScreenState();
}

class _HolidayScreenState extends State<HolidayScreen> {
  late Future<HolidayScreenResponse> _holidayFuture;

  Future<HolidayScreenResponse> fetchHolidays() async {
    final url = Uri.parse('${AppConstant.apiUrl}LeaveCalander/leaveCalendarView/1');
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('accessToken');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.body.isEmpty) {
      throw Exception('Empty response from server.');
    }

    if (response.statusCode != 200) {
      throw Exception('Failed to load holidays (Status: ${response.statusCode})');
    }

    try {
      final jsonData = json.decode(response.body);

      if (jsonData is Map<String, dynamic>) {
        return HolidayScreenResponse.fromJson(jsonData);
      } else {
        throw Exception('Unexpected JSON format: $jsonData');
      }
    } catch (e) {
      throw Exception('JSON Parsing Error: $e');
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'Date not available';
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return 'Invalid date';
    }
  }

  @override
  void initState() {
    super.initState();
    _holidayFuture = fetchHolidays();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Holidays", style: TextStyle(color: Colors.white)),
        backgroundColor: AppColor.primary,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      body: FutureBuilder<HolidayScreenResponse>(
        future: _holidayFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                "⚠️ Error: ${snapshot.error}",
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: Text("No holidays found."));
          }

          final allHolidays = snapshot.data!;
          print("✅ Parsed Holiday Data: $allHolidays");

          if (allHolidays.lcdel == null || allHolidays.lcdel!.isEmpty) {
            return const Center(child: Text("No holiday details available."));
          }

          return ListView.builder(
            itemCount: allHolidays.lcdel!.length,
            itemBuilder: (context, index) {
              final holiday = allHolidays.lcdel![index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  leading: const Icon(Icons.event, color: AppColor.primary),
                  title: Text(holiday.holidayName ?? 'Unknown Holiday'),
                    subtitle: Text(
                    _formatDate(holiday.holidayDate)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
