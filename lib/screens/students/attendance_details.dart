import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vinsup_infotech/app/app_theme.dart';
import '../../widgets/appbar/custom_appbar.dart';

class AttendanceDetails extends StatefulWidget {
@override
State<AttendanceDetails> createState() => _AttendanceDetailsState();
}

class _AttendanceDetailsState extends State<AttendanceDetails> {
  Map<String, dynamic>? studentData;
  bool isLoading = true;

  bool isClockedIn = false;
  bool isClockedOut = false;

  String? clockInStr;
  String? clockOutStr;
  DateTime? _fromDate;
  DateTime? _toDate;

  List<Map<String, dynamic>> _attendanceData = [];

  int workingDays = 0;
  int presentDays = 0;
  int absentDays = 0;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _fromDate = now;
    _toDate = now;
  }



  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      studentData = args;
      _checkTodayAttendance();
      fetchAttendanceSummary(); // fetch one-week summary
    }
  }
  int calculateWorkingDays(DateTime start, DateTime end, List<String> holidayDates) {
    final format = DateFormat('yyyy-MM-dd');
    final holidaySet = holidayDates.toSet();
    int workingDays = 0;

    for (DateTime day = start;
    day.isBefore(end.add(Duration(days: 1)));
    day = day.add(Duration(days: 1))) {
      final isWeekend = day.weekday == DateTime.saturday || day.weekday == DateTime.sunday;
      final dayStr = format.format(day);

      if (!isWeekend && !holidaySet.contains(dayStr)) {
        workingDays++;
      }
    }
    return workingDays;
  }

  Future<void> _checkTodayAttendance() async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final docId = '${studentData!['id']}_$today';

    final doc = await FirebaseFirestore.instance
        .collection('student_attendance')
        .doc(docId)
        .get();

    if (doc.exists) {
      final data = doc.data()!;
      setState(() {
        isClockedIn = data['clockIn'] != null;
        isClockedOut = data['clockOut'] != null;
        clockInStr = data['clockIn'] != null
            ? DateFormat('hh:mm a').format(data['clockIn'].toDate())
            : null;
        clockOutStr = data['clockOut'] != null
            ? DateFormat('hh:mm a').format(data['clockOut'].toDate())
            : null;
        isLoading = false;
      });
    } else {
      setState(() {
        isClockedIn = false;
        isClockedOut = false;
        clockInStr = null;
        clockOutStr = null;
        isLoading = false;
      });
    }
  }

  Future<void> _clockIn() async {
    final now = Timestamp.now();
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final docId = '${studentData!['id']}_$today';

    await FirebaseFirestore.instance
        .collection('student_attendance')
        .doc(docId)
        .set({
      'uid': studentData!['id'],
      'studentName': studentData!['studentName'],
      'date': today,
      'clockIn': now,
      'clockOut': null,
    });

    await _checkTodayAttendance();
  }

  Future<void> _clockOut() async {
    final now = Timestamp.now();
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final docId = '${studentData!['id']}_$today';

    await FirebaseFirestore.instance
        .collection('student_attendance')
        .doc(docId)
        .update({'clockOut': now});

    await _checkTodayAttendance();
  }
  Future<void> _selectDate(BuildContext context, bool isFrom) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
          child: child ?? const SizedBox(),
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isFrom) {
          _fromDate = picked;
        } else {
          _toDate = picked;
        }
      });

      if (_fromDate != null && _toDate != null) {
        fetchAttendanceSummary();
      }
    }
  }
  Future<void> fetchAttendanceSummary() async {
    if (studentData == null || _fromDate == null || _toDate == null) return;

    final from = DateFormat('yyyy-MM-dd').format(_fromDate!);
    final to = DateFormat('yyyy-MM-dd').format(_toDate!);

    // 1. Fetch student attendance
    final query = await FirebaseFirestore.instance
        .collection('student_attendance')
        .where('uid', isEqualTo: studentData!['id'])
        .where('date', isGreaterThanOrEqualTo: from)
        .where('date', isLessThanOrEqualTo: to)
        .get();

    // 2. Map attendance by date
    Map<String, Map<String, dynamic>> attendanceMap = {};
    for (var doc in query.docs) {
      final data = doc.data();
      attendanceMap[data['date']] = data;
    }

    // 3. Fetch holiday list from Firestore
    final holidayDates = await _fetchHolidayDates();
    final holidaySet = holidayDates.toSet();

    // 4. Build full list of attendance days
    List<Map<String, dynamic>> fullData = [];
    int calculatedWorkingDays = 0;
    DateTime current = _fromDate!;

    while (current.isBefore(_toDate!.add(Duration(days: 1)))) {
      final dateStr = DateFormat('yyyy-MM-dd').format(current);
      final record = attendanceMap[dateStr];

      final isWeekend = current.weekday == DateTime.saturday || current.weekday == DateTime.sunday;
      final isHoliday = holidaySet.contains(dateStr);

      final status = record != null && record['clockIn'] != null ? 'Present' : 'Absent';

      // Count only if it's a working day
      if (!isWeekend && !isHoliday) {
        calculatedWorkingDays++;
      }

      fullData.add({
        'date': dateStr,
        'clockIn': record?['clockIn'],
        'clockOut': record?['clockOut'],
        'status': (!isWeekend && !isHoliday) ? status : 'Holiday',
      });

      current = current.add(Duration(days: 1));
    }

    final presentCount = fullData.where((d) => d['status'] == 'Present').length;
    final absentCount = fullData.where((d) => d['status'] == 'Absent').length;

    setState(() {
      _attendanceData = fullData;
      workingDays = calculatedWorkingDays;
      presentDays = presentCount;
      absentDays = absentCount;
    });
  }

  Future<List<String>> _fetchHolidayDates() async {
    final holidaysSnapshot = await FirebaseFirestore.instance
        .collection('holidays')
        .get();

    return holidaysSnapshot.docs.map((doc) => doc['date'] as String).toList();
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return MediaQuery(      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),


      child: Scaffold(
        appBar: CusotmAppBar(
          title: 'Student Attendance',
          leading: Icons.arrow_back,
          onTap: () => Navigator.pop(context),
        ),
        body: isLoading
            ? Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
              child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
              children: [

                Card(
                  color: Colors.white,
                  elevation: 4,
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 35,
                              backgroundColor: VinsupTheme.primaryColor,
                              child: Icon(Icons.person, color: Colors.white, size: 40),
                            ),
                            SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(studentData?['studentName'] ?? '',
                                    style: TextStyle(
                                        fontSize: 18, fontWeight: FontWeight.bold)),
                                Text(studentData?['courseName'] ?? ''),
                                Text('Date: ${DateFormat('dd/MM/yyyy').format(today)}'),
                              ],
                            )
                          ],
                        ),
                        SizedBox(height: 5),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Duration:${studentData?['startDate'] ?? ''} - ${studentData?['finishDate'] ?? ''} ',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: (isClockedIn || isClockedOut) ? null : _clockIn,
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white),
                                child: Text(clockInStr ?? 'Clock In'),
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: (!isClockedIn || isClockedOut)
                                    ? null
                                    : () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (context) => MediaQuery(
                                      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),

                                      child: AlertDialog(
                                        backgroundColor: Colors.white,
                                        title:  Text('Confirm Clock Out',style:VinsupTheme.titleSmall(Colors.black, FontWeight.bold),),
                                        content: const Text('Are you sure you want to clock out?'),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(context, false),
                                            child: const Text('Cancel'),
                                          ),
                                          ElevatedButton(
                                            onPressed: () => Navigator.pop(context, true),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.red,
                                              foregroundColor: Colors.white
                                            ),
                                            child: const Text('Yes, Clock Out'),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );

                                  if (confirm == true) {
                                    _clockOut(); // Call your clock out function
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                ),
                                child: Text(clockOutStr ?? 'Clock Out'),
                              ),
                            )

                          ],
                        )
                      ],
                    ),
                  ),
                ),
                // Date filters
                SizedBox(height: 10),
                Text('Attendance Details:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal:10,),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _selectDate(context, true),
                          child: AbsorbPointer(
                            child: TextFormField(
                              decoration: InputDecoration(
                                labelText: 'From Date',
                                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(color: Colors.grey.shade400, width: 2),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(color: Colors.grey.shade400, width: 2),
                                ),
                              ),
                              controller: TextEditingController(
                                text: _fromDate != null
                                    ? DateFormat('yyyy-MM-dd').format(_fromDate!)
                                    : '',
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _selectDate(context, false),
                          child: AbsorbPointer(
                            child: TextFormField(
                              decoration: InputDecoration(
                                labelText: 'To Date',
                                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(color: Colors.grey.shade400, width: 2),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(color: Colors.grey.shade400, width: 2),
                                ),
                              ),
                              controller: TextEditingController(
                                text: _toDate != null
                                    ? DateFormat('yyyy-MM-dd').format(_toDate!)
                                    : '',
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                // Summary Cards
                if (_fromDate != null && _toDate != null)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatCard(
                          'Working Days', workingDays.toString(), Colors.blue),
                      _buildStatCard(
                          'Present', presentDays.toString(), Colors.green),
                      _buildStatCard('Absent', absentDays.toString(), Colors.red),
                    ],
                  ),

                SizedBox(height: 15),

                // Table view
                if (_attendanceData.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            border: TableBorder.all(color: VinsupTheme.primaryColor),
                            headingRowColor: WidgetStateProperty.all(VinsupTheme.primaryColor),
                            dataRowColor: WidgetStateProperty.all(Colors.white),
                            headingTextStyle: VinsupTheme.bodySmall(Colors.white, FontWeight.bold),
                            dataTextStyle: VinsupTheme.labelLarge(Colors.black, FontWeight.bold),
                            columns: const [
                              DataColumn(label: Text('Date')),
                              DataColumn(label: Text('Day')),
                              DataColumn(label: Text('Clock In')),
                              DataColumn(label: Text('Clock Out')),
                              DataColumn(label: Text('Status')),
                            ],
                            rows: _attendanceData.map((data) {
                              final status = data['status'] ?? 'Absent';
                              final color = status == 'Present' ? Colors.green : Colors.red;
                              final isHoliday = data['status'] == 'Holiday';
                              final rowColor = isHoliday ? Colors.grey.shade200 : Colors.white;

                              final dateStr = data['date'] ?? '';
                              final weekday = dateStr.isNotEmpty
                                  ? DateFormat('EEEE').format(DateTime.parse(dateStr))
                                  : '';

                              return DataRow(
                                color: WidgetStateProperty.all(rowColor),
                                cells: [
                                  DataCell(Text(dateStr)),
                                  DataCell(Text(weekday)), // NEW CELL
                                  DataCell(Text(data['clockIn'] != null
                                      ? DateFormat('hh:mm a').format(data['clockIn'].toDate())
                                      : '-')),
                                  DataCell(Text(data['clockOut'] != null
                                      ? DateFormat('hh:mm a').format(data['clockOut'].toDate())
                                      : '-')),
                                  DataCell(Text(
                                    data['status'] ?? '',
                                    style: TextStyle(
                                      color: data['status'] == 'Present'
                                          ? Colors.green
                                          : data['status'] == 'Absent'
                                          ? Colors.red
                                          : Colors.grey,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )),
                                ],
                              );
                            }).toList(),

                          ),
                        )

                      ),
                    ],
                  )
              ],
                      ),
                    ),
            ),
      ),
    );
  }
  Widget _buildStatCard(String title, String value, Color color) {
    return Expanded(
      child: Card(
        color: Colors.white,
        elevation: 4,
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            children: [
              Text(value,
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold, color: color)),
              SizedBox(height: 4),
              Text(title, style: TextStyle(fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }

}


// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:vinsup_infotech/app/app_theme.dart';
// import '../../widgets/appbar/custom_appbar.dart';
//
// class AttendanceDetails extends StatefulWidget {
// @override
// State<AttendanceDetails> createState() => _AttendanceDetailsState();
// }
//
// class _AttendanceDetailsState extends State<AttendanceDetails> {
//   Map<String, dynamic>? studentData;
//   bool isLoading = true;
//
//   bool isClockedIn = false;
//   bool isClockedOut = false;
//
//   String? clockInStr;
//   String? clockOutStr;
//   DateTime? _fromDate;
//   DateTime? _toDate;
//
//   List<Map<String, dynamic>> _attendanceData = [];
//
//   int workingDays = 0;
//   int presentDays = 0;
//   int absentDays = 0;
//
//   @override
//   void initState() {
//     super.initState();
//     final now = DateTime.now();
//     _fromDate = now.subtract(Duration(days: 6)); // 7 days including today
//     _toDate = now;
//   }
//
//
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     final args = ModalRoute.of(context)?.settings.arguments;
//     if (args is Map<String, dynamic>) {
//       studentData = args;
//       _checkTodayAttendance();
//       fetchAttendanceSummary(); // fetch one-week summary
//     }
//   }
//
//   Future<void> _checkTodayAttendance() async {
//     final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
//     final docId = '${studentData!['id']}_$today';
//
//     final doc = await FirebaseFirestore.instance
//         .collection('student_attendance')
//         .doc(docId)
//         .get();
//
//     if (doc.exists) {
//       final data = doc.data()!;
//       setState(() {
//         isClockedIn = data['clockIn'] != null;
//         isClockedOut = data['clockOut'] != null;
//         clockInStr = data['clockIn'] != null
//             ? DateFormat('hh:mm a').format(data['clockIn'].toDate())
//             : null;
//         clockOutStr = data['clockOut'] != null
//             ? DateFormat('hh:mm a').format(data['clockOut'].toDate())
//             : null;
//         isLoading = false;
//       });
//     } else {
//       setState(() {
//         isClockedIn = false;
//         isClockedOut = false;
//         clockInStr = null;
//         clockOutStr = null;
//         isLoading = false;
//       });
//     }
//   }
//
//   Future<void> _clockIn() async {
//     final now = Timestamp.now();
//     final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
//     final docId = '${studentData!['id']}_$today';
//
//     await FirebaseFirestore.instance
//         .collection('student_attendance')
//         .doc(docId)
//         .set({
//       'uid': studentData!['id'],
//       'studentName': studentData!['studentName'],
//       'date': today,
//       'clockIn': now,
//       'clockOut': null,
//     });
//
//     await _checkTodayAttendance();
//   }
//
//   Future<void> _clockOut() async {
//     final now = Timestamp.now();
//     final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
//     final docId = '${studentData!['id']}_$today';
//
//     await FirebaseFirestore.instance
//         .collection('student_attendance')
//         .doc(docId)
//         .update({'clockOut': now});
//
//     await _checkTodayAttendance();
//   }
//   Future<void> _selectDate(BuildContext context, bool isFrom) async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2101),
//     );
//     if (picked != null) {
//       setState(() {
//         if (isFrom) {
//           _fromDate = picked;
//         } else {
//           _toDate = picked;
//         }
//       });
//       if (_fromDate != null && _toDate != null) {
//         fetchAttendanceSummary();
//       }
//     }
//   }
//   Future<void> fetchAttendanceSummary() async {
//     if (studentData == null || _fromDate == null || _toDate == null) return;
//
//     final from = DateFormat('yyyy-MM-dd').format(_fromDate!);
//     final to = DateFormat('yyyy-MM-dd').format(_toDate!);
//
//     final query = await FirebaseFirestore.instance
//         .collection('student_attendance')
//         .where('uid', isEqualTo: studentData!['id'])
//         .where('date', isGreaterThanOrEqualTo: from)
//         .where('date', isLessThanOrEqualTo: to)
//         .get();
//
//     // Map attendance by date
//     Map<String, Map<String, dynamic>> attendanceMap = {};
//     for (var doc in query.docs) {
//       final data = doc.data();
//       attendanceMap[data['date']] = data;
//     }
//
//     // Generate 7-day list
//     List<Map<String, dynamic>> fullData = [];
//     DateTime current = _fromDate!;
//     while (current.isBefore(_toDate!.add(Duration(days: 1)))) {
//       final dateStr = DateFormat('yyyy-MM-dd').format(current);
//       final record = attendanceMap[dateStr];
//
//       fullData.add({
//         'date': dateStr,
//         'clockIn': record?['clockIn'],
//         'clockOut': record?['clockOut'],
//         'status': record != null && record['clockIn'] != null ? 'Present' : 'Absent',
//       });
//
//       current = current.add(Duration(days: 1));
//     }
//
//     setState(() {
//       _attendanceData = fullData;
//       workingDays = fullData.length;
//       presentDays = fullData.where((d) => d['status'] == 'Present').length;
//       absentDays = workingDays - presentDays;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final today = DateTime.now();
//     return MediaQuery(      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
//
//
//       child: Scaffold(
//         appBar: CusotmAppBar(
//           title: 'Student Attendance',
//           leading: Icons.arrow_back,
//           onTap: () => Navigator.pop(context),
//         ),
//         body: isLoading
//             ? Center(child: CircularProgressIndicator())
//             : SingleChildScrollView(
//           physics: AlwaysScrollableScrollPhysics(),
//               child: Padding(
//                       padding: const EdgeInsets.all(16),
//                       child: Column(
//               children: [
//
//                 Card(
//                   color: Colors.white,
//                   elevation: 4,
//                   child: Padding(
//                     padding: EdgeInsets.all(16),
//                     child: Column(
//                       children: [
//                         Row(
//                           children: [
//                             CircleAvatar(
//                               radius: 35,
//                               backgroundColor: VinsupTheme.primaryColor,
//                               child: Icon(Icons.person, color: Colors.white, size: 40),
//                             ),
//                             SizedBox(width: 16),
//                             Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(studentData?['studentName'] ?? '',
//                                     style: TextStyle(
//                                         fontSize: 18, fontWeight: FontWeight.bold)),
//                                 Text(studentData?['courseName'] ?? ''),
//                                 Text('Date: ${DateFormat('dd/MM/yyyy').format(today)}'),
//                               ],
//                             )
//                           ],
//                         ),
//                         SizedBox(height: 20),
//                         Row(
//                           children: [
//                             Expanded(
//                               child: ElevatedButton(
//                                 onPressed: (isClockedIn || isClockedOut) ? null : _clockIn,
//                                 style: ElevatedButton.styleFrom(
//                                     backgroundColor: Colors.green,
//                                     foregroundColor: Colors.white),
//                                 child: Text(clockInStr ?? 'Clock In'),
//                               ),
//                             ),
//                             SizedBox(width: 10),
//                             Expanded(
//                               child: ElevatedButton(
//                                 onPressed: (!isClockedIn || isClockedOut) ? null : _clockOut,
//                                 style: ElevatedButton.styleFrom(
//                                     backgroundColor: Colors.red,
//                                     foregroundColor: Colors.white),
//                                 child: Text(clockOutStr ?? 'Clock Out'),
//                               ),
//                             ),
//                           ],
//                         )
//                       ],
//                     ),
//                   ),
//                 ),
//                 // Date filters
//                 SizedBox(height: 10),
//                 Text('Attendance Details:',
//                     style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//                 SizedBox(height: 20),
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 5),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: GestureDetector(
//                           onTap: () => _selectDate(context, true),
//                           child: AbsorbPointer(
//                             child: TextFormField(
//                               decoration: InputDecoration(
//                                 labelText: 'From Date',
//                                 contentPadding: EdgeInsets.symmetric(horizontal: 10,vertical: 10),
//                                 enabledBorder: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(8),
//                                   borderSide:  BorderSide(color:Colors.grey.shade400,width: 2),
//                                 ),
//                                 focusedBorder: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(8),
//                                   borderSide:  BorderSide(color:Colors.grey.shade400,width: 2),
//                                 ),
//                               ),
//                               controller: TextEditingController(
//                                   text: _fromDate != null
//                                       ? DateFormat('yyyy-MM-dd')
//                                       .format(_fromDate!)
//                                       : ''),
//                             ),
//                           ),
//                         ),
//                       ),
//                       SizedBox(width: 10),
//                       Expanded(
//                         child: GestureDetector(
//                           onTap: () => _selectDate(context, false),
//                           child: AbsorbPointer(
//                             child: TextFormField(
//                               decoration: InputDecoration(labelText: 'To Date',
//                                 contentPadding: EdgeInsets.symmetric(horizontal: 10,vertical: 10),
//                                 enabledBorder: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(8),
//                                   borderSide:  BorderSide(color:Colors.grey.shade400,width: 2),
//                                 ),
//                                 focusedBorder: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(8),
//                                   borderSide:  BorderSide(color:Colors.grey.shade400,width: 2),
//                                 ),
//                               ),
//                               controller: TextEditingController(
//                                   text: _toDate != null
//                                       ? DateFormat('yyyy-MM-dd').format(_toDate!)
//                                       : ''),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 SizedBox(height: 20),
//
//                 // Summary Cards
//                 if (_fromDate != null && _toDate != null)
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceAround,
//                     children: [
//                       _buildStatCard(
//                           'Working Days', workingDays.toString(), Colors.blue),
//                       _buildStatCard(
//                           'Present', presentDays.toString(), Colors.green),
//                       _buildStatCard('Absent', absentDays.toString(), Colors.red),
//                     ],
//                   ),
//
//                 SizedBox(height: 15),
//
//                 // Table view
//                 if (_attendanceData.isNotEmpty)
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Center(
//                         child: SingleChildScrollView(
//                           scrollDirection: Axis.horizontal,
//                           child: DataTable(
//                             border: TableBorder.all(color: VinsupTheme.primaryColor),
//                             headingRowColor: WidgetStateProperty.all(VinsupTheme.primaryColor),
//                             dataRowColor: WidgetStateProperty.all(Colors.white),
//                             headingTextStyle: VinsupTheme.bodySmall(Colors.white, FontWeight.bold),
//                             dataTextStyle: VinsupTheme.labelLarge(Colors.black, FontWeight.bold),
//                             columns: const [
//                               DataColumn(label: Text('Date')),
//                               DataColumn(label: Text('Clock In')),
//                               DataColumn(label: Text('Clock Out')),
//                               DataColumn(label: Text('Status')),
//                             ],
//                             rows: _attendanceData.map((data) {
//                               final status = data['status'] ?? 'Absent';
//                               final color = status == 'Present' ? Colors.green : Colors.red;
//
//                               return DataRow(
//                                 cells: [
//                                   DataCell(Text(data['date'] ?? '')),
//                                   DataCell(Text(data['clockIn'] != null
//                                       ? DateFormat('hh:mm a').format(data['clockIn'].toDate())
//                                       : '-')),
//                                   DataCell(Text(data['clockOut'] != null
//                                       ? DateFormat('hh:mm a').format(data['clockOut'].toDate())
//                                       : '-')),
//                                   DataCell(Text(
//                                     status,
//                                     style: TextStyle(color: color, fontWeight: FontWeight.bold),
//                                   )),
//                                 ],
//                               );
//                             }).toList(),
//                           ),
//                         )
//
//                       ),
//                     ],
//                   )
//               ],
//                       ),
//                     ),
//             ),
//       ),
//     );
//   }
//   Widget _buildStatCard(String title, String value, Color color) {
//     return Expanded(
//       child: Card(
//         color: Colors.white,
//         elevation: 4,
//         child: Padding(
//           padding: EdgeInsets.all(12),
//           child: Column(
//             children: [
//               Text(value,
//                   style: TextStyle(
//                       fontSize: 20, fontWeight: FontWeight.bold, color: color)),
//               SizedBox(height: 4),
//               Text(title, style: TextStyle(fontSize: 14)),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
// }
