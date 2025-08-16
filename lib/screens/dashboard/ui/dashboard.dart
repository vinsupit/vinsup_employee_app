import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vinsup_infotech/screens/dashboard/widget/dashboard_card.dart';
import '../../../app/app_theme.dart';
import '../../../widgets/appbar/vinsup_appbar.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
      child: Scaffold(
        appBar: VinsupAppBar(),
        body: Column(
          children: [
            SizedBox(
              height: 30,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Expanded(
                    child: DashboardCard(
                      onTap: () {
                        Get.toNamed('/empattendance');
                      },
                      title: 'Employee ',
                      subtitle: 'Attendance',
                      image: 'assets/images/2.png',
                    ),
                  ),
                  SizedBox(
                    width: 25,
                  ),
                  Expanded(
                    child: DashboardCard(
                      onTap: () {
                        Get.toNamed('/studattendance');
                      },
                      title: 'Student',
                      subtitle: 'Attendance',
                      image: 'assets/images/5.png',
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 25,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Expanded(
                    child: DashboardCard(
                      onTap: () {
                        Get.toNamed('/salaryreport');
                      },
                      title: 'Salary',
                      subtitle: 'Report',
                      image: 'assets/images/3.png',
                    ),
                  ),
                  SizedBox(
                    width: 25,
                  ),
                  Expanded(
                    child: DashboardCard(
                      onTap: () {
                        Get.toNamed('/profile');
                      },
                      title: 'My',
                      subtitle: 'Profile',
                      image: 'assets/images/avatar.png',
                    ),
                  ),
                ],
              ),
            ),

          ],
        ),
      ),
    );
  }
  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text('Confirm Logout'),
        content: Text('Are you sure you want to logout?'),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red,foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/login');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green,foregroundColor: Colors.white),
            child: Text('Logout'),
          ),
        ],
      ),
    );
  }
}
