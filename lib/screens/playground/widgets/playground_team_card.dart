import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../home/providers/home_provider.dart';
import '../marketplace.dart';

String teamAction(RowData team, bool requested) =>
    fields(team['membership'])['is_member'] == true
    ? 'Joined'
    : (fields(team['join_request'])['request_sent'] ?? requested) == true
    ? 'Request Sent'
    : 'Join Team';

class PlaygroundTeamCard extends StatelessWidget {
  const PlaygroundTeamCard({
    super.key,
    required this.team,
    this.onJoin,
    this.onTap,
  });
  final RowData team;
  final VoidCallback? onJoin;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final id = positiveId(team['id']);
    final name = label(team['team_name']) ?? label(team['name']) ?? 'Team';
    final captain = fields(team['captain']);
    final captainName =
        label(captain['display_name']) ??
        label(captain['name']) ??
        label(fields(captain['profile'])['full_name']);
    final count = int.tryParse("${fields(team['members'])['current_count']}");
    final details = [
      label(fields(team['sport'])['name']),
      if (captainName != null) 'Captain: $captainName',
      label(team['city']),
    ].whereType<String>().join('  •  ');
    final action = teamAction(
      team,
      context.watch<HomeProvider>().hasRequestedToJoin(id ?? -1),
    );
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: const Color(0xff191c23),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.glassBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: const Color(0xff19342e),
                    child: Text(
                      name.characters.first.toUpperCase(),
                      style: const TextStyle(color: AppColors.mintGreen),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (details.isNotEmpty)
                          Text(
                            details,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(color: AppColors.glassBorder),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      count != null && count >= 0
                          ? '$count ${count == 1 ? "player" : "players"}'
                          : '',
                      style: const TextStyle(color: AppColors.infoBlue),
                    ),
                  ),
                  if (action != 'Join Team')
                    Text(action, style: const TextStyle(color: Colors.white70))
                  else if (id != null)
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.amberAccent,
                        foregroundColor: Colors.black,
                      ),
                      onPressed: onJoin,
                      child: Text(action),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
