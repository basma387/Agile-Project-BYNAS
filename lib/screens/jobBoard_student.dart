import 'package:bynas/screens/job_details_screen.dart';
import 'package:bynas/screens/student_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:bynas/widget/student_board_widgets.dart';
import 'package:bynas/models/job_posting.dart';

class JobBoardStudent extends StatefulWidget {
  const JobBoardStudent({super.key, this.onDetails, this.onBack});

  final void Function(StudentOpportunity opportunity)? onDetails;
  final VoidCallback? onBack;

  @override
  State<JobBoardStudent> createState() => _JobBoardStudentState();
}

class _JobBoardStudentState extends State<JobBoardStudent> {
  static const double _sidePadding = 42;
  static const List<String> _filters = [
    'All', 'Saved', 'Applied', 'Accepted', 'Rejected', 'Shortlisted',
  ];

  int _selected = 0;
  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

  String _getInitials(String name) {
    if (name.trim().isEmpty) return 'CO';
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.length == 1) {
      return words[0].substring(0, words[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return (words[0][0] + words[1][0]).toUpperCase();
  }

  void _openDetails(StudentOpportunity o) {
    final callback = widget.onDetails;
    if (callback != null) {
      callback(o);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => JobDetailsScreen(jobId: o.id), 
      ),
    );
  }

  bool _matches(StudentOpportunity o) {
    switch (_selected) {
      case 1: return o.saved;
      case 2: return o.status != OpportunityStatus.none; // Applied
      case 3: return o.status == OpportunityStatus.accepted;
      case 4: return o.status == OpportunityStatus.rejected;
      case 5: return o.status == OpportunityStatus.shortlisted;
      default: return true; // All
    }
  }

  Future<void> _toggleSaved(String jobId, bool currentlySaved) async {
    final collection = FirebaseFirestore.instance.collection('saved_jobs');
    if (currentlySaved) {
      final docs = await collection.where('studentId', isEqualTo: currentUserId).where('jobId', isEqualTo: jobId).get();
      for (var doc in docs.docs) { await doc.reference.delete(); }
    } else {
      await collection.add({'studentId': currentUserId, 'jobId': jobId, 'savedAt': FieldValue.serverTimestamp()});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: StudentPalette.cream,
      body: Column(
        children: [
          StudentBoardHeader(
            onBack: widget.onBack ?? () => Navigator.maybePop(context),
            onProfileTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const StudentProfileScreen()),
              );
            },
          ),
          Expanded(
            // 1. Listen to SAVED jobs
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('saved_jobs').where('studentId', isEqualTo: currentUserId).snapshots(),
              builder: (context, savedSnapshot) {
                final savedJobIds = savedSnapshot.data?.docs.map((doc) => doc['jobId'] as String).toSet() ?? {};

                // 2. Listen to APPLICATIONS
                return StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('applications').where('studentId', isEqualTo: currentUserId).snapshots(),
                  builder: (context, appSnapshot) {
                    // Create a map of JobId -> Status
                    final Map<String, OpportunityStatus> applicationStatuses = {};
                    if (appSnapshot.hasData) {
                      for (var doc in appSnapshot.data!.docs) {
                        final data = doc.data() as Map<String, dynamic>;
                        final jobId = data['jobId'];
                        final statusStr = data['status'] ?? 'none';
                        
                        OpportunityStatus status = OpportunityStatus.none;
                        if (statusStr == 'applied') status = OpportunityStatus.applied;
                        if (statusStr == 'accepted') status = OpportunityStatus.accepted;
                        if (statusStr == 'rejected') status = OpportunityStatus.rejected;
                        if (statusStr == 'shortlisted') status = OpportunityStatus.shortlisted;
                        
                        // If a student applies, default to 'applied' if the company hasn't updated it yet
                        applicationStatuses[jobId] = status == OpportunityStatus.none ? OpportunityStatus.applied : status;
                      }
                    }

                    // 3. Listen to JOB POSTINGS
                    return StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('job_postings').where('status', isEqualTo: 'approved').snapshots(),
                      builder: (context, jobSnapshot) {
                        if (jobSnapshot.connectionState == ConnectionState.waiting || savedSnapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        if (!jobSnapshot.hasData || jobSnapshot.data!.docs.isEmpty) {
                          return Center(child: Text('No opportunities available.', style: studentMono(size: 16, color: StudentPalette.teal)));
                        }

                        final List<StudentOpportunity> opportunities = jobSnapshot.data!.docs.map((doc) {
                          final job = JobPosting.fromFirestore(doc);
                          return StudentOpportunity(
                            id: job.id,
                            company: job.companyNameCopy,
                            initials: _getInitials(job.companyNameCopy),
                            title: job.title,
                            pay: job.compensation,
                            details: job.arrangement,
                            saved: savedJobIds.contains(job.id),
                            status: applicationStatuses[job.id] ?? OpportunityStatus.none,
                          );
                        }).toList();

                        final visible = opportunities.where(_matches).toList();

                        return CustomScrollView(
                          slivers: [
                            SliverToBoxAdapter(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 29),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
                                    child: StudentFilterBar(
                                      labels: _filters,
                                      selected: _selected,
                                      onSelected: (i) => setState(() => _selected = i),
                                    ),
                                  ),
                                  const SizedBox(height: 28),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 20),
                                    child: Text('Opportunities', style: studentMono(size: 21, weight: FontWeight.w700, color: StudentPalette.teal)),
                                  ),
                                  const SizedBox(height: 30),
                                ],
                              ),
                            ),
                            if (visible.isEmpty)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.all(32),
                                  child: Center(child: Text('No opportunities here yet', style: studentMono(size: 16, color: StudentPalette.teal))),
                                ),
                              )
                            else
                              SliverPadding(
                                padding: const EdgeInsets.fromLTRB(_sidePadding, 0, _sidePadding, 32),
                                sliver: SliverGrid(
                                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: 480, mainAxisSpacing: 36, crossAxisSpacing: 100, mainAxisExtent: 195,
                                  ),
                                  delegate: SliverChildBuilderDelegate(
                                    (context, index) {
                                      final o = visible[index];
                                      return StudentOpportunityCard(
                                        opportunity: o,
                                        onToggleSaved: () => _toggleSaved(o.id, o.saved),
                                        onDetails: () => _openDetails(o),
                                      );
                                    },
                                    childCount: visible.length,
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}