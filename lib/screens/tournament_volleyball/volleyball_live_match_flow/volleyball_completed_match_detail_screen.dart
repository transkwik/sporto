import 'package:flutter/material.dart';
import 'package:sporto/core/constants/app_colors.dart';
import 'package:sporto/core/widgets/glass_back_button.dart';
import '../dummy_volleyball_data.dart';
import '../live_match_volleyball/volleyball_scorecard_tab.dart';
import '../live_match_volleyball/volleyball_states_tab.dart';
import '../tournament_overview_volleyball/vb_overview_common.dart';
import '../tournament_overview_volleyball/volleyball_tournament_prizes_screen.dart';
import 'volleyball_commentary_tab.dart';
import 'volleyball_graph_tab.dart';
import 'volleyball_match_player_detail_screen.dart';

/// Completed Volleyball Match Details screen with 5 tabs:
/// Info, Scorecard, States, Graph, and Commentary.
class VolleyballCompletedMatchDetailScreen extends StatefulWidget {
  const VolleyballCompletedMatchDetailScreen({
    super.key,
    required this.item,
    this.initialTab = 0,
  });

  final VolleyballMatchItem item;

  /// 0 = Info, 1 = Scorecard, 2 = States, 3 = Graph, 4 = Commentary
  final int initialTab;

  @override
  State<VolleyballCompletedMatchDetailScreen> createState() =>
      _VolleyballCompletedMatchDetailScreenState();
}

class _VolleyballCompletedMatchDetailScreenState
    extends State<VolleyballCompletedMatchDetailScreen> {
  static const List<String> _tabs = [
    'Info',
    'Scorecard',
    'States',
    'Graph',
    'Commentary',
  ];

  late int _selectedTab = widget.initialTab.clamp(0, _tabs.length - 1);
  int _selectedRosterTeam = 0;

  late final List<VolleyballMatchPlayerData> _team1Roster = [
    VolleyballMatchPlayerData(
      fullName: 'Shravan Prajapati',
      shortName: 'Shravan P. (C)',
      playerId: '#P-0101',
      teamName: widget.item.teamA,
      role: 'Captain · Outside Hitter',
    ),
    VolleyballMatchPlayerData(
      fullName: 'Rohit Sharma',
      shortName: 'Rohit S.',
      playerId: '#P-0102',
      teamName: widget.item.teamA,
      role: 'Setter',
      mvpPts: 172,
      points: '5',
      mvpTotal: '64.0',
    ),
    VolleyballMatchPlayerData(
      fullName: 'Kiran Babu',
      shortName: 'Kiran B.',
      playerId: '#P-0103',
      teamName: widget.item.teamA,
      role: 'Middle Blocker',
      mvpPts: 158,
      points: '10',
      mvpTotal: '58.0',
    ),
    VolleyballMatchPlayerData(
      fullName: 'Suresh M.',
      shortName: 'Suresh M.',
      playerId: '#P-0104',
      teamName: widget.item.teamA,
      role: 'Opposite Hitter',
      mvpPts: 141,
      points: '6',
      mvpTotal: '52.0',
    ),
    VolleyballMatchPlayerData(
      fullName: 'Vamsi T.',
      shortName: 'Vamsi T.',
      playerId: '#P-0105',
      teamName: widget.item.teamA,
      role: 'Libero',
      mvpPts: 134,
      points: '7',
      mvpTotal: '49.0',
    ),
    VolleyballMatchPlayerData(
      fullName: 'Naveen R.',
      shortName: 'Naveen R.',
      playerId: '#P-0106',
      teamName: widget.item.teamA,
      role: 'Outside Hitter',
      mvpPts: 120,
      points: '7',
      mvpTotal: '41.0',
    ),
  ];

  late final List<VolleyballMatchPlayerData> _team2Roster = [
    VolleyballMatchPlayerData(
      fullName: 'Arjun Kumar',
      shortName: 'Arjun K. (C)',
      playerId: '#P-0201',
      teamName: widget.item.teamB,
      role: 'Captain · Outside Hitter',
      mvpPts: 186,
      points: '12',
      mvpTotal: '68.0',
    ),
    VolleyballMatchPlayerData(
      fullName: 'Lavanya D.',
      shortName: 'Lavanya D.',
      playerId: '#P-0202',
      teamName: widget.item.teamB,
      role: 'Setter',
      mvpPts: 162,
      points: '12',
      mvpTotal: '60.0',
    ),
    VolleyballMatchPlayerData(
      fullName: 'Nikhil Rao',
      shortName: 'Nikhil R.',
      playerId: '#P-0203',
      teamName: widget.item.teamB,
      role: 'Middle Blocker',
      mvpPts: 150,
      points: '9',
      mvpTotal: '54.0',
    ),
    VolleyballMatchPlayerData(
      fullName: 'Venkat Reddy',
      shortName: 'Venkat R.',
      playerId: '#P-0204',
      teamName: widget.item.teamB,
      role: 'Opposite Hitter',
      mvpPts: 132,
      points: '8',
      mvpTotal: '46.0',
    ),
    VolleyballMatchPlayerData(
      fullName: 'Anjali T.',
      shortName: 'Anjali T.',
      playerId: '#P-0205',
      teamName: widget.item.teamB,
      role: 'Libero',
      mvpPts: 124,
      points: '7',
      mvpTotal: '43.0',
    ),
    VolleyballMatchPlayerData(
      fullName: 'Robin Reddy',
      shortName: 'Robin R.',
      playerId: '#P-0206',
      teamName: widget.item.teamB,
      role: 'Outside Hitter',
      mvpPts: 108,
      points: '5',
      mvpTotal: '36.0',
    ),
  ];

  void _openPlayerDetail(VolleyballMatchPlayerData player) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VolleyballMatchPlayerDetailScreen(
          player: player,
          match: widget.item,
        ),
      ),
    );
  }

  void _openPrizes() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VolleyballTournamentPrizesScreen(
          tournamentName: widget.item.tournamentTitle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VbColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: NestedScrollView(
                headerSliverBuilder: (context, _) => [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                      child: Column(
                        children: [
                          _buildStatusStrip(),
                          const SizedBox(height: 12),
                          if (_selectedTab == 0) ...[
                            _buildTournamentBanner(),
                            const SizedBox(height: 12),
                            _buildCompletedScoreboardCard(isInfoTab: true),
                            const SizedBox(height: 12),
                            _buildInfoActionButtons(),
                          ] else
                            _buildCompletedScoreboardCard(isInfoTab: false),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(child: _buildTabBar()),
                ],
                body: _buildTabBody(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBody() {
    switch (_selectedTab) {
      case 0:
        return _buildInfoBody();
      case 1:
        return VolleyballScorecardTab(
          item: widget.item,
          scoreboardCard: const SizedBox.shrink(),
        );
      case 2:
        return VolleyballStatesTab(
          item: widget.item,
          scoreboardCard: const SizedBox.shrink(),
        );
      case 3:
        return VolleyballGraphTab(
          item: widget.item,
          scoreboardCard: const SizedBox.shrink(),
        );
      case 4:
        return VolleyballCommentaryTab(item: widget.item);
      default:
        return _buildInfoBody();
    }
  }

  // ---------------------------------------------------------------------------
  // HEADER & TOP COMPLETED SUMMARY
  // ---------------------------------------------------------------------------

  Widget _buildHeader() {
    final m = widget.item;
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
                  'Match Details',
                  style: vbText(17, weight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                RichText(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '${m.matchCode} · ',
                        style: vbText(11.5, color: Colors.white54),
                      ),
                      TextSpan(
                        text: m.roundLabel,
                        style: vbText(
                          11.5,
                          color: VbColors.green,
                          weight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text: ' · ${m.tournamentTitle}',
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

  Widget _buildStatusStrip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B1320), Color(0xFF14131D)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          Text(
            'Volleyball',
            style: vbText(12.5, color: VbColors.green, weight: FontWeight.w700),
          ),
          Text(
            ' · ${widget.item.matchCode}',
            style: vbText(12, color: Colors.white54),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: VbColors.blue.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: VbColors.blue.withValues(alpha: 0.3)),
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
    );
  }

  Widget _buildTournamentBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF211728), Color(0xFF151621)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Community Tournament',
                  style: vbText(
                    11.5,
                    color: AppColors.amberAccent,
                    weight: FontWeight.w700,
                  ),
                ),
                TextSpan(
                  text: '  ·  LOCAL QUALIFIER',
                  style: vbText(11, color: Colors.white54),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Text(
            widget.item.tournamentTitle.toUpperCase(),
            style: vbText(16.5, weight: FontWeight.w800),
          ),
          const SizedBox(height: 3),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Presented by: ',
                  style: vbText(11.5, color: Colors.white54),
                ),
                TextSpan(
                  text: 'CoolBreeze Beverages',
                  style: vbText(
                    11.5,
                    color: VbColors.blue,
                    weight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedScoreboardCard({required bool isInfoTab}) {
    final m = widget.item;
    final winnerName = m.setsWonA >= m.setsWonB ? m.teamA : m.teamB;
    final setsA = m.setsWonA > 0 ? m.setsWonA : 3;
    final setsB = m.setsWonB > 0 ? m.setsWonB : 1;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2C1E23), Color(0xFF1A1614)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.amberAccent.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.teamA,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: vbText(13.5, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '$setsA',
                              style: vbText(
                                20,
                                color: VbColors.green,
                                weight: FontWeight.w800,
                              ),
                            ),
                            TextSpan(
                              text: ' · 20.0',
                              style: vbText(12, color: Colors.white38),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    'Vs',
                    style: vbText(12, color: Colors.white54),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        m.teamB,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: vbText(13.5, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '$setsB',
                              style: vbText(
                                20,
                                color: Colors.white70,
                                weight: FontWeight.w800,
                              ),
                            ),
                            TextSpan(
                              text: ' · 20.0',
                              style: vbText(12, color: Colors.white38),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Inner winner banner
          Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF332113), Color(0xFF231810)],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.amberAccent.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.amberAccent.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    color: AppColors.amberAccent,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Winner',
                        style: vbText(
                          10.5,
                          color: AppColors.amberAccent,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 1),
                      RichText(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: winnerName,
                              style: vbText(13, weight: FontWeight.w800),
                            ),
                            if (isInfoTab)
                              TextSpan(
                                text: ' won',
                                style: vbText(12, color: Colors.white60),
                              ),
                          ],
                        ),
                      ),
                      if (isInfoTab) ...[
                        const SizedBox(height: 2),
                        Text(
                          '$setsA-$setsB (25-14, 18-25, 25-18, 25-13)',
                          style: vbText(11, color: Colors.white54),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (!isInfoTab)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'Mon, 6 Jul · Kompally Turf Arena',
                style: vbText(11, color: Colors.white54),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoActionButtons() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: _openPrizes,
            child: Container(
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF211424),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: VbColors.magenta.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.emoji_events_rounded,
                    color: AppColors.amberAccent,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Winner Prized',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: vbText(
                        12.5,
                        color: VbColors.magenta,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _selectedTab = 1),
            child: Container(
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF7CF587),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.leaderboard_rounded,
                    color: Color(0xFF0A140C),
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'View Full Scoreboard',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: vbText(
                        12.5,
                        color: const Color(0xFF0A140C),
                        weight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Column(
      children: [
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _tabs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 22),
            itemBuilder: (context, index) {
              final selected = _selectedTab == index;
              return GestureDetector(
                onTap: () => setState(() => _selectedTab = index),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      _tabs[index],
                      style: vbText(
                        13.5,
                        color: selected ? Colors.white : Colors.white54,
                        weight: selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      height: 2.5,
                      width: selected ? 44 : 0,
                      decoration: BoxDecoration(
                        color: AppColors.amberAccent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const Divider(color: Color(0xFF1E232D), height: 1),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // INFO TAB BODY (Screenshot 4)
  // ---------------------------------------------------------------------------

  Widget _buildInfoBody() {
    final activeRoster =
        _selectedRosterTeam == 0 ? _team1Roster : _team2Roster;
    final activeTeamName =
        _selectedRosterTeam == 0 ? widget.item.teamA : widget.item.teamB;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        _buildTournamentDetailsCard(),
        const SizedBox(height: 14),
        _buildRefereeCard(),
        const SizedBox(height: 14),
        _buildTeamRosterCard(activeTeamName, activeRoster),
        const SizedBox(height: 14),
        _buildSponsoredByCard(),
      ],
    );
  }

  Widget _buildTournamentDetailsCard() {
    final divider = Divider(
      color: Colors.white.withValues(alpha: 0.06),
      height: 18,
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: vbCardDecoration(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tournament Details',
            style: vbText(13, color: Colors.white60, weight: FontWeight.w600),
          ),
          divider,
          const _KvRow(label: 'Ball Type', value: 'Natural Leather'),
          const _KvRow(label: 'Sets Per Match', value: '3 Sets'),
          const _KvRow(label: 'Points Per Set', value: '25 Points'),
          const _KvRow(label: 'Players Per Team', value: '6 Players'),
          const _KvRow(label: 'Number of Teams', value: '16 Teams'),
          divider,
          const _KvRow(label: 'Match Duration (mins)', value: '30 mins'),
          const _KvRow(
            label: 'Break Between Matches (mins)',
            value: '5 mins',
          ),
          const _KvRow(label: 'Lunch Break', value: '05:30 - 05:45'),
          divider,
          const _KvRow(label: 'Registration Fee', value: '₹400'),
        ],
      ),
    );
  }

  Widget _buildRefereeCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF251727), Color(0xFF1B1420)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Referee',
                  style: vbText(11.5, color: Colors.white60),
                ),
                TextSpan(
                  text: '  ·  REF-61307662',
                  style: vbText(11, color: Colors.white38),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const VbLogoBox(initials: 'SR', size: 42, radius: 10),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Suresh Reddy',
                      style: vbText(
                        14.5,
                        color: VbColors.magenta,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Volleyball',
                      style: vbText(
                        11.5,
                        color: VbColors.green,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTeamRosterCard(
    String teamName,
    List<VolleyballMatchPlayerData> roster,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      decoration: vbCardDecoration(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _RosterTab(
                label: 'Teams 1',
                selected: _selectedRosterTeam == 0,
                onTap: () => setState(() => _selectedRosterTeam = 0),
              ),
              const SizedBox(width: 18),
              _RosterTab(
                label: 'Teams 2',
                selected: _selectedRosterTeam == 1,
                onTap: () => setState(() => _selectedRosterTeam = 1),
              ),
            ],
          ),
          Divider(color: Colors.white.withValues(alpha: 0.08), height: 18),
          Text(
            teamName,
            style: vbText(
              14.5,
              color: VbColors.magenta,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < roster.length; i++)
            GestureDetector(
              onTap: () => _openPlayerDetail(roster[i]),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF171C27),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${i + 1}',
                        style: vbText(11.5, color: Colors.white70),
                      ),
                    ),
                    const SizedBox(width: 10),
                    VbLogoBox(
                      initials: vbInitials(roster[i].fullName),
                      size: 34,
                      radius: 8,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        roster[i].shortName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: vbText(13.5, weight: FontWeight.w700),
                      ),
                    ),
                    Text('· · ·', style: vbText(12, color: Colors.white38)),
                    const SizedBox(width: 8),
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
      ),
    );
  }

  Widget _buildSponsoredByCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: vbCardDecoration(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sponsored by:',
            style: vbText(13, color: Colors.white60, weight: FontWeight.w600),
          ),
          Divider(color: Colors.white.withValues(alpha: 0.06), height: 18),
          Text('Presented by', style: vbText(11, color: Colors.white54)),
          const SizedBox(height: 2),
          Text(
            'CoolBreeze Beverages',
            style: vbText(13.5, weight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Text('Co-Sponsored by', style: vbText(11, color: Colors.white54)),
          const SizedBox(height: 2),
          Text(
            'Apex Indoor Sports',
            style: vbText(13.5, weight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _RosterTab extends StatelessWidget {
  const _RosterTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: vbText(
              13,
              color: selected ? VbColors.blue : Colors.white54,
              weight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 2,
            width: selected ? 44 : 0,
            color: VbColors.blue,
          ),
        ],
      ),
    );
  }
}

class _KvRow extends StatelessWidget {
  const _KvRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: vbText(12.5, color: Colors.white60)),
          ),
          const SizedBox(width: 8),
          Text(value, style: vbText(12.5, weight: FontWeight.w700)),
        ],
      ),
    );
  }
}
