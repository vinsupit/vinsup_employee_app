import 'package:flutter/material.dart';
import 'package:vinsup_infotech/app/app_theme.dart';

class DashboardCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String image;
  final VoidCallback onTap;
  const DashboardCard(
      {super.key,
      required this.title,
      required this.image,
      required this.subtitle,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 155,
        width: 180,
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  spreadRadius: 4,
                  blurRadius: 4)
            ]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image(
              image: AssetImage(image),
              height: 60,
            ),
            SizedBox(
              height: 10,
            ),
            Center(
                child: Column(
              children: [
                Text(
                  title,
                  style: VinsupTheme.bodyMedium(
                      VinsupTheme.primaryColor, FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                Text(
                  subtitle,
                  style: VinsupTheme.bodyMedium(
                      VinsupTheme.primaryColor, FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ],
            ))
          ],
        ),
      ),
    );
  }
}
