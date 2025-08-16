import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:vinsup_infotech/app/app_theme.dart';
import '../../../widgets/appbar/custom_appbar.dart';
import '../widget/student_card.dart';

class StudentAttendance extends StatefulWidget {
  const StudentAttendance({super.key});

  @override
  State<StudentAttendance> createState() => _StudentAttendanceState();
}

class _StudentAttendanceState extends State<StudentAttendance> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Map<String, dynamic>> courseData = [];
  final String defaultImage = 'assets/images/vinsup.png';

  @override
  void initState() {
    super.initState();
    _loadCoursesWithStudentCount();
  }

  Future<void> _loadCoursesWithStudentCount() async {
    // Fetch all courses
    final coursesSnapshot = await _firestore.collection('courses').get();
    final studentSnapshot = await _firestore.collection('students').get();

    final students = studentSnapshot.docs.map((doc) => doc.data()).toList();

    List<Map<String, dynamic>> tempList = [];

    for (var courseDoc in coursesSnapshot.docs) {
      final courseName = courseDoc['courseName'];
      final count = students
          .where((student) => student['courseName'] == courseName)
          .length;

      tempList.add({
        'courseName': courseName,
        'count': count,
      });
    }

    setState(() {
      courseData = tempList;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),

      child: Scaffold(
        appBar: CusotmAppBar(
          title: 'Student List',
          leading: Icons.arrow_back,
          onTap: () => Navigator.pop(context),
        ),
        body: courseData.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : Padding(
          padding: const EdgeInsets.all(16.0),
          child: GridView.builder(
            itemCount: courseData.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.5,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemBuilder: (context, index) {
              final course = courseData[index];
              return StudentCard(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/attendancelist',
                    arguments: course['courseName'],
                  );
                },
                title: course['courseName'],
                count: '${course['count']}', image: 'assets/images/5.png',
              );
            },
          ),
        ),
      ),
    );
  }
}
