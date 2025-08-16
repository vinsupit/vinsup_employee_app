import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:vinsup_infotech/app/app_theme.dart';
import 'package:vinsup_infotech/widgets/button/button.dart';
import 'package:vinsup_infotech/widgets/textformfield/authfield.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final _formKey = GlobalKey<FormState>();
  final _auth=FirebaseAuth.instance;
  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final addressController = TextEditingController();
  final emergencyController = TextEditingController();
  List<String> designations = [];
  String? selectedDesignation;
  DateTime? selectedDOB;
  DateTime? selectedDOJ;
  bool _isLoading = false;
  String? _firebaseError;
  String? _firebaseSuccess;

  @override
  void initState() {
    super.initState();
    fetchDesignations();
  }
  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    passwordController.dispose();
    addressController.dispose();
    emergencyController.dispose();
    super.dispose();
  }

  Future<String> generateEmployeeId() async {
    final collection = FirebaseFirestore.instance.collection('registered_employee');

    // Fetch all employee documents
    final snapshot = await collection.get();

    // Extract and parse existing empIds
    final existingIds = snapshot.docs
        .map((doc) => doc['empId'] as String?)
        .where((id) => id != null && id.startsWith('VIN'))
        .map((id) => int.tryParse(id!.replaceFirst('VIN', '')))
        .whereType<int>()
        .toList();

    // Determine the next available ID number
    final nextNumber = existingIds.isEmpty ? 1 : (existingIds.reduce((a, b) => a > b ? a : b) + 1);

    // Format the new ID as VIN001, VIN002, etc.
    final newEmpId = 'VIN${nextNumber.toString().padLeft(3, '0')}';
    return newEmpId;
  }



  Future<void> fetchDesignations() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('designation').get();
    setState(() {
      designations =
          snapshot.docs.map((doc) => doc['designation'].toString()).toList();
    });
  }

  Future<void> pickDate(BuildContext context, bool isDOB) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),

          child: Theme(
            data: Theme.of(context).copyWith(
              dialogBackgroundColor: Colors.white, // 💡 Change this to any color
              colorScheme: ColorScheme.light(
                primary: Colors.green, // Header background color
                onPrimary: Colors.white,    // Header text color
                onSurface: Colors.black,    // Body text color
              ),
              textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.deepPurple, // Button text color
                ),
              ),
            ),
            child: child!,
          ),
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        if (isDOB) {
          selectedDOB = pickedDate;
        } else {
          selectedDOJ = pickedDate;
        }
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),

        child: Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    SizedBox(
                      height: 30,
                    ),
                    Image(
                      image: AssetImage('assets/images/logo.png'),
                      height: 150,
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Text(
                      'Register Here',
                      style: VinsupTheme.headlineMedium(
                          VinsupTheme.black, FontWeight.bold),
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    Text(
                      'Build Your Career With Vinsup',
                      style: VinsupTheme.bodyLarge(
                          VinsupTheme.primaryColor, FontWeight.w500),
                    ),
                    Form(
                        key: _formKey,
                        child: Column(
                      children: [
                        SizedBox(
                          height: 30,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: AuthField(
                            controller: nameController,
                            keyboardType: TextInputType.emailAddress,
                            labeltext: 'Name ',
                            prefixIcon: Icons.person,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) return 'Please enter your name';
                              return null;
                            },
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: AuthField(
                            controller: mobileController,
                            keyboardType: TextInputType.numberWithOptions(),
                            labeltext: 'Mobile No',
                            prefixIcon: Icons.call,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) return 'Please enter your mobile no';
                              return null;
                            },
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: AuthField(
                            controller: emergencyController,
                            keyboardType: TextInputType.numberWithOptions(),
                            labeltext: 'Emergency No',
                            prefixIcon: Icons.phone_android,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) return 'Please enter your emergency no';
                              return null;
                            },
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: DropdownButtonFormField<String>(
                            style: VinsupTheme.bodyMedium(
                                Colors.black, FontWeight.bold),
                            value: selectedDesignation,
                            decoration: InputDecoration(
                              labelText: 'Designation',
                              labelStyle: VinsupTheme.labelLarge(
                                  Colors.black, FontWeight.bold),
                              prefixIcon: Icon(Icons.work,
                                  color: VinsupTheme.primaryColor),
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                    color: VinsupTheme.primaryColor, width: 2),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                    color: VinsupTheme.primaryColor, width: 2),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                    color: VinsupTheme.primaryColor, width: 2),
                              ),
                            ),
                            items: designations.map((designation) {
                              return DropdownMenuItem(
                                value: designation,
                                child: MediaQuery(      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
                                    child: Text(designation)),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedDesignation = value;
                              });
                            },
                          ),
                        ),
                        SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: GestureDetector(
                            onTap: () => pickDate(context, true),
                            child: AbsorbPointer(
                              child: AuthField(
                                controller: TextEditingController(
                                    text: selectedDOB == null
                                        ? ''
                                        : '${selectedDOB!.day}/${selectedDOB!.month}/${selectedDOB!.year}'),
                                labeltext: 'Date of Birth',
                                prefixIcon: Icons.calendar_today,
                                keyboardType: TextInputType.datetime,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) return 'Please enter your DOB';
                                  return null;
                                },
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: GestureDetector(
                            onTap: () => pickDate(context, false),
                            child: AbsorbPointer(
                              child: AuthField(
                                controller: TextEditingController(
                                    text: selectedDOJ == null
                                        ? ''
                                        : '${selectedDOJ!.day}/${selectedDOJ!.month}/${selectedDOJ!.year}'),
                                labeltext: 'Date of Joining',
                                prefixIcon: Icons.calendar_month,
                                keyboardType: TextInputType.datetime,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) return 'Please enter your DOJ';
                                  return null;
                                },
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: AuthField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            labeltext: 'Email',
                            prefixIcon: Icons.email,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) return 'Please enter your Email';
                              return null;
                            },
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: AuthField(
                            controller: passwordController,
                            keyboardType: TextInputType.text,
                            labeltext: 'Password',
                            obscureText: true,
                            prefixIcon: Icons.lock,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) return 'Please enter your password';
                              return null;
                            },
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: AuthField(
                            controller: addressController,
                            keyboardType: TextInputType.text,
                            labeltext: 'Address',
                            prefixIcon: Icons.location_city,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) return 'Please enter your address';
                              return null;
                            },
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                      ],
                    )),
                    SizedBox(
                      height: 30,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _isLoading
                          ? const CircularProgressIndicator()
                          : Column(
                        children: [
                          SizedBox(
                            height: 40.h,
                            width: 250.w,
                            child: ElevatedButton.icon(
                              style:ElevatedButton.styleFrom(backgroundColor: VinsupTheme.primaryColor,foregroundColor: Colors.white,shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                              label: Text('Register',style: VinsupTheme.titleSmall(Colors.white, FontWeight.bold),),
                              icon: Icon(Icons.login,color: Colors.white,),
                              onPressed: () async {
                                setState(() {
                                  _firebaseError = null;
                                  _firebaseSuccess = null;
                                });

                                // Validate all input fields first
                                if (!_formKey.currentState!.validate()) {
                                  setState(() {
                                    _firebaseError = "Please fill all the required fields";
                                  });
                                  return;
                                }

                                if (selectedDesignation == null) {
                                  setState(() => _firebaseError = 'Please select a designation');
                                  return;
                                }

                                if (selectedDOB == null || selectedDOJ == null) {
                                  setState(() => _firebaseError = 'Please select both DOB and DOJ');
                                  return;
                                }

                                try {
                                  setState(() => _isLoading = true);

                                  UserCredential userCredential = await _auth
                                      .createUserWithEmailAndPassword(
                                    email: emailController.text.trim(),
                                    password: passwordController.text.trim(),
                                  );

                                  final uid = userCredential.user!.uid;
                                  final empId = await generateEmployeeId();

                                  await userCredential.user!.updateDisplayName('oc');

                                  await FirebaseFirestore.instance
                                      .collection('registered_employee')
                                      .doc(uid)
                                      .set({
                                    'uid': uid,
                                    'empId': empId,
                                    'name': nameController.text.trim(),
                                    'mobile': mobileController.text.trim(),
                                    'emergency': emergencyController.text.trim(),
                                    'designation': selectedDesignation,
                                    'dob': selectedDOB!.toIso8601String(),
                                    'doj': selectedDOJ!.toIso8601String(),
                                    'email': emailController.text.trim(),
                                    'address': addressController.text.trim(),
                                    'createdAt': FieldValue.serverTimestamp(),
                                    'displayName': 'oc',
                                  });

                                  setState(() {
                                    _firebaseSuccess = 'Registration successful!';
                                  });

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Registration successful'),
                                      backgroundColor: Colors.green,
                                    ),
                                  );

                                  Navigator.pushNamed(context, '/dashboard');
                                } on FirebaseAuthException catch (e) {
                                  setState(() {
                                    _firebaseError = e.message ?? 'Registration failed. Please try again.';
                                  });
                                } catch (e) {
                                  setState(() {
                                    _firebaseError = 'Unexpected error: $e';
                                  });
                                } finally {
                                  setState(() => _isLoading = false);
                                }
                              },

                            ),
                          ),

                          // Show error message below button
                          if (_firebaseError != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Text(
                                _firebaseError!,
                                style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
                              ),
                            ),

                          // Show success message
                          if (_firebaseSuccess != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Text(
                                _firebaseSuccess!,
                                style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600),
                              ),
                            ),
                        ],
                      ),
                    ),

                    SizedBox(
                      height: 20,
                    ),
                    Text('Don\'t have an Account'),
                    TextButton(
                      onPressed: () async {

                        Navigator.pushNamed(context, '/login');
                      },
                      child: Text(
                          'Login Here',
                          style: VinsupTheme.titleMedium(
                              Colors.red, FontWeight.w600),
                        )),
                    SizedBox(
                      height: 20,
                    ),
                  ],
                ),
              ),
            )),
      ),
    );
  }
}
