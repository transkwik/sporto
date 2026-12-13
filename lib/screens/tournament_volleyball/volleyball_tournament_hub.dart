import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sporto/core/constants/app_colors.dart';
import 'package:sporto/screens/tournament_volleyball/vellyboll_tour_detials_scree.dart' show VolleyballTournamentDetailsScreen;

import 'create_tournament_volleyball/volleyball_create_tournament_screen.dart';
import 'dummy_volleyball_data.dart';
import 'live_match_volleyball/volleyball_live_card.dart';
import 'live_match_volleyball/volleyball_live_match_detail_screen.dart';
import 'tournament_overview_volleyball/volleyball_tournament_overview_screen.dart';
import 'upcoming_match_volleyball/volleyball_upcoming_card.dart';
import 'upcoming_match_volleyball/volleyball_upcoming_match_detail_screen.dart';
import 'upcoming_match_volleyball/volleyball_upcoming_select_squad_screen.dart';
import 'widgets/volleyball_hub_tabs.dart';
import 'widgets/volleyball_tournament_card.dart';

/// Volleyball-only tournament hub. Own tabs and dummy lists.
/// Does not reuse cricket / All tournament widgets.
class VolleyballTournamentHub extends StatefulWidget {
  const VolleyballTournamentHub({super.key});

  @override
  State<VolleyballTournamentHub> createState() =>
      _VolleyballTournamentHubState();
}

class _VolleyballTournamentHubState extends State<VolleyballTournamentHub> {
  int _tabIndex = 0;

  Future<void> _openCreateTournament() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const VolleyballCreateTournamentScreen(),
      ),
    );
    if (created == true && mounted) {
      setState(() => _tabIndex = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final upcoming = dummyVolleyballUpcomingMatches;

    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: VolleyballHubTabs(
                index: _tabIndex,
                upcomingCount: upcoming.length,
                onChanged: (index) => setState(() => _tabIndex = index),
              ),
            ),
            Expanded(child: _buildTabBody()),
          ],
        ),
        Positioned(
          right: 18,
          bottom: 18,
          child: GestureDetector(
            onTap: _openCreateTournament,
            child: Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: AppColors.bannerGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF7A1E).withValues(alpha: 0.45),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabBody() {
    if (_tabIndex == 1) {
      return _VolleyballList(
        emptyLabel: 'No live volleyball matches',
        children: [
          for (final item in dummyVolleyballLiveMatches)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: VolleyballLiveCard(
                item: item,
                onCardTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          VolleyballTournamentOverviewScreen(item: item),
                    ),
                  );
                },
                onOpenLiveMatch: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          VolleyballLiveMatchDetailScreen(item: item),
                    ),
                  );
                },
              ),
            ),
        ],
      );
    }

    if (_tabIndex == 2) {
      return _VolleyballList(
        emptyLabel: 'No upcoming volleyball matches',
        children: [
          for (final item in dummyVolleyballUpcomingMatches)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: VolleyballUpcomingCard(
                item: item,
                onViewDetails: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          VolleyballUpcomingMatchDetailScreen(item: item),
                    ),
                  );
                },
                onStartMatch: () async {
                  final navigator = Navigator.of(context);
                  final submitted = await navigator.push<bool>(
                    MaterialPageRoute(
                      builder: (_) =>
                          VolleyballUpcomingSelectSquadScreen(item: item),
                    ),
                  );
                  if (submitted == true && mounted) {
                    navigator.push(
                      MaterialPageRoute(
                        builder: (_) => VolleyballUpcomingMatchDetailScreen(
                          item: item,
                          initialShowOtp: true,
                        ),
                      ),
                    );
                  }
                },
              ),
            ),
        ],
      );
    }

    return _VolleyballList(
      emptyLabel: 'No volleyball tournaments',
      header: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          'Browse Tournaments',
          style: GoogleFonts.quicksand(
            color: Colors.white70,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      children: [
        for (final item in VolleyballTournamentStore.tournaments)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: VolleyballTournamentCard(item: item, onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      VolleyballTournamentDetailsScreen(item: item),
                ),
              );
            }),
          ),
      ],
    );
  }
}

class _VolleyballList extends StatelessWidget {
  const _VolleyballList({
    required this.children,
    required this.emptyLabel,
    this.header,
  });

  final List<Widget> children;
  final String emptyLabel;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.25),
          Center(
            child: Text(
              emptyLabel,
              style: GoogleFonts.quicksand(color: Colors.white54),
            ),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        if (header != null) header!,
        ...children,
      ],
    );
  }
}
