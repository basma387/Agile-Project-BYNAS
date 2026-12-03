import 'package:bynas/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // <-- UNCOMMENTED
import 'package:cloud_firestore/cloud_firestore.dart'; // <-- UNCOMMENTED

// If you have a specific login screen file, import it here to navigate back
// import 'package:bynas/screens/login.dart'; 

class SignupCompanyScreen extends StatefulWidget {
  const SignupCompanyScreen({super.key});

  @override
  State<SignupCompanyScreen> createState() => _SignupCompanyScreenState();
}

class _SignupCompanyScreenState extends State<SignupCompanyScreen> {
  // 1. Form Key for validation
  final _formKey = GlobalKey<FormState>();

  // 2. Controllers
  final TextEditingController _companyNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  bool _obscurePassword = true;
  bool _isLoading = false; // For showing a loading spinner during Firebase call

  final Color navy = const Color(0xFF0B2027);
  final Color beige = const Color(0xFFF6F1D1);
  final Color gold = const Color(0xFFE2A13E);

  @override
  void dispose() {
    _companyNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // 3. Firebase Sign Up Logic
  Future<void> _onSignUpPressed() async {
    // Validate the form first
    if (!_formKey.currentState!.validate()) {
      return; 
    }

    setState(() => _isLoading = true);

    try {
      // Step 1: Create user in Firebase Auth
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // Step 2: Save company name and email to Firestore 'companies' collection
      await FirebaseFirestore.instance.collection('companies').doc(userCredential.user!.uid).set({
        'companyName': _companyNameController.text.trim(),
        'email': _emailController.text.trim(),
      });

      // Step 3: Show Success and Navigate back to Login
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Company account created successfully! Please login.'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Pop the signup screen to return to the login screen
        Navigator.pop(context); 
      }

    } on FirebaseAuthException catch (e) {
      // Handle specific Firebase Auth Errors
      String errorMessage = 'An error occurred during signup.';
      if (e.code == 'weak-password') {
        errorMessage = 'The password provided is too weak.';
      } else if (e.code == 'email-already-in-use') {
        errorMessage = 'An account already exists for that email.';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'The email address is badly formatted.';
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage), backgroundColor: Colors.redAccent),
        );
      }
    } catch (e) {
      // Handle other errors (e.g., Firestore permission denied)
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.only(top: 10.0, bottom: 20.0, left: 20.0, right: 20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // --- HEADER SECTION ---
                  SizedBox(
                    width: 700, 
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Back Button
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: ColorManager.gold.withOpacity(0.4)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back_ios_new, color: ColorManager.gold, size: 21),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                        
                        // Center Logo
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: gold, width: 2),
                          ),
                          child: Icon(Icons.school, color: gold, size: 60),
                        ),
                        
                        // Empty space to keep logo perfectly centered
                        const SizedBox(width: 45),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // --- TITLE SECTION ---
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 32, 
                        fontWeight: FontWeight.w800, 
                        color: Colors.white,
                      ),
                      children: [
                        const TextSpan(text: "Welcome to ", style: TextStyle(color:Colors.white, fontFamily: 'Plus Jakarta Sans'),),
                        TextSpan(
                          text: "GradLaunch",
                          style: TextStyle(color: gold, fontFamily: 'Plus Jakarta Sans'),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 10),
                  
                  // Subtitle
                  Text(
                    "Sign up to create job postings and discover candidates.",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // --- MAIN CARD SECTION ---
                  Container(
                    width: 700, 
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
                    decoration: BoxDecoration(
                      color: beige,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.black, width: 1.5),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black,
                          offset: Offset(0, 6),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          
                          // Company Name Field
                          _buildTextField(
                            label: "Company Name",
                            hint: "Name",
                            controller: _companyNameController,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter your company name';
                              }
                              if (value.trim().length < 2) {
                                return 'Name is too short';
                              }
                              return null;
                            },
                          ),
                          
                          const SizedBox(height: 20),

                          // Company Email Field
                          _buildTextField(
                            label: "Company Email",
                            hint: "Email",
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter your email';
                              }
                              // Basic Regex for email validation
                              final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                              if (!emailRegex.hasMatch(value.trim())) {
                                return 'Please enter a valid email address';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 20),

                          // Password Field
                          _buildTextField(
                            label: "Create password",
                            hint: "Password",
                            controller: _passwordController,
                            isPassword: true,
                            obscureText: _obscurePassword,
                            onTogglePassword: () {
                              setState(() => _obscurePassword = !_obscurePassword);
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please create a password';
                              }
                              // Firebase requires at least 6 characters
                              if (value.length < 6) {
                                return 'Password must be at least 6 characters';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 40),

                          // Sign Up Button
                          Center(
                            child: SizedBox(
                              width: 280, 
                              height: 55,
                              child: Container(
                                decoration: const BoxDecoration(
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black,
                                      offset: Offset(0, 4),
                                      blurRadius: 0,
                                    ),
                                  ],
                                  borderRadius: BorderRadius.all(Radius.circular(8)),
                                ),
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _onSignUpPressed,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: gold,
                                    foregroundColor: navy,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      side: const BorderSide(color: Colors.black, width: 1.5),
                                    ),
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
                                    : const Text(
                                        "Sign Up",
                                        style: TextStyle(
                                          fontFamily: 'JetBrains Mono',
                                          fontSize: 24,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.black,
                                        ),
                                      ),
                                ),
                              ),
                            ),
                          ),
                          
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- HELPER WIDGET FOR TEXT FIELDS ---
  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onTogglePassword,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: navy,
            fontFamily: 'JetBrains Mono', 
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          validator: validator,
          style: TextStyle(color: navy, fontSize: 15),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.black, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: navy, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.red, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                      obscureText ? Icons.visibility_off : Icons.visibility,
                      color: Colors.grey.shade600,
                    ),
                    onPressed: onTogglePassword,
                  )
                : null,
          ),
        ),
      ],
    );
  }
}