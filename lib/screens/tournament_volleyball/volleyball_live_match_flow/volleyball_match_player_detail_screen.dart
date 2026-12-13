import 'package:flutter/material.dart';
import 'package:sporto/core/constants/app_colors.dart';
import 'package:sporto/core/widgets/glass_back_button.dart';
import '../dummy_volleyball_data.dart';
import '../tournament_overview_volleyball/vb_overview_common.dart';

/// Data model for a player's live-match & tournament breakdown screen.
class VolleyballMatchPlayerData {
  const VolleyballMatchPlayerData({
    required this.fullName,
    required this.shortName,
    required this.playerId,
    required this.teamName,
    required this.role,
    this.matches = 6,
    this.mvpPts = 204,
    this.wins = 6,
    this.points = '1',
    this.kills = '0/3',
    this.attackEff = '0.0%',
    this.aces = '1',
    this.serveErrors = '1',
    this.blocks = '0',
    this.digs = '6',
    this.assists = '35',
    this.recAccuracy = '100.0%',
    this.mvpBreakdown = const [
      ('Aces', '+3.0', true),
      ('Digs', '+6.0', true),
      ('Assists', '+70.0', true),
      ('Positive receptions', '+1.0', true),
      ('Service errors', '-2.0', false),
      ('Setting errors', '-2.0', false),
    ],
    this.mvpTotal = '76.0',
    this.tourMatches = '2',
    this.tourSets = '9',
    this.tourPoints = '6',
    this.tourKillsPerSet = '0.11',
    this.tourAttackEff = '100.0%',
    this.tourMvpPts = '193.0',
  });

  final String fullName;
  final String shortName;
  final String playerId;
  final String teamName;
  final String role;
  final int matches;
  final int mvpPts;
  final int wins;
  final String points;
  final String kills;
  final String attackEff;
  final String aces;
  final String serveErrors;
  final String blocks;
  final String digs;
  final String assists;
  final String recAccuracy;
  final List<(String label, String value, bool positive)> mvpBreakdown;
  final String mvpTotal;
  final String tourMatches;
  final String tourSets;
  final String tourPoints;
  final String tourKillsPerSet;
  final String tourAttackEff;
  final String tourMvpPts;
}

/// Player match-stats detail screen opened by tapping a player in the
/// Volleyball Live Match Flow (Info -> Teams 1 / Teams 2 roster).
class VolleyballMatchPlayerDetailScreen extends StatelessWidget {
  const VolleyballMatchPlayerDetailScreen({
    super.key,
    required this.player,
    required this.match,
  });

  final VolleyballMatchPlayerData player;
  final VolleyballMatchItem match;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VbColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                children: [
                  _buildHeroCard(),
                  const SizedBox(height: 18),
                  Text(
                    'This Match',
                    style: vbText(
                      13,
                      color: Colors.white70,
                      weight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildStatGrid(
                    rows: [
                      [
                        (player.points, 'Points', Colors.white),
                        (player.kills, 'Kills', Colors.white),
                        (player.attackEff, 'Attack Eff.', Colors.white),
                      ],
                      [
                        (player.aces, 'Aces', Colors.white),
                        (player.serveErrors, 'Serve Errors', Colors.white),
                        (player.blocks, 'Blocks', Colors.white),
                      ],
                      [
                        (player.digs, 'Digs', Colors.white),
                        (player.assists, 'Assists', Colors.white),
                        (
                          player.recAccuracy,
                          'Rec. Accuracy',
                          VbColors.green,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Match MVP Points',
                    style: vbText(
                      13,
                      color: Colors.white70,
                      weight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildMvpBreakdownCard(),
                  const SizedBox(height: 20),
                  Text(
                    'Tournament · Completed Matches',
                    style: vbText(
                      13,
                      color: Colors.white70,
                      weight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildStatGrid(
                    rows: [
                      [
                        (player.tourMatches, 'Matches', Colors.white),
                        (player.tourSets, 'Sets', Colors.white),
                        (player.tourPoints, 'Points', Colors.white),
                      ],
                      [
                        (player.tourKillsPerSet, 'Kills/Set', Colors.white),
                        (player.tourAttackEff, 'Attack Eff.', Colors.white),
                        (player.tourMvpPts, 'MVP Pts', Colors.white),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Row(
        children: [
          GlassBackButton(onTap: () => Navigator.of(context).pop()),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  player.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: vbText(16.5, weight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                RichText(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '${match.matchCode} · ',
                        style: vbText(11.5, color: Colors.white54),
                      ),
                      TextSpan(
                        text: match.roundLabel,
                        style: vbText(
                          11.5,
                          color: VbColors.green,
                          weight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text: ' · ${match.tournamentTitle}',
                        style: vbText(11.5, color: Colors.white54),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF281629),
            Color(0xFF1D1220),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              player.playerId,
              style: vbText(11.5, color: Colors.white54, weight: FontWeight.w600),
            ),
          ),
          VbLogoBox(
            initials: vbInitials(player.fullName),
            size: 68,
            radius: 16,
          ),
          const SizedBox(height: 12),
          Text(
            player.fullName,
            textAlign: TextAlign.center,
            style: vbText(19, weight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            player.teamName,
            textAlign: TextAlign.center,
            style: vbText(13, color: VbColors.blue, weight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            player.role,
            textAlign: TextAlign.center,
            style: vbText(11.5, color: Colors.white54),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _HeroStatBox(
                  value: '${player.matches}',
                  label: 'Matches',
                  valueColor: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeroStatBox(
                  value: '${player.mvpPts}',
                  label: 'MVP pts',
                  valueColor: AppColors.amberAccent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeroStatBox(
                  value: '${player.wins}',
                  label: 'Wins',
                  valueColor: VbColors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatGrid({
    required List<List<(String value, String label, Color color)>> rows,
  }) {
    final borderColor = Colors.white.withValues(alpha: 0.06);
    return Container(
      decoration: vbCardDecoration(radius: 16),
      child: Column(
        children: [
          for (int r = 0; r < rows.length; r++) ...[
            if (r > 0) Divider(color: borderColor, height: 1),
            IntrinsicHeight(
              child: Row(
                children: [
                  for (int c = 0; c < rows[r].length; c++) ...[
                    if (c > 0) VerticalDivider(color: borderColor, width: 1),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 14,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              rows[r][c].$1,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: vbText(
                                15,
                                color: rows[r][c].$3,
                                weight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              rows[r][c].$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: vbText(11, color: Colors.white54),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMvpBreakdownCard() {
    final dividerColor = Colors.white.withValues(alpha: 0.06);
    return Container(
      decoration: vbCardDecoration(radius: 16),
      child: Column(
        children: [
          for (int i = 0; i < player.mvpBreakdown.length; i++) ...[
            if (i > 0) Divider(color: dividerColor, height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      player.mvpBreakdown[i].$1,
                      style: vbText(13, color: Colors.white70),
                    ),
                  ),
                  Text(
                    player.mvpBreakdown[i].$2,
                    style: vbText(
                      13.5,
                      color: player.mvpBreakdown[i].$3
                          ? VbColors.green
                          : VbColors.red,
                      weight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
          Divider(color: Colors.white.withValues(alpha: 0.12), height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Total',
                    style: vbText(13.5, weight: FontWeight.w800),
                  ),
                ),
                Text(
                  player.mvpTotal,
                  style: vbText(
                    14.5,
                    color: AppColors.amberAccent,
                    weight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStatBox extends StatelessWidget {
  const _HeroStatBox({
    required this.value,
    required this.label,
    required this.valueColor,
  });

  final String value;
  final String label;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: vbText(15, color: valueColor, weight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: vbText(10.5, color: Colors.white54),
          ),
        ],
      ),
    );
  }
}
