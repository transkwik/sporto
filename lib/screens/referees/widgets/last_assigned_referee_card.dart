import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/referee_info.dart';

/// Row for a referee from `referee-booking/last-assigned`.
class LastAssignedRefereeCard extends StatelessWidget {
  const LastAssignedRefereeCard({super.key, required this.item, this.onTap});

  final LastAssignedReferee item;
  final VoidCallback? onTap;

  static const _red = Color(0xFFE35A4A);
  static const _orange = Color(0xFFFF8A4C);

  Color get _statusColor {
    final s = (item.assignmentStatus ?? '').toUpperCase();
    if (s.contains('CANCEL') || s.contains('REJECT') || s.contains('EXPIRE')) {
      return _red;
    }
    if (s.contains('ACCEPT') || s.contains('COMPLETE') || s.contains('CONFIRM')) {
      return AppColors.mintGreen;
    }
    if (s.contains('ASSIGN')) return _orange;
    return Colors.white54;
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF141820),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Row(
          children: [
            _Avatar(name: item.displayName, photoUrl: item.profilePhoto),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.quicksand(
                      color: Colors.white,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: item.sportName ?? 'Sport',
                          style: GoogleFonts.quicksand(
                            color: AppColors.mintGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextSpan(text: '  •  ${item.bookingTypeLabel}'),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.quicksand(
                      color: Colors.white54,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(
                        Icons.event_rounded,
                        color: Color(0xFFE3A93D),
                        size: 13,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.scheduleLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.quicksand(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      item.statusLabel,
                      style: GoogleFonts.quicksand(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                if (item.assignedLabel != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    item.assignedLabel!,
                    style: GoogleFonts.quicksand(
                      color: Colors.white38,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, this.photoUrl});

  final String name;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final initials = parts.isEmpty
        ? 'R'
        : parts.length >= 2
        ? '${parts.first[0]}${parts.elementAt(1)[0]}'
        : parts.first[0];
    final fallback = Container(
      width: 52,
      height: 52,
      alignment: Alignment.center,
      color: const Color(0xFF2A241C),
      child: Text(
        initials.toUpperCase(),
        style: GoogleFonts.quicksand(
          color: AppColors.amberAccent,
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
    final url = photoUrl?.trim();
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: url != null && url.isNotEmpty
          ? Image.network(
              url,
              width: 52,
              height: 52,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback,
            )
          : fallback,
    );
  }
}

