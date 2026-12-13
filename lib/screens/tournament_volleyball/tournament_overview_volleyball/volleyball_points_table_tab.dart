import 'package:flutter/material.dart';
import 'package:sporto/core/constants/app_colors.dart';
import 'vb_overview_common.dart';

/// Points Table tab inside [VolleyballTournamentOverviewScreen]:
/// Standings (P / W / L / SW / SR / Pts + Info legend) and Team Form toggle.
class VolleyballPointsTableTab extends StatefulWidget {
  const VolleyballPointsTableTab({
    super.key,
    required this.teams,
  });

  final List<Map<String, dynamic>> teams;

  @override
  State<VolleyballPointsTableTab> createState() =>
      _VolleyballPointsTableTabState();
}

class _VolleyballPointsTableTabState extends State<VolleyballPointsTableTab> {
  bool _showTeamForm = false;

  List<_VbStandingRow> get _rows {
    const sampleForm = [
      _VbForm.yet,
      _VbForm.win,
      _VbForm.lose,
      _VbForm.win,
      _VbForm.win,
      _VbForm.win,
    ];
    return List.generate(widget.teams.length, (i) {
      final rawName = widget.teams[i]['name']?.toString() ?? 'Team ${i + 1}';
      return _VbStandingRow(
        name: vbShortName(rawName),
        initials: vbInitials(rawName),
        played: i == 0 ? 6 : 5,
        won: i == 0 ? 5 : 4,
        lost: 1,
        setsWon: i == 0 ? 15 : 12,
        setRatio: i == 0 ? '2.50' : '2.00',
        pts: i == 0 ? 15 : 12,
        form: sampleForm,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Row(
          children: [
            Text(
              'Points Table',
              style: vbText(15.5, color: Colors.white70, weight: FontWeight.w700),
            ),
            const Spacer(),
            Text(
              'Team Form',
              style: vbText(12.5, color: Colors.white54, weight: FontWeight.w500),
            ),
            const SizedBox(width: 8),
            Transform.scale(
              scale: 0.82,
              child: Switch(
                value: _showTeamForm,
                onChanged: (v) => setState(() => _showTeamForm = v),
                activeThumbColor: VbColors.blue,
                activeTrackColor: const Color(0xFF1F3B57),
                inactiveThumbColor: Colors.white70,
                inactiveTrackColor: const Color(0xFF202532),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: vbCardDecoration(radius: 18, color: const Color(0xFF11151E)),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              _showTeamForm ? _buildFormHeader() : _buildStandingsHeader(),
              for (int i = 0; i < rows.length; i++) ...[
                _showTeamForm
                    ? _buildFormRow(rows[i])
                    : _buildStandingsRow(rows[i]),
                if (i != rows.length - 1)
                  Divider(
                    color: Colors.white.withValues(alpha: 0.06),
                    height: 1,
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (_showTeamForm) _buildFormLegend() else _buildInfoLegendCard(),
      ],
    );
  }

  Widget _buildStandingsHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      color: VbColors.tableHead,
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Text('Team', style: vbText(12, color: Colors.white70)),
          ),
          for (final col in ['P', 'W', 'L', 'SW'])
            Expanded(
              flex: 1,
              child: Text(
                col,
                textAlign: TextAlign.center,
                style: vbText(11.5, color: Colors.white70),
              ),
            ),
          Expanded(
            flex: 2,
            child: Text(
              'SR',
              textAlign: TextAlign.center,
              style: vbText(11.5, color: Colors.white70),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Pts',
              textAlign: TextAlign.right,
              style: vbText(12, color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStandingsRow(_VbStandingRow row) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Row(
              children: [
                VbLogoBox(initials: row.initials, size: 26, circle: true),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    row.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: vbText(13, weight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              '${row.played}',
              textAlign: TextAlign.center,
              style: vbText(12.5, weight: FontWeight.w700),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              '${row.won}',
              textAlign: TextAlign.center,
              style: vbText(12.5, color: Colors.white60),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              '${row.lost}',
              textAlign: TextAlign.center,
              style: vbText(12.5, color: Colors.white60),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              '${row.setsWon}',
              textAlign: TextAlign.center,
              style: vbText(12.5, color: Colors.white60),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              row.setRatio,
              textAlign: TextAlign.center,
              style: vbText(12, color: Colors.white60),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${row.pts}',
              textAlign: TextAlign.right,
              style: vbText(
                13,
                color: AppColors.amberAccent,
                weight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      color: VbColors.tableHead,
      child: Row(
        children: [
          Text('Team', style: vbText(12, color: Colors.white70)),
          const Spacer(),
          Text('Form', style: vbText(12, color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _buildFormRow(_VbStandingRow row) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          VbLogoBox(initials: row.initials, size: 26, circle: true),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              row.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: vbText(13.5, weight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < row.form.length; i++) ...[
                _formBox(row.form[i]),
                if (i != row.form.length - 1) const SizedBox(width: 6),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _formBox(_VbForm f) {
    switch (f) {
      case _VbForm.win:
        return Container(
          width: 19,
          height: 19,
          decoration: BoxDecoration(
            color: const Color(0xFF237D4B),
            borderRadius: BorderRadius.circular(5),
          ),
        );
      case _VbForm.lose:
        return Container(
          width: 19,
          height: 19,
          decoration: BoxDecoration(
            color: const Color(0xFF9E343B),
            borderRadius: BorderRadius.circular(5),
          ),
        );
      case _VbForm.tie:
        return Container(
          width: 19,
          height: 19,
          decoration: BoxDecoration(
            color: const Color(0xFFA8801C),
            borderRadius: BorderRadius.circular(5),
          ),
        );
      case _VbForm.yet:
        return Container(
          width: 19,
          height: 19,
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: Colors.white24),
          ),
        );
    }
  }

  Widget _buildFormLegend() {
    return Wrap(
      spacing: 16,
      runSpacing: 10,
      children: [
        _legendChip(_VbForm.lose, 'Lose'),
        _legendChip(_VbForm.win, 'Win'),
        _legendChip(_VbForm.tie, 'Tie/Draw'),
        _legendChip(_VbForm.yet, 'Yet to play'),
      ],
    );
  }

  Widget _legendChip(_VbForm f, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _formBox(f),
        const SizedBox(width: 7),
        Text(
          label,
          style: vbText(12, color: Colors.white54, weight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildInfoLegendCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Info', style: vbText(14, color: Colors.white54)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: vbCardDecoration(radius: 18, color: const Color(0xFF10141C)),
          child: Column(
            children: [
              _pair('P:', 'Played Matches', 'W:', 'Won Matches'),
              const SizedBox(height: 14),
              _pair('L:', 'Lost Matches', 'SR:', 'Set Ratio'),
              const SizedBox(height: 14),
              _pair('SW:', 'Sets Won', 'SL:', 'Sets Lost'),
              const SizedBox(height: 14),
              _pair(
                'Pts:',
                'Points',
                'E:',
                'Eliminated',
                rightKeyColor: const Color(0xFFE05A52),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _abbr(
                      'Q:',
                      'Qualified',
                      keyColor: AppColors.amberAccent,
                    ),
                  ),
                  const Expanded(child: SizedBox.shrink()),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _pair(
    String k1,
    String v1,
    String k2,
    String v2, {
    Color rightKeyColor = Colors.white70,
  }) {
    return Row(
      children: [
        Expanded(child: _abbr(k1, v1)),
        const SizedBox(width: 12),
        Expanded(child: _abbr(k2, v2, keyColor: rightKeyColor)),
      ],
    );
  }

  Widget _abbr(String k, String v, {Color keyColor = Colors.white70}) {
    return RichText(
      text: TextSpan(
        style: vbText(12.5),
        children: [
          TextSpan(
            text: '$k ',
            style: TextStyle(color: keyColor, fontWeight: FontWeight.w700),
          ),
          TextSpan(
            text: v,
            style: const TextStyle(
              color: Colors.white38,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

enum _VbForm { win, lose, tie, yet }

class _VbStandingRow {
  const _VbStandingRow({
    required this.name,
    required this.initials,
    required this.played,
    required this.won,
    required this.lost,
    required this.setsWon,
    required this.setRatio,
    required this.pts,
    required this.form,
  });

  final String name;
  final String initials;
  final int played;
  final int won;
  final int lost;
  final int setsWon;
  final String setRatio;
  final int pts;
  final List<_VbForm> form;
}
