import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sporto/core/constants/app_colors.dart';
import '../dummy_volleyball_data.dart';
import '../tournament_overview_volleyball/vb_overview_common.dart';

/// Volleyball Graph tab showing Score Progression, Points by player,
/// Serve & Side-out by team, Points by Set, Errors Gifted by Set, and
/// Momentum (lead by rally).
class VolleyballGraphTab extends StatefulWidget {
  const VolleyballGraphTab({
    super.key,
    required this.item,
    required this.scoreboardCard,
  });

  final VolleyballMatchItem item;
  final Widget scoreboardCard;

  @override
  State<VolleyballGraphTab> createState() => _VolleyballGraphTabState();
}

class _VolleyballGraphTabState extends State<VolleyballGraphTab> {
  int _progressionSet = 3; // 0..3 -> Set 1..Set 4
  int _momentumSet = 3; // 0..3 -> Set 1..Set 4

  static const _chartBg = Color(0xFF0C1018);
  static const _serveRed = Color(0xFFE94E5C);

  static const List<List<FlSpot>> _progressionTeamA = [
    [
      FlSpot(0, 0),
      FlSpot(8, 5),
      FlSpot(15, 11),
      FlSpot(24, 16),
      FlSpot(34, 21),
      FlSpot(42, 25),
    ],
    [
      FlSpot(0, 0),
      FlSpot(10, 4),
      FlSpot(18, 9),
      FlSpot(26, 12),
      FlSpot(35, 14),
      FlSpot(41, 16),
    ],
    [
      FlSpot(0, 0),
      FlSpot(9, 6),
      FlSpot(17, 13),
      FlSpot(26, 18),
      FlSpot(34, 22),
      FlSpot(40, 25),
    ],
    [
      FlSpot(0, 0),
      FlSpot(9, 4),
      FlSpot(15, 12),
      FlSpot(25, 14),
      FlSpot(32, 16),
      FlSpot(36, 23),
      FlSpot(43, 25),
    ],
  ];

  static const List<List<FlSpot>> _progressionTeamB = [
    [
      FlSpot(0, 0),
      FlSpot(8, 4),
      FlSpot(15, 9),
      FlSpot(24, 15),
      FlSpot(34, 20),
      FlSpot(42, 21),
    ],
    [
      FlSpot(0, 0),
      FlSpot(10, 6),
      FlSpot(18, 13),
      FlSpot(26, 18),
      FlSpot(35, 22),
      FlSpot(41, 25),
    ],
    [
      FlSpot(0, 0),
      FlSpot(9, 5),
      FlSpot(17, 10),
      FlSpot(26, 15),
      FlSpot(34, 17),
      FlSpot(40, 19),
    ],
    [
      FlSpot(0, 0),
      FlSpot(9, 2.5),
      FlSpot(16, 9),
      FlSpot(25, 15),
      FlSpot(32, 14),
      FlSpot(37, 21),
      FlSpot(41, 24),
    ],
  ];

  static const List<({
    String name,
    bool isTeamA,
    int total,
    int servePts,
    int rallyPts,
  })> _playerPoints = [
    (
      name: 'Shravan Prajapati',
      isTeamA: true,
      total: 18,
      servePts: 6,
      rallyPts: 12,
    ),
    (name: 'Arjun K.', isTeamA: false, total: 12, servePts: 4, rallyPts: 8),
    (name: 'Lavanya G.', isTeamA: false, total: 12, servePts: 4, rallyPts: 8),
    (name: 'Kiran B.', isTeamA: true, total: 10, servePts: 1, rallyPts: 9),
    (name: 'Naveen R.', isTeamA: true, total: 7, servePts: 2, rallyPts: 5),
    (name: 'Anjali P.', isTeamA: false, total: 7, servePts: 2, rallyPts: 5),
    (name: 'Suresh M.', isTeamA: true, total: 6, servePts: 2, rallyPts: 4),
    (name: 'Rohit S.', isTeamA: true, total: 5, servePts: 2, rallyPts: 3),
  ];

  static const List<List<double>> _momentumBySet = [
    [
      1, 2, 1, 2, 3, 2, 4, 3, 4, 5, 4, 5, 6, 5, 6, 5, 4, 5, 6, 5, 4, 5, 4, 3,
      4,
    ],
    [
      -1, -2, -1, 1, 2, 1, 2, 3, 2, 1, 2, 3, 4, 3, 2, 3, 4, 3, 2, 3, 4, 5, 4,
      3, 4,
    ],
    [
      1, 1, 2, 3, 4, 3, 4, 5, 6, 5, 6, 7, 6, 5, 6, 7, 6, 5, 4, 5, 6, 5, 6, 5,
      6,
    ],
    [
      -1, 1, 2, -1, 1, -1, 1, 2, 3, 4, 5, 4, 5, 4, 3, 4, 5, 6, 7, 8, 7, 8, 7,
      6, 7, 6, 5, 4, 5, 6,
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final m = widget.item;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        widget.scoreboardCard,
        const SizedBox(height: 16),
        _buildScoreProgressionCard(m),
        const SizedBox(height: 14),
        _buildPointsByPlayerCard(m),
        const SizedBox(height: 14),
        _buildServeSideOutCard(m),
        const SizedBox(height: 14),
        _buildPointsBySetCard(m),
        const SizedBox(height: 14),
        _buildErrorsGiftedCard(m),
        const SizedBox(height: 14),
        _buildMomentumCard(),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 1. SCORE PROGRESSION
  // ---------------------------------------------------------------------------

  Widget _buildScoreProgressionCard(VolleyballMatchItem m) {
    final spotsA = _progressionTeamA[_progressionSet];
    final spotsB = _progressionTeamB[_progressionSet];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: vbCardDecoration(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Score Progression',
            style: vbText(14, weight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          _buildSetPills(
            selectedIndex: _progressionSet,
            onSelect: (i) => setState(() => _progressionSet = i),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(10, 12, 14, 10),
            decoration: BoxDecoration(
              color: _chartBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Points',
                  style: vbText(10, color: Colors.white38),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 170,
                  child: LineChart(
                    LineChartData(
                      minX: 0,
                      maxX: 44,
                      minY: 0,
                      maxY: 26,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 12.5,
                        getDrawingHorizontalLine: (_) => FlLine(
                          color: Colors.white.withValues(alpha: 0.06),
                          strokeWidth: 1,
                          dashArray: [4, 4],
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 24,
                            interval: 12.5,
                            getTitlesWidget: (val, _) {
                              if (val == 0) {
                                return Text(
                                  '0',
                                  style: vbText(10, color: Colors.white38),
                                );
                              }
                              if ((val - 12.5).abs() < 1) {
                                return Text(
                                  '13',
                                  style: vbText(10, color: Colors.white38),
                                );
                              }
                              if ((val - 25).abs() < 1) {
                                return Text(
                                  '25',
                                  style: vbText(10, color: Colors.white38),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 22,
                            interval: 10,
                            getTitlesWidget: (val, _) {
                              if (val == 10 || val == 20 || val == 40) {
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    '${val.toInt()}',
                                    style: vbText(10, color: Colors.white38),
                                  ),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: spotsA,
                          isCurved: false,
                          color: VbColors.green,
                          barWidth: 2,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (_, __, ___, ____) =>
                                FlDotCirclePainter(
                              radius: 2.8,
                              color: VbColors.green,
                              strokeWidth: 0,
                            ),
                          ),
                        ),
                        LineChartBarData(
                          spots: spotsB,
                          isCurved: false,
                          color: AppColors.amberAccent,
                          barWidth: 2,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (_, __, ___, ____) =>
                                FlDotCirclePainter(
                              radius: 2.8,
                              color: AppColors.amberAccent,
                              strokeWidth: 0,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _buildTeamLegend(m),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. POINTS BY PLAYER
  // ---------------------------------------------------------------------------

  Widget _buildPointsByPlayerCard(VolleyballMatchItem m) {
    const double maxPts = 18;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: vbCardDecoration(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Points ',
                  style: vbText(14, weight: FontWeight.w700),
                ),
                TextSpan(
                  text: 'by player',
                  style: vbText(12, color: Colors.white54),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          for (final p in _playerPoints) ...[
            Row(
              children: [
                Expanded(
                  child: RichText(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: p.name,
                          style: vbText(12, weight: FontWeight.w700),
                        ),
                        TextSpan(
                          text: ' · ${p.isTeamA ? m.teamA : m.teamB}',
                          style: vbText(11, color: Colors.white38),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${p.total}',
                  style: vbText(12.5, weight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 5),
            LayoutBuilder(
              builder: (context, constraints) {
                final fullW = constraints.maxWidth;
                final serveW = (p.servePts / maxPts) * fullW;
                final rallyW = (p.rallyPts / maxPts) * fullW;
                return Container(
                  height: 7,
                  width: fullW,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      if (serveW > 0)
                        Container(
                          width: serveW,
                          decoration: const BoxDecoration(
                            color: _serveRed,
                            borderRadius: BorderRadius.horizontal(
                              left: Radius.circular(4),
                            ),
                          ),
                        ),
                      if (rallyW > 0)
                        Container(
                          width: rallyW,
                          decoration: BoxDecoration(
                            color: p.isTeamA
                                ? VbColors.green
                                : AppColors.amberAccent,
                            borderRadius: const BorderRadius.horizontal(
                              right: Radius.circular(4),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 2),
          Row(
            children: [
              _LegendItem(
                color: VbColors.green,
                label: 'Rallies',
                square: true,
              ),
              const SizedBox(width: 16),
              const _LegendItem(
                color: _serveRed,
                label: 'Serve',
                square: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. SERVE & SIDE-OUT BY TEAM
  // ---------------------------------------------------------------------------

  Widget _buildServeSideOutCard(VolleyballMatchItem m) {
    return _buildGroupedBarCard(
      title: 'Serve & Side-out',
      subtitle: 'by team',
      yAxisLabel: 'Count',
      maxY: 60,
      yInterval: 30,
      labels: const ['Won on serve', 'Side-out', 'Aces', 'Total serves'],
      valuesA: const [52, 52, 11, 7],
      valuesB: const [40, 38, 6, 5],
      match: m,
    );
  }

  // ---------------------------------------------------------------------------
  // 4. POINTS BY SET
  // ---------------------------------------------------------------------------

  Widget _buildPointsBySetCard(VolleyballMatchItem m) {
    return _buildGroupedBarCard(
      title: 'Points',
      subtitle: 'by Set',
      yAxisLabel: null,
      maxY: 28,
      yInterval: 25,
      labels: const ['S1', 'S2', 'S3', 'S4'],
      valuesA: const [25, 18, 25, 25],
      valuesB: const [15, 25, 19, 14],
      match: m,
    );
  }

  // ---------------------------------------------------------------------------
  // 5. ERRORS GIFTED BY SET
  // ---------------------------------------------------------------------------

  Widget _buildErrorsGiftedCard(VolleyballMatchItem m) {
    return _buildGroupedBarCard(
      title: 'Errors Gifted',
      subtitle: 'by Set',
      yAxisLabel: null,
      maxY: 12,
      yInterval: 10,
      labels: const ['S1', 'S2', 'S3', 'S4'],
      valuesA: const [4, 7, 7.5, 2],
      valuesB: const [5, 5, 9, 10],
      match: m,
    );
  }

  Widget _buildGroupedBarCard({
    required String title,
    required String subtitle,
    required String? yAxisLabel,
    required double maxY,
    required double yInterval,
    required List<String> labels,
    required List<double> valuesA,
    required List<double> valuesB,
    required VolleyballMatchItem match,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: vbCardDecoration(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$title ',
                  style: vbText(14, weight: FontWeight.w700),
                ),
                TextSpan(
                  text: subtitle,
                  style: vbText(12, color: Colors.white54),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(10, 12, 12, 10),
            decoration: BoxDecoration(
              color: _chartBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (yAxisLabel != null) ...[
                  Text(yAxisLabel, style: vbText(10, color: Colors.white38)),
                  const SizedBox(height: 6),
                ],
                SizedBox(
                  height: 140,
                  child: BarChart(
                    BarChartData(
                      maxY: maxY,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: yInterval,
                        getDrawingHorizontalLine: (_) => FlLine(
                          color: Colors.white.withValues(alpha: 0.06),
                          strokeWidth: 1,
                          dashArray: [4, 4],
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      barTouchData: BarTouchData(enabled: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 26,
                            interval: yInterval,
                            getTitlesWidget: (v, _) {
                              if (v == 0 || (v - yInterval).abs() < 1) {
                                return Text(
                                  '${v.toInt()}',
                                  style: vbText(10, color: Colors.white38),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 24,
                            getTitlesWidget: (v, _) {
                              final idx = v.toInt();
                              if (idx < 0 || idx >= labels.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  labels[idx],
                                  style: vbText(10, color: Colors.white54),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: [
                        for (int i = 0; i < labels.length; i++)
                          BarChartGroupData(
                            x: i,
                            barsSpace: 4,
                            barRods: [
                              BarChartRodData(
                                toY: valuesA[i],
                                width: 13,
                                color: VbColors.green,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(3),
                                ),
                              ),
                              BarChartRodData(
                                toY: valuesB[i],
                                width: 13,
                                color: AppColors.amberAccent,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(3),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _buildTeamLegend(match),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 6. MOMENTUM (LEAD BY RALLY)
  // ---------------------------------------------------------------------------

  Widget _buildMomentumCard() {
    final bars = _momentumBySet[_momentumSet];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: vbCardDecoration(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Momentum ',
                  style: vbText(14, weight: FontWeight.w700),
                ),
                TextSpan(
                  text: '(lead by rally)',
                  style: vbText(12, color: Colors.white54),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _buildSetPills(
            selectedIndex: _momentumSet,
            onSelect: (i) => setState(() => _momentumSet = i),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(10, 12, 12, 10),
            decoration: BoxDecoration(
              color: _chartBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: SizedBox(
              height: 110,
              child: BarChart(
                BarChartData(
                  maxY: 9,
                  minY: 0,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 8,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: Colors.white.withValues(alpha: 0.06),
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 20,
                        interval: 8,
                        getTitlesWidget: (v, _) {
                          if (v == 0 || v == 8) {
                            return Text(
                              '${v.toInt()}',
                              style: vbText(10, color: Colors.white38),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (int i = 0; i < bars.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: bars[i].abs(),
                            width: 3.5,
                            color: bars[i] >= 0
                                ? VbColors.green
                                : AppColors.amberAccent,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(2),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HELPERS
  // ---------------------------------------------------------------------------

  Widget _buildSetPills({
    required int selectedIndex,
    required ValueChanged<int> onSelect,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(4, (i) {
        final active = selectedIndex == i;
        return GestureDetector(
          onTap: () => onSelect(i),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: active
                  ? VbColors.blue.withValues(alpha: 0.14)
                  : Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: active
                    ? VbColors.blue
                    : Colors.white.withValues(alpha: 0.08),
              ),
            ),
            child: Text(
              'Set ${i + 1}',
              style: vbText(
                11.5,
                color: active ? VbColors.blue : Colors.white54,
                weight: FontWeight.w700,
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildTeamLegend(VolleyballMatchItem m) {
    return Row(
      children: [
        Flexible(
          child: _LegendItem(color: VbColors.green, label: m.teamA),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: _LegendItem(color: AppColors.amberAccent, label: m.teamB),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    this.square = false,
  });

  final Color color;
  final String label;
  final bool square;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: square ? BoxShape.rectangle : BoxShape.circle,
            borderRadius: square ? BorderRadius.circular(2) : null,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: vbText(11, color: Colors.white54),
          ),
        ),
      ],
    );
  }
}
