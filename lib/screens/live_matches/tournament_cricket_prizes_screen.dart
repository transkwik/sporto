import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/apiServices/user_api.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';

/// Tournament Prizes screen opened from the "Tournament Prizes" banner inside
/// [TournamentCricketOverviewScreen].
class TournamentCricketPrizesScreen extends StatefulWidget {
  const TournamentCricketPrizesScreen({
    super.key,
    required this.tournamentName,
    this.tournamentId,
    this.initialPrizes,
  });

  final String tournamentName;
  final int? tournamentId;
  final List<Map<String, dynamic>>? initialPrizes;

  @override
  State<TournamentCricketPrizesScreen> createState() =>
      _TournamentCricketPrizesScreenState();
}

class _TournamentCricketPrizesScreenState
    extends State<TournamentCricketPrizesScreen> {
  String _bestBatsman = '₹5,000';
  String _bestBowler = '₹5,000';
  List<Map<String, dynamic>> _prizes = const [
    {'rank': 1, 'label': 'Winner', 'amount': '₹50,000'},
    {'rank': 2, 'label': 'Runner-up', 'amount': '₹20,000'},
    {'rank': 3, 'label': '3rd Place', 'amount': '₹10,000'},
    {'rank': 4, 'label': '4th Place', 'amount': '₹5,000'},
    {'rank': 5, 'label': '5th Place', 'amount': '₹2,500'},
    {'rank': 6, 'label': '6th Place', 'amount': '₹2,500'},
    {'rank': 7, 'label': '7th Place', 'amount': '₹2,500'},
    {'rank': 8, 'label': '8th Place', 'amount': '₹2,500'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialPrizes != null && widget.initialPrizes!.isNotEmpty) {
      _applyRawPrizes(widget.initialPrizes!);
    }
    if (widget.tournamentId != null) {
      _fetchPrizes(widget.tournamentId!);
    }
  }

  String _formatAmount(dynamic raw) {
    if (raw == null) return '₹0';
    final s = raw.toString().trim();
    if (s.startsWith('₹')) return s;
    final numVal = num.tryParse(s.replaceAll(',', ''));
    if (numVal == null) return '₹$s';
    return '₹${NumberFormat('#,##,###').format(numVal)}';
  }

  void _applyRawPrizes(List<dynamic> list) {
    final ranked = <Map<String, dynamic>>[];
    int fallbackRank = 1;
    for (final item in list) {
      if (item is! Map) continue;
      final title = (item['title'] ?? item['name'] ?? item['label'] ?? '')
          .toString()
          .trim();
      final amount = _formatAmount(item['amount'] ?? item['prize_amount']);
      final lower = title.toLowerCase();
      if (lower.contains('batsman') || lower.contains('batter')) {
        _bestBatsman = amount;
      } else if (lower.contains('bowler')) {
        _bestBowler = amount;
      } else {
        final rank =
            int.tryParse((item['rank'] ?? item['position'] ?? '').toString()) ??
            fallbackRank;
        ranked.add({
          'rank': rank,
          'label': title.isEmpty ? 'Place $rank' : title,
          'amount': amount,
        });
        fallbackRank++;
      }
    }
    if (ranked.isNotEmpty) {
      _prizes = ranked;
    }
  }

  Future<void> _fetchPrizes(int tournamentId) async {
    try {
      final res = await UserApis().getTournamentPrizes(tournamentId);
      if (!mounted) return;
      if (res is Map && res['success'] == true && res['data'] != null) {
        final data = res['data'];
        final rawList = data is List
            ? data
            : (data is Map && data['prizes'] is List
                ? data['prizes'] as List
                : null);
        if (rawList != null && rawList.isNotEmpty) {
          setState(() => _applyRawPrizes(rawList));
        }
      }
    } catch (_) {
      // Keep default/initial prizes on transient failure.
    }
  }

  Color _badgeBg(int rank) {
    switch (rank) {
      case 1:
        return const Color(0xFFE9B424);
      case 2:
        return const Color(0xFF5EE67E);
      case 3:
        return const Color(0xFFF26B44);
      default:
        return const Color(0xFF222733);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090D12),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(
                children: [
                  GlassBackButton(onTap: () => Navigator.of(context).pop()),
                  const SizedBox(width: 14),
                  const Text('🏆', style: TextStyle(fontSize: 22)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tournament Prizes',
                          style: GoogleFonts.quicksand(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.tournamentName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.quicksand(
                            color: Colors.white54,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _AwardCard(
                          label: 'Best Batsman',
                          amount: _bestBatsman,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _AwardCard(
                          label: 'Best Bowler',
                          amount: _bestBowler,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF121620),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.06),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (int i = 0; i < _prizes.length; i++) ...[
                          _buildPrizeRow(_prizes[i]),
                          if (i != _prizes.length - 1)
                            Divider(
                              color: Colors.white.withValues(alpha: 0.06),
                              height: 1,
                            ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrizeRow(Map<String, dynamic> prize) {
    final rank = (prize['rank'] as int?) ?? 1;
    final label = prize['label']?.toString() ?? 'Prize';
    final amount = prize['amount']?.toString() ?? '₹0';
    final isTop3 = rank <= 3;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _badgeBg(rank),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$rank',
              style: GoogleFonts.quicksand(
                color: isTop3 ? const Color(0xFF101418) : Colors.white60,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.quicksand(
                color: isTop3 ? Colors.white : Colors.white70,
                fontSize: 15,
                fontWeight: isTop3 ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          Text(
            amount,
            style: GoogleFonts.quicksand(
              color: isTop3 ? AppColors.amberAccent : Colors.white70,
              fontSize: 15,
              fontWeight: isTop3 ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _AwardCard extends StatelessWidget {
  const _AwardCard({
    required this.label,
    required this.amount,
  });

  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 82,
      decoration: BoxDecoration(
        color: const Color(0xFF141822),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: GoogleFonts.quicksand(
              color: Colors.white54,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            amount,
            style: GoogleFonts.quicksand(
              color: AppColors.amberAccent,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
