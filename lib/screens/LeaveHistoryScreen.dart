import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_attendence/model/LeaveHistoryModel.dart';
import 'package:hr_attendence/utiliti/AppColor.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../model/AppConstant.dart';


class LeaveHistoryScreen extends StatefulWidget {
  const LeaveHistoryScreen({super.key});

  @override
  State<LeaveHistoryScreen> createState() => _LeaveHistoryScreenState();
}

class _LeaveHistoryScreenState extends State<LeaveHistoryScreen> {
  bool loading = true;
  List<LeaveHistoryModel> leaves = [];

  @override
  void initState() {
    super.initState();
    fetchLeaveHistory();
  }

  Future<void> fetchLeaveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final employeeId = prefs.getInt('employeeId');
    final token = prefs.getString('accessToken');
    final url = Uri.parse("${AppConstant.apiUrl}EmpLeave/search");

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "employeeId": employeeId,
        }),
      );

      debugPrint("STATUS CODE: ${response.statusCode}");
      debugPrint("RESPONSE BODY: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['items'] != null) {
          leaves = (data['items'] as List)
              .map((e) => LeaveHistoryModel.fromJson(e))
              .toList();
        } else {
          debugPrint("No 'items' key in response");
        }
      } else {
        debugPrint("API FAILED ❌");
      }
    } catch (e) {
      debugPrint("EXCEPTION ❌: $e");
    }

    setState(() {
      loading = false;
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        title: const Text("Leave History",style: TextStyle(color: Colors.white),),
        leading: IconButton(
          color: Colors.white,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),


      body: loading
          ? const Center(child: CircularProgressIndicator())
          : leaves.isEmpty
          ? const Center(child: Text("No Leave Records Found"))
          : ListView.builder(
        padding: EdgeInsets.all(16.w),
        itemCount: leaves.length,
        itemBuilder: (context, index) {
          return _leaveCard(leaves[index]);
        },
      ),
    );
  }



  Widget _leaveCard(LeaveHistoryModel leave) {
    return Container(
      margin: EdgeInsets.only(bottom: 14),
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColor.primarylight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _row("Apply Date", leave.leaveApplyDate),
          _row("Period", "${leave.periodFrom} - ${leave.periodTo}"),
          _row("Leave Type", leave.leaveType),
          _row("Nature", leave.leaveNature),
          _row("Status", leave.status == 1 ? "Approved" : "Pending"),
        ],
      ),
    );
  }

  Widget _row(String title, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              "$title:",
              style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColor.primary),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

}