import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hr_attendence/model/LoginModel.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_attendence/widgets/Widgest.dart';
import '../model/AppConstant.dart';
import '../utiliti/AppColor.dart';
import 'DashboardScreen.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

final _secureStorage = const FlutterSecureStorage();

String? deviceId = "";
String? ipAddress = "";

// ip address
Future<void> getIpAddress() async {
  try {
    final response = await http.get(Uri.parse('https://api.ipify.org?format=json'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      ipAddress = data['ip'];
    }
    print("@@@@@@  Ip :  $ipAddress");
  } catch (_) {
    ipAddress = '0.0.0.0';
  }
}

//device id
Future<void> getDeviceId() async {
  try {
    final deviceInfo = DeviceInfoPlugin();
    String? id;

    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      id = androidInfo.id;
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      id = iosInfo.identifierForVendor;
    }

    if (id == null || id.isEmpty) {
      id = await _secureStorage.read(key: 'app_device_uuid');
      if (id == null) {
        id = const Uuid().v4();
        await _secureStorage.write(key: 'app_device_uuid', value: id);
      }
    }

    deviceId = id;
  } catch (e) {
    String? id = await _secureStorage.read(key: 'app_device_uuid');
    if (id == null) {
      id = const Uuid().v4();
      await _secureStorage.write(key: 'app_device_uuid', value: id);
    }
    deviceId = id;
  }
  print("##### device : $deviceId");
}


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscurePassword = true;
  bool isLoading = false;

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();


  // API Login Function
  Future<LoginScreenResponse?> _login() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty && password.isEmpty) {
      _showSnack("Please fill in all fields", Colors.redAccent);
      return null;
    } else if (username.isEmpty) {
      _showSnack("Please fill in User Name", Colors.redAccent);
      return null;
    } else if (password.isEmpty) {
      _showSnack("Please fill in password", Colors.redAccent);
      return null;
    }

    setState(() => isLoading = true);

    final requestBody = {'email': username, 'password': password};

    try {
      final response = await http.post(
        Uri.parse('${AppConstant.apiUrl}EmployeeSelfLogin/sign-in'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final data = LoginScreenResponse.fromJson(responseData);
        final prefs = await SharedPreferences.getInstance();

        await prefs.setString(AppConstant.accessToken, data.accessToken ?? '');
        await prefs.setInt( AppConstant.employeeId,data.employeeId ?? 0 );
        await prefs.setString(AppConstant.email, username);
        await prefs.setString(AppConstant.name, data.name ?? '');
        await prefs.setBool('isLoggedIn', true);

        print("????????????${data.employeeId}");

        _showSnack("Login successful!", Colors.green);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DashboardScreen()),
        );
      } else {
        String backendMessage = responseData['title'] ?? 'Login failed!';

        _showSnack(backendMessage, Colors.redAccent);
      }
    } catch (e) {
      _showSnack("Something went wrong. Please try again.\nError: $e", Colors.redAccent);
    } finally {
      setState(() => isLoading = false);
    }

    return null;
  }

//  SnackBar
  void _showSnack(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.r)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.primary,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 400.h,
              alignment: Alignment.center,
              child: Text(
                "Welcome!!",
                style: TextStyle(
                  fontSize: 60.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(60.r),
                    topRight: Radius.circular(60.r),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: 40.w, vertical: 80.h),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        TextField(
                          controller: _usernameController,
                          decoration: InputDecoration(
                            labelText: "Email",
                            prefixIcon: const Icon(Icons.person_2_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ),
                        Gap(g: 50.h),
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: "Password",
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ),
                        Gap(g: 50.h),
                        // Row(
                        //   children: [
                        //     TextButton(
                        //       onPressed: () {},
                        //       child: Text(
                        //         "Forgot Password?",
                        //         style: TextStyle(color: AppColor.primary),
                        //       ),
                        //     ),
                        //   ],
                        // ),
                        // Gap(g: 10.h),
                        //
                        // Login Button
                        isLoading
                            ? const CircularProgressIndicator()
                            : Button(
                          text: "Sign In",
                          onTap: _login,
                          w: double.infinity,
                          h: 40,
                          curve: 30,
                          size: 20,
                        ),
                        //
                        // Gap(g: 25.h),
                        // Row(
                        //   mainAxisAlignment: MainAxisAlignment.center,
                        //   children: [
                        //     const Text("Don't have an account? "),
                        //     GestureDetector(
                        //       onTap: () {},
                        //       child: Text(
                        //         "Sign Up",
                        //         style: TextStyle(
                        //           color: AppColor.primary,
                        //           fontWeight: FontWeight.bold,
                        //         ),
                        //       ),
                        //     ),
                        //   ],
                        // ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
