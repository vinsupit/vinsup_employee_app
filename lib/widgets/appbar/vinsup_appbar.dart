import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/app_theme.dart';

class VinsupAppBar extends StatelessWidget implements PreferredSizeWidget {
  const VinsupAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 130,
      backgroundColor: VinsupTheme.primaryColor,
      automaticallyImplyLeading: false,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20))),
      titleTextStyle: VinsupTheme.titleMedium(Colors.white, FontWeight.bold),
      title: Column(
        children: [
          Row(
            children: [
              Image.asset(
                'assets/images/vinsup.png',
                height: 70,
              ),
              SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vinsup Infotech Private Limited',
                    style: VinsupTheme.bodyLarge(Colors.white, FontWeight.bold),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Text(
                    'Ayikudi,Tenkasi',
                    style:
                        VinsupTheme.bodyMedium(Colors.white, FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  // TODO: implement preferredSize
  Size get preferredSize => Size.fromHeight(130);
}
