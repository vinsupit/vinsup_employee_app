import 'package:flutter/material.dart';

import '../../app/app_theme.dart';

class CusotmAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CusotmAppBar({super.key, required this.title, required this.leading, required this.onTap});
final String title;
final IconData leading;
final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: VinsupTheme.primaryColor,
      automaticallyImplyLeading: false,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20))),
      titleTextStyle: VinsupTheme.titleMedium(Colors.white, FontWeight.bold),
      title:Text(title),
      centerTitle: true,
      leading: IconButton(onPressed: onTap, icon: Icon(leading,color: Colors.white,size: 25,)),
    );
  }

  @override
  // TODO: implement preferredSize
  Size get preferredSize => Size.fromHeight(70);
}
