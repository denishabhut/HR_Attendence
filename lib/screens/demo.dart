import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hr_attendence/utiliti/AppColor.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../model/AppConstant.dart';
import '../widgets/Widgest.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<Map<String, dynamic>> historyList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  // load history
  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken');
    final employeeId = prefs.getInt('employeeId');

    try {
      final url =
      Uri.parse('${AppConstant.apiUrl}EmpGeoAttendance/History/$employeeId');

      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      debugPrint("API RESPONSE: ${response.body}");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        List<dynamic> apiList = [];

        if (decoded is List) {
          apiList = decoded;
        } else if (decoded is Map<String, dynamic>) {
          if (decoded['data'] is List) {
            apiList = decoded['data'];
          } else if (decoded['result'] is List) {
            apiList = decoded['result'];
          }
        }

        Map<String, List<Map<String, dynamic>>> grouped = {};

        for (final item in apiList) {
          if (item == null || item is! Map<String, dynamic>) continue;
          if (item['attendanceDate'] == null) continue;

          DateTime rawDate;
          try {
            rawDate = DateTime.parse(item['attendanceDate']);
          } catch (_) {
            continue;
          }

          final date = DateFormat('dd/MM/yyyy').format(rawDate);
          grouped.putIfAbsent(date, () => []);

          final bool isCheckIn = item['isCheckingIn'] == true;

          String? checkIn;
          if (item['checkInDateTime'] != null &&
              item['checkInDateTime'] != "00:00:00") {
            checkIn = _formatTime(item['checkInDateTime']);
          }

          String? checkOut;
          if (item['checkOutDateTime'] != null &&
              item['checkOutDateTime'] != "00:00:00") {
            checkOut = _formatTime(item['checkOutDateTime']);
          }

          grouped[date]!.add({
            'check_in': isCheckIn ? checkIn : null,
            'check_out': !isCheckIn ? checkOut : null,
            'location': item['isFromOffice'] == true
                ? 'From Office'
                : 'Outside Office',
          });
        }
        print("????$grouped");

        setState(() {
          historyList = grouped.entries.map((e) {
            return {
              'date': e.key,
              'records': e.value,
            };
          }).toList()
            ..sort((a, b) {
              final dateA =
              DateFormat('dd/MM/yyyy').parse(a['date']as String);
              final dateB =
              DateFormat('dd/MM/yyyy').parse(b['date']as String);
              return dateB.compareTo(dateA);
            });

          isLoading = false;
        });
      }
      print(">>>>>>>>$historyList");
    } catch (e) {
      debugPrint("History API error: $e");
      setState(() => isLoading = false);
    }
  }

  // date formate
  String _formatTime(String? time) {
    if (time == null || time.isEmpty) return '-';
    final parsed = DateFormat("HH:mm:ss").parse(time);
    return DateFormat("hh:mm a").format(parsed);
  }

  // card color
  Color _getRecordColor(Map<String, dynamic> rec) {
    final status = rec['location'];
    return status == 'From Office'
        ? Colors.green.shade50
        : Colors.red.shade50;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Attendance History",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppColor.primary,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : historyList.isEmpty
            ? const Center(
          child: Text(
            "No attendance records yet.",
            style:
            TextStyle(color: Colors.grey, fontSize: 16),
          ),
        )
            : ListView.builder(
          itemCount: historyList.length,
          itemBuilder: (context, index) {
            final item = historyList[index];
            final records =
            item['records'] as List<dynamic>;

            return Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              margin:
              const EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['date'],
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(),

                    Column(
                      children: records.map((rec) {
                        return Container(
                          margin: const EdgeInsets.symmetric(
                              vertical: 6),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _getRecordColor(rec),
                            borderRadius:
                            BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Column(
                                children: const [
                                  Icon(Icons.login,
                                      color: Colors.green,
                                      size: 20),
                                  SizedBox(height: 6),
                                  Icon(Icons.logout,
                                      color: Colors.red,
                                      size: 18),
                                ],
                              ),
                              Gap(g: 15.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,
                                  children: [
                                    Text(
                                      "Check In: ${rec['check_in'] ?? '-'} (${rec['location']})",
                                      style: const TextStyle(
                                          color:
                                          Colors.green),
                                    ),
                                    Text(
                                      "Check Out: ${rec['check_out'] ?? '-'} (${rec['location']})",
                                      style: const TextStyle(
                                          color: Colors.red),
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                        );
                      }).toList(),
                    )
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
