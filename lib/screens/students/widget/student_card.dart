import 'package:flutter/material.dart';
import 'package:vinsup_infotech/app/app_theme.dart';

class StudentCard extends StatelessWidget {
  const StudentCard({super.key, required this.title, required this.count, required this.image, required this.onTap});

  final String title;
  final String image;
  final String count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        height: 130,
        width: 100,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              spreadRadius: 3,
              blurRadius: 3,
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // Center content vertically
          crossAxisAlignment: CrossAxisAlignment.center, // Center content horizontally
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image(image: AssetImage(image),height: 50,),
                SizedBox(width: 20,),
                Text(
                  count,
                  style: VinsupTheme.titleLarge(
                    Colors.red,
                    FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                title,
                textAlign: TextAlign.center, // Center text
                style: VinsupTheme.labelLarge(
                  VinsupTheme.primaryColor,
                  FontWeight.bold,
                ),
                maxLines: 2, // Optional: limit lines
                overflow: TextOverflow.ellipsis, // Optional: handle overflow
              ),
            ),

          ],
        ),
      ),
    );
  }
}
