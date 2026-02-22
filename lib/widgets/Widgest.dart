import 'package:flutter/material.dart';
import 'package:hr_attendence/utiliti/AppColor.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Size Box....
class Gap extends StatelessWidget {
  final double ? g;
  const Gap({
    Key ? key,
    this.g
  }):super(key: key);
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: g,
      width: g,
    );
  }
}


//Button...
class Button extends StatelessWidget {
  final String text;
  final Function()? onTap;
  final double? w;
  final double? h;
  final double? size;
  final double? curve;
  final Color? color;
  final Color? textColor;
  final Color? borderColor;
  final double? borderWidth;

  const Button({
    Key? key,
    required this.text,
    this.onTap,
    this.w,
    this.h,
    this.size,
    this.curve,
    this.color,
    this.textColor,
    this.borderColor, // New property for border color
    this.borderWidth, // New property for border width
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        width: w,
        height: h,
        decoration: ShapeDecoration(
          color: color ?? AppColor.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(curve ?? 16.r),
            side: BorderSide(
              color: borderColor ?? Colors.transparent,
              width: borderWidth ?? 2.0,
            ),
          ),
        ),
        child:Text(
          text,
          style: TextStyle(fontSize: size ?? 18.sp,
          color: textColor ?? Colors.white,),
        ),
      ),
    );
  }
}

