import 'package:flutter/material.dart';
import 'package:hr_attendence/screens/AttendanceHistoryScreen.dart';
import 'package:hr_attendence/screens/LeaveApplyScreen.dart';
import 'package:hr_attendence/utiliti/AppColor.dart' ;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_attendence/widgets/ImageConstant.dart';
import 'package:hr_attendence/widgets/Widgest.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/AppConstant.dart';
import '../screens/EmpExpenses.dart';
import '../screens/HolidayScreen.dart';
import '../screens/LoginScreen.dart';

class Appdrawer extends StatefulWidget {
  const Appdrawer({super.key});

  @override
  State<Appdrawer> createState() => _AppdrawerState();
}

class _AppdrawerState extends State<Appdrawer> {
  String? userName;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedName = prefs.getString('name');

    setState(() {
      userName = savedName;
    });
  }

  Future<void> _logout(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstant.email);
    await prefs.remove(AppConstant.name);
    await prefs.remove(AppConstant.isAdminRights);
    await prefs.remove(AppConstant.accessToken);
    await prefs.remove("isLoggedIn");

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Logout"),
          content: const Text("Are you sure you want to logout?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _logout(context);
              },
              child: const Text(
                "Logout",
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColor.primary,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.only(top: 50,bottom: 20),
            width: double.infinity,
            child: Column(
              children: [
                CircleAvatar(
                  radius: 60.r,
                  backgroundImage: AssetImage(ImageConstant.profile),
                ),
                Gap(g: 12.h,),
                Text(
                  userName ?? "",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColor.primarylight,
                  borderRadius: BorderRadius.all(
                    Radius.circular(26.r)
                  ),
                ),
                child: ListView(
                  padding: EdgeInsets.only(top: 20),
                  children: [
                    ListTile(
                      leading: Icon(Icons.home, color: AppColor.primary),
                      title: Text(
                        "Home",
                        style: TextStyle(
                          color: AppColor.primary,
                          fontSize:16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                      },
                    ),


                    ListTile(
                      leading: Icon(Icons.history, color: AppColor.primary),
                      title: Text(
                        "History",
                        style: TextStyle(
                          color: AppColor.primary,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AttendanceHistoryScreen(),
                          ),
                        );
                      },
                    ),

                    ListTile(
                      leading: Icon(
                          Icons.calendar_month, color: AppColor.primary),
                      title: Text(
                        "Holidays",
                        style: TextStyle(
                          color: AppColor.primary,
                          fontSize:16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => HolidayScreen()),
                        );
                      },
                    ),

                    ListTile(
                      leading: Icon(Icons.library_books, color: AppColor.primary),
                      title: Text(
                        "Leave Apply",
                        style: TextStyle(
                          color: AppColor.primary,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => Leaveapplyscreen()),
                        );
                      },
                    ),

                    ListTile(
                      leading: Icon(Icons.currency_rupee, color: AppColor.primary),
                      title: Text(
                        "Add Expenses",
                        style: TextStyle(
                          color: AppColor.primary,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => EmployeeExpenseScreen()),
                        );
                      },
                    ),


                  Divider(),

                    ListTile(
                      leading: Icon(Icons.logout, color: AppColor.primary),
                      title: Text(
                        "Logout",
                        style: TextStyle(
                          color: AppColor.primary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: () {
                        _showLogoutDialog(context);
                      },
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
}



