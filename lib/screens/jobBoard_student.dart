// Needs the google_fonts package:  flutter pub add google_fonts
// (If you don't want the package, only change the `_mono` function below.)

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ------------------------------------------------------------
/// Font: change ONLY this function if you want a different font
/// ------------------------------------------------------------
TextStyle _mono({
  required double size,
  FontWeight weight = FontWeight.w500,
  Color color = Colors.black,
  double? height,
}) {
  return GoogleFonts.jetBrainsMono(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
  );
  // Without google_fonts use this instead:
  // return TextStyle(
  //   fontFamily: 'monospace',
  //   fontSize: size,
  //   fontWeight: weight,
  //   color: color,
  //   height: height,
  // );
}

/// ------------------------------------------------------------
/// Colors (private to this file, so they never clash with yours)
/// ------------------------------------------------------------
class _Palette {
  static const navy = Color(0xFF0D1F26);
  static const gold = Color(0xFFE5A23D);
  static const cream = Color(0xFFF6EFD2);
  static const teal = Color(0xFF0B5057);
  static const divider = Color(0xFF9B9784);
  static const payBg = Color(0xFFF9E2B8);
  static const modeBg = Color(0xFFD5DBC6);
  static const modeBorder = Color(0xFF8D9B82);
  static const black = Colors.black;
  static const white = Colors.white;
}

/// ------------------------------------------------------------
/// Model
/// ------------------------------------------------------------
enum OpportunityStatus { none, applied, accepted, rejected, shortlisted }

class StudentOpportunity {
  final String company;
  final String initials;
  final String title;
  final String pay;
  final String details;
  bool saved;
  OpportunityStatus status;

  StudentOpportunity({
    required this.company,
    required this.initials,
    required this.title,
    required this.pay,
    required this.details,
    this.saved = false,
    this.status = OpportunityStatus.none,
  });
}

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
      backgroundColor: _Palette.cream,
      body: Column(
        children: [
          _Header(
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
                        child: _FilterBar(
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
                          style: _mono(
                            size: 21,
                            weight: FontWeight.w700,
                            color: _Palette.teal,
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
                          style: _mono(size: 16, color: _Palette.teal),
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
                          return _OpportunityCard(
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
/// Header (no title in this design)
/// ------------------------------------------------------------
class _Header extends StatelessWidget {
  const _Header({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final double top = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      height: 180 + top,
      decoration: const BoxDecoration(
        color: _Palette.navy,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
      ),
      child: Stack(
        children: [
          // Back button
          Positioned(
            left: 45,
            top: top + 67,
            child: GestureDetector(
              onTap: onBack,
              child: Container(
                width: 50,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFE8E0C8),
                    width: 1,
                  ),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 22,
                  color: _Palette.gold,
                ),
              ),
            ),
          ),

          // Logo (centered)
          Positioned(
            top: top + 12,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 102,
                height: 102,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _Palette.gold, width: 2),
                ),
                child: const Icon(
                  Icons.school_rounded,
                  size: 56,
                  color: _Palette.gold,
                ),
              ),
            ),
          ),

          // Profile icon
          Positioned(
            right: 45,
            top: top + 52,
            child: Container(
              width: 78,
              height: 78,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _Palette.gold, width: 3),
              ),
              child: const Icon(
                Icons.person_rounded,
                size: 46,
                color: _Palette.cream,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ------------------------------------------------------------
/// Filter chips row
/// ------------------------------------------------------------
class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final children = <Widget>[];
        for (var i = 0; i < labels.length; i++) {
          if (i > 0) children.add(const SizedBox(width: 12));
          children.add(
            _FilterChip(
              label: labels[i],
              selected: i == selected,
              onTap: () => onSelected(i),
            ),
          );
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: children,
            ),
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color background = selected ? _Palette.navy : _Palette.white;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minWidth: 100),
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(30),
          boxShadow: selected
              ? null
              : const [
                  BoxShadow(
                    color: Color(0x33000000),
                    offset: Offset(0, 3),
                    blurRadius: 4,
                  ),
                ],
        ),
        child: Text(
          label,
          style: _mono(
            size: 17,
            weight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? _Palette.cream : _Palette.black,
          ),
        ),
      ),
    );
  }
}

/// ------------------------------------------------------------
/// Opportunity card
/// ------------------------------------------------------------
class _OpportunityCard extends StatelessWidget {
  const _OpportunityCard({
    required this.opportunity,
    required this.onToggleSaved,
    required this.onDetails,
  });

  final StudentOpportunity opportunity;
  final VoidCallback onToggleSaved;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Shrinks fonts a little on narrow (phone) screens
        final double s = (constraints.maxWidth / 433).clamp(0.72, 1.0).toDouble();

        return Container(
          decoration: BoxDecoration(
            color: _Palette.white,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: _Palette.black, width: 2.5),
            boxShadow: const [
              BoxShadow(
                color: _Palette.black,
                offset: Offset(3, 6),
                blurRadius: 0,
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(17, 26, 20, 0),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 76 * s,
                            height: 72 * s,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _Palette.navy,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              opportunity.initials,
                              style: _mono(
                                size: 34 * s,
                                weight: FontWeight.w700,
                                color: _Palette.cream,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  opportunity.company,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: _mono(
                                    size: 17 * s,
                                    color: _Palette.teal,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Padding(
                                  padding: EdgeInsets.only(right: 40 * s),
                                  child: Text(
                                    opportunity.title,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: _mono(
                                      size: 21 * s,
                                      weight: FontWeight.w700,
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      const Padding(
                        padding: EdgeInsets.only(left: 13),
                        child: Divider(
                          height: 1,
                          thickness: 1,
                          color: _Palette.divider,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _Pill(
                            text: opportunity.pay,
                            background: _Palette.payBg,
                            border: _Palette.gold,
                            fontSize: 15 * s,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: _Pill(
                                  text: opportunity.details,
                                  background: _Palette.modeBg,
                                  border: _Palette.modeBorder,
                                  fontSize: 15 * s,
                                ),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: onDetails,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Details',
                                  style: _mono(
                                    size: 14 * s,
                                    weight: FontWeight.w700,
                                    color: _Palette.teal,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 14 * s,
                                  color: _Palette.teal,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              ),

              // Bookmark (top right)
              Positioned(
                top: 10,
                right: 24,
                child: GestureDetector(
                  onTap: onToggleSaved,
                  child: Icon(
                    opportunity.saved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 40 * s,
                    color: _Palette.gold,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.text,
    required this.background,
    required this.border,
    required this.fontSize,
  });

  final String text;
  final Color background;
  final Color border;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Text(
        text,
        style: _mono(size: fontSize),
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
      backgroundColor: _Palette.cream,
      body: Column(
        children: [
          _Header(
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
                      color: _Palette.white,
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: _Palette.black, width: 2.5),
                      boxShadow: const [
                        BoxShadow(
                          color: _Palette.black,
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
                                color: _Palette.navy,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                opportunity.initials,
                                style: _mono(
                                  size: 34,
                                  weight: FontWeight.w700,
                                  color: _Palette.cream,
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
                                    style: _mono(
                                      size: 17,
                                      color: _Palette.teal,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    opportunity.title,
                                    style: _mono(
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
                          color: _Palette.divider,
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _Pill(
                              text: opportunity.pay,
                              background: _Palette.payBg,
                              border: _Palette.gold,
                              fontSize: 15,
                            ),
                            _Pill(
                              text: opportunity.details,
                              background: _Palette.modeBg,
                              border: _Palette.modeBorder,
                              fontSize: 15,
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'Status',
                          style: _mono(
                            size: 15,
                            color: _Palette.teal,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _statusLabel,
                          style: _mono(
                            size: 19,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Saved',
                          style: _mono(
                            size: 15,
                            color: _Palette.teal,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          opportunity.saved ? 'Yes' : 'No',
                          style: _mono(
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