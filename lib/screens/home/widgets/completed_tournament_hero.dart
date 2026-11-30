import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/apiServices/user_api.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../profile/prizes/my_prizes_screen.dart';

class CompletedTournamentHero extends StatefulWidget {
  const CompletedTournamentHero({super.key});
  @override
  State<CompletedTournamentHero> createState() =>
      _CompletedTournamentHeroState();
}

class _CompletedTournamentHeroState extends State<CompletedTournamentHero> {
  Map<String, dynamic>? _tournament;
  Map<String, dynamic>? _prize;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await UserApis().getCompletedMyTournaments(perPage: 100);
      if (list is! Map || list['success'] != true || list['data'] is! List) {
        return;
      }
      final rows = list['data'] as List;
      final selected = rows.whereType<Map>().where((row) {
        final result = row['result'];
        return row['id'] != null &&
            result is Map &&
            result['is_my_team_winner'] == true &&
            (result['winner_team_name']?.toString().trim().isNotEmpty ?? false);
      }).firstOrNull;
      if (selected == null) return;
      final id = int.tryParse(selected['id'].toString());
      if (id == null) return;
      final detail = await UserApis().getTournamentDetail(id);
      if (!mounted) return;
      final body =
          detail is Map && detail['success'] == true && detail['data'] is Map
          ? detail['data'] as Map
          : {};
      setState(() {
        _tournament = Map<String, dynamic>.from(selected);
        _prize = body['my_prize_summary'] is Map
            ? Map<String, dynamic>.from(body['my_prize_summary'] as Map)
            : null;
      });
    } catch (_) {
      // The home screen remains available when this optional section fails.
    }
  }

  String _status(String? state) => switch (state) {
    'NOT_STARTED' => 'Prize processing has not started.',
    'CALCULATED' => 'Your prize has been calculated.',
    'PENDING' => 'Your prize is pending.',
    'READY' => 'Your prize is ready for processing.',
    'PROCESSING' => 'Your prize is being processed.',
    'PARTIALLY_CREDITED' => 'Your prize is partially credited.',
    'CREDITED' => 'Your prize has been credited.',
    'NEEDS_REVIEW' => 'Your prize requires review.',
    'FAILED' => 'Prize processing failed.',
    'CANCELLED' => 'Your prize was cancelled.',
    _ => 'Prize status unavailable.',
  };
  @override
  Widget build(BuildContext context) {
    final tournament = _tournament;
    if (tournament == null) return const SizedBox.shrink();
    final id = int.tryParse(tournament['id']?.toString() ?? '');
    if (id == null) return const SizedBox.shrink();
    final result = tournament['result'];
    if (result is! Map) return const SizedBox.shrink();
    final winnerName = result['winner_team_name']?.toString().trim() ?? '';
    if (winnerName.isEmpty) return const SizedBox.shrink();
    final tournamentName = tournament['name']?.toString() ?? 'Tournament';
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.mintGreen, Color(0xFFE3A93D)],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.mintGreen.withValues(alpha: 0.15),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(1.2),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(17),
            child: SizedBox(
              height: 145,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      AppAssets.prizeBackground,
                      fit: BoxFit.cover,
                      alignment: Alignment.centerRight,
                    ),
                  ),
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xEE10121B),
                            Color(0xC8131724),
                            Color(0x22131724),
                          ],
                          stops: [0, 0.53, 1],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(11, 10, 10, 9),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _CompletedBadge(),
                        const SizedBox(height: 5),
                        Text(
                          tournamentName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.quicksand(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text.rich(
                          TextSpan(
                            children: [
                              const TextSpan(text: 'Your team '),
                              TextSpan(
                                text: winnerName,
                                style: const TextStyle(
                                  color: Color(0xFFFFC236),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const TextSpan(text: ' has won the tournament!'),
                            ],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.quicksand(
                            color: Colors.white,
                            fontSize: 13,
                            height: 1.2,
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                _status(_prize?['status']?.toString()),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.quicksand(
                                  color: Colors.white,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Material(
                              color: const Color(0xFF64C9F7),
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => MyPrizesScreen(
                                      tournamentId: id,
                                      tournamentName: tournamentName,
                                    ),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    9,
                                    5,
                                    7,
                                    5,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Prize Details',
                                        style: GoogleFonts.quicksand(
                                          color: const Color(0xFF08202B),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        color: Color(0xFF08202B),
                                        size: 15,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CompletedBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: const Color(0xAA2B2515),
      borderRadius: BorderRadius.circular(11),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.emoji_events_rounded,
          color: Color(0xFFE3A93D),
          size: 14,
        ),
        const SizedBox(width: 4),
        Text(
          'Tournament Completed!',
          style: GoogleFonts.quicksand(
            color: const Color(0xFFFFC236),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
