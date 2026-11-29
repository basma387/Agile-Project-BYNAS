import 'package:flutter/material.dart';
import 'package:bynas/theme/colors.dart';
import 'package:bynas/theme/textStyles.dart';
import 'package:bynas/models/job_posting.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart';

class JobBoardCareerOffice extends StatefulWidget {
  const JobBoardCareerOffice({super.key});

  @override
  State<JobBoardCareerOffice> createState() => _JobBoardCareerOfficeState();
}

class _JobBoardCareerOfficeState extends State<JobBoardCareerOffice> {
  String _activeFilter = 'All';
  final List<String> _filters = ['All', 'Pending', 'Approved', 'Rejected'];

  final CollectionReference _jobsCollection = 
      FirebaseFirestore.instance.collection('job_postings');

  Future<void> _updateJobStatus(String jobId, String newStatus) async {
    try {
      await _jobsCollection.doc(jobId).update({
        'status': newStatus.toLowerCase(),
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Job marked as $newStatus')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating status: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.beige,
      body: StreamBuilder<QuerySnapshot>(
        stream: _jobsCollection.orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No job postings found.'));
          }

          final allJobs = snapshot.data!.docs
              .map((doc) => JobPosting.fromFirestore(doc))
              .toList();

          int pendingCount = allJobs.where((job) => job.status == 'pending').length;
          int approvedCount = allJobs.where((job) => job.status == 'approved').length;
          int rejectedCount = allJobs.where((job) => job.status == 'rejected').length;

          final filteredJobs = _activeFilter == 'All'
              ? allJobs
              : allJobs.where((job) => job.status == _activeFilter.toLowerCase()).toList();

          return Column(
            children: [
              // --- TOP NAVY HEADER SECTION ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(top: 40, bottom: 20, left: 20, right: 20),
                decoration: const BoxDecoration(
                  color: ColorManager.navy,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              border: Border.all(color: ColorManager.gold.withOpacity(0.3)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.arrow_back_ios_new, color: ColorManager.gold, size: 21),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: ColorManager.navy,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: ColorManager.gold),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.star, color: ColorManager.gold, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                "Admin",
                                style: TextStyles.subtitleBlack.copyWith(
                                  color: ColorManager.gold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    
                    Text(
                      "Admin Moderation",
                      style: TextStyles.titleBlack.copyWith(color: ColorManager.gold, fontSize: 30, fontWeight: FontWeight.bold,),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Posting approval queue",
                      style: TextStyles.subtextGrey.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 25),

                    Center(
                      child: Container(
                        width: 650,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: ColorManager.navy,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: ColorManager.gold, width: 2),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildCounterItem(pendingCount.toString(), "Pending", Color(0xffED9A1B)),
                            Container(width: 1, height: 30, color: Colors.white.withOpacity(0.2)),
                            _buildCounterItem(approvedCount.toString(), "Approved", Color(0xff10DEA4)),
                            Container(width: 1, height: 30, color: Colors.white.withOpacity(0.2)),
                            _buildCounterItem(rejectedCount.toString(), "Rejected", Color(0xffFA0B23)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // --- FILTER PILLS SECTION ---
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: _filters.map((filter) {
                      bool isActive = _activeFilter == filter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 10.0),
                        child: GestureDetector(
                          onTap: () => setState(() => _activeFilter = filter),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                            decoration: BoxDecoration(
                              color: isActive ? ColorManager.navy : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isActive ? ColorManager.navy : Colors.black.withOpacity(0.2),
                              ),
                            ),
                            child: Text(
                              filter,
                              style: TextStyles.subtitleBlack.copyWith(
                                color: isActive ? Colors.white : ColorManager.navy,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              const Divider(color: Colors.black26, thickness: 1, indent: 20, endIndent: 20),

              // --- JOB GRID SECTION ---
              Expanded(
                child: filteredJobs.isEmpty
                    ? Center(
                        child: Text(
                          "No $_activeFilter postings.",
                          style: TextStyles.subtitleBlack.copyWith(color: ColorManager.navy),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                        child: GridView.builder(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 20,
                            mainAxisSpacing: 20,
                            mainAxisExtent: 180, // Reduced from 220 to make the card smaller
                          ),
                          itemCount: filteredJobs.length,
                          itemBuilder: (context, index) {
                            final job = filteredJobs[index];
                            return _buildJobCard(job);
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCounterItem(String count, String label, Color color) {
    return Column(
      children: [
        Text(count, style: TextStyles.titleBlack.copyWith(color: color, fontSize: 18)),
        const SizedBox(height: 4),
        Text(label, style: TextStyles.subtextGrey.copyWith(color: Colors.white, fontSize: 12)),
      ],
    );
  }

  // --- HELPER WIDGET: JOB CARD ---
  Widget _buildJobCard(JobPosting job) {
    String initials = job.companyNameCopy.isNotEmpty
        ? job.companyNameCopy.trim().split(' ').map((l) => l[0]).take(2).join().toUpperCase()
        : 'CO';

    String displayStatus = job.status.isNotEmpty 
        ? job.status[0].toUpperCase() + job.status.substring(1) 
        : 'Pending';

    Color badgeColor;
    IconData badgeIcon;
    if (job.status.toLowerCase() == 'approved') {
      badgeColor = ColorManager.teal;
      badgeIcon = Icons.check;
    } else if (job.status.toLowerCase() == 'rejected') {
      badgeColor = Colors.redAccent;
      badgeIcon = Icons.close;
    } else {
      badgeColor = Colors.transparent;
      badgeIcon = Icons.hourglass_empty;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black, width: 1.5),
        boxShadow: const [
          BoxShadow(color: Colors.black, offset: Offset(0, 4), blurRadius: 0),
        ],
      ),
      padding: const EdgeInsets.all(16), // Slightly increased padding for better spacing
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Initials Box (Slightly bigger)
              Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: ColorManager.navy,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: TextStyles.titleBlack.copyWith(color: Colors.white, fontSize: 22), // Bigger font
                  ),
                ),
              ),
              const SizedBox(width: 12),
              
              // Company and Title
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Company Name (Explicitly set font and color)
                    Text(
                      job.companyNameCopy,
                      style: const TextStyle(
                        fontFamily: 'JetBrainsMono', // Using the imported font
                        fontSize: 14, // Bigger font
                        fontWeight: FontWeight.bold,
                        color: Color(0xff074F57), 
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    // Job Title (Bigger font)
                    Text(
                      job.title,
                      style: const TextStyle(
                        fontFamily: 'JetBrainsMono',
                        fontSize: 16, // Bigger font
                        height: 1.2,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Status Badge
              if (job.status.toLowerCase() != 'pending')
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), // Bigger padding
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(badgeIcon, color: Colors.white, size: 14), // Bigger icon
                      const SizedBox(width: 4),
                      Text(
                        displayStatus,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12, // Bigger font
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          
          const Spacer(), 
          Divider(color: Colors.grey.shade300, height: 1),
          const SizedBox(height: 12),

          // Bottom Row: Action Buttons (Bigger buttons)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _buildActionButton(
                    label: "Approve",
                    icon: Icons.check,
                    color: ColorManager.teal,
                    isActive: job.status.toLowerCase() == 'approved',
                    onTap: () => _updateJobStatus(job.id, 'approved'),
                  ),
                  const SizedBox(width: 8),
                  _buildActionButton(
                    label: "Reject",
                    icon: Icons.close,
                    color: Colors.redAccent,
                    isActive: job.status.toLowerCase() == 'rejected',
                    onTap: () => _updateJobStatus(job.id, 'rejected'),
                  ),
                ],
              ),

              InkWell(
                onTap: () => _showJobDetailsDialog(job),
                child: const Row(
                  children: [
                    Text(
                      "Details",
                      style: TextStyle(
                        fontFamily: 'JetBrainsMono',
                        fontSize: 14, // Bigger font
                        fontWeight: FontWeight.bold,
                        color: ColorManager.navy,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_ios, size: 12, color: ColorManager.navy),
                  ],
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), // Bigger padding
        decoration: BoxDecoration(
          color: isActive ? color : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color, width: 1.5),
        ),
        child: Row(
          children: [
            Icon(icon, color: isActive ? Colors.white : color, size: 16), // Bigger icon
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'JetBrainsMono',
                color: isActive ? Colors.white : color,
                fontSize: 13, // Bigger font
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- DETAILS POPUP DIALOG ---
  void _showJobDetailsDialog(JobPosting job) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: ColorManager.beige,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.black, width: 2),
          ),
          title: Text("Job Details", style: TextStyles.titleBlack.copyWith(fontSize: 24)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Company: ${job.companyNameCopy}", style: TextStyles.subtitleBlack),
                const SizedBox(height: 8),
                Text("Role: ${job.title}", style: TextStyles.subtitleBlack),
                const SizedBox(height: 8),
                Text("Location: ${job.country}", style: TextStyles.subtextGrey.copyWith(color: ColorManager.navy)),
                const SizedBox(height: 4),
                Text("Duration: ${job.duration}", style: TextStyles.subtextGrey.copyWith(color: ColorManager.navy)),
                const SizedBox(height: 4),
                Text("Arrangement: ${job.arrangement}", style: TextStyles.subtextGrey.copyWith(color: ColorManager.navy)),
                const SizedBox(height: 4),
                Text("Compensation: ${job.compensation}", style: TextStyles.subtextGrey.copyWith(color: ColorManager.navy)),
                const SizedBox(height: 12),
                Divider(color: Colors.grey.shade400),
                const SizedBox(height: 12),
                Text("Requirements:", style: TextStyles.subtitleBlack.copyWith(fontSize: 14)),
                Text(job.requirements, style: TextStyles.subtextGrey.copyWith(color: ColorManager.navy)),
                const SizedBox(height: 8),
                Text("Description:", style: TextStyles.subtitleBlack.copyWith(fontSize: 14)),
                Text(job.description, style: TextStyles.subtextGrey.copyWith(color: ColorManager.navy)),
                const SizedBox(height: 12),
                Text("Status: ${job.status.toUpperCase()}", style: TextStyles.subtitleBlack.copyWith(
                  color: job.status.toLowerCase() == 'approved' ? ColorManager.teal 
                      : job.status.toLowerCase() == 'rejected' ? Colors.redAccent 
                      : Colors.amber,
                )),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Close", style: TextStyles.subtitleBlack.copyWith(color: ColorManager.blue)),
            ),
          ],
        );
      },
    );
  }
}