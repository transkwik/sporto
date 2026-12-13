import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sporto/core/constants/app_colors.dart';
import '../dummy_volleyball_data.dart';

/// Info tab content for [VolleyballLiveMatchDetailScreen], displaying
/// tournament overview, schedule/format, referee, specs, teams, referee
/// checklist, and volleyball rules.
class VolleyballInfoTab extends StatefulWidget {
  const VolleyballInfoTab({
    super.key,
    required this.item,
  });

  final VolleyballMatchItem item;

  @override
  State<VolleyballInfoTab> createState() => _VolleyballInfoTabState();
}

class _VolleyballInfoTabState extends State<VolleyballInfoTab> {
  bool _showAllTeams = false;

  static const List<Map<String, String>> _teams = [
    {'initials': 'KK', 'name': 'Karimnagar Kings', 'meta': '6 Players'},
    {'initials': 'NN', 'name': 'Nizamabad Ninjas', 'meta': '6 Players'},
    {'initials': 'HH', 'name': 'Hyderabad Hawks', 'meta': '6 Players'},
    {'initials': 'WW', 'name': 'Warangal Wolves', 'meta': '6 Players'},
    {'initials': 'AS', 'name': 'Ace Spikers', 'meta': '6 Players'},
    {'initials': 'NW', 'name': 'Net Warriors', 'meta': '6 Players'},
  ];

  static const List<String> _rules = [
    'Best of 5 sets',
    'Sets to 25',
    'Deciding set to 15',
    'Win by 2',
    'Rally scoring - the rally winner serves',
    '2 Timeouts per team per set',
    'Teams switch sides after each set.',
  ];

  @override
  Widget build(BuildContext context) {
    final m = widget.item;
    final visibleTeams = _showAllTeams ? _teams : _teams.take(3).toList();
    final checklist = [
      'Match-start OTP verified by ${m.refereeName}',
      'Both rosters confirmed present',
      'Toss: ${m.teamB} called Heads, coin landed Tails · ${m.teamA} won',
      '${m.teamA} chose to serve first · Left court',
      'Lineup confirmed · scoring started',
      'Result confirmed & submitted (scoring locked)',
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        _buildHeroCard(m),
        const SizedBox(height: 14),
        _buildScheduleFormatCard(),
        const SizedBox(height: 14),
        _buildRefereeCard(m),
        const SizedBox(height: 14),
        _buildFormatFeeCard(),
        const SizedBox(height: 14),
        _buildSpecsCard(),
        const SizedBox(height: 14),
        _buildTeamsCard(visibleTeams),
        const SizedBox(height: 14),
        _buildRefereeChecklistCard(checklist),
        const SizedBox(height: 14),
        _buildRulesCard(),
      ],
    );
  }

  Widget _buildHeroCard(VolleyballMatchItem m) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF211A2B),
            Color(0xFF181622),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Community Tournament',
            style: GoogleFonts.quicksand(
              color: AppColors.amberAccent,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            m.tournamentTitle,
            style: GoogleFonts.quicksand(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Presented by: ',
                  style: GoogleFonts.quicksand(
                    color: Colors.white54,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                TextSpan(
                  text: 'CoolBreeze Beverages',
                  style: GoogleFonts.quicksand(
                    color: const Color(0xFF59B7FF),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'KPHB Indoor Stadium',
            style: GoogleFonts.quicksand(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: Color(0xFF46E67A),
                size: 16,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'ABC Sports Arena, Madhapur, Hyderabad',
                  style: GoogleFonts.quicksand(
                    color: Colors.white54,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF232018),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.amberAccent.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: Color(0xFF46E67A),
                      size: 13,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '8.4 km',
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.navigation_rounded,
                      color: AppColors.amberAccent,
                      size: 14,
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

  Widget _buildScheduleFormatCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: const Color(0xFF15130E),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.amberAccent.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _scheduleStat('Mon, 13 Oct', 'Date'),
              ),
              Expanded(
                child: _scheduleStat('5:00 PM', 'Start Time'),
              ),
              Expanded(
                child: _scheduleStat('6-A-Side', 'Format'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
          const SizedBox(height: 10),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Tournament Format ',
                  style: GoogleFonts.quicksand(
                    color: Colors.white54,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                TextSpan(
                  text: 'Knockout',
                  style: GoogleFonts.quicksand(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _scheduleStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.quicksand(
            color: AppColors.amberAccent,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.quicksand(
            color: Colors.white54,
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildRefereeCard(VolleyballMatchItem m) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF231626),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFC45AD4).withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFF332138),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: Colors.white70,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Referee',
                style: GoogleFonts.quicksand(
                  color: Colors.white54,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                m.refereeName,
                style: GoogleFonts.quicksand(
                  color: const Color(0xFFD964E8),
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFormatFeeCard() {
    return _SectionCard(
      title: 'Tournament Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Knockout Format',
            style: GoogleFonts.quicksand(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Synthetic Ball · 3 Sets · 25 Points/Set · 15-pt Decider · 20 mins Match · 10 mins Buffer',
            style: GoogleFonts.quicksand(
              color: Colors.white54,
              fontSize: 12,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
          const SizedBox(height: 12),
          _kvRow('Registration Fee', '₹400'),
        ],
      ),
    );
  }

  Widget _buildSpecsCard() {
    return _SectionCard(
      title: 'Tournament Details',
      child: Column(
        children: [
          _kvRow('Ball Type', 'Natural Leather'),
          const SizedBox(height: 10),
          _kvRow('Sets Per Match', '3 Sets'),
          const SizedBox(height: 10),
          _kvRow('Points Per Set', '25 Points'),
          const SizedBox(height: 10),
          _kvRow('Players Per Team', '6 Players'),
          const SizedBox(height: 10),
          _kvRow('Number of Teams', '16 Teams'),
          const SizedBox(height: 14),
          Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
          const SizedBox(height: 14),
          _kvRow('Match Duration (mins)', '30 mins'),
          const SizedBox(height: 10),
          _kvRow('Break Between Matches (mins)', '5 mins'),
          const SizedBox(height: 10),
          _kvRow('Lunch Break', '05:30 - 05:45'),
        ],
      ),
    );
  }

  Widget _buildTeamsCard(List<Map<String, String>> visibleTeams) {
    return _SectionCard(
      title: 'Teams',
      child: Column(
        children: [
          for (int i = 0; i < visibleTeams.length; i++) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF171C28),
                borderRadius: BorderRadius.circular(14),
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
                      color: const Color(0xFF232836),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: GoogleFonts.quicksand(
                        color: Colors.white70,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2B2518),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      visibleTeams[i]['initials']!,
                      style: GoogleFonts.quicksand(
                        color: AppColors.amberAccent,
                        fontSize: 12,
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
                          visibleTeams[i]['name']!,
                          style: GoogleFonts.quicksand(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          visibleTeams[i]['meta']!,
                          style: GoogleFonts.quicksand(
                            color: Colors.white38,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFF59B7FF),
                    size: 20,
                  ),
                ],
              ),
            ),
            if (i != visibleTeams.length - 1) const SizedBox(height: 10),
          ],
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => setState(() => _showAllTeams = !_showAllTeams),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 11),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF161B26),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
              child: Text(
                _showAllTeams ? 'Show Less' : 'View All Teams (16) →',
                style: GoogleFonts.quicksand(
                  color: const Color(0xFF59B7FF),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRefereeChecklistCard(List<String> checklist) {
    return _SectionCard(
      title: 'Referee checklist',
      child: Column(
        children: [
          for (int i = 0; i < checklist.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.check_rounded,
                    color: Color(0xFF46E67A),
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    checklist[i],
                    style: GoogleFonts.quicksand(
                      color: Colors.white70,
                      fontSize: 12.5,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            if (i != checklist.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _buildRulesCard() {
    return _SectionCard(
      title: 'Rules',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < _rules.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '•',
                  style: GoogleFonts.quicksand(
                    color: Colors.white54,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _rules[i],
                    style: GoogleFonts.quicksand(
                      color: Colors.white60,
                      fontSize: 12.5,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            if (i != _rules.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _kvRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.quicksand(
              color: Colors.white54,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.quicksand(
            color: Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF11151E),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.quicksand(
              color: Colors.white54,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Divider(color: Colors.white.withValues(alpha: 0.07), height: 1),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
