import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Volleyball-only inner tabs: Tournament, Live, Upcoming.
class VolleyballHubTabs extends StatelessWidget {
  const VolleyballHubTabs({
    super.key,
    required this.index,
    required this.upcomingCount,
    required this.onChanged,
  });

  final int index;
  final int upcomingCount;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: Row(
        children: [
          _VolleyballTabItem(
            label: 'Tournament',
            selected: index == 0,
            onTap: () => onChanged(0),
          ),
          const SizedBox(width: 18),
          _VolleyballTabItem(
            label: 'Live',
            selected: index == 1,
            showDot: true,
            onTap: () => onChanged(1),
          ),
          const SizedBox(width: 18),
          _VolleyballTabItem(
            label: upcomingCount > 0 ? 'Upcoming($upcomingCount)' : 'Upcoming',
            selected: index == 2,
            onTap: () => onChanged(2),
          ),
        ],
      ),
    );
  }
}

class _VolleyballTabItem extends StatelessWidget {
  const _VolleyballTabItem({
    required this.label,
    required this.selected,
    required this.onTap,
    this.showDot = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showDot) ...[
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: selected ? const Color(0xFFFF3B3B) : Colors.white38,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: GoogleFonts.quicksand(
                  color: selected ? Colors.white : Colors.white54,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 2.5,
            width: selected ? 52 : 0,
            decoration: BoxDecoration(
              color: const Color(0xFFFF8A1E),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}
