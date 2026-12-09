import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/colors.dart';
import '../widget/text_bar.dart';
import 'jobBoard_student.dart';

import '../theme/colors.dart';
import '../widget/text_bar.dart';
// Import your student job board screen file with the exact path in your project:
import 'jobBoard_student.dart';

/// ------------------------------------------------------------
/// Sign up screen (2 steps)
/// ------------------------------------------------------------
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _pageController = PageController();
  int _page = 0;

  final _name = TextEditingController();
  final _job = TextEditingController();
  final _country = TextEditingController();
  final _password = TextEditingController();
  final _dob = TextEditingController();
  final _desc = TextEditingController();
  PlatformFile? _cvFile; // CV file: _cvFile!.path / .bytes / .name

  void _goTo(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    setState(() => _page = page);
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime(2002),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (d != null) {
      _dob.text =
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _submitSignUp() {
    // 1. Validate Step 1 fields
    if (_name.text.trim().isEmpty) {
      _goTo(0);
      _showError('Please enter your Name.');
      return;
    }
    if (_job.text.trim().isEmpty) {
      _goTo(0);
      _showError('Please enter your Job title / Major.');
      return;
    }
    if (_country.text.trim().isEmpty) {
      _goTo(0);
      _showError('Please enter your Country.');
      return;
    }
    if (_password.text.trim().isEmpty) {
      _goTo(0);
      _showError('Please create a Password.');
      return;
    }
    if (_password.text.length < 6) {
      _goTo(0);
      _showError('Password must be at least 6 characters.');
      return;
    }

    // 2. Validate Step 2 fields (Description and CV are optional)
    if (_dob.text.trim().isEmpty) {
      _showError('Please select your Date of Birth.');
      return;
    }

    // 3. Navigate to the student job board screen
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        // Replace StudentJobBoardScreen with your actual class name
        builder: (context) => const JobBoardStudent(),
      ),
          (route) => false,
    );
  }

  @override
  void dispose() {
    for (final c in [_name, _job, _country, _password, _dob, _desc]) {
      c.dispose();
    }
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.navy,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),
            // --- HEADER SECTION ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: SizedBox(
                width: 700,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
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
                          size: 21,
                        ),
                        onPressed: () =>
                        _page == 0 ? Navigator.maybePop(context) : _goTo(0),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: ColorManager.gold, width: 2),
                      ),
                      child: const Icon(
                        Icons.school,
                        color: ColorManager.gold,
                        size: 60,
                      ),
                    ),
                    const SizedBox(width: 45),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const SignUpTitle(),
            const SizedBox(height: 30),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [_stepOne(), _stepTwo()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Step 1: Name / Job / Country / Password ----------------
  Widget _stepOne() {
    return CreamCard(
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LabeledField(label: 'Name', hint: 'Name', controller: _name),
                  LabeledField(
                    label: 'Job title/ Major',
                    hint: 'Job Title',
                    controller: _job,
                  ),
                  LabeledField(
                    label: 'Country',
                    hint: 'Country',
                    controller: _country,
                  ),
                  LabeledField(
                    label: 'Create Password',
                    hint: 'Password',
                    controller: _password,
                    obscure: true,
                    showVisibilityToggle: true,
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: () => _goTo(1),
            icon: const Icon(
              Icons.chevron_right,
              color: ColorManager.gold,
              size: 32,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Step 2: DOB / Description / CV / Google / Sign up ----------------
  Widget _stepTwo() {
    return CreamCard(
      child: Row(
        children: [
          IconButton(
            onPressed: () => _goTo(0),
            icon: const Icon(
              Icons.chevron_left,
              color: ColorManager.gold,
              size: 32,
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  LabeledField(
                    label: 'Date of Birth',
                    hint: 'dd/MM/yyyy',
                    controller: _dob,
                    readOnly: true,
                    onTap: _pickDate,
                  ),
                  LabeledField(
                    label: 'Description (optional)',
                    hint: 'Description',
                    controller: _desc,
                    maxLines: 2,
                  ),
                  CvUploadField(
                    file: _cvFile,
                    onPicked: (f) => setState(() => _cvFile = f),
                  ),
                  const SizedBox(height: 14),
                  // Divider: Or sign up with
                  Row(
                    children: [
                      const Expanded(
                        child: Divider(color: Colors.black38, thickness: 1),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          'Or sign up with',
                          style: TextStyle(
                            color: Colors.black.withValues(alpha: 0.7),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Divider(color: Colors.black38, thickness: 1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Google Button only (without LinkedIn)
                  Center(
                    child: SizedBox(
                      width: 170,
                      height: 40,
                      child: OutlinedButton(
                        onPressed: () {
                          // TODO: Google sign up
                        },
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          side: const BorderSide(
                            color: Colors.black45,
                            width: 1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'G',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Google',
                              style: TextStyle(
                                fontSize: 14,
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Gold Sign Up Button
                  Center(
                    child: SizedBox(
                      width: 210,
                      height: 44,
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
                          onPressed: _submitSignUp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColorManager.gold,
                            foregroundColor: Colors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: const BorderSide(
                                color: Colors.black,
                                width: 1.5,
                              ),
                            ),
                          ),
                          child: const Text(
                            'Sign Up',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
    );
  }
}

/// "Welcome to GradLaunch" + subtitle
class SignUpTitle extends StatelessWidget {
  const SignUpTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        children: [
          RichText(
            textAlign: TextAlign.center,
            text: const TextSpan(
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                fontFamily: 'Plus Jakarta Sans',
              ),
              children: [
                TextSpan(text: 'Welcome to '),
                TextSpan(
                  text: 'GradLaunch',
                  style: TextStyle(color: ColorManager.gold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Sign up to find jobs and internships to launch your career.',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.8),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// The cream rounded card that holds the form
class CreamCard extends StatelessWidget {
  final Widget child;
  const CreamCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Container(
            width: 700,
            padding: const EdgeInsets.fromLTRB(40, 36, 16, 36),
            decoration: BoxDecoration(
              color: ColorManager.beige,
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
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Small square back button (top-left)
class SquareIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const SquareIconButton({super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          border: Border.all(color: ColorManager.gold),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, color: ColorManager.gold, size: 20),
      ),
    );
  }
}