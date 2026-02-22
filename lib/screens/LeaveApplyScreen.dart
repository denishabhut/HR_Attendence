import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;

import 'package:hr_attendence/model/AppConstant.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/LeaveNatureModel.dart';
import '../model/LeaveTypeModel.dart';
import '../utiliti/AppColor.dart';
import '../widgets/Widgest.dart';
import 'DashboardScreen.dart';

enum DateType { apply, from, to }
class Leaveapplyscreen extends StatefulWidget {
  const Leaveapplyscreen({super.key});

  @override
  State<Leaveapplyscreen> createState() => _LeaveapplyscreenState();
}

class _LeaveapplyscreenState extends State<Leaveapplyscreen> {
  final _formKey = GlobalKey<FormState>();

  List<LeaveNature> leaveNatureList = [];
  List<LeaveType> leaveTypeList = [];

  int? selectedLeaveNatureId;
  int? selectedLeaveTypeId;

  DateTime? periodApply;
  DateTime? periodFrom;
  DateTime? periodTo;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    await loadLeaveNature();
    await loadLeaveTypes();
    setState(() => isLoading = false);
  }

  //get leave nature
  static Future<List<LeaveNature>> getLeaveNature() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken');
    final url = Uri.parse('${AppConstant.apiUrl}EmpLeave/GetLeaveNature');
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );
    print(">>>>>>${response.body}<<<<<<${response.statusCode}");
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => LeaveNature.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load leave nature");
    }
  }

//load leave nature
  Future<void> loadLeaveNature() async {
    leaveNatureList = await getLeaveNature();
  }

  //get leave types
  static Future<List<LeaveType>> getLeaveTypes() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken');
    final url = Uri.parse("${AppConstant.apiUrl}LeaveType/list");
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );
    print("???????????${response.body}<<<<<<${response.statusCode}");
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => LeaveType.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load leave types");
    }
  }

//load leave type
  Future<void> loadLeaveTypes() async {
    leaveTypeList = await getLeaveTypes();
  }

  //create leave
  Future<void> createLeave() async {
    if (!_formKey.currentState!.validate()) return;

    if (periodFrom == null || periodTo == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Please Select Date"),backgroundColor: Colors.redAccent,));
      return;
    }

    if (periodTo!.isBefore(periodFrom!)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("To date cannot be before From date"),backgroundColor: Colors.redAccent,));
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstant.accessToken);
    final employeeId = prefs.getInt(AppConstant.employeeId);

    final body = {
      "employeeId": employeeId,
      "leaveApplyDate": periodApply!.toIso8601String().split('T').first,
      "leaveTypeId": selectedLeaveTypeId,
      "leaveNatureId": selectedLeaveNatureId,
      "periodFrom": periodFrom!.toIso8601String().split('T').first,
      "periodTo": periodTo!.toIso8601String().split('T').first,
    };

    final response = await http.post(
      Uri.parse('${AppConstant.apiUrl}EmpLeave/Create'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      showMsg("Leave applied successfully");
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DashboardScreen()),
      );
    } else {
      final msg = jsonDecode(response.body)['title'] ?? "Failed";
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg),backgroundColor: Colors.redAccent,));
    }
  }

  //pickdate
  Future<void> pickDate(DateType type) async {
    DateTime initialDate = DateTime.now();
    DateTime firstDate = DateTime.now();

    if (type == DateType.to && periodFrom != null) {
      initialDate = periodFrom!;
      firstDate = periodFrom!;
    }

    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime(2030),
    );

    if (date != null) {
      setState(() {
        switch (type) {
          case DateType.apply:
            periodApply = date;
            break;
          case DateType.from:
            periodFrom = date;
            periodTo = null;
            break;
          case DateType.to:
            periodTo = date;
            break;
        }
      });
    }
  }


  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg),backgroundColor: Colors.green,));
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Apply Leave",style: TextStyle(color: Colors.white),),
        backgroundColor: AppColor.primary,
        leading: const BackButton(color: Colors.white),
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              _dateTile(
                "Apply Date",
                periodApply,
                    () => pickDate(DateType.apply),
              ),

              Gap(g: 30.h),

              Container(
                decoration: _cardDecoration(),
                padding: EdgeInsets.only(left:12,right: 4,bottom: 4,top: 4),
                width: double.infinity,
                child: DropdownButtonHideUnderline(
                  child: DropdownButton(
                    hint: Text("Select Leave Nature"),
                    value: selectedLeaveNatureId,
                    items: leaveNatureList
                        .map(
                          (e) => DropdownMenuItem(value: e.id, child: Text(e.name)),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => selectedLeaveNatureId = v),
                    dropdownColor: AppColor.primarylight,
                    iconEnabledColor: AppColor.primary,
                  ),
                ),
              ),

              Gap(g: 30.h),

              Container(
                decoration: _cardDecoration(),
                padding: EdgeInsets.only(left:12,right: 4,bottom: 4,top: 4),
                width: double.infinity,
                child: DropdownButtonHideUnderline(
                  child: DropdownButton(
                    hint: Text("Select Leave Type"),
                    value: selectedLeaveTypeId,
                    items: leaveTypeList
                        .map(
                          (e) => DropdownMenuItem(
                            value: e.id,
                            child: Text(e.leaveName),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => selectedLeaveTypeId = v),
                    dropdownColor: AppColor.primarylight,
                    iconEnabledColor: AppColor.primary,
                  ),
                ),
              ),

              Gap(g: 30.h),

                    _dateTile(
                      "From Date",
                      periodFrom,
                      () => pickDate(DateType.from),
                    ),

                  Gap(g: 30.h),

              _dateTile(
                "To Date",
                periodTo,
                periodFrom == null
                    ? () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Please select From Date first"),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                }
                    : () => pickDate(DateType.to),
              ),

              Gap(g: 40.h),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: createLeave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.primary,
                  ),
                  child: const Text(
                    "Apply Leave",
                    style: TextStyle(color: Colors.white,fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  String formatDate(DateTime date) {
    return DateFormat('d MMM yyyy').format(date);
  }


  Widget _dateTile(String title, DateTime? date, VoidCallback onTap) {
    return Container(
      decoration: _cardDecoration(),
      child: ListTile(
        title: Text(
          date == null ? title : formatDate(date),
        ),
        trailing: const Icon(Icons.calendar_month,color: AppColor.primary,),
        onTap: onTap,
      ),
    );
  }
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: AppColor.primarylight,
    borderRadius: BorderRadius.circular(12),
  );
}

