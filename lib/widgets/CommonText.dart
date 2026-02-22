import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_attendence/utiliti/AppColor.dart';

class CommonText extends StatelessWidget {
  final String text;
  final double size;
  final Color color;
  final TextAlign? textAlign;
  final TextOverflow? overflow;
  final int? maxLines;
  final bool isItalic;
  final double? height;
  final double? letterSpacing;
  final FontWeight fontWeight;
  final VoidCallback? onTap;
  final String? fontFamily;
  final bool isDecoration;
  final Color? decorationColor;

  const CommonText(
      this.text, {
        this.size = 12,
        this.color = AppColor.primary,
        this.textAlign,
        this.overflow,
        this.maxLines,
        this.isItalic = false,
        this.height,
        this.letterSpacing,
        this.fontWeight = FontWeight.normal,
        this.onTap,
        this.fontFamily ,
        this.isDecoration = false,
        Key? key, this.decorationColor
      }) : super(key: key);

  const CommonText.extraBold(
      this.text, {
        this.size = 12,
        this.color = AppColor.primary,
        this.textAlign,
        this.overflow,
        this.maxLines,
        this.isItalic = false,
        this.height,
        this.letterSpacing,
        this.onTap,
        this.fontFamily ,
        this.isDecoration = false,
        Key? key, this.decorationColor,
      })  : fontWeight = FontWeight.w800,
        super(key: key);

  const CommonText.bold(
      this.text, {
        this.size = 12,
        this.color = AppColor.primary,
        this.textAlign,
        this.overflow,
        this.maxLines,
        this.isItalic = false,
        this.height,
        this.letterSpacing,
        this.onTap,
        this.fontFamily ,
        this.isDecoration = false,
        Key? key, this.decorationColor,
      })  : fontWeight = FontWeight.w700,
        super(key: key);

  const CommonText.semiBold(
      this.text, {
        this.size = 12,
        this.color = AppColor.primary,
        this.textAlign,
        this.overflow,
        this.maxLines,
        this.isItalic = false,
        this.height,
        this.letterSpacing,
        this.onTap,
        this.fontFamily ,
        this.isDecoration = false,
        Key? key, this.decorationColor,
      })  : fontWeight = FontWeight.w600,
        super(key: key);

  const CommonText.medium(
      this.text, {
        this.size = 12,
        this.color = AppColor.primary,
        this.textAlign,
        this.overflow,
        this.maxLines,
        this.isItalic = false,
        this.height,
        this.letterSpacing,
        this.onTap,
        this.fontFamily ,
        this.isDecoration = false,
        Key? key, this.decorationColor,
      })  : fontWeight = FontWeight.w500,
        super(key: key);

  const CommonText.regular(
      this.text, {
        this.size = 12,
        this.color = AppColor.primary,
        this.textAlign,
        this.overflow,
        this.maxLines,
        this.isItalic = false,
        this.height = 1.5,
        this.letterSpacing,
        this.onTap,
        this.fontFamily ,
        this.isDecoration = false,
        Key? key, this.decorationColor,
      })  : fontWeight = FontWeight.w400,
        super(key: key);

  const CommonText.light(
      this.text, {
        this.size = 12,
        this.color = AppColor.primary,
        this.textAlign,
        this.overflow,
        this.maxLines,
        this.isItalic = false,
        this.height = 1.5,
        this.letterSpacing,
        this.onTap,
        this.fontFamily ,
        this.isDecoration = false,
        Key? key, this.decorationColor,
      })  : fontWeight = FontWeight.w300,
        super(key: key);

  @override
  Widget build(BuildContext context) {
    var child = Text(
      text,
      textAlign: textAlign,
      overflow: overflow,
      maxLines: maxLines,
      style: TextStyle(
          fontFamily: fontFamily,
          color: color,
          fontSize: size,
          fontStyle: isItalic ? FontStyle.italic : null,
          fontWeight: fontWeight,
          height: height,
          letterSpacing: letterSpacing,
          decoration: isDecoration ? TextDecoration.underline : null,
          decorationColor: decorationColor
      ),
    );

    return onTap != null ? GestureDetector(onTap: onTap, child: child) : child;
  }
}
