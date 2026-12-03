import 'package:flutter/material.dart';
import 'package:bynas/theme/widgets2/student_board_widgets.dart';

/// ------------------------------------------------------------
/// Screen
/// ------------------------------------------------------------
class JobBoardStudent extends StatefulWidget {
  const JobBoardStudent({super.key, this.onDetails, this.onBack});

  /// Called when "Details" is tapped. If null, the built-in details page opens.
  final void Function(StudentOpportunity opportunity)? onDetails;

  /// Called when "<" is tapped. If null, it just goes back (pop).
  final VoidCallback? onBack;

  @override
  State<JobBoardStudent> createState() =>
      _JobBoardStudentState();
}

class _JobBoardStudentState
    extends State<JobBoardStudent> {
  static const double _sidePadding = 42;
  static const List<String> _filters = [
    'All',
    'Saved',
    'Applied',
    'Accepted',
    'Rejected',
    'Shortlisted',
  ];

  int _selected = 0;

  final List<StudentOpportunity> _opportunities = [
    StudentOpportunity(
      company: 'Canopy Labs',
      initials: 'CL',
      title: 'Frontend & Flutter Engineering Intern',
      pay: '\$38/hr',
      details: 'Remote.12 Weeks',
      saved: true,
    ),
    StudentOpportunity(
      company: 'Studio Meadow',
      initials: 'SM',
      title: 'Product Design (UI/UX) Intern',
      pay: 'Unpaid',
      details: 'Hybrid.6 Weeks',
    ),
  ];

  void _openDetails(StudentOpportunity o) {
    final callback = widget.onDetails;
    if (callback != null) {
      callback(o);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _OpportunityDetailsScreen(opportunity: o),
      ),
    );
  }

  bool _matches(StudentOpportunity o) {
    switch (_selected) {
      case 1:
        return o.saved;
      case 2:
        return o.status != OpportunityStatus.none;
      case 3:
        return o.status == OpportunityStatus.accepted;
      case 4:
        return o.status == OpportunityStatus.rejected;
      case 5:
        return o.status == OpportunityStatus.shortlisted;
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = _opportunities.where(_matches).toList();

    return Scaffold(
      backgroundColor: StudentPalette.cream,
      body: Column(
        children: [
          StudentBoardHeader(
            onBack: widget.onBack ??
                () {
                  Navigator.maybePop(context);
                },
          ),
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 29),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: _sidePadding),
                        child: StudentFilterBar(
                          labels: _filters,
                          selected: _selected,
                          onSelected: (i) => setState(() => _selected = i),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Padding(
                        padding: const EdgeInsets.only(left: 20),
                        child: Text(
                          'Opportunities',
                          style: studentMono(
                            size: 21,
                            weight: FontWeight.w700,
                            color: StudentPalette.teal,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
                if (visible.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(
                        child: Text(
                          'No opportunities here yet',
                          style: studentMono(size: 16, color: StudentPalette.teal),
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                        _sidePadding, 0, _sidePadding, 32),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 480,
                        mainAxisSpacing: 36,
                        crossAxisSpacing: 100,
                        mainAxisExtent: 195,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final o = visible[index];
                          return StudentOpportunityCard(
                            opportunity: o,
                            onToggleSaved: () =>
                                setState(() => o.saved = !o.saved),
                            onDetails: () => _openDetails(o),
                          );
                        },
                        childCount: visible.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ------------------------------------------------------------
/// Details page (opens from the "Details" button)
/// ------------------------------------------------------------
class _OpportunityDetailsScreen extends StatelessWidget {
  const _OpportunityDetailsScreen({required this.opportunity});

  final StudentOpportunity opportunity;

  String get _statusLabel {
    switch (opportunity.status) {
      case OpportunityStatus.applied:
        return 'Applied';
      case OpportunityStatus.accepted:
        return 'Accepted';
      case OpportunityStatus.rejected:
        return 'Rejected';
      case OpportunityStatus.shortlisted:
        return 'Shortlisted';
      case OpportunityStatus.none:
        return 'Not applied yet';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: StudentPalette.cream,
      body: Column(
        children: [
          StudentBoardHeader(
            onBack: () {
              Navigator.maybePop(context);
            },
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(42, 36, 42, 40),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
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
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 76,
                              height: 72,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: StudentPalette.navy,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                opportunity.initials,
                                style: studentMono(
                                  size: 34,
                                  weight: FontWeight.w700,
                                  color: StudentPalette.cream,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    opportunity.company,
                                    style: studentMono(
                                      size: 17,
                                      color: StudentPalette.teal,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    opportunity.title,
                                    style: studentMono(
                                      size: 21,
                                      weight: FontWeight.w700,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: StudentPalette.divider,
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            StudentPill(
                              text: opportunity.pay,
                              background: StudentPalette.payBg,
                              border: StudentPalette.gold,
                              fontSize: 15,
                            ),
                            StudentPill(
                              text: opportunity.details,
                              background: StudentPalette.modeBg,
                              border: StudentPalette.modeBorder,
                              fontSize: 15,
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'Status',
                          style: studentMono(
                            size: 15,
                            color: StudentPalette.teal,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _statusLabel,
                          style: studentMono(
                            size: 19,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Saved',
                          style: studentMono(
                            size: 15,
                            color: StudentPalette.teal,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          opportunity.saved ? 'Yes' : 'No',
                          style: studentMono(
                            size: 19,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}