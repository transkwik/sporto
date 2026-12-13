import 'package:flutter/material.dart';
import 'package:sporto/core/constants/app_colors.dart';
import 'package:sporto/core/widgets/glass_back_button.dart';
import 'package:sporto/models/team_player_info.dart';
import 'package:sporto/screens/team/widgets/squad_member_status_card.dart';
import 'package:sporto/screens/team/widgets/team_created_success_card.dart';
import 'package:sporto/screens/tournament_volleyball/team_selected_vollyboll.dart/team_selected_vollyboll.dart';

/// Full-page celebration shown right after a new volleyball team is saved:
/// a success card with the squad's membership validity, and a list of every
/// player added along with their invite status.
class VolleyballTeamCreatedScreen extends StatelessWidget {
  const VolleyballTeamCreatedScreen({
    super.key,
    required this.players,
    this.validUntilLabel = '31 Dec 2026',
    this.daysRemaining = 30,
    this.popCount = 2,
    this.openTeamSelectionOnDone = false,
    this.tournament,
  });

  final List<TeamPlayerInfo> players;
  final String validUntilLabel;
  final int daysRemaining;
  final int popCount;
  final bool openTeamSelectionOnDone;
  final Map<String, dynamic>? tournament;

  void _popFlow(BuildContext context) {
    final navigator = Navigator.of(context);
    for (int i = 0; i < popCount; i++) {
      if (navigator.canPop()) {
        navigator.pop();
      }
    }
    if (openTeamSelectionOnDone && tournament != null) {
      navigator.push(
        MaterialPageRoute(
          builder: (_) => VolleyballTeamSelectedScreen(
            tournament: tournament!,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.authBackgroundBottom,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.authBackgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  children: [
                    GlassBackButton(onTap: () => _popFlow(context)),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                  children: [
                    TeamCreatedSuccessCard(
                      validUntilLabel: validUntilLabel,
                      daysRemaining: daysRemaining,
                    ),
                    const SizedBox(height: 26),
                    const Text(
                      'Your Squads',
                      style: TextStyle(
                        color: AppColors.mintGreen,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SquadMemberStatusCard(players: players),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: GestureDetector(
                  onTap: () => _popFlow(context),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    width: double.infinity,
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: AppColors.bannerGradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF7A1E).withValues(alpha: 0.4),
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Text(
                      'Done',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
