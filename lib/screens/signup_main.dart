import 'package:bynas/theme/colors.dart';
import 'package:flutter/material.dart';
import 'signup_company.dart';
import 'signup_student.dart';

class SignupMainScreen extends StatefulWidget {
  const SignupMainScreen({super.key});

  @override
  State<SignupMainScreen> createState() => _SignupMainScreenState();
}

class _SignupMainScreenState extends State<SignupMainScreen> {
  String selectedRole = 'Student';

  final Color navy = const Color(0xFF0B2027);
  final Color beige = const Color(0xFFF6F1D1);
  final Color gold = const Color(0xFFE2A13E);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      body: SafeArea(
        // Aligns the content to the top instead of the center
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.only(
                top: 10.0,
                bottom: 20.0,
                left: 20.0,
                right: 20.0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 700,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        // Back Button
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: ColorManager.gold.withValues(alpha: 0.4),
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.arrow_back_ios_new,
                              color: ColorManager.gold,
                              size: 19,
                            ),
                            onPressed: () {
                              Navigator.pushNamed(context, '/splash');
                            },
                          ),
                        ),

                        const SizedBox(width: 260),

                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: gold, width: 2),
                          ),
                          child: Icon(Icons.school, color: gold, size: 60),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // --- TITLE SECTION ---
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                      children: [
                        const TextSpan(
                          text: "Welcome to ",
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'Plus Jakarta Sans',
                          ),
                        ),
                        TextSpan(
                          text: "GradLaunch",
                          style: TextStyle(
                            color: gold,
                            fontFamily: 'Plus Jakarta Sans',
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 100),

                  // --- MAIN CARD SECTION ---
                  Container(
                    width: 700,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 110,
                    ),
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
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          "Sign Up as:",
                          style: TextStyle(
                            fontSize: 30,
                            fontFamily: "JetBrains Mono",
                            fontWeight: FontWeight.w800,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 70),

                        // Student Button
                        _buildGoldButton(
                          text: "Student",
                          onTap: () {
                            setState(() {
                              selectedRole = 'Student';
                            });
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SignUpScreen(),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 25),

                        // Company Button
                        _buildGoldButton(
                          text: "Company",
                          onTap: () {
                            setState(() {
                              selectedRole = 'Company';
                            });
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                const SignupCompanyScreen(),
                              ),
                            );
                          },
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
    );
  }

  // Helper widget for the buttons
  Widget _buildGoldButton({
    required String text,
    required VoidCallback onTap,
  }) {
    return SizedBox(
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
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: gold,
            foregroundColor: Colors.black,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: Colors.black, width: 1.5),
            ),
          ),
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 24,
              fontFamily: "JetBrains Mono",
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}