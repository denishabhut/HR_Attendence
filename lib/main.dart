import 'package:flutter/material.dart';
import 'package:hr_attendence/screens/LoginScreen.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_attendence/screens/SplashScreen.dart';
void main() {
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
        return ScreenUtilInit(
            designSize: const Size(720, 1600),
            minTextAdapt: true,
            splitScreenMode: true,
          builder: (context,child) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              home: SplashScreen(),
            );
          }
        );
    }
  }
