import 'package:flutter/material.dart';
import '../../playground/marketplace.dart';
import '../../../core/constants/app_colors.dart';

/// Gradient hero card at the top of the Team Details screen: a large avatar
/// that overlaps the card's top edge, the team name, sport/captain line, and
/// location — sport-tinted to match the team's card on the Playground list.
class TeamDetailHeroCard extends StatelessWidget {
  const TeamDetailHeroCard({super.key, required this.team});

  final Map<String, dynamic> team;

  static const double _avatarSize = 68;

  @override
  Widget build(BuildContext context) {
    final teamName = label(team['team_name']) ?? label(team['name']) ?? 'Team';
    final sportName = label(fields(team['sport'])['name']) ?? 'Sport';
    final captain = fields(team['captain']);
    final captainName =
        label(captain['display_name']) ??
        label(captain['name']) ??
        label(fields(captain['profile'])['full_name']) ??
        'Unknown captain';
    final location = label(team['city']);
    final isCricket = sportName.toLowerCase() == 'cricket';
    final initials = teamName
        .split(RegExp(r'\s+'))
        .take(2)
        .map((word) => word.characters.first)
        .join()
        .toUpperCase();

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          margin: const EdgeInsets.only(top: _avatarSize / 2),
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 44, 20, 22),
          decoration: BoxDecoration(
            gradient: isCricket
                ? AppColors.playgroundCricketCardGradient
                : AppColors.playgroundFootballCardGradient,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Column(
            children: [
              Text(
                teamName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: sportName,
                      style: const TextStyle(
                        color: AppColors.amberAccent,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const TextSpan(
                      text: '  •  Captain: ',
                      style: TextStyle(color: Colors.white54, fontSize: 13),
                    ),
                    TextSpan(
                      text: captainName,
                      style: const TextStyle(
                        color: AppColors.mintGreen,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (location != null)
                Text(
                  location,
                  style: const TextStyle(color: Colors.white54, fontSize: 12.5),
                ),
            ],
          ),
        ),
        Container(
          width: _avatarSize,
          height: _avatarSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isCricket
                ? const Color(0xFF1F4A3A)
                : const Color(0xFF8A4A22),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: Text(
            initials,
            style: const TextStyle(
              color: AppColors.mintGreen,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
