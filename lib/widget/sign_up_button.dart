import 'package:flutter/material.dart';
import 'colors.dart';
import '../theme/colors.dart';

/// The golden "Sign Up" button
class SignUpButton extends StatelessWidget {
  final VoidCallback onTap;

  const SignUpButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 8),
        decoration: BoxDecoration(

          color: ColorManager.gold,
          border: Border.all(color: Colors.black, width: 1.5),
          boxShadow: const [
            BoxShadow(
                color: Colors.black38, offset: Offset(0, 3), blurRadius: 3),
          ],
        ),
        child: const Text(
          'Sign Up',
          style: TextStyle(
            fontFamily: 'monospace',
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}

/// "Google" outlined button
class GoogleButton extends StatelessWidget {
  final VoidCallback onTap;

  const GoogleButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black, width: 1.5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('G',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(width: 6),
            Text('Google',
                style: TextStyle(
                    fontFamily: 'monospace', fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

/// ——— Or sign up with ———
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: Divider(color: Colors.black54)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 6),
          child: Text('Or sign up with',
              style: TextStyle(fontFamily: 'monospace', fontSize: 9)),
        ),
        Expanded(child: Divider(color: Colors.black54)),
      ],
    );
  }
}

/// Sign up section: divider + Google + Sign Up button
class SignUpSection extends StatelessWidget {
  final VoidCallback onGoogle;
  final VoidCallback onSignUp;

  const SignUpSection({
    super.key,
    required this.onGoogle,
    required this.onSignUp,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 4),
        const OrDivider(),
        const SizedBox(height: 14),
        GoogleButton(onTap: onGoogle),
        const SizedBox(height: 18),
        SignUpButton(onTap: onSignUp),
      ],
    );
  }
}
