import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';
import '../home/providers/home_provider.dart';
import '../playground/marketplace.dart';
import '../playground/widgets/playground_team_card.dart';
import '../auth/providers/auth_provider.dart';
import 'invite_player_screen.dart';
import 'widgets/team_detail_hero_card.dart';

class TeamDetailScreen extends StatefulWidget {
  const TeamDetailScreen({super.key, required this.team});
  final RowData team;
  @override
  State<TeamDetailScreen> createState() => _TeamDetailScreenState();
}

class _TeamDetailScreenState extends State<TeamDetailScreen> {
  bool busy = false;

  Future<void> join(int id) async {
    if (busy) return;
    setState(() => busy = true);
    final res = await context.read<HomeProvider>().joinTeamRequest(id);
    if (!mounted) return;
    setState(() => busy = false);
    final ok = res?['success'] == true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Join request sent. Waiting for captain approval.'
              : apiError(res ?? {}, 'Could not send join request.'),
        ),
      ),
    );
    if (ok) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final team = widget.team;
    final id = positiveId(team['id']);
    final sport = positiveId(team['sport_id'] ?? fields(team['sport'])['id']);
    final auth = fields(context.watch<AuthProvider>().checkResponse);
    final user = profileUserId(auth);
    final action = teamAction(
      team,
      context.watch<HomeProvider>().hasRequestedToJoin(id ?? -1),
    );
    final count = int.tryParse("${fields(team['members'])['current_count']}");
    final owned = id != null && sport != null && canInvite(team, sport, user);
    return Scaffold(
      backgroundColor: AppColors.authBackgroundBottom,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.authBackgroundGradient,
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  GlassBackButton(onTap: () => Navigator.pop(context)),
                  const SizedBox(width: 14),
                  const Text(
                    'Team Details',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TeamDetailHeroCard(team: team),
              const SizedBox(height: 20),
              if (count != null && count >= 0)
                ListTile(
                  leading: const Icon(
                    Icons.groups_rounded,
                    color: AppColors.mintGreen,
                  ),
                  title: const Text(
                    'Current squad',
                    style: TextStyle(color: Colors.white70),
                  ),
                  trailing: Text(
                    '$count ${count == 1 ? "player" : "players"}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              const SizedBox(height: 12),
              if (!owned && id != null)
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.amberAccent,
                    foregroundColor: Colors.black,
                    disabledForegroundColor: Colors.white70,
                  ),
                  onPressed: busy || action != 'Join Team'
                      ? null
                      : () => join(id),
                  child: Text(action),
                ),
              if (busy) const LinearProgressIndicator(),
              if (owned)
                FilledButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => InvitePlayerScreen(team: team),
                    ),
                  ),
                  child: const Text('Find players'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
