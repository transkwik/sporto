import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sporto/core/constants/app_colors.dart';

/// Shared colours, helpers and small widgets for the Volleyball tournament
/// overview flow (overview, matches, teams, points table, stats, prizes).
class VbColors {
  VbColors._();

  static const Color bg = Color(0xFF090D12);
  static const Color card = Color(0xFF121620);
  static const Color cardAlt = Color(0xFF131720);
  static const Color tableHead = Color(0xFF1E2536);
  static const Color blue = Color(0xFF59B7FF);
  static const Color green = Color(0xFF46E67A);
  static const Color red = Color(0xFFFF5A52);
  static const Color magenta = Color(0xFFD964E8);
  static const Color coral = Color(0xFFFF7A45);
  static const Color logoBg = Color(0xFF28241C);
}

String vbInitials(String name, {String fallback = 'VB'}) {
  final words = name.trim().split(RegExp(r'\s+'));
  if (words.length >= 2 && words[0].isNotEmpty && words[1].isNotEmpty) {
    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }
  final t = name.trim();
  if (t.isEmpty) return fallback;
  return t.substring(0, t.length >= 2 ? 2 : 1).toUpperCase();
}

/// "Hyderabad Hawks" -> "Hyderabad H"
String vbShortName(String name) {
  final words = name.trim().split(RegExp(r'\s+'));
  if (words.length >= 2 && words[1].isNotEmpty) {
    return '${words[0]} ${words[1][0]}';
  }
  return name;
}

Color vbRankColor(int rank) {
  switch (rank) {
    case 1:
      return AppColors.amberAccent;
    case 2:
      return VbColors.green;
    case 3:
      return VbColors.coral;
    default:
      return Colors.white54;
  }
}

TextStyle vbText(
  double size, {
  Color color = Colors.white,
  FontWeight weight = FontWeight.w600,
  double? height,
}) {
  return GoogleFonts.quicksand(
    color: color,
    fontSize: size,
    fontWeight: weight,
    height: height,
  );
}

BoxDecoration vbCardDecoration({double radius = 16, Color? color}) {
  return BoxDecoration(
    color: color ?? VbColors.card,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
  );
}

/// Rounded square logo / avatar with initials fallback.
class VbLogoBox extends StatelessWidget {
  const VbLogoBox({
    super.key,
    required this.initials,
    this.size = 40,
    this.radius = 10,
    this.circle = false,
  });

  final String initials;
  final double size;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: VbColors.logoBg,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Text(
        initials,
        style: vbText(
          size * 0.32,
          color: AppColors.amberAccent,
          weight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Small rank badge (1 gold, 2 green, 3 coral, rest muted).
class VbRankBadge extends StatelessWidget {
  const VbRankBadge({super.key, required this.rank});

  final int rank;

  @override
  Widget build(BuildContext context) {
    final c = vbRankColor(rank);
    final top = rank <= 3;
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: top ? c.withValues(alpha: 0.12) : const Color(0xFF1D2230),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: top
              ? c.withValues(alpha: 0.55)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Text('$rank', style: vbText(12, color: c, weight: FontWeight.w800)),
    );
  }
}

/// Underlined horizontal tab bar (amber indicator) used by overview & profile.
class VbUnderlineTabs extends StatelessWidget {
  const VbUnderlineTabs({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onChanged,
  });

  final List<String> tabs;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 24),
        itemBuilder: (context, index) {
          final isSelected = selected == index;
          return GestureDetector(
            onTap: () => onChanged(index),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tabs[index],
                  style: vbText(
                    14,
                    color: isSelected ? Colors.white : Colors.white54,
                    weight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 2.5,
                  width: isSelected ? 54 : 0,
                  decoration: BoxDecoration(
                    color: AppColors.amberAccent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Magenta text + dot sub-tabs (All/Live/Upcoming, stat categories...).
class VbDotTabs extends StatelessWidget {
  const VbDotTabs({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onChanged,
    this.liveIndex,
    this.padding = EdgeInsets.zero,
  });

  final List<String> tabs;
  final int selected;
  final ValueChanged<int> onChanged;
  final int? liveIndex;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 20),
        itemBuilder: (context, index) {
          final isSelected = selected == index;
          return GestureDetector(
            onTap: () => onChanged(index),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (liveIndex == index) ...[
                      const VbLiveDot(),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      tabs[index],
                      style: vbText(
                        13.5,
                        color: isSelected ? VbColors.magenta : Colors.white54,
                        weight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: isSelected ? 5 : 0,
                  height: isSelected ? 5 : 0,
                  decoration: const BoxDecoration(
                    color: VbColors.magenta,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class VbLiveDot extends StatelessWidget {
  const VbLiveDot({super.key, this.size = 7});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Color(0xFFFF3B30),
        shape: BoxShape.circle,
      ),
    );
  }
}

/// "● Live" red label.
class VbLiveLabel extends StatelessWidget {
  const VbLiveLabel({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const VbLiveDot(),
        const SizedBox(width: 6),
        Text('Live', style: vbText(13, color: VbColors.red, weight: FontWeight.w700)),
      ],
    );
  }
}

/// Blue "All Teams v" style picker link.
class VbPickerLink extends StatelessWidget {
  const VbPickerLink({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: vbText(12.5, color: VbColors.blue, weight: FontWeight.w700)),
          const SizedBox(width: 4),
          const Icon(Icons.keyboard_arrow_down_rounded, color: VbColors.blue, size: 16),
        ],
      ),
    );
  }
}

/// Bottom sheet option picker used for team / filter selections.
Future<void> showVbOptionSheet({
  required BuildContext context,
  required String title,
  required List<String> options,
  required String selected,
  required ValueChanged<String> onSelected,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF141822),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: vbText(16, weight: FontWeight.w700)),
            const SizedBox(height: 10),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final opt in options)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                      title: Text(
                        opt,
                        style: vbText(
                          14,
                          color: opt == selected ? VbColors.blue : Colors.white70,
                          weight: opt == selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                      trailing: opt == selected
                          ? const Icon(Icons.check_rounded, color: VbColors.blue, size: 18)
                          : null,
                      onTap: () {
                        onSelected(opt);
                        Navigator.pop(ctx);
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Label / value row (Series, Host ...) with safe overflow handling.
class VbKeyValueRow extends StatelessWidget {
  const VbKeyValueRow({
    super.key,
    required this.label,
    required this.value,
    this.mutedValue = false,
  });

  final String label;
  final String value;
  final bool mutedValue;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: vbText(13, color: Colors.white38, weight: FontWeight.w500)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: vbText(
              13,
              color: mutedValue ? Colors.white38 : Colors.white70,
            ),
          ),
        ),
      ],
    );
  }
}

/// Card containing a vertical list of [VbKeyValueRow]s with dividers.
class VbKeyValueCard extends StatelessWidget {
  const VbKeyValueCard({super.key, required this.rows});

  final List<VbKeyValueRow> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      decoration: vbCardDecoration(),
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: rows[i]),
            if (i != rows.length - 1)
              Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),
          ],
        ],
      ),
    );
  }
}

/// Grid of stat values (value on top, small label below).
class VbStatCell {
  const VbStatCell(this.value, this.label, {this.color = Colors.white});

  final String value;
  final String label;
  final Color color;
}

class VbStatGridCard extends StatelessWidget {
  const VbStatGridCard({super.key, required this.rows, this.footer});

  final List<List<VbStatCell>> rows;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: vbCardDecoration(color: VbColors.cardAlt),
      child: Column(
        children: [
          for (int r = 0; r < rows.length; r++) ...[
            Row(
              children: [
                for (final cell in rows[r])
                  Expanded(
                    child: Column(
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            cell.value,
                            style: vbText(15.5, color: cell.color, weight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          cell.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: vbText(11, color: Colors.white38, weight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            if (r != rows.length - 1) const SizedBox(height: 16),
          ],
          if (footer != null) footer!,
        ],
      ),
    );
  }
}
