import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sporto/core/constants/app_colors.dart';
import '../dummy_volleyball_data.dart';
import '../volleyball_live_match_flow/volleyball_match_player_detail_screen.dart';

/// Scorecard tab content for [VolleyballLiveMatchDetailScreen]:
/// displays the live scoreboard card, Set By Set table, Team Stats comparison
/// bars, Points by player toggleable table, and Set results summary.
class VolleyballScorecardTab extends StatefulWidget {
  const VolleyballScorecardTab({
    super.key,
    required this.item,
    required this.scoreboardCard,
  });

  final VolleyballMatchItem item;
  final Widget scoreboardCard;

  @override
  State<VolleyballScorecardTab> createState() => _VolleyballScorecardTabState();
}

class _VolleyballScorecardTabState extends State<VolleyballScorecardTab> {
  int _selectedTeamIndex = 0;

  static const List<Map<String, dynamic>> _teamStats = [
    {'label': 'Point Won', 'a': 75, 'b': 61},
    {'label': 'Point Won Serve', 'a': 38, 'b': 25},
    {'label': 'Points won on rally', 'a': 37, 'b': 36},
    {'label': 'Longest Run', 'a': 6, 'b': 5},
    {'label': 'Timeouts Used', 'a': 1, 'b': 4},
  ];

  static const List<Map<String, dynamic>> _teamAPlayers = [
    {
      'name': 'Shravan P.(C)',
      'subtitle': 'Outside Hitter · Scored by set: 6 · 5 · 4 · 3',
      's1': 15,
      's2': 13,
      's3': 0,
      'total': 18,
    },
    {
      'name': 'Rohit S.',
      'subtitle': 'Setter · Scored by set: 1 · 0 · 0 · 0',
      's1': 1,
      's2': 0,
      's3': 1,
      'total': 6,
    },
    {
      'name': 'Kiran B.',
      'subtitle': 'Middle Blocker · Scored by set: 1 · 1 · 5 · 3',
      's1': 11,
      's2': 4,
      's3': 2,
      'total': 6,
    },
    {
      'name': 'Suresh M.',
      'subtitle': 'Opposite Hitter · Scored by set: 4 · 1 · 6 · 2',
      's1': 13,
      's2': 10,
      's3': 1,
      'total': 22,
    },
    {
      'name': 'Naveen R.',
      'subtitle': 'Opposite Hitter · Scored by set: 3 · 5 · 1 · 0',
      's1': 9,
      's2': 8,
      's3': 0,
      'total': 18,
    },
    {
      'name': 'Vamsi T.',
      'subtitle': 'Middle Blocker · Scored by set: 1 · 3 · 2 · 2',
      's1': 7,
      's2': 3,
      's3': 1,
      'total': 7,
    },
    {
      'name': 'Sandeep L.(L)',
      'subtitle': 'Libero · Scored by set: 0 · 0 · 0 · 0',
      's1': 0,
      's2': 0,
      's3': 0,
      'total': 0,
    },
  ];

  static const List<Map<String, dynamic>> _teamBPlayers = [
    {
      'name': 'Nikhil Rao (C)',
      'subtitle': 'Outside Hitter · Scored by set: 5 · 6 · 4 · 5',
      's1': 12,
      's2': 11,
      's3': 3,
      'total': 20,
    },
    {
      'name': 'Arjun Reddy',
      'subtitle': 'Opposite Hitter · Scored by set: 4 · 5 · 3 · 5',
      's1': 10,
      's2': 9,
      's3': 2,
      'total': 17,
    },
    {
      'name': 'Venkat Reddy',
      'subtitle': 'Middle Blocker · Scored by set: 3 · 4 · 2 · 4',
      's1': 8,
      's2': 6,
      's3': 1,
      'total': 13,
    },
    {
      'name': 'Robin Reddy',
      'subtitle': 'Setter · Scored by set: 2 · 3 · 2 · 3',
      's1': 6,
      's2': 4,
      's3': 2,
      'total': 10,
    },
    {
      'name': 'Srinivas Naidu',
      'subtitle': 'Middle Blocker · Scored by set: 1 · 2 · 1 · 1',
      's1': 4,
      's2': 3,
      's3': 0,
      'total': 5,
    },
  ];

  static const List<Map<String, dynamic>> _setResults = [
    {
      'set': 'Set 1',
      'winner': 'War Wolves',
      'isTeamA': false,
      'score': '25-27 · 52 rallies',
    },
    {
      'set': 'Set 2',
      'winner': 'War Wolves',
      'isTeamA': false,
      'score': '16-25 · 41 rallies',
    },
    {
      'set': 'Set 3',
      'winner': 'Hyd Hawks',
      'isTeamA': true,
      'score': '25-19 · 44 rallies',
    },
    {
      'set': 'Set 4',
      'winner': 'War Wolves',
      'isTeamA': false,
      'score': '18-25 · 43 rallies',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final m = widget.item;
    final players = _selectedTeamIndex == 0 ? _teamAPlayers : _teamBPlayers;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        widget.scoreboardCard,
        const SizedBox(height: 20),
        _sectionLabel('Set By Set'),
        const SizedBox(height: 10),
        _buildSetBySetCard(m),
        const SizedBox(height: 20),
        _sectionLabel('Team Stats'),
        const SizedBox(height: 10),
        _buildTeamStatsCard(),
        const SizedBox(height: 24),
        Center(
          child: Text(
            'Points by player',
            style: GoogleFonts.quicksand(
              color: Colors.white,
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 14),
        _buildTeamToggle(m),
        const SizedBox(height: 14),
        _buildPointsByPlayerCard(players),
        const SizedBox(height: 22),
        _sectionLabel('Set results'),
        const SizedBox(height: 10),
        _buildSetResultsCard(),
      ],
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.quicksand(
        color: Colors.white54,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildSetBySetCard(VolleyballMatchItem m) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF11151E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            color: const Color(0xFF1B2130),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Text(
                    'Team',
                    style: GoogleFonts.quicksand(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                for (final col in ['S1', 'S2', 'S3', 'S4', 'Won'])
                  Expanded(
                    child: Text(
                      col,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.quicksand(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          _setRow(
            teamName: m.teamA,
            teamColor: const Color(0xFF46E67A),
            scores: const ['25', '16', '25', '18'],
            won: '1',
            scoreColor: const Color(0xFF46E67A),
          ),
          Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),
          _setRow(
            teamName: m.teamB,
            teamColor: AppColors.amberAccent,
            scores: const ['27', '25', '19', '25'],
            won: '3',
            scoreColor: Colors.white70,
          ),
        ],
      ),
    );
  }

  Widget _setRow({
    required String teamName,
    required Color teamColor,
    required List<String> scores,
    required String won,
    required Color scoreColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              teamName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.quicksand(
                color: teamColor,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          for (final s in scores)
            Expanded(
              child: Text(
                s,
                textAlign: TextAlign.center,
                style: GoogleFonts.quicksand(
                  color: scoreColor,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Expanded(
            child: Text(
              won,
              textAlign: TextAlign.center,
              style: GoogleFonts.quicksand(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamStatsCard() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF11151E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            color: const Color(0xFF1B2130),
            child: Row(
              children: [
                Text(
                  'Team',
                  style: GoogleFonts.quicksand(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  'S1    S2    S3      Sets',
                  style: GoogleFonts.quicksand(
                    color: Colors.white54,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          for (int i = 0; i < _teamStats.length; i++) ...[
            _buildStatBarRow(
              label: _teamStats[i]['label'] as String,
              valA: _teamStats[i]['a'] as int,
              valB: _teamStats[i]['b'] as int,
            ),
            if (i != _teamStats.length - 1)
              Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),
          ],
        ],
      ),
    );
  }

  Widget _buildStatBarRow({
    required String label,
    required int valA,
    required int valB,
  }) {
    final total = (valA + valB) == 0 ? 1 : (valA + valB);
    final ratioA = (valA / total).clamp(0.08, 0.92);
    final ratioB = (valB / total).clamp(0.08, 0.92);

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                '$valA',
                style: GoogleFonts.quicksand(
                  color: const Color(0xFF46E67A),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.quicksand(
                    color: Colors.white70,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$valB',
                style: GoogleFonts.quicksand(
                  color: AppColors.amberAccent,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: (ratioA * 100).round(),
                child: Container(
                  height: 3.5,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3AE374),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: (ratioB * 100).round(),
                child: Container(
                  height: 3.5,
                  decoration: BoxDecoration(
                    color: AppColors.amberAccent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTeamToggle(VolleyballMatchItem m) {
    return Row(
      children: [
        Expanded(
          child: _teamTogglePill(
            label: m.teamA,
            selected: _selectedTeamIndex == 0,
            onTap: () => setState(() => _selectedTeamIndex = 0),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _teamTogglePill(
            label: m.teamB,
            selected: _selectedTeamIndex == 1,
            onTap: () => setState(() => _selectedTeamIndex = 1),
          ),
        ),
      ],
    );
  }

  Widget _teamTogglePill({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.bannerGradient : null,
          color: selected ? null : const Color(0xFF171C26),
          borderRadius: BorderRadius.circular(12),
          border: selected
              ? null
              : Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.quicksand(
            color: selected ? Colors.white : Colors.white54,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  void _openPlayerDetail(Map<String, dynamic> player, int index) {
    final teamName =
        _selectedTeamIndex == 0 ? widget.item.teamA : widget.item.teamB;
    final name = player['name'] as String;
    final subtitle = player['subtitle'] as String;
    final role = subtitle.split('·').first.trim();
    final total = player['total'] as int;
    final data = VolleyballMatchPlayerData(
      fullName: name,
      shortName: name,
      playerId: '#P-${_selectedTeamIndex == 0 ? '01' : '02'}0${index + 1}',
      teamName: teamName,
      role: role.isNotEmpty ? role : 'Player',
      points: '$total',
      mvpTotal: (total * 3.5).toStringAsFixed(1),
    );
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VolleyballMatchPlayerDetailScreen(
          player: data,
          match: widget.item,
        ),
      ),
    );
  }

  Widget _buildPointsByPlayerCard(List<Map<String, dynamic>> players) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF11151E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            color: const Color(0xFF1B2130),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Text(
                    'Player',
                    style: GoogleFonts.quicksand(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                for (final col in ['Set 1', 'Set 2', 'Set 3', 'Total'])
                  Expanded(
                    child: Text(
                      col,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.quicksand(
                        color: Colors.white70,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          for (int i = 0; i < players.length; i++) ...[
            InkWell(
              onTap: () => _openPlayerDetail(players[i], i),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: Text(
                            players[i]['name'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.quicksand(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            '${players[i]['s1']}',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.quicksand(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            '${players[i]['s2']}',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.quicksand(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            '${players[i]['s3']}',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.quicksand(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            '${players[i]['total']}',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.quicksand(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      players[i]['subtitle'] as String,
                      style: GoogleFonts.quicksand(
                        color: Colors.white38,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Flexible(
                  child: RichText(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      style: GoogleFonts.quicksand(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                      children: const [
                        TextSpan(text: 'From opp. errors: '),
                        TextSpan(
                          text: '27',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: RichText(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    text: TextSpan(
                      style: GoogleFonts.quicksand(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                      children: const [
                        TextSpan(text: 'Total: '),
                        TextSpan(
                          text: '84',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextSpan(text: ' (96 conceded)'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSetResultsCard() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF11151E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            color: const Color(0xFF1B2130),
            child: Row(
              children: [
                Text(
                  'Set',
                  style: GoogleFonts.quicksand(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  'Score · Rallies',
                  style: GoogleFonts.quicksand(
                    color: Colors.white54,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          for (int i = 0; i < _setResults.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: GoogleFonts.quicksand(
                          color: Colors.white54,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                        children: [
                          TextSpan(text: '${_setResults[i]['set']} · '),
                          TextSpan(
                            text: _setResults[i]['winner'] as String,
                            style: TextStyle(
                              color: (_setResults[i]['isTeamA'] as bool)
                                  ? const Color(0xFF46E67A)
                                  : AppColors.amberAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const TextSpan(text: ' won'),
                        ],
                      ),
                    ),
                  ),
                  Text(
                    _setResults[i]['score'] as String,
                    style: GoogleFonts.quicksand(
                      color: Colors.white60,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (i != _setResults.length - 1)
              Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),
          ],
        ],
      ),
    );
  }
}
