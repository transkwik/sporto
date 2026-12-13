import 'package:flutter/material.dart';
import 'package:sporto/core/constants/app_colors.dart';
import '../dummy_volleyball_data.dart';
import '../tournament_overview_volleyball/vb_overview_common.dart';

/// Live match feed card for the Matches bottom-navigation tab when the
/// Volleyball sport filter is active.
class VolleyballLiveMatchFlowCard extends StatelessWidget {
  const VolleyballLiveMatchFlowCard({
    super.key,
    required this.item,
    required this.onOpenLiveMatch,
  });

  final VolleyballMatchItem item;
  final VoidCallback onOpenLiveMatch;

  @override
  Widget build(BuildContext context) {
    final liveScoreA = item.scoreA.isNotEmpty
        ? item.scoreA
        : '${item.currentSetScoreA}';
    final liveScoreB = item.scoreB.isNotEmpty
        ? item.scoreB
        : '${item.currentSetScoreB}';
    final setChip = item.setLabel.isNotEmpty ? item.setLabel : 'Set 2';
    final timeChip = item.timeLabel.isNotEmpty ? item.timeLabel : '18:42';
    final displaySets = item.setScores.take(2).toList();

    return GestureDetector(
      onTap: onOpenLiveMatch,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF562C14),
              Color(0xFF42210F),
              Color(0xFF33190C),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFF8C4A22).withValues(alpha: 0.65),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top badges + Set & Time
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const VbLiveDot(size: 7),
                      const SizedBox(width: 6),
                      Text(
                        'Live',
                        style: vbText(12, weight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: VbColors.green.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    item.roundLabel,
                    style: vbText(
                      12,
                      color: VbColors.green,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                Flexible(
                  child: RichText(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: setChip,
                          style: vbText(
                            13,
                            color: VbColors.blue,
                            weight: FontWeight.w700,
                          ),
                        ),
                        TextSpan(
                          text: ' · $timeChip',
                          style: vbText(
                            13,
                            color: Colors.white70,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Tournament title + Sport & City
            Text(
              item.tournamentTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: vbText(15.5, weight: FontWeight.w700),
            ),
            const SizedBox(height: 3),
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
                Text(
                  '  ·  ',
                  style: vbText(12, color: Colors.white54),
                ),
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

            // Inner dark matchup box
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.24),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        VbLogoBox(
                          initials: vbInitials(item.teamA),
                          size: 40,
                          radius: 10,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.teamA,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: vbText(12, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.setsWonA} Sets Won',
                          style: vbText(10.5, color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const VbLiveDot(size: 7),
                            const SizedBox(width: 5),
                            Text(
                              'Live',
                              style: vbText(
                                12,
                                color: VbColors.red,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$liveScoreA : $liveScoreB',
                          style: vbText(18, weight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$setChip Live',
                          style: vbText(11, color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        VbLogoBox(
                          initials: vbInitials(item.teamB),
                          size: 40,
                          radius: 10,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.teamB,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: vbText(12, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.setsWonB} Sets Won',
                          style: vbText(10.5, color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Bottom set summary + Open Live Match CTA
            Row(
              children: [
                Expanded(
                  child: RichText(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      children: [
                        for (int i = 0; i < displaySets.length; i++) ...[
                          if (i > 0)
                            TextSpan(
                              text: ' · ',
                              style: vbText(12, color: Colors.white54),
                            ),
                          TextSpan(
                            text: 'S${i + 1}: ',
                            style: vbText(
                              12,
                              color: VbColors.blue,
                              weight: FontWeight.w700,
                            ),
                          ),
                          TextSpan(
                            text: displaySets[i],
                            style: vbText(12, weight: FontWeight.w700),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: onOpenLiveMatch,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      gradient: AppColors.bannerGradient,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF7A1E)
                              .withValues(alpha: 0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      'Open Live Match',
                      style: vbText(12, weight: FontWeight.w700),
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
