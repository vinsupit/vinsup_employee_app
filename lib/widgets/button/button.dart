import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:vinsup_infotech/app/app_theme.dart';


class AuthButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onpressed;
  const AuthButton({super.key, required this.title, required this.onpressed, required this.icon});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
        height: 40.h,
        width: 250.w,
        child: ElevatedButton.icon(
          onPressed: onpressed,
          icon: Icon(icon,color:Colors.white),
          label: Text(title,style: VinsupTheme.titleSmall(Colors.white, FontWeight.bold),),
          style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              backgroundColor: VinsupTheme.primaryColor,
              foregroundColor: Colors.white),
        ));
  }
}
