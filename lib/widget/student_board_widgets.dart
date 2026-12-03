// Needs the google_fonts package:  flutter pub add google_fonts
// (If you don't want the package, only change the `studentMono` function below.)

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ------------------------------------------------------------
/// Font: change ONLY this function if you want a different font
/// ------------------------------------------------------------
TextStyle studentMono({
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
/// Colors (prefixed with Student so they never clash with your own classes)
/// ------------------------------------------------------------
class StudentPalette {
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
/// Header (no title in this design)
/// ------------------------------------------------------------
class StudentBoardHeader extends StatelessWidget {
  const StudentBoardHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final double top = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      height: 180 + top,
      decoration: const BoxDecoration(
        color: StudentPalette.navy,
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
                  color: StudentPalette.gold,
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
                  border: Border.all(color: StudentPalette.gold, width: 2),
                ),
                child: const Icon(
                  Icons.school_rounded,
                  size: 56,
                  color: StudentPalette.gold,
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
                border: Border.all(color: StudentPalette.gold, width: 3),
              ),
              child: const Icon(
                Icons.person_rounded,
                size: 46,
                color: StudentPalette.cream,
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
class StudentFilterBar extends StatelessWidget {
  const StudentFilterBar({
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
            StudentFilterChip(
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

class StudentFilterChip extends StatelessWidget {
  const StudentFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color background = selected ? StudentPalette.navy : StudentPalette.white;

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
          style: studentMono(
            size: 17,
            weight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? StudentPalette.cream : StudentPalette.black,
          ),
        ),
      ),
    );
  }
}

/// ------------------------------------------------------------
/// Opportunity card
/// ------------------------------------------------------------
class StudentOpportunityCard extends StatelessWidget {
  const StudentOpportunityCard({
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
                              color: StudentPalette.navy,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              opportunity.initials,
                              style: studentMono(
                                size: 34 * s,
                                weight: FontWeight.w700,
                                color: StudentPalette.cream,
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
                                  style: studentMono(
                                    size: 17 * s,
                                    color: StudentPalette.teal,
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
                                    style: studentMono(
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
                          color: StudentPalette.divider,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          StudentPill(
                            text: opportunity.pay,
                            background: StudentPalette.payBg,
                            border: StudentPalette.gold,
                            fontSize: 15 * s,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: StudentPill(
                                  text: opportunity.details,
                                  background: StudentPalette.modeBg,
                                  border: StudentPalette.modeBorder,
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
                                  style: studentMono(
                                    size: 14 * s,
                                    weight: FontWeight.w700,
                                    color: StudentPalette.teal,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 14 * s,
                                  color: StudentPalette.teal,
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
                    color: StudentPalette.gold,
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

class StudentPill extends StatelessWidget {
  const StudentPill({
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
        style: studentMono(size: fontSize),
      ),
    );
  }
}