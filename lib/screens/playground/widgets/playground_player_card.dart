import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../marketplace.dart';

class PlaygroundPlayerCard extends StatelessWidget {
  const PlaygroundPlayerCard({
    super.key,
    required this.player,
    this.onInvite,
    this.sent = false,
    this.sending = false,
  });
  final RowData player;
  final VoidCallback? onInvite;
  final bool sent;
  final bool sending;

  @override
  Widget build(BuildContext context) {
    final name = label(player['display_name']) ?? 'Player';
    final photo = Uri.tryParse(label(player['profile_photo_url']) ?? '');
    final distance = double.tryParse("${player['distance_km']}");
    final details = [
      label(player['sport_name']),
      label(fields(player['player_role'])['name']),
      label(player['city']),
      if (distance != null && distance.isFinite && distance >= 0)
        '${distance.toStringAsFixed(2)} km',
    ].whereType<String>().join('  •  ');
    final initials = Text(
      name.characters.first.toUpperCase(),
      style: const TextStyle(color: Colors.white),
    );
    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.glassFillLighter,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 23,
            backgroundColor: const Color(0xff264439),
            child:
                photo != null &&
                    photo.isScheme('https') &&
                    photo.host.isNotEmpty
                ? ClipOval(
                    child: Image.network(
                      photo.toString(),
                      width: 46,
                      height: 46,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Center(child: initials),
                    ),
                  )
                : initials,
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
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                if (details.isNotEmpty)
                  Text(
                    details,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                if (player['is_available'] == true)
                  const Text(
                    'Available Now',
                    style: TextStyle(color: AppColors.mintGreen, fontSize: 12),
                  ),
              ],
            ),
          ),
          if (sent || sending)
            Text(
              sent ? 'Sent' : 'Sending…',
              style: const TextStyle(color: Colors.white70),
            )
          else if (onInvite != null)
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.amberAccent,
                foregroundColor: Colors.black,
              ),
              onPressed: onInvite,
              child: const Text('Invite'),
            ),
        ],
      ),
    );
  }
}
