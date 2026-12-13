import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sporto/core/constants/app_colors.dart';
import 'package:sporto/core/widgets/glass_back_button.dart';
import 'package:sporto/models/team_player_info.dart';
import 'package:sporto/screens/onboarding/widgets/profile_text_field.dart';
import 'package:sporto/screens/team/widgets/registration_stepper.dart';
import 'create_team_volleyball_screen.dart';

/// Step 2 of volleyball tournament registration: name the team, then continue
/// into [VolleyballCreateTeamScreen] to add squad players.
class VolleyballRegisterNewTeamScreen extends StatefulWidget {
  const VolleyballRegisterNewTeamScreen({
    super.key,
    this.tournament,
    this.maxPlayers = 5,
    this.openTeamSelectionOnDone = false,
    this.onTeamCreated,
  });

  final Map<String, dynamic>? tournament;
  final int maxPlayers;
  final bool openTeamSelectionOnDone;
  final void Function(String teamName, List<TeamPlayerInfo> players)?
      onTeamCreated;

  @override
  State<VolleyballRegisterNewTeamScreen> createState() =>
      _VolleyballRegisterNewTeamScreenState();
}

class _VolleyballRegisterNewTeamScreenState
    extends State<VolleyballRegisterNewTeamScreen> {
  final TextEditingController _teamNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _teamNameController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _teamNameController.dispose();
    super.dispose();
  }

  void _continueToCreateTeam() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VolleyballCreateTeamScreen(
          initialTeamName: _teamNameController.text.trim(),
          maxPlayers: widget.maxPlayers,
          tournament: widget.tournament,
          openTeamSelectionOnDone: widget.openTeamSelectionOnDone,
          onTeamCreated: widget.onTeamCreated,
        ),
      ),
    );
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
                    GlassBackButton(onTap: () => Navigator.of(context).pop()),
                    const SizedBox(width: 14),
                    Text(
                      'Register Tournament',
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 22, 20, 0),
                child: RegistrationStepper(currentStep: 2),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
                  children: [
                    Text(
                      'Create Your Team',
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 22),
                    ProfileTextField(
                      label: 'Team Name',
                      hint: 'Enter your team name',
                      controller: _teamNameController,
                    ),
                    const SizedBox(height: 28),
                    GestureDetector(
                      onTap: _continueToCreateTeam,
                      child: Container(
                        height: 54,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: AppColors.bannerGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF7A1E).withValues(alpha: 0.45),
                              blurRadius: 22,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Create Team',
                              style: GoogleFonts.quicksand(
                                color: Colors.white,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
