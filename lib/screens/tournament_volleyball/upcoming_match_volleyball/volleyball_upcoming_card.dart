import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../dummy_volleyball_data.dart';

/// Upcoming match card for the Volleyball Hub Upcoming tab, matching the
/// design with time, Upcoming badge, tournament/court info, matchup,
/// countdown, "View Details" and "Start Match" buttons.
class VolleyballUpcomingCard extends StatelessWidget {
  const VolleyballUpcomingCard({
    super.key,
    required this.item,
    required this.onViewDetails,
    required this.onStartMatch,
  });

  final VolleyballMatchItem item;
  final VoidCallback onViewDetails;
  final VoidCallback onStartMatch;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onViewDetails,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          color: const Color(0xFF131822),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: Time + Upcoming badge
            Row(
              children: [
                Text(
                  item.timeLabel,
                  style: GoogleFonts.quicksand(
                    color: const Color(0xFF59B7FF),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2B1E1B),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFE07D54).withValues(alpha: 0.25),
                    ),
                  ),
                  child: Text(
                    'Upcoming',
                    style: GoogleFonts.quicksand(
                      color: const Color(0xFFE07D54),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Tournament badge, title, sport & court
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1D2726),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    item.initials,
                    style: GoogleFonts.quicksand(
                      color: const Color(0xFF4BE082),
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.tournamentTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.quicksand(
                          color: Colors.white,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Text(
                            'Volleyball',
                            style: GoogleFonts.quicksand(
                              color: const Color(0xFFF5A623),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            '·',
                            style: TextStyle(color: Colors.white54),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.location_on_outlined,
                            color: Color(0xFF59B7FF),
                            size: 14,
                          ),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              item.venue,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.quicksand(
                                color: const Color(0xFF59B7FF),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),
            Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
            const SizedBox(height: 12),

            // Team A Vs Team B
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.teamA,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.quicksand(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    'Vs',
                    style: GoogleFonts.quicksand(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    item.teamB,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: GoogleFonts.quicksand(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
            const SizedBox(height: 12),

            // Footer: Starts in 1h 30m + View Details + Start Match
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.statusNote.isNotEmpty
                        ? item.statusNote
                        : 'Starts in 1h 30m',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.quicksand(
                      color: const Color(0xFFD964E8),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onViewDetails,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1F2B),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Text(
                      'View Details',
                      style: GoogleFonts.quicksand(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onStartMatch,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF66C7FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Start Match',
                      style: GoogleFonts.quicksand(
                        color: const Color(0xFF0A1018),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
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
