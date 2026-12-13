import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../dummy_volleyball_data.dart';

class VolleyballTournamentCard extends StatelessWidget {
  const VolleyballTournamentCard({
    super.key,
    required this.item,
    this.onTap,
  });

  final VolleyballTournamentItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        decoration: BoxDecoration(
          color: const Color(0xFF141820),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Volleyball  •  ${item.startLabel}',
              style: GoogleFonts.quicksand(
                color: Colors.white54,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: const Color(0xFF1A241C),
                    border: Border.all(
                      color: AppColors.mintGreen.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Text(
                    item.initials,
                    style: GoogleFonts.quicksand(
                      color: AppColors.mintGreen,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.quicksand(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            color: Color(0xFF5AC8FA),
                            size: 13,
                          ),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              item.city,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.quicksand(
                                color: const Color(0xFF5AC8FA),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '  •  ',
                            style: GoogleFonts.quicksand(
                              color: Colors.white38,
                              fontSize: 12,
                            ),
                          ),
                          const Icon(
                            Icons.near_me_rounded,
                            color: Color(0xFF5AC8FA),
                            size: 12,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            item.distanceKm,
                            style: GoogleFonts.quicksand(
                              color: const Color(0xFF5AC8FA),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFFE3A93D),
                  size: 22,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.amberAccent,
                  size: 15,
                ),
                const SizedBox(width: 4),
                Text(
                  item.prizeLabel,
                  style: GoogleFonts.quicksand(
                    color: AppColors.amberAccent,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: item.fillRatio,
                      minHeight: 4,
                      backgroundColor: const Color(0xFF2A3038),
                      color: const Color(0xFFE3A93D),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${item.registeredTeams}/${item.maxTeams}',
                  style: GoogleFonts.quicksand(
                    color: Colors.white38,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  '${item.maxTeams} Teams',
                  style: GoogleFonts.quicksand(
                    color: Colors.white54,
                    fontSize: 11.5,
                  ),
                ),
                const Spacer(),
                Text(
                  'Registration Ends : ${item.registrationEndsLabel}',
                  style: GoogleFonts.quicksand(
                    color: Colors.white38,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
