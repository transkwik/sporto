import 'package:flutter/material.dart';
import 'package:sporto/core/constants/app_colors.dart';
import '../dummy_volleyball_data.dart';
import '../tournament_overview_volleyball/vb_overview_common.dart';
import 'volleyball_match_player_detail_screen.dart';

/// One user prediction entry displayed in the "My Picks" tab.
class VbPredictPick {
  const VbPredictPick({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.points,
    required this.codeAndTime,
    this.isDeuce = false,
    this.canDispute = false,
  });

  final String title;
  final String subtitle;

  /// 'Pending', 'Won', 'Lost', or 'Cancelled'
  final String status;
  final int points;
  final String codeAndTime;
  final bool isDeuce;
  final bool canDispute;
}

/// Reusable dark plum prediction card container used in Live and Match tabs.
class VbPredictionCard extends StatelessWidget {
  const VbPredictionCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.pointsLabel,
    required this.child,
    this.showLockBar = false,
    this.submitted = false,
    this.canSubmit = false,
    this.showSkip = true,
    this.onSkip,
    this.onSubmit,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String pointsLabel;
  final Widget child;
  final bool showLockBar;
  final bool submitted;
  final bool canSubmit;
  final bool showSkip;
  final VoidCallback? onSkip;
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF211326), Color(0xFF15121F)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: submitted
              ? VbColors.green.withValues(alpha: 0.45)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(icon, color: iconColor, size: 17),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: vbText(14, weight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: vbText(11, color: Colors.white54)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: (submitted ? VbColors.blue : VbColors.green)
                          .withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      submitted ? 'Locked' : 'Open',
                      style: vbText(
                        10.5,
                        color: submitted ? VbColors.blue : VbColors.green,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    pointsLabel,
                    style: vbText(
                      12,
                      color: AppColors.amberAccent,
                      weight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (showLockBar) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.hourglass_bottom_rounded,
                  size: 12,
                  color: Colors.white54,
                ),
                const SizedBox(width: 4),
                Text('Lock in', style: vbText(10.5, color: Colors.white54)),
                const Spacer(),
                Text('100s', style: vbText(10.5, color: Colors.white60)),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: 0.72,
                minHeight: 4,
                backgroundColor: Colors.white.withValues(alpha: 0.1),
                valueColor: const AlwaysStoppedAnimation<Color>(VbColors.green),
              ),
            ),
          ],
          const SizedBox(height: 12),
          child,
          const SizedBox(height: 12),
          if (showSkip)
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: onSkip,
                    child: Container(
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Text(
                        'Skip',
                        style: vbText(12.5, color: Colors.white70),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: canSubmit && !submitted ? onSubmit : null,
                    child: Container(
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: canSubmit && !submitted
                            ? AppColors.bannerGradient
                            : null,
                        color: canSubmit && !submitted
                            ? null
                            : Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        submitted
                            ? 'Submitted'
                            : canSubmit
                                ? 'Submit'
                                : 'Choose an option',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: vbText(
                          12.5,
                          color: canSubmit && !submitted
                              ? Colors.white
                              : Colors.white54,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            GestureDetector(
              onTap: canSubmit && !submitted ? onSubmit : null,
              child: Container(
                width: double.infinity,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: canSubmit && !submitted
                      ? AppColors.bannerGradient
                      : null,
                  color: canSubmit && !submitted
                      ? null
                      : Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  submitted ? 'Submitted' : 'Submit',
                  style: vbText(
                    13,
                    color: canSubmit && !submitted
                        ? Colors.white
                        : Colors.white54,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Leaderboard tab for [VolleyballPredictWinScreen].
class VbPredictLeaderboardTab extends StatelessWidget {
  const VbPredictLeaderboardTab({super.key, required this.item});

  final VolleyballMatchItem item;

  static const _highlights = [
    (
      title: 'MVP',
      color: AppColors.amberAccent,
      score: '279',
      player: 'Shravan Prajapati',
      team: 'Hyd Highlanders',
    ),
    (
      title: 'Score More Points',
      color: VbColors.green,
      score: '279',
      player: 'Nikhil Rao',
      team: 'Warangal Wolves',
    ),
    (
      title: 'More Service Points',
      color: VbColors.blue,
      score: '279',
      player: 'Karthik Reddy',
      team: 'Hyd Highlanders',
    ),
    (
      title: 'More Rally Points',
      color: VbColors.magenta,
      score: '279',
      player: 'Arjun Reddy',
      team: 'Warangal Wolves',
    ),
  ];

  static const _ranked = [
    (
      rank: 1,
      initials: 'SP',
      name: 'Shravan Prajapati',
      team: 'Hyd Highlanders',
      pts: '279',
    ),
    (
      rank: 2,
      initials: 'NR',
      name: 'Nikhil Rao',
      team: 'Warangal Wolves',
      pts: '20',
    ),
    (
      rank: 3,
      initials: 'KR',
      name: 'Karthik Reddy',
      team: 'Hyd Highlanders',
      pts: '19',
    ),
    (
      rank: 4,
      initials: 'AR',
      name: 'Arjun Reddy',
      team: 'Warangal Wolves',
      pts: '17',
    ),
    (
      rank: 5,
      initials: 'VR',
      name: 'Venkat Reddy',
      team: 'Warangal Wolves',
      pts: '13',
    ),
    (
      rank: 6,
      initials: 'RR',
      name: 'Robin Reddy',
      team: 'Warangal Wolves',
      pts: '10',
    ),
  ];

  void _openPlayer(BuildContext context, String name, String team, int index) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VolleyballMatchPlayerDetailScreen(
          player: VolleyballMatchPlayerData(
            fullName: name,
            shortName: name,
            playerId: '#P-010${index + 1}',
            teamName: team,
            role: 'Outside Hitter',
          ),
          match: item,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        _sectionHeader('Players With High Score Points'),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _highlights.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            mainAxisExtent: 104,
          ),
          itemBuilder: (context, i) {
            final h = _highlights[i];
            return GestureDetector(
              onTap: () => _openPlayer(context, h.player, h.team, i),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: vbCardDecoration(radius: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      h.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: vbText(11.5, color: h.color, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(h.score, style: vbText(16, weight: FontWeight.w800)),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: VbColors.blue,
                          size: 16,
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      h.player,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: vbText(11.5, weight: FontWeight.w700),
                    ),
                    Text(
                      h.team,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: vbText(10, color: Colors.white38),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        _sectionHeader('Ranked by points'),
        const SizedBox(height: 12),
        for (int i = 0; i < _ranked.length; i++) ...[
          GestureDetector(
            onTap: () =>
                _openPlayer(context, _ranked[i].name, _ranked[i].team, i),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: vbCardDecoration(radius: 14),
              child: Row(
                children: [
                  VbRankBadge(rank: _ranked[i].rank),
                  const SizedBox(width: 10),
                  VbLogoBox(
                    initials: _ranked[i].initials,
                    size: 36,
                    radius: 10,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _ranked[i].name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: vbText(13.5, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _ranked[i].team,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: vbText(11, color: Colors.white38),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '75/123 Correct · 61% · 11 Void',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: vbText(10.5, color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _ranked[i].pts,
                    style: vbText(14.5, weight: FontWeight.w800),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: VbColors.blue,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _sectionHeader(String title) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: vbText(13, color: Colors.white70, weight: FontWeight.w600),
          ),
        ),
        const VbLiveDot(size: 7),
        const SizedBox(width: 6),
        Text('Live', style: vbText(12, color: Colors.white70)),
      ],
    );
  }
}

/// My Picks tab for [VolleyballPredictWinScreen].
class VbPredictMyPicksTab extends StatelessWidget {
  const VbPredictMyPicksTab({
    super.key,
    required this.picks,
    required this.pointsEarned,
    required this.onRaiseDispute,
  });

  final List<VbPredictPick> picks;
  final int pointsEarned;
  final ValueChanged<VbPredictPick> onRaiseDispute;

  @override
  Widget build(BuildContext context) {
    final wonCount = picks.where((p) => p.status == 'Won').length;
    final lostCount = picks.where((p) => p.status == 'Lost').length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: _KpiTile(
                value: '${picks.length}',
                label: 'Made',
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _KpiTile(
                value: '$wonCount',
                label: 'Won',
                color: VbColors.green,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _KpiTile(
                value: '$lostCount',
                label: 'Lost',
                color: VbColors.red,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _KpiTile(
                value: '$pointsEarned',
                label: 'Points',
                color: AppColors.amberAccent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Text(
              'Ranked by points',
              style: vbText(13, color: Colors.white70, weight: FontWeight.w600),
            ),
            const Spacer(),
            const VbLiveDot(size: 7),
            const SizedBox(width: 6),
            Text('Live', style: vbText(12, color: Colors.white70)),
          ],
        ),
        const SizedBox(height: 12),
        for (final pick in picks) _buildPickCard(pick),
      ],
    );
  }

  Widget _buildPickCard(VbPredictPick pick) {
    final Color statusColor;
    switch (pick.status) {
      case 'Won':
        statusColor = VbColors.green;
        break;
      case 'Lost':
        statusColor = VbColors.red;
        break;
      case 'Pending':
        statusColor = VbColors.blue;
        break;
      default:
        statusColor = Colors.white54;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: vbCardDecoration(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  pick.isDeuce
                      ? Icons.balance_rounded
                      : Icons.sports_volleyball_rounded,
                  size: 18,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pick.title, style: vbText(14, weight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                      pick.subtitle,
                      style: vbText(11.5, color: Colors.white54),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: statusColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      pick.status,
                      style: vbText(
                        10.5,
                        color: statusColor,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${pick.points}',
                    style: vbText(14, weight: FontWeight.w800),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  pick.codeAndTime,
                  style: vbText(11, color: Colors.white38),
                ),
              ),
              if (pick.canDispute)
                GestureDetector(
                  onTap: () => onRaiseDispute(pick),
                  child: Text(
                    'Raise dispute',
                    style: vbText(
                      11.5,
                      color: AppColors.amberAccent,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: vbCardDecoration(radius: 14),
      child: Column(
        children: [
          Text(value, style: vbText(15, color: color, weight: FontWeight.w800)),
          const SizedBox(height: 3),
          Text(label, style: vbText(11, color: Colors.white54)),
        ],
      ),
    );
  }
}
