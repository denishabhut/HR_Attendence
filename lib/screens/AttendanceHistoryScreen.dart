import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_attendence/screens/DashboardScreen.dart';
import 'package:hr_attendence/widgets/Widgest.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/AppConstant.dart';
import '../utiliti/AppColor.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  State<AttendanceHistoryScreen> createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  bool isLoading = true;
  DateTime currentMonth = DateTime.now();
  List<Map<String, dynamic>> historyList = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

 //api
  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('accessToken');
      final employeeId = prefs.getInt('employeeId');

      if (token == null || employeeId == null) {
        debugPrint("Token or EmployeeId missing");
        setState(() => isLoading = false);
        return;
      }

      final url = Uri.parse(
          '${AppConstant.apiUrl}EmpGeoAttendance/History/$employeeId');

      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode != 200 || response.body.isEmpty) {
        debugPrint("API failed: ${response.statusCode}");
        setState(() => isLoading = false);
        return;
      }

      final decoded = jsonDecode(response.body);
      List apiList = [];
print("<<<<<<<<<<<${response.body}");
      if (decoded is List) {
        apiList = decoded;
      } else if (decoded is Map<String, dynamic>) {
        if (decoded['data'] is List) {
          apiList = decoded['data'];
        } else if (decoded['result'] is List) {
          apiList = decoded['result'];
        }
      }

      Map<String, Map<String, dynamic>> grouped = {};

      apiList.sort((a, b) {
        final aId = a['id'] ?? 0;
        final bId = b['id'] ?? 0;
        return aId.compareTo(bId);
      });


      for (final item in apiList) {
        if (item is! Map) continue;

        final attendanceDate = item['attendanceDate'];
        if (attendanceDate == null) continue;

        DateTime date;
        try {
          date = DateTime.parse(attendanceDate.toString());
        } catch (_) {
          continue;
        }

        if (date.month != currentMonth.month ||
            date.year != currentMonth.year) continue;

        final dateKey = DateFormat('dd MMM yyyy').format(date);

        grouped.putIfAbsent(dateKey, () {
          return {
            'date': dateKey,
            'sessions': <Map<String, dynamic>>[],
            'totalMinutes': 0,
          };
        });

        final sessions = grouped[dateKey]!['sessions'] as List;

        final checkInTime = item['checkInDateTime'];
        final checkOutTime = item['checkOutDateTime'];

        if (item['isCheckingIn'] == true &&
            checkInTime != null &&
            checkInTime != '00:00:00') {
          sessions.add({
            'checkIn': checkInTime,
            'checkOut': null,
            'minutes': 0,
          });
        } else if (item['isCheckingIn'] == false &&
            checkOutTime != null &&
            checkOutTime != '00:00:00') {
          if (sessions.isNotEmpty && sessions.last['checkOut'] == null) {
            sessions.last['checkOut'] = checkOutTime;

            final mins = _calculateMinutes(
              sessions.last['checkIn'],
              checkOutTime,
            );

            sessions.last['minutes'] = mins;
            grouped[dateKey]!['totalMinutes'] =
                (grouped[dateKey]!['totalMinutes'] ?? 0) + mins;
          }
        }

        grouped.forEach((_, value) {
          value['sessions'] ??= [];
          value['totalMinutes'] ??= 0;
        });
      }
      grouped.forEach((_, value) {
        final sessions = value['sessions'] as List?;
        if (sessions != null) {
          value['sessions'] = sessions.reversed.toList();
        }
      });

      setState(() {
        historyList = grouped.values.toList()
          ..sort((a, b) => DateFormat('dd MMM yyyy')
              .parse(b['date'])
              .compareTo(DateFormat('dd MMM yyyy').parse(a['date'])));
        isLoading = false;
      });
    } catch (e, s) {
      debugPrint("History error: $e");
      debugPrint("STACK: $s");
      setState(() => isLoading = false);
    }

  }


  int _calculateMinutes(String? inTime, String? outTime) {
    if (inTime == null || outTime == null) return 0;

    try {
      final start = DateFormat('HH:mm:ss').parse(inTime);
      final end = DateFormat('HH:mm:ss').parse(outTime);
      return end.difference(start).inMinutes;
    } catch (_) {
      return 0;
    }
  }



  String _formatTime(String? time) {
    if (time == null || time.isEmpty) return '-';

    try {
      // Try full datetime first
      final dt = DateTime.parse(time);
      return DateFormat('hh:mm a').format(dt);
    } catch (_) {
      try {
        // Fallback: only time
        return DateFormat('hh:mm a')
            .format(DateFormat('HH:mm:ss').parse(time));
      } catch (_) {
        return '-';
      }
    }
  }


  String _formatHours(dynamic minutes) {
    if (minutes == null || minutes is! int) {
      return "00:00";
    }
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  void _clearHistory() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Remove History"),
        content: const Text("Are you sure you want to remove attendance history?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                historyList.clear();
              });
              Navigator.pop(context);
            },
            child: const Text(
              "Remove",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Attendance History",style: TextStyle(color: Colors.white,)),
        backgroundColor: AppColor.primary,
        leading: IconButton(
          color: Colors.white,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: ( context)=>DashboardScreen())),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.white),
            onPressed: _clearHistory,
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(12.w),
        child: Column(
          children: [
            Gap(g: 30.h,),
            _monthHeader(),
            Gap(g: 40.h,),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : historyList.isEmpty
                  ? const Center(child: Text("No records"))
                  : ListView.builder(
                itemCount: historyList.length,
                itemBuilder: (_, i) =>
                    _dayCard(historyList[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _monthHeader() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColor.primarylight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            color: AppColor.primary,
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              setState(() {
                currentMonth =
                    DateTime(currentMonth.year, currentMonth.month - 1);
                isLoading = true;
              });
              _loadHistory();
            },
          ),
          Text(
            DateFormat('MMMM yyyy').format(currentMonth),
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600,color: AppColor.primary),
          ),
          IconButton(
            color: AppColor.primary,
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              setState(() {
                currentMonth =
                    DateTime(currentMonth.year, currentMonth.month + 1);
                isLoading = true;
              });
              _loadHistory();
            },
          ),
        ],
      ),
    );
  }

  Widget _dayCard(Map<String, dynamic> day) {
    final List sessions = day['sessions'] ?? [];

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.primarylight,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Gap(g: 20.h,),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Date: ${day['date']}",
                style: const TextStyle(fontWeight: FontWeight.w600,color: AppColor.primary),
              ),
              Text(
                "Total: ${_formatHours(day['totalMinutes'] ?? 0)}",
              ),
            ],
          ),
          Gap(g: 20.h,),
          Divider(height: 30.h),
          Gap(g: 20.h,),
          sessions.isEmpty
              ? const Text(
            "No sessions",
            style: TextStyle(color: Colors.grey),
          )
              : Column(
            children: List.generate(sessions.length, (i) {
              final s = sessions[i] as Map<String, dynamic>;
              return Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _timeColumn(
                      Icons.login,
                      "Check In",
                      _formatTime(s['checkIn']),
                    ),
                    _timeColumn(
                      Icons.logout,
                      "Check Out",
                      _formatTime(s['checkOut']),
                    ),
                    _timeColumn(
                      Icons.timer,
                      "Hrs",
                      _formatHours(s['minutes'] ?? 0),
                    ),
                  ],
                ),
              );
            }
            ),
          ),
        ],
      ),
    );
  }

  Widget _timeColumn(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: AppColor.primary),
        SizedBox(height: 6.h),
        Text(value,),
        Text(label,
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
