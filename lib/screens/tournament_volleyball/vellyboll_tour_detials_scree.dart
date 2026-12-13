
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sporto/screens/tournament_volleyball/create_new_team_vollyboll/register_tournament_vollyboll.dart';
import 'package:sporto/screens/tournament_volleyball/dummy_volleyball_data.dart';
import 'package:sporto/screens/tournament_volleyball/team_selected_vollyboll.dart/team_selected_vollyboll.dart';

class VolleyballTournamentDetailsScreen extends StatefulWidget {
  const VolleyballTournamentDetailsScreen({
    super.key,
    this.item,
  });

  final VolleyballTournamentItem? item;

  @override
  State<VolleyballTournamentDetailsScreen> createState() =>
      _VolleyballTournamentDetailsScreenState();
}

class _VolleyballTournamentDetailsScreenState
    extends State<VolleyballTournamentDetailsScreen> {
  bool _showAllPrizes = false;

  late final Map<String, dynamic> tournament = {
    'sport': 'Volleyball',
    'tournament_id': widget.item?.id.toUpperCase() ?? 'SVB-00101',
    'name': widget.item?.title ?? 'Beachside Volleyball Rally',
    'location': widget.item != null
        ? '${widget.item!.city} Sports Arena, ${widget.item!.city}'
        : 'ABC Sports Arena, Madhapur, Hyderabad',
    'registration_end': widget.item?.registrationEndsLabel ?? '1 Oct 2026',
    'match_prize': widget.item?.prizeLabel ?? '₹50,000',
    'registration_fee': '₹999',
    'team_format': '5-a-side',
    'sets': '3 sets',
    'start_date': widget.item?.startLabel ?? '9 Oct',
    'start_time': '4:00 PM',
    'team_size': '5 players',
    'max_players': '${widget.item?.maxTeams ?? 32}',
    'distance': widget.item?.distanceKm ?? '8.4 km',
    'mvp_1': '₹5,000',
    'mvp_2': '₹5,000',
    'prizes': [
      {'rank': 1, 'name': 'Winner', 'amount': widget.item?.prizeLabel ?? '₹50,000'},
      {'rank': 2, 'name': 'Runner-up', 'amount': '₹20,000'},
      {'rank': 3, 'name': '3rd Place', 'amount': '₹10,000'},
      {'rank': 4, 'name': '4th Place', 'amount': '₹5,000'},
      {'rank': 5, 'name': '5th Place', 'amount': '₹2,500'},
    ],
    'format_rules': [
      '5 players per team, best of 3 sets (25 points each)',
      'Single elimination:\nRound 1 → Quarter Final → Semi Final → Final',
      'Deciding set: 15 points with a 2-point lead to win',
    ],
  };

  // COLORS
  static const Color bg = Color(0xFF090D11);
  static const Color card = Color(0xFF1C2027);
  static const Color muted = Color(0xFF929398);
  static const Color amber = Color(0xFFFFB928);
  static const Color green = Color(0xFF62E987);
  static const Color orange = Color(0xFFFF8200);

  Color getPrizeColor(int rank) {
    switch (rank) {
      case 1:
        return const Color(0xFFFFC52D);
      case 2:
        return const Color(0xFF68F18B);
      case 3:
        return const Color(0xFFFF784A);
      default:
        return const Color(0xFF64748B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prizes = tournament['prizes'] as List;
    final visiblePrizes =
        _showAllPrizes ? prizes : prizes.take(3).toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: bg,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: bg,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  children: [
                    _buildHeroCard(),
                    const SizedBox(height: 18),
                    _buildDateTimeCards(),
                    const SizedBox(height: 18),
                    _buildTeamInfo(),
                    const SizedBox(height: 18),
                    _buildBookingLocation(),
                    const SizedBox(height: 26),
                    _buildPrizeHeader(),
                    const SizedBox(height: 12),
                    _buildAwardCards(),
                    const SizedBox(height: 12),
                    _buildPrizeList(visiblePrizes),
                    if (prizes.length > 3) ...[
                      const SizedBox(height: 8),
                      _buildViewAllButton(),
                    ],
                    const SizedBox(height: 26),
                    _buildFormatSection(),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              _buildRegisterButton(),
            ],
          ),
        ),
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF202428),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 19,
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tournaments Details',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  tournament['tournament_id'],
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // HERO CARD
  Widget _buildHeroCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF59342F),
            Color(0xFF102B20),
            Color(0xFF30391A),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.10),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                tournament['sport'],
                style: const TextStyle(
                  color: amber,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Flexible(
                child: RichText(
                  textAlign: TextAlign.right,
                  text: TextSpan(
                    children: [
                      const TextSpan(
                        text: 'Reg. Ends: ',
                        style: TextStyle(
                          color: muted,
                          fontSize: 12,
                        ),
                      ),
                      TextSpan(
                        text: tournament['registration_end'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 19),
          Text(
            tournament['name'],
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: muted,
                size: 17,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  tournament['location'],
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.08)),
          const SizedBox(height: 9),
          Center(
            child: Text(
              '${tournament['team_format']}  ·  ${tournament['sets']}',
              style: const TextStyle(
                color: muted,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 9),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.08)),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    const Text(
                      'Match Prize',
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🏆', style: TextStyle(fontSize: 17)),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            tournament['match_prize'],
                            style: const TextStyle(
                              color: orange,
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 42,
                color: Colors.white.withValues(alpha: 0.15),
              ),
              Expanded(
                child: Column(
                  children: [
                    const Text(
                      'Reg. Fee',
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        tournament['registration_fee'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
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

  // DATE TIME CARDS
  Widget _buildDateTimeCards() {
    return Row(
      children: [
        Expanded(
          child: _dateCard(
            value: tournament['start_date'],
            label: 'Start Date',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _dateCard(
            value: tournament['start_time'],
            label: 'Start Time',
          ),
        ),
      ],
    );
  }

  Widget _dateCard({
    required String value,
    required String label,
  }) {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF24231C),
            Color(0xFF211F18),
          ],
        ),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: const Color(0xFF393329)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(
              color: muted,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // TEAM INFO
  Widget _buildTeamInfo() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF152D22),
            Color(0xFF0D2018),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.07),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _infoText('Team Size: ', tournament['team_size']),
          ),
          const SizedBox(width: 5),
          _infoText('Max Players: ', tournament['max_players']),
        ],
      ),
    );
  }

  Widget _infoText(String label, String value) {
    return RichText(
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        children: [
          TextSpan(
            text: label,
            style: const TextStyle(
              color: muted,
              fontSize: 12.5,
            ),
          ),
          TextSpan(
            text: value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // BOOKING LOCATION
  Widget _buildBookingLocation() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1916),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: const Color(0xFF124533),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Booking Location',
                      style: TextStyle(color: muted, fontSize: 13),
                    ),
                    const SizedBox(width: 7),
                    const Text('·', style: TextStyle(color: muted)),
                    const SizedBox(width: 7),
                    Text(
                      tournament['distance'],
                      style: const TextStyle(color: muted, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: Color(0xFF13B77D),
                      size: 19,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        tournament['location'],
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: const Color(0xFF202418),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.navigation_rounded,
              color: amber,
              size: 23,
            ),
          ),
        ],
      ),
    );
  }

  // PRIZE HEADER
  Widget _buildPrizeHeader() {
    return const Row(
      children: [
        Text('🏆', style: TextStyle(fontSize: 17)),
        SizedBox(width: 8),
        Text(
          'Tournament Prizes',
          style: TextStyle(
            color: amber,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  // MVP AWARDS
  Widget _buildAwardCards() {
    return Row(
      children: [
        Expanded(
          child: _awardCard('MVP 1', tournament['mvp_1']),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _awardCard('MVP 2', tournament['mvp_2']),
        ),
      ],
    );
  }

  Widget _awardCard(String title, String amount) {
    return Container(
      height: 88,
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(21),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: muted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            amount,
            style: const TextStyle(
              color: amber,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // PRIZE LIST
  Widget _buildPrizeList(List prizes) {
    return Container(
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (int i = 0; i < prizes.length; i++) ...[
            _prizeRow(prizes[i]),
            if (i != prizes.length - 1)
              Container(height: 1, color: bg),
          ],
        ],
      ),
    );
  }

  Widget _prizeRow(Map<String, dynamic> prize) {
    final rank = prize['rank'] as int;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 10,
      ),
      child: Row(
        children: [
          Container(
            height: 38,
            width: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: getPrizeColor(rank),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$rank',
              style: const TextStyle(
                color: Color(0xFF161616),
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              prize['name'],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            prize['amount'],
            style: const TextStyle(
              color: amber,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // VIEW ALL PRIZES
  Widget _buildViewAllButton() {
    return Center(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _showAllPrizes = !_showAllPrizes;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _showAllPrizes ? 'View Less' : 'View All Prizes',
                style: const TextStyle(
                  color: muted,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                _showAllPrizes
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                color: muted,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // FORMAT SECTION
  Widget _buildFormatSection() {
    final rules = tournament['format_rules'] as List;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Format',
          style: TextStyle(
            color: green,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 15),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(23),
            border: Border.all(
              color: const Color(0xFF1D3D31),
              width: 1.2,
            ),
          ),
          child: Column(
            children: [
              for (int i = 0; i < rules.length; i++) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 5),
                      child: Icon(
                        Icons.circle_outlined,
                        color: green,
                        size: 11,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        rules[i].toString(),
                        style: const TextStyle(
                          color: muted,
                          fontSize: 13,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
                if (i != rules.length - 1)
                  const SizedBox(height: 16),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // REGISTER BUTTON
  Widget _buildRegisterButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(38, 8, 38, 12),
      child: GestureDetector(
        onTap: () {
          if (VolleyballTeamStore.teams.isEmpty) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => VolleyballRegisterNewTeamScreen(
                  tournament: tournament,
                  maxPlayers:
                      requiredPlayersForTournamentvollybolla(tournament),
                  openTeamSelectionOnDone: true,
                ),
              ),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    VolleyballTeamSelectedScreen(tournament: tournament),
              ),
            );
          }
        },
        child: Container(
          height: 55,
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFFFF8000),
                Color(0xFFDDA51D),
              ],
            ),
            borderRadius: BorderRadius.circular(23),
            boxShadow: [
              BoxShadow(
                color: orange.withValues(alpha: 0.20),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Text(
            'Register Tournament',
            style: TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
