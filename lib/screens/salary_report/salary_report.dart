import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../widgets/appbar/custom_appbar.dart';
import '../../../app/app_theme.dart';

class SalaryReport extends StatefulWidget {
  const SalaryReport({super.key});

  @override
  State<SalaryReport> createState() => _SalaryReportState();
}

class _SalaryReportState extends State<SalaryReport> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool isLoading = true;

  List<Map<String, dynamic>> salaryData = [];
  Map<String, dynamic>? employeeDetails;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    fetchAllData();
  }
  Future<void> _selectDateRange(BuildContext context) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      await fetchAllData();
    }
  }


  Future<void> fetchAllData() async {
    final user = _auth.currentUser;
    if (user == null) return;

    setState(() => isLoading = true);

    try {
      final regSnap = await FirebaseFirestore.instance
          .collection('registered_employee')
          .doc(user.uid)
          .get();
      print('User Id --- > ${user.uid}');
      // if (!regSnap.exists) {
      //   print("Employee not registered.");
      //   return;
      // }

      final regData = regSnap.data();
      final empId = regData?['uid'];
      print('User Id 1--- > ${empId}');
      final empSnap = await FirebaseFirestore.instance
          .collection('emp_salary')
          .where('uid', isEqualTo: empId)
          .limit(1)
          .get();

      if (empSnap.docs.isNotEmpty) {
        employeeDetails = empSnap.docs.first.data();
      }

      final salarySnap = await FirebaseFirestore.instance
          .collection('emp_update_salary')
          .where('uid', isEqualTo: empId)
          .orderBy('date', descending: true)
          .get();

      salaryData = salarySnap.docs.map((doc) => doc.data()).where((data) {
        if (_startDate != null && _endDate != null && data['date'] != null) {
          final date = DateTime.tryParse(data['date']);
          if (date != null) {
            return date.isAfter(_startDate!.subtract(Duration(days: 1))) &&
                date.isBefore(_endDate!.add(Duration(days: 1)));
          }
        }
        return true; // Include all if no date filter
      }).toList();
    } catch (e) {
      print('Error: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Widget _buildEmployeeCard() {
    if (employeeDetails == null) return SizedBox();

    final name = employeeDetails!['name'] ?? '';
    final designation = employeeDetails!['designation'] ?? '';
    final salary = employeeDetails!['salary'] ?? '0';

    return Card(
      color: Colors.white,
      elevation: 5,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        child: Row(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.blueAccent,
              child: Icon(Icons.person, size: 45, color: Colors.white),
            ),
            SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: VinsupTheme.titleMedium(
                        VinsupTheme.primaryColor, FontWeight.bold)),
                Text(designation,
                    style: VinsupTheme.bodyMedium(
                        VinsupTheme.black, FontWeight.bold)),
                Text('Salary : ₹$salary',
                    style: VinsupTheme.bodyLarge(Colors.red, FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSalaryTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: DataTable(
          border: TableBorder.all(color: VinsupTheme.primaryColor),
          headingRowColor: WidgetStateProperty.all(VinsupTheme.primaryColor),
          headingTextStyle:
              VinsupTheme.bodySmall(Colors.white, FontWeight.bold),
          dataTextStyle:
              VinsupTheme.labelLarge(Colors.black, FontWeight.normal),
          columns: const [
            DataColumn(label: Text('Date')),
            DataColumn(label: Text('Amount')),
            DataColumn(label: Text('Paid')),
            DataColumn(label: Text('Pending')),
            DataColumn(label: Text('Status')),
          ],
          rows: salaryData.map((data) {
            final status = data['status'] ?? '';
            final statusColor = status.toString().toLowerCase() == 'paid' ? Colors.green : Colors.red;

            return DataRow(cells: [
              DataCell(Text(
                data['date'] != null
                    ? DateFormat('dd MMM yyyy')
                        .format(DateTime.parse(data['date']))
                    : '',
              )),
              DataCell(Text('${data['amount'] ?? '0'}')),
              DataCell(Text('${data['paid'] ?? '0'}')),
              DataCell(Text('${data['pending'] ?? '0'}')),
              DataCell(Text(
                status,
                style:
                    TextStyle(color: statusColor, fontWeight: FontWeight.bold),
              )),
            ]);
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
      child: Scaffold(
        appBar: CusotmAppBar(
          title: 'My Salary Report',
          leading: Icons.arrow_back,
          onTap: () => Get.back(),
        ),
        body: Padding(
          padding: const EdgeInsets.all(12.0),
          child: isLoading
              ? Center(child: CircularProgressIndicator())
              : RefreshIndicator(
            onRefresh: ()async{
              await fetchAllData();

            },
                child: SingleChildScrollView(
                  child: Column(
                      children: [
                        _buildEmployeeCard(),
                        SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => _selectDateRange(context),
                              icon: Icon(Icons.calendar_month,color: Colors.white,),
                              label: Text('Filter by Date'),
                              style: ElevatedButton.styleFrom(backgroundColor: VinsupTheme.primaryColor,foregroundColor: Colors.white),
                            ),
                            if (_startDate != null && _endDate != null)
                              Text(
                                '${DateFormat('dd MMM yyyy').format(_startDate!)} - ${DateFormat('dd MMM yyyy').format(_endDate!)}',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                          ],
                        ),
                        SizedBox(height: 20),
                        salaryData.isEmpty
                            ? Center(
                                child: Text(
                                  'No salary records found.',
                                  style: TextStyle(fontSize: 16),
                                ),
                              )
                            : _buildSalaryTable(),
                      ],
                    ),
                ),
              ),
        ),
      ),
    );
  }
}
