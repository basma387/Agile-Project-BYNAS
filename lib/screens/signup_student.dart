import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/colors.dart';
import '../widget/text_bar.dart';
import 'jobBoard_student.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _pageController = PageController();
  final _cvUrlController = TextEditingController();
  int _page = 0;
  bool _isLoading = false; 

  final _name = TextEditingController();
  final _email = TextEditingController(); 
  final _job = TextEditingController();
  final _country = TextEditingController();
  final _password = TextEditingController();
  final _dob = TextEditingController();
  final _desc = TextEditingController();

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

  Future<void> _submitSignUp() async {
    // 1. Validate Step 1 fields
    if (_name.text.trim().isEmpty) {
      _goTo(0);
      _showError('Please enter your Name.');
      return;
    }
    if (_email.text.trim().isEmpty || !_email.text.contains('@')) {
      _goTo(0);
      _showError('Please enter a valid Email.');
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

    // 2. Validate Step 2 fields
    if (_dob.text.trim().isEmpty) {
      _showError('Please select your Date of Birth.');
      return;
    }

    if (_cvUrlController.text.trim().isEmpty) {
    _showError('Please provide a link to your CV.');
    return;
  }

    setState(() => _isLoading = true);

    try {
    // 1. Create Auth Account
    UserCredential cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: _email.text.trim(),
      password: _password.text.trim(),
    );
    String uid = cred.user!.uid;

    // 2. Save Student Data to Firestore (No Storage Upload!)
    await FirebaseFirestore.instance.collection('students').doc(uid).set({
      'name': _name.text.trim(),
      'email': _email.text.trim(),
      'majorOrJobTitle': _job.text.trim(),
      'country': _country.text.trim(),
      'dateOfBirth': _dob.text.trim(),
      'description': _desc.text.trim(),
      'cvUrl': _cvUrlController.text.trim(), // <--- Just save the string URL
    });

    // 3. Navigate to Job Board
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const JobBoardStudent()),
        (route) => false,
      );
    }
  } catch (e) {
    if (mounted) _showError('Error: ${e.toString()}');
  } finally {
    if (mounted) setState(() => _isLoading = false);
  }
}

  @override
  void dispose() {
    for (final c in [_name, _email, _job, _country, _password, _dob, _desc]) {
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
            // Back button
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: SquareIconButton(
                  icon: Icons.chevron_left,
                  onTap: () =>
                  _page == 0 ? Navigator.maybePop(context) : _goTo(0),
                ),
              ),
            ),
            // Logo
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: ColorManager.gold, width: 1.5),
              ),
              child: const Icon(
                Icons.school,
                color: ColorManager.gold,
                size: 28,
              ),
            ),
            const SizedBox(height: 14),
            const SignUpTitle(),
            const SizedBox(height: 14),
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

  // ---------------- Step 1: Name / Email / Job / Country / Password ----------------
  Widget _stepOne() {
    return CreamCard(
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  LabeledField(label: 'Name', hint: 'Name', controller: _name),
                  LabeledField(label: 'Email', hint: 'student@email.com', controller: _email), // Added Email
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

  // ---------------- Step 2: DOB / Description / CV / Sign up ----------------
  Widget _stepTwo() {
  return CreamCard(
    child: Row(
      children: [
        IconButton(
          onPressed: () => _goTo(0),
          icon: const Icon(Icons.chevron_left, color: ColorManager.gold, size: 32),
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
                // REPLACED CvUploadField with a simple text field
                LabeledField(
                  label: 'CV Link (URL)',
                  hint: 'https://drive.google.com/...',
                  controller: _cvUrlController,
                ),
                const SizedBox(height: 14),
                
                Center(
                  child: SizedBox(
                    width: 210,
                    height: 44,
                    child: Container(
                      decoration: const BoxDecoration(
                        boxShadow: [BoxShadow(color: Colors.black, offset: Offset(0, 4), blurRadius: 0)],
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submitSignUp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorManager.gold,
                          foregroundColor: Colors.black,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: const BorderSide(color: Colors.black, width: 1.5),
                          ),
                        ),
                        child: _isLoading 
                          ? const CircularProgressIndicator(color: Colors.black)
                          : const Text('Sign Up', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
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

// --- HELPER WIDGETS (Kept the same) ---
class SignUpTitle extends StatelessWidget {
  const SignUpTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Text.rich(
          TextSpan(
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            children: [
              TextSpan(text: 'Welcome to '),
              TextSpan(text: 'GradLaunch', style: TextStyle(color: ColorManager.gold)),
            ],
          ),
        ),
        SizedBox(height: 4),
        Text(
          'Sign up to find jobs and internships to launch your career.',
          style: TextStyle(color: Colors.white, fontSize: 10),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class CreamCard extends StatelessWidget {
  final Widget child;
  const CreamCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.fromLTRB(16, 16, 4, 16),
          decoration: BoxDecoration(
            color: ColorManager.beige,
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(color: Colors.black45, offset: Offset(0, 4), blurRadius: 6),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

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