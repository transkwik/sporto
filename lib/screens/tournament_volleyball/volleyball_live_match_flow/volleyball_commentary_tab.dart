import 'package:flutter/material.dart';
import '../dummy_volleyball_data.dart';
import '../tournament_overview_volleyball/vb_overview_common.dart';

/// Volleyball rally-by-rally Commentary tab used in both
/// [VolleyballLiveMatchFlowScreen] and [VolleyballCompletedMatchDetailScreen].
class VolleyballCommentaryTab extends StatelessWidget {
  const VolleyballCommentaryTab({
    super.key,
    required this.item,
    this.scoreboardCard,
    this.shrinkWrap = false,
  });

  final VolleyballMatchItem item;
  final Widget? scoreboardCard;
  final bool shrinkWrap;

  static const List<({
    String? scoreBadge,
    bool isTimeout,
    String title,
    String subtitle,
    String? highlightSuffix,
    String time,
  })> _entries = [
    (
      scoreBadge: '21-13',
      isTimeout: false,
      title: 'Rally point Lavanya D. (WW)',
      subtitle: 'Served by Shravan P.',
      highlightSuffix: null,
      time: '10:20 AM',
    ),
    (
      scoreBadge: '19-11',
      isTimeout: false,
      title: 'Fault by Rohit S. (HH)',
      subtitle: 'Served by Shravan P.',
      highlightSuffix: null,
      time: '10:20 AM',
    ),
    (
      scoreBadge: null,
      isTimeout: true,
      title: 'Timeout',
      subtitle: 'Warangal Wolves (WW) (2/2)',
      highlightSuffix: null,
      time: '10:20 AM',
    ),
    (
      scoreBadge: '8-4',
      isTimeout: false,
      title: 'Rally point Vamsi T. (HH)',
      subtitle: 'Served by Suresh M.',
      highlightSuffix: '5 in a row',
      time: '10:20 AM',
    ),
    (
      scoreBadge: '6-3',
      isTimeout: false,
      title: 'Service Ace Shravan P. (HH)',
      subtitle: 'Jump serve down the line',
      highlightSuffix: 'Ace',
      time: '10:18 AM',
    ),
    (
      scoreBadge: '4-2',
      isTimeout: false,
      title: 'Block point Kiran B. (HH)',
      subtitle: 'Served by Arjun K.',
      highlightSuffix: null,
      time: '10:15 AM',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (scoreboardCard != null) ...[
          scoreboardCard!,
          const SizedBox(height: 18),
        ],
        Text(
          'Commentary',
          style: vbText(16, weight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: vbCardDecoration(radius: 16),
          child: Column(
            children: [
              for (int i = 0; i < _entries.length; i++) ...[
                if (i > 0)
                  Divider(
                    color: Colors.white.withValues(alpha: 0.06),
                    height: 1,
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 50,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0C1018),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.06),
                          ),
                        ),
                        child: _entries[i].isTimeout
                            ? const Icon(
                                Icons.timer_outlined,
                                size: 16,
                                color: VbColors.red,
                              )
                            : Text(
                                _entries[i].scoreBadge ?? '',
                                style: vbText(
                                  11.5,
                                  color: Colors.white,
                                  weight: FontWeight.w700,
                                ),
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _entries[i].title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: vbText(
                                13,
                                color: _entries[i].isTimeout
                                    ? VbColors.red
                                    : Colors.white,
                                weight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            RichText(
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: _entries[i].subtitle,
                                    style: vbText(11, color: Colors.white54),
                                  ),
                                  if (_entries[i].highlightSuffix != null) ...[
                                    TextSpan(
                                      text: ' · ',
                                      style: vbText(11, color: Colors.white38),
                                    ),
                                    TextSpan(
                                      text: _entries[i].highlightSuffix,
                                      style: vbText(
                                        11,
                                        color: VbColors.green,
                                        weight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _entries[i].time,
                        style: vbText(11, color: Colors.white38),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );

    if (shrinkWrap) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        child: content,
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [content],
    );
  }
}
