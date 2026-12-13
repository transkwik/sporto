import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../models/match_data_parser.dart';

/// Cricket live match card used exclusively inside the Tournaments bottom-nav
/// tab (`LiveMatchesScreen` -> Live tab).
class TournamentCricketLiveCard extends StatelessWidget {
  const TournamentCricketLiveCard({
    super.key,
    required this.matchData,
    required this.onOpenLiveMatch,
    this.onCardTap,
  });

  final Map<String, dynamic> matchData;
  final VoidCallback onOpenLiveMatch;
  final VoidCallback? onCardTap;

  String _ordinalDay(int day) {
    if (day >= 11 && day <= 13) return '${day}th';
    switch (day % 10) {
      case 1:
        return '${day}st';
      case 2:
        return '${day}nd';
      case 3:
        return '${day}rd';
      default:
        return '${day}th';
    }
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  String _initials(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.length >= 2 && words[0].isNotEmpty && words[1].isNotEmpty) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    final t = name.trim();
    if (t.isEmpty) return 'CR';
    return t.substring(0, t.length >= 2 ? 2 : 1).toUpperCase();
  }

  String? _imageUrl(dynamic node) {
    if (node is! Map) return null;
    for (final key in [
      'logo_url',
      'logo',
      'image_url',
      'banner_url',
      'avatar_url',
    ]) {
      final v = node[key]?.toString().trim();
      if (v != null && v.isNotEmpty && v.startsWith('http')) return v;
    }
    return null;
  }

  List<String> _recentBalls() {
    final raw =
        matchData['recent_balls'] ??
        matchData['scoring']?['recent_balls'] ??
        matchData['scoring']?['current_over_balls'] ??
        matchData['score_summary']?['recent_balls'];
    if (raw is List) {
      return raw
          .map((e) {
            if (e is Map) {
              return (e['label'] ?? e['runs'] ?? e['value'] ?? '').toString();
            }
            return e.toString();
          })
          .where((s) => s.trim().isNotEmpty)
          .take(6)
          .toList();
    }
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    final teamA = MatchDataParser.team(matchData, isA: true);
    final teamB = MatchDataParser.team(matchData, isA: false);
    final scoreA = MatchDataParser.score(matchData, teamA.id);
    final scoreB = MatchDataParser.score(matchData, teamB.id);

    final tournamentNode = matchData['tournament'];
    final tournamentTitle =
        (tournamentNode is Map ? tournamentNode['name'] : null)?.toString() ??
        matchData['title']?.toString() ??
        'Cricket Tournament';
    final tournamentLogo = _imageUrl(tournamentNode);

    final sportName =
        matchData['sport']?['name']?.toString() ??
        matchData['sport_name']?.toString() ??
        'Cricket';

    final roundLabel =
        matchData['round']?['name']?.toString() ??
        matchData['stage']?['name']?.toString() ??
        'Live';

    final location =
        matchData['venue']?['city']?.toString() ??
        matchData['venue']?['name']?.toString() ??
        (tournamentNode is Map ? tournamentNode['city']?.toString() : null) ??
        '';

    final startTime = MatchDataParser.startTime(matchData);
    final String dayPart =
        startTime != null ? _ordinalDay(startTime.day) : '';
    final String clockPart = startTime != null
        ? '${_two(startTime.hour)}:${_two(startTime.minute)}'
        : MatchDataParser.timeLabel(matchData);

    final teamALogo = _imageUrl(matchData['team_a']);
    final teamBLogo = _imageUrl(matchData['team_b']);
    final balls = _recentBalls();

    return GestureDetector(
      onTap: onCardTap ?? onOpenLiveMatch,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF422119),
              Color(0xFF351B15),
              Color(0xFF2E1713),
            ],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: const Color(0xFF7B4131).withValues(alpha: 0.55),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top badges & date/time
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF3B30),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Live',
                        style: GoogleFonts.quicksand(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2EDB4C).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      roundLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.quicksand(
                        color: const Color(0xFF46E67A),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (dayPart.isNotEmpty || clockPart.isNotEmpty)
                  RichText(
                    text: TextSpan(
                      children: [
                        if (dayPart.isNotEmpty) ...[
                          TextSpan(
                            text: dayPart,
                            style: GoogleFonts.quicksand(
                              color: const Color(0xFF59B7FF),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextSpan(
                            text: ' · ',
                            style: GoogleFonts.quicksand(
                              color: Colors.white54,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        TextSpan(
                          text: clockPart,
                          style: GoogleFonts.quicksand(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 14),

            // Tournament header row
            Row(
              children: [
                _LogoBox(
                  url: tournamentLogo,
                  initials: _initials(tournamentTitle),
                  size: 46,
                  radius: 12,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tournamentTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.quicksand(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            sportName,
                            style: GoogleFonts.quicksand(
                              color: const Color(0xFFF5A623),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (location.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            const Text(
                              '·',
                              style: TextStyle(color: Colors.white54),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.location_on_outlined,
                              color: Color(0xFF59B7FF),
                              size: 14,
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.quicksand(
                                  color: const Color(0xFF59B7FF),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Inner matchup box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: _TeamColumn(
                      name: teamA.name,
                      logoUrl: teamALogo,
                      initials: _initials(teamA.name),
                      score: scoreA.score,
                      overs: scoreA.overs,
                      hasData: scoreA.hasData,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFF3B30),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Live',
                          style: GoogleFonts.quicksand(
                            color: const Color(0xFFFF5A52),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _TeamColumn(
                      name: teamB.name,
                      logoUrl: teamBLogo,
                      initials: _initials(teamB.name),
                      score: scoreB.score,
                      overs: scoreB.overs,
                      hasData: scoreB.hasData,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Bottom row: recent balls + Open Live Match CTA
            Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(6, (index) {
                        final label =
                            index < balls.length ? balls[index] : '';
                        return Padding(
                          padding: EdgeInsets.only(right: index < 5 ? 6 : 0),
                          child: Container(
                            width: 26,
                            height: 26,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(
                                alpha: label.isNotEmpty ? 0.11 : 0.05,
                              ),
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.06),
                              ),
                            ),
                            child: Text(
                              label,
                              style: GoogleFonts.quicksand(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: onOpenLiveMatch,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFFF6E1A),
                          Color(0xFFF38A14),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Open Live Match',
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TeamColumn extends StatelessWidget {
  const _TeamColumn({
    required this.name,
    required this.logoUrl,
    required this.initials,
    required this.score,
    required this.overs,
    required this.hasData,
  });

  final String name;
  final String? logoUrl;
  final String initials;
  final String score;
  final String overs;
  final bool hasData;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _LogoBox(
          url: logoUrl,
          initials: initials,
          size: 40,
          radius: 10,
        ),
        const SizedBox(height: 8),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: GoogleFonts.quicksand(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        if (hasData)
          RichText(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            text: TextSpan(
              children: [
                TextSpan(
                  text: score,
                  style: GoogleFonts.quicksand(
                    color: const Color(0xFF3AE374),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (overs.isNotEmpty) ...[
                  TextSpan(
                    text: ' · ',
                    style: GoogleFonts.quicksand(
                      color: Colors.white38,
                      fontSize: 11.5,
                    ),
                  ),
                  TextSpan(
                    text: '$overs Overs',
                    style: GoogleFonts.quicksand(
                      color: Colors.white54,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          )
        else
          Text(
            'Yet to Bat',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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

class _LogoBox extends StatelessWidget {
  const _LogoBox({
    required this.url,
    required this.initials,
    required this.size,
    required this.radius,
  });

  final String? url;
  final String initials;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF282022),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      clipBehavior: Clip.antiAlias,
      child: url != null
          ? Image.network(
              url!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _initialsText(),
            )
          : _initialsText(),
    );
  }

  Widget _initialsText() {
    return Text(
      initials,
      style: GoogleFonts.quicksand(
        color: const Color(0xFFF5A623),
        fontSize: size * 0.34,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}
