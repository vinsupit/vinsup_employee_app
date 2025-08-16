import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vinsup_infotech/app/app_theme.dart';
import '../../widgets/appbar/custom_appbar.dart';
import '../../widgets/appbar/vinsup_appbar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? userData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserDetails();
  }
  Future<void> _fetchUserDetails() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      print("Current UID: $uid");
      if (uid != null) {
        final doc = await FirebaseFirestore.instance
            .collection('registered_employee')
            .doc(uid)
            .get();

        if (doc.exists) {
          print("Fetched Data: ${doc.data()}");
          setState(() {
            userData = doc.data();
          });
        } else {
          print("No document found for UID: $uid");
        }
      } else {
        print("UID is null, user not logged in.");
      }
    } catch (e) {
      print("Error fetching user data: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }


  void logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  String formatDate(String? isoDate) {
    if (isoDate == null) return 'N/A';
    try {
      final date = DateTime.parse(isoDate);
      return DateFormat('dd-MM-yyyy').format(date);
    } catch (e) {
      return 'Invalid date';
    }
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),

      child: Scaffold(
        appBar: CusotmAppBar(
          title: 'My Profile',
          leading: Icons.arrow_back,
          onTap: () => Get.back(),
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
          children: [
            const SizedBox(height: 30),
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: Colors.grey.shade300,
                child: Icon(
                  Icons.person,
                  color: VinsupTheme.primaryColor,
                  size: 50,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              userData?['name'] ?? '',
              style: VinsupTheme.headlineSmall(
                  Colors.black, FontWeight.bold),
            ),
            Text(
              userData?['address'] ?? '',
              style: VinsupTheme.bodyLarge(
                  Colors.black, FontWeight.bold),
            ),
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      spreadRadius: 4,
                    )
                  ],
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: VinsupTheme.primaryColor),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    profileRow('Employee ID', userData?['empId']),
                    profileRow('Email', userData?['email']),
                    profileRow('Mobile', userData?['mobile']),
                    profileRow('Designation', userData?['designation']),
                    profileRow('DOB', formatDate(userData?['dob'])),
                    profileRow('DOJ', formatDate(userData?['doj'])),
                    profileRow('Emergency', userData?['emergency']),
                    const SizedBox(height: 10),
                    const Divider(thickness: 1),
                    GestureDetector(
                      onTap: (){logout(context);},
                      child: addCard('Logout', Icons.logout),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget addCard(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: SizedBox(
        height: 60,
        child: Row(
          children: [
            const SizedBox(width: 10),
            CircleAvatar(
              child: Icon(icon, color: Colors.white, size: 20),
              backgroundColor: VinsupTheme.primaryColor,
              radius: 15,
            ),
            const SizedBox(width: 10),
            Text(
              title,
              style: VinsupTheme.titleSmall(Colors.black, FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget profileRow(String title, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
      child: Row(
        children: [
          Text(
            '$title: ',
            style: VinsupTheme.bodyMedium(
                Colors.grey.shade800, FontWeight.w600),
          ),
          Expanded(
            child: Text(
              value ?? 'N/A',
              style: VinsupTheme.bodyMedium(
                  Colors.black, FontWeight.normal),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
