// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:hr_attendence/utiliti/AppColor.dart';
// import 'package:hr_attendence/widgets/Widgest.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../widgets/AppDrawer.dart';
// import '../widgets/ImageConstant.dart';
//
// class DashboardScreen extends StatefulWidget {
//   const DashboardScreen({super.key});
//   @override
//   State<DashboardScreen> createState() => _DashboardScreenState();
// }_DashboardScreenState
//
// class _DashboardScreenState extends State<DashboardScreen> {
//   late Timer _timer;
//   String _currentTime = "";
//   int _currentIndex = 0;
//   String? userName;
//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
//   @override
//   void initState() {
//     super.initState();
//     _updateTime();
//     _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       _updateTime();
//       _loadUserData();
//     });
//   }
// }
//
// void _updateTime() {
//   final now = DateTime.now();
//   setState(() {
//     _currentTime =
//         "${_twoDigits(now.hour)}:${_twoDigits(now.minute)}:${_twoDigits(now.second)}";
//   });
// }
//
// String _twoDigits(int n) => n.toString().padLeft(2, '0');
// @override
// void dispose() {
//   _timer.cancel();
//   super.dispose();
// }
//
// // load user name
// Future<void> _loadUserData() async {
//   final prefs = await SharedPreferences.getInstance();
//   setState(() {
//     userName = prefs.getString('name') ?? "User";
//   });
//   print("??????$userName");
// }
//
// @override
// Widget build(BuildContext context) {
//   return Scaffold(
//     key: _scaffoldKey,
//     endDrawer: const Appdrawer(),
//     backgroundColor: AppColor.primary,
//     bottomNavigationBar: _bottomNavigation(),
//     body: SafeArea(
//       child: Column(
//         children: [
//           _header(),
//           Expanded(
//             child: Container(
//               decoration: const BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
//               ),
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   children: [
//                     _attendanceCard(),
//                     Gap(g: 40.h),
//                     _gridSection(),
//                     Gap(g: 40.h),
//                     _newsSection(),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }
//
// // header
// Widget _header() {
//   return Padding(
//     padding: const EdgeInsets.all(16),
//     child: Row(
//       children: [
//         Container(
//           height: 55,
//           width: 55,
//           decoration: BoxDecoration(
//             image: DecorationImage(image: AssetImage(ImageConstant.profile)),
//             border: Border.all(color: Colors.amber, width: 2),
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: const Icon(Icons.person, size: 40, color: Colors.white),
//         ),
//         Gap(g: 30.w),
//         Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               "$userName",
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 18,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             Gap(g: 10.h),
//             Text(
//               "Engineering Sr.Manager\nHead Office",
//               style: TextStyle(color: Colors.white70, fontSize: 12),
//             ),
//           ],
//         ),
//       ],
//     ),
//   );
// }
//
// // attendence
// Widget _attendanceCard() {
//   return Container(
//     padding: const EdgeInsets.all(16),
//     decoration: BoxDecoration(
//       color: Colors.white,
//       boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
//       borderRadius: BorderRadius.circular(16),
//     ),
//     child: Column(
//       children: [
//         const Text(
//           "Attendance",
//           style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
//         ),
//         Gap(g: 20.h),
//         Row(
//           children: [
//             const Icon(Icons.access_time, size: 30),
//             Gap(g: 20.w),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   _currentTime,
//                   style: const TextStyle(
//                     fontSize: 22,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const Text(
//                   "you're not check in yet today",
//                   style: TextStyle(color: Colors.grey, fontSize: 12),
//                 ),
//               ],
//             ),
//             const Spacer(),
//             Column(
//               children: const [
//                 Text(
//                   "Thursday",
//                   style: TextStyle(color: Colors.grey, fontSize: 18),
//                 ),
//                 Text(
//                   "20 Feb\n2026",
//                   style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
//                 ),
//               ],
//             ),
//           ],
//         ),
//         Gap(g: 20.h),
//         Row(
//           children: [
//             Expanded(
//               child: ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppColor.primary,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//                 onPressed: () {},
//                 child: const Text(
//                   "CHECK IN",
//                   style: TextStyle(color: Colors.white),
//                 ),
//               ),
//             ),
//             Gap(g: 20.w),
//             Expanded(
//               child: ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppColor.primary,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//                 onPressed: () {},
//                 child: const Text(
//                   "CHECK OUT",
//                   style: TextStyle(color: Colors.white),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ],
//     ),
//   );
// }
//
// // grid
// Widget _gridSection() {
//   return GridView.count(
//     crossAxisCount: 2,
//     shrinkWrap: true,
//     physics: const NeverScrollableScrollPhysics(),
//     crossAxisSpacing: 12,
//     mainAxisSpacing: 12,
//     childAspectRatio: 1.1,
//     children: const [
//       PercentCard(title: "My Tasks", count: "6", percent: 0.80),
//       PercentCard(title: "Approvals", count: "4", percent: 0.68),
//       PercentCard(title: "Leave", count: "3", percent: 0.25),
//       PercentCard(title: "Expenses", count: "2", percent: 0.50),
//     ],
//   );
// }
//
// // news
// Widget _newsSection() {
//   return Container(
//     padding: const EdgeInsets.all(16),
//     decoration: BoxDecoration(
//       border: Border.all(color: Colors.grey.shade300),
//       borderRadius: BorderRadius.circular(16),
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Icon(Icons.description, color: AppColor.primary),
//             Gap(g: 15.w),
//             Text(
//               "News",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
//             ),
//           ],
//         ),
//         Gap(g: 20.h),
//         const Text(
//           "System Maintenance Scheduled for ...",
//           style: TextStyle(color: Colors.grey),
//         ),
//         Align(
//           alignment: Alignment.centerRight,
//           child: TextButton(onPressed: () {}, child: const Text("Read More")),
//         ),
//       ],
//     ),
//   );
// }
// // navbar
// Widget _bottomNavigation() {
//   return BottomNavigationBar(
//     currentIndex: _currentIndex, selectedItemColor: AppColor.primary, onTap: (index) { if (index == 3) {
//   // MENU INDEX
//   _scaffoldKey.currentState?.openEndDrawer(); return; }
//   setState(() => _currentIndex = index); },
//     items:[ BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home",backgroundColor: Colors.grey[300]), BottomNavigationBarItem(icon: Icon(Icons.history), label: "History",backgroundColor: Colors.grey[300]), BottomNavigationBarItem( icon: Icon(Icons.notifications), label: "Alerts",backgroundColor: Colors.grey[300] ), BottomNavigationBarItem(icon: Icon(Icons.menu), label: "Menu",backgroundColor: Colors.grey[300]), ], ); } }
// // percent card
// class PercentCard extends StatelessWidget { final String title; final String count; final double percent; const PercentCard({ super.key, required this.title, required this.count, required this.percent, }); @override Widget build(BuildContext context) { return Container( padding: const EdgeInsets.all(14), decoration: BoxDecoration( color: const Color(0xffEEF3F7), borderRadius: BorderRadius.circular(16), ), child: Column( crossAxisAlignment: CrossAxisAlignment.start, children: [ SizedBox( height: 60, width: 60, child: Stack( alignment: Alignment.center, children: [ CircularProgressIndicator( value: percent, strokeWidth: 5, backgroundColor: Colors.grey.shade300, color: AppColor.primary, ), Text("${(percent * 100).toInt()}%"), ], ), ), const Spacer(), Text( count, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold), ), Text(title, style: const TextStyle(color:AppColor.primary)), ], ), ); } }
