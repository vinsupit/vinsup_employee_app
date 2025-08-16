import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:vinsup_infotech/app/app_theme.dart';
import '../../../widgets/appbar/custom_appbar.dart';

class AttendanceList extends StatefulWidget {
  const AttendanceList({super.key});

  @override
  State<AttendanceList> createState() => _AttendanceListState();
}

class _AttendanceListState extends State<AttendanceList> {
  late String courseName;
  List<Map<String, dynamic>> students = [];
  List<Map<String, dynamic>> filteredStudents = [];
  bool _isInit = false;
  String searchQuery = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is String) {
        courseName = args;
        fetchStudents();
        _isInit = true;
      }
    }
  }

  Future<void> fetchStudents() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('students')
        .where('courseName', isEqualTo: courseName)
        .get();

    if (!mounted) return;

    final data = snapshot.docs.map((doc) {
      final d = doc.data();
      d['id'] = doc.id;
      return d;
    }).toList();

    setState(() {
      students = data;
      filteredStudents = data; // initially show all
    });
  }

  void filterSearchResults(String query) {
    List<Map<String, dynamic>> results = [];
    if (query.isEmpty) {
      results = students;
    } else {
      results = students.where((student) {
        final name = (student['studentName'] ?? '').toString().toLowerCase();
        return name.contains(query.toLowerCase());
      }).toList();
    }
    setState(() {
      searchQuery = query;
      filteredStudents = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),

      child: Scaffold(
        appBar: CusotmAppBar(
          title: 'Attendance List',
          leading: Icons.arrow_back,
          onTap: () => Navigator.pop(context),
        ),
        body: Column(
          children: [
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TextField(
                onChanged: filterSearchResults,
                decoration: InputDecoration(
                  labelText: 'Search by name',
                  prefixIcon: Icon(Icons.search),
                  contentPadding: EdgeInsets.symmetric(horizontal: 10,vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:  BorderSide(color: VinsupTheme.primaryColor,width: 2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:  BorderSide(color:VinsupTheme.primaryColor,width: 2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:  BorderSide(color: VinsupTheme.primaryColor,width: 2),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (filteredStudents.isEmpty)
              const Center(child: Text('No students found')),
            if (filteredStudents.isNotEmpty)
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: DataTable(
                        border: TableBorder.all(color: VinsupTheme.primaryColor),
                        headingRowColor:
                        WidgetStateProperty.all(VinsupTheme.primaryColor),
                        dataRowColor: WidgetStateProperty.all(Colors.white),
                        headingTextStyle:
                        VinsupTheme.bodySmall(Colors.white, FontWeight.bold),
                        dataTextStyle:
                        VinsupTheme.labelLarge(Colors.black, FontWeight.bold),
                        columns: const [
                          DataColumn(label: Text('Sno')),
                          DataColumn(label: Text('Name')),
                          DataColumn(label: Text('Type')),
                          DataColumn(label: Text('Action')),
                        ],
                        rows: List.generate(filteredStudents.length, (index) {
                          final student = filteredStudents[index];
                          return DataRow(cells: [
                            DataCell(Text('${index + 1}')),
                            DataCell(Text(student['studentName'] ?? '')),
                            DataCell(Text(student['courseType'] ?? '')),
                            DataCell(Row(
                              children: [
                                IconButton(
                                  onPressed: () {
                                    Navigator.pushNamed(
                                      context,
                                      '/attendancedetails',
                                      arguments: student,
                                    );
                                  },
                                  icon: Icon(
                                    Icons.visibility_rounded,
                                    color: Colors.blue.shade900,
                                    size: 25,
                                  ),
                                ),
                              ],
                            )),
                          ]);
                        }),
                      ),
                    ),
                  ),
                ),
              ),
            SizedBox(height: 20,)
          ],
        ),
      ),
    );
  }
}
