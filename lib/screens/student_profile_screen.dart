import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:bynas/widget/student_board_widgets.dart'; // Using your existing palette & fonts

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  final String uid = FirebaseAuth.instance.currentUser!.uid;
  bool _isLoading = false;
  bool _isEditing = false;

  // Controllers for editable fields
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _cvController = TextEditingController();

  // Store fetched data
  Map<String, dynamic>? _studentData;

  @override
  void dispose() {
    _descController.dispose();
    _cvController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance.collection('students').doc(uid).update({
        'description': _descController.text.trim(),
        'cvUrl': _cvController.text.trim(),
      });
      
      setState(() {
        _isEditing = false;
        // Update local data to reflect changes instantly
        _studentData!['description'] = _descController.text.trim();
        _studentData!['cvUrl'] = _cvController.text.trim();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!'), backgroundColor: StudentPalette.teal),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating profile: $e'), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: StudentPalette.cream,
      body: Column(
        children: [
          // Reuse your existing header
          StudentBoardHeader(
            onBack: () => Navigator.pop(context),
          ),
          Expanded(
            child: FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance.collection('students').doc(uid).get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
                  return const Center(child: Text('Profile not found.'));
                }

                if (_studentData == null) {
                  // Initialize data on first load
                  _studentData = snapshot.data!.data() as Map<String, dynamic>;
                  _descController.text = _studentData!['description'] ?? '';
                  _cvController.text = _studentData!['cvUrl'] ?? '';
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(42, 36, 42, 40),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: StudentPalette.white,
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(color: StudentPalette.black, width: 2.5),
                          boxShadow: const [
                            BoxShadow(
                              color: StudentPalette.black,
                              offset: Offset(3, 6),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'My Profile',
                                  style: studentMono(size: 24, weight: FontWeight.w700, color: StudentPalette.navy),
                                ),
                                IconButton(
                                  icon: Icon(
                                    _isEditing ? Icons.close : Icons.edit,
                                    color: StudentPalette.gold,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _isEditing = !_isEditing;
                                      if (!_isEditing) {
                                        // Reset controllers if canceling
                                        _descController.text = _studentData!['description'] ?? '';
                                        _cvController.text = _studentData!['cvUrl'] ?? '';
                                      }
                                    });
                                  },
                                ),
                              ],
                            ),
                            const Divider(color: StudentPalette.divider, thickness: 1.5, height: 30),

                            // Fixed Fields
                            _buildInfoRow('Name', _studentData!['name'] ?? 'N/A'),
                            const SizedBox(height: 16),
                            _buildInfoRow('Email', _studentData!['email'] ?? 'N/A'),
                            const SizedBox(height: 16),
                            _buildInfoRow('Major / Title', _studentData!['majorOrJobTitle'] ?? 'N/A'),
                            const SizedBox(height: 16),
                            _buildInfoRow('Country', _studentData!['country'] ?? 'N/A'),
                            const SizedBox(height: 16),
                            _buildInfoRow('Date of Birth', _studentData!['dateOfBirth'] ?? 'N/A'),
                            const SizedBox(height: 30),

                            // Editable Fields
                            Text(
                              'Description (Optional)',
                              style: studentMono(size: 14, weight: FontWeight.w700, color: StudentPalette.teal),
                            ),
                            const SizedBox(height: 8),
                            _isEditing
                                ? TextField(
                                    controller: _descController,
                                    maxLines: 3,
                                    decoration: _inputDecoration('Tell us about yourself...'),
                                  )
                                : Text(
                                    _studentData!['description'] ?? 'No description provided.',
                                    style: studentMono(size: 16, height: 1.4),
                                  ),
                            
                            const SizedBox(height: 24),

                            Text(
                              'CV Link',
                              style: studentMono(size: 14, weight: FontWeight.w700, color: StudentPalette.teal),
                            ),
                            const SizedBox(height: 8),
                            _isEditing
                                ? TextField(
                                    controller: _cvController,
                                    decoration: _inputDecoration('https://...'),
                                  )
                                : InkWell(
                                    onTap: () {
                                      // Optional: add url_launcher here if you want students to test their own link
                                    },
                                    child: Text(
                                      _studentData!['cvUrl'] ?? 'No CV link provided.',
                                      style: studentMono(
                                        size: 16, 
                                        color: StudentPalette.teal,
                                        
                                      ),
                                    ),
                                  ),

                            // Save Button
                            if (_isEditing) ...[
                              const SizedBox(height: 40),
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _saveProfile,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: StudentPalette.gold,
                                    foregroundColor: StudentPalette.navy,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: const BorderSide(color: StudentPalette.navy, width: 1.5),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: _isLoading
                                      ? const SizedBox(
                                          height: 24, 
                                          width: 24, 
                                          child: CircularProgressIndicator(color: StudentPalette.navy, strokeWidth: 2)
                                        )
                                      : Text(
                                          'Save Changes',
                                          style: studentMono(size: 18, weight: FontWeight.w700, color: StudentPalette.navy),
                                        ),
                                ),
                              ),
                            ]
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: studentMono(size: 14, weight: FontWeight.w700, color: StudentPalette.teal),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: studentMono(size: 16, weight: FontWeight.w500, color: StudentPalette.black),
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: studentMono(size: 14, color: Colors.grey),
      filled: true,
      fillColor: StudentPalette.cream.withOpacity(0.5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: StudentPalette.black, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: StudentPalette.black, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: StudentPalette.gold, width: 2),
      ),
    );
  }
}