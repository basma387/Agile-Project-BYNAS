import 'package:bynas/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:bynas/models/job_posting.dart'; 

// FormScreen: Screen for creating a new job post
class FormScreen extends StatefulWidget {
  const FormScreen({super.key});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {

  // GlobalKey used to manage form validation
  final formKey = GlobalKey<FormState>();

  // Controllers used to retrieve user input
  final companyNameController = TextEditingController();
  final jobTitleController = TextEditingController(); // Added for Job Title
  final jobDescriptionController = TextEditingController();
  final requirementsController = TextEditingController();
  final countryController = TextEditingController(); // Added
  final durationController = TextEditingController(); // Added
  
  // Variables for dropdowns and date picker
  String _arrangement = 'onsite';
  String _workHours = 'full time';
  String _compensation = 'paid';
  DateTime _selectedDeadline = DateTime.now().add(const Duration(days: 30));
  
  // Loading state to prevent double-clicks
  bool _isSubmitting = false;

  // Dispose controllers to release resources
  @override
  void dispose() {
    companyNameController.dispose();
    jobTitleController.dispose();
    jobDescriptionController.dispose();
    requirementsController.dispose();
    countryController.dispose();
    durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Screen background color
      backgroundColor: ColorManager.beige,

      // Top navigation bar
      appBar: AppBar(
        backgroundColor: ColorManager.beige,
        elevation: 0,

        // Back button to return to the previous screen
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: ColorManager.darkBlue,
          ),
          onPressed: () => Navigator.pop(context),
        ),

        // Screen title
        title: const Text(
          'Create Job Post',
          style: TextStyle(
            color: ColorManager.darkBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // SafeArea prevents content from overlapping system UI
      body: SafeArea(
        child: SingleChildScrollView(
          // Add padding around the form content
          padding: const EdgeInsets.all(24),

          child: Form(
            // Connect the form with the GlobalKey
            key: formKey,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [

                // Job-related icon
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: ColorManager.blue.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.work_outline_rounded,
                      size: 45,
                      color: ColorManager.blue,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // Main heading
                const Text(
                  'Post a New Opportunity',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.darkBlue,
                  ),
                ),

                const SizedBox(height: 6),

                // Subtitle
                const Text(
                  'Fill in the details below for the job post.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ColorManager.grey,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 30),

                // 1. Company Name Field
                TextFormField(
                  controller: companyNameController,
                  decoration: _inputDecoration(
                    'Company Name',
                    'Enter company name',
                    Icons.business_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter the company name';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // 2. Job Title Field
                TextFormField(
                  controller: jobTitleController,
                  decoration: _inputDecoration(
                    'Job Title',
                    'e.g. Software Engineering Intern',
                    Icons.title,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter the job title';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // 3. Job Description Field
                TextFormField(
                  controller: jobDescriptionController,
                  maxLines: 3,
                  decoration: _inputDecoration(
                    'Job Description',
                    'Describe the role and responsibilities',
                    Icons.description_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter the job description';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // 4. Requirements Field
                TextFormField(
                  controller: requirementsController,
                  maxLines: 3,
                  decoration: _inputDecoration(
                    'Requirements',
                    'List the required skills',
                    Icons.list_alt_rounded,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter the requirements';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // 5. Country Field
                TextFormField(
                  controller: countryController,
                  decoration: _inputDecoration(
                    'Country',
                    'e.g. United States',
                    Icons.public,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a country';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // 6. Duration Field
                TextFormField(
                  controller: durationController,
                  decoration: _inputDecoration(
                    'Duration',
                    'e.g. 3 Months',
                    Icons.timer_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a duration';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // 7. Arrangement Dropdown
                DropdownButtonFormField<String>(
                  value: _arrangement,
                  decoration: _inputDecoration('Arrangement', '', Icons.location_on_outlined),
                  items: ['onsite', 'remote', 'hybrid']
                      .map((String val) => DropdownMenuItem(value: val, child: Text(val.toUpperCase())))
                      .toList(),
                  onChanged: (val) => setState(() => _arrangement = val!),
                ),

                const SizedBox(height: 20),

                // 8. Work Hours Dropdown
                DropdownButtonFormField<String>(
                  value: _workHours,
                  decoration: _inputDecoration('Work Hours', '', Icons.access_time),
                  items: ['full time', 'part time', 'flexible']
                      .map((String val) => DropdownMenuItem(value: val, child: Text(val.toUpperCase())))
                      .toList(),
                  onChanged: (val) => setState(() => _workHours = val!),
                ),

                const SizedBox(height: 20),

                // 9. Compensation Dropdown
                DropdownButtonFormField<String>(
                  value: _compensation,
                  decoration: _inputDecoration('Compensation', '', Icons.attach_money),
                  items: ['paid', 'unpaid']
                      .map((String val) => DropdownMenuItem(value: val, child: Text(val.toUpperCase())))
                      .toList(),
                  onChanged: (val) => setState(() => _compensation = val!),
                ),

                const SizedBox(height: 20),

                // 10. Deadline Date Picker
                InkWell(
                  onTap: () async {
                    final pickedDate = await showDatePicker(
                      context: context,
                      initialDate: _selectedDeadline,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                    );
                    if (pickedDate != null) {
                      setState(() => _selectedDeadline = pickedDate);
                    }
                  },
                  child: InputDecorator(
                    decoration: _inputDecoration('Deadline', '', Icons.calendar_today_outlined),
                    child: Text(
                      "${_selectedDeadline.year}-${_selectedDeadline.month.toString().padLeft(2, '0')}-${_selectedDeadline.day.toString().padLeft(2, '0')}",
                      style: const TextStyle(fontSize: 16, color: ColorManager.darkBlue),
                    ),
                  ),
                ),

                const SizedBox(height: 35),

                // 11. Submit Button
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSubmitting 
                        ? null 
                        : () async {
                            // Check if all form fields are valid
                            if (formKey.currentState!.validate()) {
                              setState(() => _isSubmitting = true);
                              
                              try {
                                final uid = FirebaseAuth.instance.currentUser!.uid;

                                // Create the JobPosting object using the form data
                                final newJob = JobPosting(
                                  id: '', // Firestore auto-generates this
                                  companyId: uid,
                                  companyNameCopy: companyNameController.text.trim(),
                                  title: jobTitleController.text.trim(),
                                  country: countryController.text.trim(),
                                  duration: durationController.text.trim(),
                                  arrangement: _arrangement,
                                  workHours: _workHours,
                                  compensation: _compensation,
                                  deadline: _selectedDeadline,
                                  status: 'pending', // Default for new posts
                                  createdAt: DateTime.now(),
                                  requirements: requirementsController.text.trim(),
                                  description: jobDescriptionController.text.trim(),
                                );

                                // Save to Firestore
                                await FirebaseFirestore.instance
                                    .collection('job_postings')
                                    .add(newJob.toFirestore());

                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Job Post Submitted Successfully!'),
                                      backgroundColor: ColorManager.darkBlue,
                                    ),
                                  );
                                  Navigator.pop(context); 
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Error saving job: $e'),
                                      backgroundColor: Colors.redAccent,
                                    ),
                                  );
                                }
                              } finally {
                                if (context.mounted) {
                                  setState(() => _isSubmitting = false);
                                }
                              }
                            }
                          },

                    // Submit button styling
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorManager.darkBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),

                    child: _isSubmitting 
                        ? const SizedBox(
                            height: 24, 
                            width: 24, 
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text(
                            'Submit Post',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper method to create a consistent style for all input fields
  InputDecoration _inputDecoration(
      String label,
      String hint,
      IconData icon,
      ) {
    return InputDecoration(
      labelText: label,
      hintText: hint.isEmpty ? null : hint,
      // Prefix icon
      prefixIcon: Icon(
        icon,
        color: ColorManager.blue,
      ),
      filled: true,
      fillColor: Colors.white,
      // Default border style
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: ColorManager.grey,
        ),
      ),
      // Border style when the field is enabled
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: ColorManager.grey.withOpacity(0.6),
        ),
      ),
      // Border style when the field is focused
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: ColorManager.darkBlue,
          width: 2,
        ),
      ),
    );
  }
}