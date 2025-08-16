import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:vinsup_infotech/app/app_theme.dart';
import 'package:vinsup_infotech/widgets/button/button.dart';
import 'package:vinsup_infotech/widgets/textformfield/authfield.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  final _auth = FirebaseAuth.instance;
  String? _errorMessage;
  bool isLoading = false;

  final _login = FirebaseAuth.instance;

  void _showSnackBar(String message, [Color color = Colors.red]) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),

        child: Scaffold(
          body: Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: VinsupTheme.white,
                ),
              ),
              Container(
                height: 500,
                decoration: const BoxDecoration(
                  color: VinsupTheme.primaryColor,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(50),
                    bottomRight: Radius.circular(50),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Center(
                        child: Image(
                      image: AssetImage('assets/images/vinsup.png'),
                      height: 120,
                    )),
                    SizedBox(
                      height: 20,
                    ),
                    Text(
                      'Fill The Below information to Log In ',
                      style: VinsupTheme.titleSmall(
                          VinsupTheme.white, FontWeight.bold),
                    ),
                    SizedBox(
                      height: 100,
                    ),
                  ],
                ),
              ),
              // Positioned LOGIN Container
              Positioned(
                top: 300,
                left: 40,
                right: 40,
                child: Container(
                  height: 470,
                  decoration: BoxDecoration(
                    color: VinsupTheme.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        SizedBox(
                          height: 30,
                        ),
                        Text(
                          'Login Account',
                          style: VinsupTheme.headlineMedium(
                              Colors.black, FontWeight.bold),
                        ),
                        SizedBox(
                          height: 30,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: AuthField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            labeltext: 'Email',
                            prefixIcon: Icons.person,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) return 'Please enter email';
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
                              if (value == null || value.trim().isEmpty) return 'Please enter password';
                              return null;
                            },

                          ),
                        ),

                        SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right:15),
                              child: TextButton(
                                onPressed: () {
                                  _showForgotPasswordDialog();
                                },
                                child: Text(
                                    'Forgot Password',
                                    style: VinsupTheme.labelLarge(Colors.red, FontWeight.normal)
                                ),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: _isLoading
                              ? CircularProgressIndicator()
                              : AuthButton(
                            title: 'Login',
                            icon: Icons.login,
                              onpressed: () async {
                                if (_formKey.currentState!.validate()) {
                                  final email = emailController.text.trim();

                                  if (email.toLowerCase() == 'vinsupitinstitute@gmail.com') {
                                    setState(() {
                                      _errorMessage = 'This email is restricted from employee login.';
                                    });
                                    return;
                                  }

                                  setState(() {
                                    _isLoading = true;
                                    _errorMessage = null; // Reset error
                                  });

                                  try {
                                    await _auth.signInWithEmailAndPassword(
                                      email: email,
                                      password: passwordController.text.trim(),
                                    );

                                    Navigator.pushNamed(context, '/dashboard');
                                  } catch (e) {
                                    setState(() {
                                      if (e is FirebaseAuthException) {
                                        switch (e.code) {
                                          case 'invalid-email':
                                            _errorMessage = 'The email address is not valid.';
                                            break;
                                          case 'user-not-found':
                                            _errorMessage = 'No user found with this email.';
                                            break;
                                          case 'wrong-password':
                                          case 'invalid-credential':
                                            _errorMessage = 'Invalid email or password.';
                                            break;
                                          case 'user-disabled':
                                            _errorMessage = 'This user account has been disabled.';
                                            break;
                                          case 'too-many-requests':
                                            _errorMessage = 'Too many attempts. Try again later.';
                                            break;
                                          default:
                                            _errorMessage = 'Login failed. Please try again.';
                                        }
                                      } else {
                                        _errorMessage = 'An unexpected error occurred.';
                                      }
                                    });
                                  } finally {
                                    setState(() => _isLoading = false);
                                  }
                                }
                              }

                          ),
                        ),

                        if (_errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            child: Text(
                              _errorMessage!,
                              style: TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
                              textAlign: TextAlign.center,
                            ),
                          ),


                        SizedBox(
                          height: 10,
                        ),
                        Text('Don\'t have an Account'),
                        TextButton(
                            onPressed: () {
                              Navigator.pushNamed(context, '/register');
                            },
                            child: Text(
                              'Register Here',
                              style: VinsupTheme.titleMedium(
                                  Colors.red, FontWeight.w600),
                            )),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  void _showForgotPasswordDialog() {
    final forgotEmailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),

        child: AlertDialog(
          backgroundColor: Colors.white,
          elevation: 5,
          title: const Text('Reset Password'),
          content: TextFormField(
            controller: forgotEmailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Enter your registered email',
              prefixIcon: Icon(Icons.email),
            ),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red,foregroundColor: Colors.white),

              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green,foregroundColor: Colors.white),
              onPressed: () async {
                final email = forgotEmailController.text.trim();
                if (email.isEmpty || !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) {
                  _showSnackBar('Please enter a valid email.');
                  return;
                }

                try {
                  await _login.sendPasswordResetEmail(email: email);
                  Navigator.pop(context);
                  _showSnackBar('Password reset link sent to your email', Colors.green);
                } on FirebaseAuthException catch (e) {
                  _showSnackBar('Error: ${e.message}');
                }
              },
              child: const Text('Send Reset Link'),
            ),
          ],
        ),
      ),
    );
  }
}
