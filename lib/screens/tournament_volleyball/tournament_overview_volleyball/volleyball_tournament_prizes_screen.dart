import 'package:flutter/material.dart';
import 'package:sporto/core/constants/app_colors.dart';
import 'package:sporto/core/widgets/glass_back_button.dart';
import 'vb_overview_common.dart';

/// Tournament Prizes screen for the Volleyball tournament overview flow.
class VolleyballTournamentPrizesScreen extends StatelessWidget {
  const VolleyballTournamentPrizesScreen({
    super.key,
    required this.tournamentName,
  });

  final String tournamentName;

  static const List<Map<String, dynamic>> _prizes = [
    {'rank': 1, 'label': 'Winner', 'amount': '₹50,000'},
    {'rank': 2, 'label': 'Runner-up', 'amount': '₹20,000'},
    {'rank': 3, 'label': '3rd Place', 'amount': '₹10,000'},
    {'rank': 4, 'label': '4th Place', 'amount': '₹5,000'},
    {'rank': 5, 'label': '5th Place', 'amount': '₹2,500'},
    {'rank': 6, 'label': '6th Place', 'amount': '₹2,500'},
    {'rank': 7, 'label': '7th Place', 'amount': '₹2,500'},
    {'rank': 8, 'label': '8th Place', 'amount': '₹2,500'},
  ];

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
      backgroundColor: VbColors.bg,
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
                          style: vbText(18, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tournamentName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: vbText(
                            12.5,
                            color: Colors.white54,
                            weight: FontWeight.w500,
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
                  const Row(
                    children: [
                      Expanded(
                        child: _AwardCard(
                          label: 'Best Spiker',
                          amount: '₹5,000',
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _AwardCard(
                          label: 'Best Blocker',
                          amount: '₹5,000',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: vbCardDecoration(radius: 20),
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
    final rank = prize['rank'] as int;
    final label = prize['label'] as String;
    final amount = prize['amount'] as String;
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
              style: vbText(
                14,
                color: isTop3 ? const Color(0xFF101418) : Colors.white60,
                weight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: vbText(
                15,
                color: isTop3 ? Colors.white : Colors.white70,
                weight: isTop3 ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          Text(
            amount,
            style: vbText(
              15,
              color: isTop3 ? AppColors.amberAccent : Colors.white70,
              weight: isTop3 ? FontWeight.w800 : FontWeight.w600,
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
      decoration: vbCardDecoration(color: const Color(0xFF141822)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: vbText(12, color: Colors.white54, weight: FontWeight.w500),
          ),
          const SizedBox(height: 6),
          Text(
            amount,
            style: vbText(
              17,
              color: AppColors.amberAccent,
              weight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
