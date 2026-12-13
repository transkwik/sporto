import 'package:flutter/material.dart';
import 'package:sporto/core/constants/app_colors.dart';
import 'package:sporto/core/globalefunction/global_functions.dart';
import 'package:sporto/core/widgets/glass_back_button.dart';
import '../dummy_volleyball_data.dart';
import '../tournament_overview_volleyball/vb_overview_common.dart';
import 'create_volleyball_tournament_model.dart';
import 'vb_create_tournament_steps_1_3.dart';
import 'vb_create_tournament_steps_4_6.dart';

/// 6-step Create Volleyball Tournament wizard opened from the `+` button in
/// [VolleyballTournamentHub].
class VolleyballCreateTournamentScreen extends StatefulWidget {
  const VolleyballCreateTournamentScreen({super.key});

  @override
  State<VolleyballCreateTournamentScreen> createState() =>
      _VolleyballCreateTournamentScreenState();
}

class _VolleyballCreateTournamentScreenState
    extends State<VolleyballCreateTournamentScreen> {
  static const int _totalSteps = 6;

  final VbCreateTournamentDraft _draft = VbCreateTournamentDraft();
  int _step = 0;

  void _goBack() {
    if (_step > 0) {
      setState(() => _step--);
    } else {
      Navigator.of(context).pop();
    }
  }

  void _nextStep() {
    if (_step < _totalSteps - 1) {
      setState(() => _step++);
    }
  }

  void _submitTournament() {
    final created = _draft.toTournamentItem();
    VolleyballTournamentStore.addTournament(created);
    MCP.showMessage(
      context,
      '${created.title} submitted for approval!',
      backgroundColor: Colors.green.shade600,
      icon: Icons.check_circle_rounded,
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VbColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Row(
                children: [
                  GlassBackButton(onTap: _goBack),
                  const SizedBox(width: 14),
                  Text(
                    'Create Tournament',
                    style: vbText(18, weight: FontWeight.w700),
                  ),
                ],
              ),
            ),

            // 6-segment amber progress bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: List.generate(_totalSteps, (index) {
                  final active = index <= _step;
                  return Expanded(
                    child: Container(
                      height: 3.5,
                      margin: EdgeInsets.only(
                        right: index == _totalSteps - 1 ? 0 : 8,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.amberAccent
                            : const Color(0xFF232836),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  );
                }),
              ),
            ),

            // Step content
            Expanded(
              child: switch (_step) {
                0 => VbCreateStep1Type(
                    onSelectType: (type) {
                      setState(() {
                        _draft.tournamentType = type;
                        _step = 1;
                      });
                    },
                  ),
                1 => VbCreateStep2Format(
                    draft: _draft,
                    onChanged: () => setState(() {}),
                    onContinue: _nextStep,
                  ),
                2 => VbCreateStep3Details(
                    draft: _draft,
                    onChanged: () => setState(() {}),
                    onContinue: _nextStep,
                  ),
                3 => VbCreateStep4Venues(
                    draft: _draft,
                    onChanged: () => setState(() {}),
                    onContinue: _nextStep,
                  ),
                4 => VbCreateStep5Budget(
                    draft: _draft,
                    onChanged: () => setState(() {}),
                    onContinue: _nextStep,
                  ),
                _ => VbCreateStep6Review(
                    draft: _draft,
                    onEditStep: (target) => setState(() => _step = target),
                    onToggleConfirm: () =>
                        setState(() => _draft.confirmed = !_draft.confirmed),
                    onBack: _goBack,
                    onSubmit: _submitTournament,
                  ),
              },
            ),
          ],
        ),
      ),
    );
  }
}
