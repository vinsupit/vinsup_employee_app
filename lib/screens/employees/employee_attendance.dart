import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vinsup_infotech/app/app_theme.dart';
import '../../widgets/appbar/custom_appbar.dart';

class EmployeeAttendance extends StatefulWidget {
  @override
  State<EmployeeAttendance> createState() => _EmployeeAttendanceState();
}

class _EmployeeAttendanceState extends State<EmployeeAttendance> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? user;
  Map<String, dynamic>? userData;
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
    _toDate = now;
    _fromDate = now.subtract(Duration(days: 6)); // Last 7 days including today
    getUserData().then((_) => _checkTodayAttendance());
  }

  List<DateTime> _generateDateRange(DateTime start, DateTime end) {
    List<DateTime> dates = [];
    DateTime current = start;
    while (current.isBefore(end.add(Duration(days: 1)))) {
      dates.add(current);
      current = current.add(Duration(days: 1));
    }
    return dates;
  }


  Future<void> getUserData() async {
    user = _auth.currentUser;
    final doc = await FirebaseFirestore.instance
        .collection('registered_employee')
        .where('uid', isEqualTo: user!.uid)
        .limit(1)
        .get();

    if (doc.docs.isNotEmpty) {
      setState(() {
        userData = doc.docs.first.data();
        isLoading = false;
      });
    }
  }

  Future<void> _checkTodayAttendance() async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final docId = '${user!.uid}_$today';

    final doc = await FirebaseFirestore.instance
        .collection('emp_attendance')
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
      });
    } else {
      setState(() {
        isClockedIn = false;
        isClockedOut = false;
        clockInStr = null;
        clockOutStr = null;
      });
    }
  }
  Future<List<String>> _fetchHolidayDates() async {
    final holidaysSnapshot = await FirebaseFirestore.instance
        .collection('holidays')
        .get();

    return holidaysSnapshot.docs.map((doc) => doc['date'] as String).toList();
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
    if (_fromDate == null || _toDate == null) return;

    final from = DateFormat('yyyy-MM-dd').format(_fromDate!);
    final to = DateFormat('yyyy-MM-dd').format(_toDate!);

    final query = await FirebaseFirestore.instance
        .collection('emp_attendance')
        .where('uid', isEqualTo: user!.uid)
        .where('date', isGreaterThanOrEqualTo: from)
        .where('date', isLessThanOrEqualTo: to)
        .get();

    // Create a map of attendance data
    Map<String, Map<String, dynamic>> attendanceMap = {};
    for (var doc in query.docs) {
      final data = doc.data();
      attendanceMap[data['date']] = data;
    }

    // Generate all dates between _fromDate and _toDate
    List<Map<String, dynamic>> mergedData = [];
    DateTime currentDate = _fromDate!;
    while (currentDate.isBefore(_toDate!.add(Duration(days: 1)))) {
      final dateStr = DateFormat('yyyy-MM-dd').format(currentDate);
      if (attendanceMap.containsKey(dateStr)) {
        mergedData.add(attendanceMap[dateStr]!);
      } else {
        mergedData.add({
          'date': dateStr,
          'clockIn': null,
          'clockOut': null,
        });
      }
      currentDate = currentDate.add(Duration(days: 1));
    }

    setState(() {
      _attendanceData = mergedData;
      workingDays = mergedData.length;
      presentDays = mergedData.where((d) => d['clockIn'] != null &&  (d['clockOut'] != null || d['clockOut'] == null)).length;
      absentDays = workingDays - presentDays;
    });
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),

      child: Scaffold(
        appBar: CusotmAppBar(
          title: 'Employee Attendance',
          leading: Icons.arrow_back,
          onTap: () => Get.back(),
        ),
        body: RefreshIndicator(
          backgroundColor: VinsupTheme.primaryColor,
          color: Colors.white,
          onRefresh: () async {
            await getUserData();
            await _checkTodayAttendance();
          },
          child: SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile + Clock In/Out
                Card(
                  color: Colors.white,
                  elevation: 4,
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(radius: 35, child: Icon(Icons.person,color: Colors.white,size: 40,),backgroundColor: VinsupTheme.primaryColor,),
                            SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(userData?['name'] ?? '',
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold)),
                                Text(userData?['designation'] ?? ''),
                                Text(
                                    'Date: ${DateFormat('dd/MM/yyyy').format(today)}'),
                              ],
                            )
                          ],
                        ),
                        SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: (isClockedIn || isClockedOut)
                                    ? null
                                    : () async {
                                        final now = Timestamp.now();
                                        final docId =
                                            '${user!.uid}_${DateFormat('yyyy-MM-dd').format(today)}';

                                        await FirebaseFirestore.instance
                                            .collection('emp_attendance')
                                            .doc(docId)
                                            .set({
                                          'uid': user!.uid,
                                          'name': userData?['name'] ?? '',
                                          'date': DateFormat('yyyy-MM-dd')
                                              .format(today),
                                          'clockIn': now,
                                          'clockOut': null,
                                        });
                                        await _checkTodayAttendance();
                                      },
                                child: Text(clockInStr ?? 'Clock In'),
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white),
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
                                    final now = Timestamp.now();
                                    final docId =
                                        '${user!.uid}_${DateFormat('yyyy-MM-dd').format(today)}';

                                    await FirebaseFirestore.instance
                                        .collection('emp_attendance')
                                        .doc(docId)
                                        .update({
                                      'clockOut': now,
                                    });

                                    await _checkTodayAttendance();
                                  }
                                },
                                child: Text(clockOutStr ?? 'Clock Out'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),

                          ],
                        )
                      ],
                    ),
                  ),
                ),

                // Date filters
                SizedBox(height: 10),
                // Date filters
                SizedBox(height: 10),
                Text('Attendance Details:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _selectDate(context, true),
                          child: AbsorbPointer(
                            child: TextFormField(
                              decoration: InputDecoration(
                                labelText: 'From Date',
                                contentPadding: EdgeInsets.symmetric(horizontal: 10,vertical: 10),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:  BorderSide(color:Colors.grey.shade400,width: 2),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:  BorderSide(color:Colors.grey.shade400,width: 2),
                                ),
                              ),
                              controller: TextEditingController(
                                  text: _fromDate != null
                                      ? DateFormat('yyyy-MM-dd')
                                      .format(_fromDate!)
                                      : ''),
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
                              decoration: InputDecoration(labelText: 'To Date',
                                contentPadding: EdgeInsets.symmetric(horizontal: 10,vertical: 10),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:  BorderSide(color:Colors.grey.shade400,width: 2),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:  BorderSide(color:Colors.grey.shade400,width: 2),
                                ),
                              ),
                              controller: TextEditingController(
                                  text: _toDate != null
                                      ? DateFormat('yyyy-MM-dd').format(_toDate!)
                                      : ''),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),
                SizedBox(height: 15),

                // Live attendance stream for last 7 days
                if (_fromDate != null && _toDate != null)
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('emp_attendance')
                        .where('uid', isEqualTo: user?.uid)
                        .where('date', isGreaterThanOrEqualTo: DateFormat('yyyy-MM-dd').format(_fromDate!))
                        .where('date', isLessThanOrEqualTo: DateFormat('yyyy-MM-dd').format(_toDate!))
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      }

                      return FutureBuilder<List<String>>(
                        future: _fetchHolidayDates(),
                        builder: (context, holidaySnapshot) {
                          if (!holidaySnapshot.hasData) {
                            return Center(child: CircularProgressIndicator());
                          }

                          final holidayDates = holidaySnapshot.data!;
                          final docs = snapshot.data?.docs ?? [];

                          // Build attendance map
                          Map<String, Map<String, dynamic>> attendanceMap = {};
                          for (var doc in docs) {
                            final data = doc.data() as Map<String, dynamic>;
                            attendanceMap[data['date']] = data;
                          }

                          final dates = _generateDateRange(_fromDate!, _toDate!);

                          List<DataRow> rows = [];
                          int working = 0;
                          int present = 0;

                          for (var date in dates) {
                            final dateStr = DateFormat('yyyy-MM-dd').format(date);
                            final weekday = DateFormat('EEEE').format(date); // Monday, Tuesday...
                            final isSunday = date.weekday == DateTime.sunday;
                            final isHoliday = holidayDates.contains(dateStr);

                            final isWorkingDay = !isSunday && !isHoliday;

                            if (isWorkingDay) working++;

                            final data = attendanceMap[dateStr];
                            final hasClockIn = data != null && data['clockIn'] != null;
                            final hasClockOut = data != null && data['clockOut'] != null;
                            final status = hasClockIn ? 'Present' : (isWorkingDay ? 'Absent' : 'Holiday');

                            if (hasClockIn && isWorkingDay) present++;

                            rows.add(DataRow(
                              cells: [
                                DataCell(Text('${dateStr} (${weekday})')),
                                DataCell(Text(hasClockIn ? DateFormat('hh:mm a').format(data!['clockIn'].toDate()) : '-')),
                                DataCell(Text(hasClockOut ? DateFormat('hh:mm a').format(data!['clockOut'].toDate()) : '-')),
                                DataCell(Text(
                                  status,
                                  style: TextStyle(
                                    color: status == 'Present' ? Colors.green : (status == 'Absent' ? Colors.red : Colors.grey),
                                    fontWeight: FontWeight.bold,
                                  ),
                                )),
                              ],
                            ));
                          }

                          int absent = working - present;

                          return Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _buildStatCard('Working Days', working.toString(), Colors.blue),
                                  _buildStatCard('Present', present.toString(), Colors.green),
                                  _buildStatCard('Absent', absent.toString(), Colors.red),
                                ],
                              ),
                              SizedBox(height: 20),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: DataTable(
                                  border: TableBorder.all(color: VinsupTheme.primaryColor),
                                  headingRowColor: WidgetStateProperty.all(VinsupTheme.primaryColor),
                                  dataRowColor: WidgetStateProperty.all(Colors.white),
                                  headingTextStyle: VinsupTheme.bodySmall(Colors.white, FontWeight.bold),
                                  dataTextStyle: VinsupTheme.labelLarge(Colors.black, FontWeight.bold),
                                  columns: const [
                                    DataColumn(label: Text('Date (Day)')),
                                    DataColumn(label: Text('Clock In')),
                                    DataColumn(label: Text('Clock Out')),
                                    DataColumn(label: Text('Status')),
                                  ],
                                  rows: rows,
                                ),
                              ),
                              SizedBox(height: 30),
                            ],
                          );
                        },
                      );
                    },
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


