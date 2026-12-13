import 'package:flutter/material.dart';
import 'package:sporto/core/constants/app_colors.dart';
import '../dummy_volleyball_data.dart';
import '../tournament_overview_volleyball/vb_overview_common.dart';

/// Completed match card shown in Matches -> Volleyball -> Completed tab.
class VolleyballCompletedMatchCard extends StatelessWidget {
  const VolleyballCompletedMatchCard({
    super.key,
    required this.item,
    required this.winnerLabel,
    required this.onViewDetails,
  });

  final VolleyballMatchItem item;
  final String winnerLabel;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    final timeText = item.timeLabel.isNotEmpty ? item.timeLabel : '10:30 AM';

    return GestureDetector(
      onTap: onViewDetails,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: vbCardDecoration(radius: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: Time | Round pill | Completed pill
            Row(
              children: [
                Text(
                  timeText,
                  style: vbText(
                    13.5,
                    color: VbColors.blue,
                    weight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: VbColors.green.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    item.roundLabel,
                    style: vbText(
                      11.5,
                      color: VbColors.green,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: VbColors.blue.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: VbColors.blue.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    'Completed',
                    style: vbText(
                      11.5,
                      color: VbColors.blue,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Team A Vs Team B
            Row(
              children: [
                Flexible(
                  child: Text(
                    item.teamA,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: vbText(15, weight: FontWeight.w700),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    'Vs',
                    style: vbText(12.5, color: Colors.white38),
                  ),
                ),
                Flexible(
                  child: Text(
                    item.teamB,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: vbText(15, weight: FontWeight.w700),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Tournament title
            Text(
              item.tournamentTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: vbText(12.5, color: Colors.white54),
            ),

            const SizedBox(height: 4),

            // Sport · Location
            Row(
              children: [
                Text(
                  'Volleyball',
                  style: vbText(
                    12,
                    color: AppColors.amberAccent,
                    weight: FontWeight.w700,
                  ),
                ),
                Text('  ·  ', style: vbText(12, color: Colors.white38)),
                const Icon(
                  Icons.location_on_outlined,
                  color: VbColors.blue,
                  size: 13,
                ),
                const SizedBox(width: 3),
                Expanded(
                  child: Text(
                    item.venue,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: vbText(
                      12,
                      color: VbColors.blue,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Bottom row: Winner badge + View Details button
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF332315), Color(0xFF1F1914)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.amberAccent.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.amberAccent.withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.emoji_events_rounded,
                            color: AppColors.amberAccent,
                            size: 13,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            winnerLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: vbText(
                              12.5,
                              color: Colors.white70,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: onViewDetails,
                  child: Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1F2B),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Text(
                      'View Details',
                      style: vbText(12.5, weight: FontWeight.w700),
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
