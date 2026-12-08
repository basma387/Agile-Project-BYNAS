import 'package:bynas/screens/jobBoard_careerOffice.dart';
import 'package:bynas/screens/jobBoard_student.dart';
import 'package:bynas/theme/colors.dart';
import 'package:bynas/theme/textStyles.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart'; // Added for routing
import 'package:bynas/screens/jobBoard_company.dart';


// import 'package:bynas/screens/student/student_home_screen.dart'; // <-- UNCOMMENT THIS IF YOU HAVE A STUDENT DASHBOARD

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  // The hardcoded UID for the Career Office
  final String _careerOfficeUid = "HRZeMt3LR3UeB34emCFh4hz7td43";

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // 1. Sign in with Firebase Auth
      UserCredential credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (!mounted) return;

      String uid = credential.user!.uid;

      // 2. Route based on who logged in
      if (uid == _careerOfficeUid) {
        // It's the Career Office
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const JobBoardCareerOffice()),
        );
      } else {
        // Check if it's a Company (we saved this to Firestore during signup)
        DocumentSnapshot companyDoc = await FirebaseFirestore.instance
            .collection('companies')
            .doc(uid)
            .get();

        if (companyDoc.exists) {
          // It's a Company
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const JobBoardCompany()), // <-- Update with your Company Screen
          );
          
          // --- TEMPORARY FALLBACK FOR TESTING ---
          // If you haven't built the Company screen yet, this will prevent a crash:
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Logged in as Company! (Company Dashboard not imported yet)')),
          );
          
        } else {
          // If not in companies, assume Student (or handle error)
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder:(context) => const JobBoardStudent()),
          );
          
          // Navigator.pushReplacement(
          //   context,
          //   MaterialPageRoute(builder: (context) => const StudentHomeScreen()),
          // );
        }
      }

    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      String errorMessage = 'Login failed. Please check your credentials.';
      if (e.code == 'invalid-credential' || e.code == 'wrong-password' || e.code == 'user-not-found') {
        errorMessage = 'Email or password incorrect.';
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage), backgroundColor: Colors.redAccent),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e'), backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.navy,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // --- TOP HEADER SECTION ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Back Button
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: ColorManager.teal.withOpacity(0.5)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: ColorManager.gold, size: 18),
                      onPressed: () {
                        Navigator.pushNamed(context, '/splash');
                      },
                    ),
                  ),
                  // Center Logo
                  Container(
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: ColorManager.gold, width: 2),
                    ),
                    child: const Icon(Icons.school, color: ColorManager.gold, size: 60),
                  ),
                  // Student Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: ColorManager.navy,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: ColorManager.gold),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.star, color: ColorManager.gold, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          "Student",
                          style: TextStyles.subtitleBlack.copyWith(
                            color: ColorManager.gold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // --- WELCOME TEXT SECTION ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 9),
                  Center(
                  child: RichText(
                    text: TextSpan(
                      style: TextStyles.titleBlack.copyWith(color: Colors.white, fontSize: 32),
                      children: [
                        const TextSpan(text: "Welcome back, "),
                        TextSpan(
                          text: "trailblazer.",
                          style: TextStyle(color: ColorManager.gold),
                        ),
                      ],
                    ),
                  ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                  child: Text(
                    "Sign in to unlock paid internships & track applications.",
                    style: TextStyles.subtextGrey.copyWith(color: ColorManager.grey),
                  ),
                  ),
                ],
              ),
            ),

            // --- MAIN FORM CONTAINER ---
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 24.0),
              child: Container(
                width: 850,
                decoration: const BoxDecoration(
                  color: ColorManager.beige,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black, 
                      offset: const Offset(0, 4), 
                      blurRadius: 0, 
                      spreadRadius: 6, 
                      ),
                  ],
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "ACCOUNT LOGIN",
                              style: TextStyles.subtitleBlack.copyWith(
                                letterSpacing: 1.5,
                                fontSize: 18,
                                fontWeight:FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        Divider(color:ColorManager.teal, thickness:1, ),
                        const SizedBox(height: 24),

                        Text("Email or ID", style: TextStyles.subtitleBlack),
                        const SizedBox(height: 8),
                        
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            prefixIcon: const Icon(Icons.mail_outline, color: ColorManager.blue),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: ColorManager.grey),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: ColorManager.grey),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: ColorManager.blue, width: 2),
                            ),
                            hintText: "maya.chen@stanford.edu",
                            hintStyle: TextStyles.subtextBlue.copyWith(color: ColorManager.grey),
                          ),
                          style: TextStyles.subtextBlue.copyWith(color: ColorManager.navy),
                          validator: (value) => value == null || value.isEmpty ? 'Please enter your email' : null,
                        ),
                        const SizedBox(height: 20),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Password", style: TextStyles.subtitleBlack),
                            InkWell(
                              onTap: () {},
                              child: Text(
                                "Forgot password?",
                                style: TextStyles.subtextBlue.copyWith(
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            prefixIcon: const Icon(Icons.lock_outline, color: ColorManager.blue),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                                color: ColorManager.blue,
                              ),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: ColorManager.grey),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: ColorManager.grey),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: ColorManager.blue, width: 2),
                            ),
                            hintText: "••••••••••••••••",
                            hintStyle: TextStyles.subtextBlue.copyWith(color: ColorManager.grey),
                          ),
                          style: TextStyles.subtextBlue.copyWith(color: ColorManager.navy),
                          validator: (value) => value == null || value.isEmpty ? 'Please enter your password' : null,
                        ),
                        const SizedBox(height: 24),

                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _signIn, 
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ColorManager.gold,
                              foregroundColor: ColorManager.navy,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: const BorderSide(color: ColorManager.navy, width: 1.5),
                              ),
                              elevation: 0,
                            ),
                            child: _isLoading 
                                ? const SizedBox(
                                    height: 24, 
                                    width: 24, 
                                    child: CircularProgressIndicator(
                                      color: ColorManager.navy, 
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Sign In to Job Board",
                                  style: TextStyles.subtitleBlack.copyWith(
                                    fontSize: 16,
                                    color: ColorManager.navy,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(Icons.arrow_forward, color: ColorManager.navy),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        Row(
                          children: [
                            Expanded(child: Divider(color: ColorManager.grey.withOpacity(0.5))),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Text(
                                "OR SO WITH",
                                style: TextStyles.subtextGrey.copyWith(
                                  color: ColorManager.blue,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                            Expanded(child: Divider(color: ColorManager.grey.withOpacity(0.5))),
                          ],
                        ),
                        const SizedBox(height: 24),

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {},
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  side: BorderSide(color: ColorManager.grey),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.g_mobiledata, color: ColorManager.navy, size: 24),
                                    const SizedBox(width: 8),
                                    Text("Google", style: TextStyles.subtitleBlack),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {},
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  side: BorderSide(color: ColorManager.grey),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.work, color: ColorManager.blue, size: 20),
                                    const SizedBox(width: 8),
                                    Text("LinkedIn", style: TextStyles.subtitleBlack),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 40),

                        Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "New to GradLaunch? ",
                                style: TextStyles.subtextGrey.copyWith(color: ColorManager.navy),
                              ),
                              InkWell(
                                onTap: () {},
                                child: Text(
                                  "Create Student Profile",
                                  style: TextStyles.subtitleBlack.copyWith(
                                    color: ColorManager.blue,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}