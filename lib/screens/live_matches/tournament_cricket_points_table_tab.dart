import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

/// Points Table tab inside [TournamentCricketOverviewScreen], supporting both
/// the standard standings table (P/W/L/NR/NRR/Pts + Info legend) and the
/// "Team Form" toggle view (colored W/L/T/Yet-to-play boxes + form legend).
class TournamentCricketPointsTableTab extends StatefulWidget {
  const TournamentCricketPointsTableTab({
    super.key,
    required this.teams,
  });

  final List<Map<String, dynamic>> teams;

  @override
  State<TournamentCricketPointsTableTab> createState() =>
      _TournamentCricketPointsTableTabState();
}

class _TournamentCricketPointsTableTabState
    extends State<TournamentCricketPointsTableTab> {
  bool _showTeamForm = false;

  String _shortName(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.length >= 2 && words[1].isNotEmpty) {
      return '${words[0]} ${words[1][0]}';
    }
    return name;
  }

  String _initials(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.length >= 2 && words[0].isNotEmpty && words[1].isNotEmpty) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    final t = name.trim();
    return t.isEmpty ? 'TM' : t.substring(0, t.length >= 2 ? 2 : 1).toUpperCase();
  }

  List<_StandingRow> get _rows {
    final defaults = [
      const _StandingRow(
        name: 'Hyd H',
        initials: 'HH',
        played: 6,
        won: 5,
        lost: 1,
        nr: 0,
        nrr: '+0.577',
        pts: 10,
        form: [_FormResult.yet, _FormResult.win, _FormResult.lose, _FormResult.win, _FormResult.win, _FormResult.win],
      ),
      const _StandingRow(
        name: 'Delhi W',
        initials: 'DW',
        played: 5,
        won: 4,
        lost: 1,
        nr: 0,
        nrr: '+1.126',
        pts: 8,
        form: [_FormResult.yet, _FormResult.win, _FormResult.lose, _FormResult.win, _FormResult.win, _FormResult.win],
      ),
      const _StandingRow(
        name: 'Zoto W',
        initials: 'ZW',
        played: 5,
        won: 4,
        lost: 1,
        nr: 0,
        nrr: '+1.126',
        pts: 8,
        form: [_FormResult.yet, _FormResult.win, _FormResult.lose, _FormResult.win, _FormResult.win, _FormResult.win],
      ),
      const _StandingRow(
        name: 'Jaipur R',
        initials: 'JR',
        played: 5,
        won: 4,
        lost: 1,
        nr: 0,
        nrr: '+1.126',
        pts: 8,
        form: [_FormResult.yet, _FormResult.win, _FormResult.lose, _FormResult.win, _FormResult.win, _FormResult.win],
      ),
      const _StandingRow(
        name: 'Thunder T',
        initials: 'TT',
        played: 5,
        won: 4,
        lost: 1,
        nr: 0,
        nrr: '+1.126',
        pts: 8,
        form: [_FormResult.yet, _FormResult.win, _FormResult.lose, _FormResult.win, _FormResult.win, _FormResult.win],
      ),
      const _StandingRow(
        name: 'Royal S',
        initials: 'RS',
        played: 5,
        won: 4,
        lost: 1,
        nr: 0,
        nrr: '+1.126',
        pts: 8,
        form: [_FormResult.yet, _FormResult.win, _FormResult.lose, _FormResult.win, _FormResult.win, _FormResult.win],
      ),
    ];

    if (widget.teams.isEmpty) return defaults;

    return List.generate(widget.teams.length, (i) {
      final t = widget.teams[i];
      final rawName = t['name']?.toString() ?? 'Team ${i + 1}';
      final base = defaults[i % defaults.length];
      return _StandingRow(
        name: _shortName(rawName),
        initials: _initials(rawName),
        logoUrl: t['logo']?.toString(),
        played: i == 0 ? 6 : 5,
        won: i == 0 ? 5 : 4,
        lost: 1,
        nr: 0,
        nrr: i == 0 ? '+0.577' : '+1.126',
        pts: i == 0 ? 10 : 8,
        form: base.form,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        // Header + Team Form toggle
        Row(
          children: [
            Text(
              'Points Table',
              style: GoogleFonts.quicksand(
                color: Colors.white70,
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            Text(
              'Team Form',
              style: GoogleFonts.quicksand(
                color: Colors.white54,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 8),
            Transform.scale(
              scale: 0.82,
              child: Switch(
                value: _showTeamForm,
                onChanged: (v) => setState(() => _showTeamForm = v),
                activeThumbColor: const Color(0xFF59B7FF),
                activeTrackColor: const Color(0xFF1F3B57),
                inactiveThumbColor: Colors.white70,
                inactiveTrackColor: const Color(0xFF202532),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Points / Form table card
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF11151E),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
          ),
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      color: const Color(0xFF1E2536),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Text(
              'Team',
              style: GoogleFonts.quicksand(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          for (final col in ['P', 'W', 'L', 'NR'])
            Expanded(
              flex: 1,
              child: Text(
                col,
                textAlign: TextAlign.center,
                style: GoogleFonts.quicksand(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Expanded(
            flex: 3,
            child: Text(
              'NRR',
              textAlign: TextAlign.center,
              style: GoogleFonts.quicksand(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Pts',
              textAlign: TextAlign.right,
              style: GoogleFonts.quicksand(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStandingsRow(_StandingRow row) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Row(
              children: [
                _teamAvatar(row),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    row.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.quicksand(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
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
              style: GoogleFonts.quicksand(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              '${row.won}',
              textAlign: TextAlign.center,
              style: GoogleFonts.quicksand(
                color: Colors.white60,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              '${row.lost}',
              textAlign: TextAlign.center,
              style: GoogleFonts.quicksand(
                color: Colors.white60,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              '${row.nr}',
              textAlign: TextAlign.center,
              style: GoogleFonts.quicksand(
                color: Colors.white60,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              row.nrr,
              textAlign: TextAlign.center,
              style: GoogleFonts.quicksand(
                color: Colors.white60,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${row.pts}',
              textAlign: TextAlign.right,
              style: GoogleFonts.quicksand(
                color: AppColors.amberAccent,
                fontSize: 13,
                fontWeight: FontWeight.w800,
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
      color: const Color(0xFF1E2536),
      child: Row(
        children: [
          Text(
            'Team',
            style: GoogleFonts.quicksand(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            'Pts',
            style: GoogleFonts.quicksand(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormRow(_StandingRow row) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          _teamAvatar(row),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              row.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.quicksand(
                color: Colors.white,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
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

  Widget _formBox(_FormResult result) {
    switch (result) {
      case _FormResult.win:
        return Container(
          width: 19,
          height: 19,
          decoration: BoxDecoration(
            color: const Color(0xFF237D4B),
            borderRadius: BorderRadius.circular(5),
          ),
        );
      case _FormResult.lose:
        return Container(
          width: 19,
          height: 19,
          decoration: BoxDecoration(
            color: const Color(0xFF9E343B),
            borderRadius: BorderRadius.circular(5),
          ),
        );
      case _FormResult.tie:
        return Container(
          width: 19,
          height: 19,
          decoration: BoxDecoration(
            color: const Color(0xFFA8801C),
            borderRadius: BorderRadius.circular(5),
          ),
        );
      case _FormResult.yet:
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
        _legendChip(_FormResult.lose, 'Lose'),
        _legendChip(_FormResult.win, 'Win'),
        _legendChip(_FormResult.tie, 'Tie/Draw'),
        _legendChip(_FormResult.yet, 'Yet to play'),
      ],
    );
  }

  Widget _legendChip(_FormResult result, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _formBox(result),
        const SizedBox(width: 7),
        Text(
          label,
          style: GoogleFonts.quicksand(
            color: Colors.white54,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoLegendCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Info',
          style: GoogleFonts.quicksand(
            color: Colors.white54,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF10141C),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Column(
            children: [
              _infoPair('P:', 'Played Matches', 'W:', 'Won Matches'),
              const SizedBox(height: 14),
              _infoPair('L:', 'Lost Matches', 'NRR:', 'Net Run Rate'),
              const SizedBox(height: 14),
              _infoPair('PCT:', 'Percentile', 'D/T:', 'Draw/Tie'),
              const SizedBox(height: 14),
              _infoPair('Cupr:', 'Cup Rate', 'NR:', 'No Result'),
              const SizedBox(height: 14),
              _infoPair(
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
                    child: _abbrText(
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

  Widget _infoPair(
    String k1,
    String v1,
    String k2,
    String v2, {
    Color keyColor = Colors.white70,
    Color rightKeyColor = Colors.white70,
  }) {
    return Row(
      children: [
        Expanded(child: _abbrText(k1, v1, keyColor: keyColor)),
        const SizedBox(width: 12),
        Expanded(child: _abbrText(k2, v2, keyColor: rightKeyColor)),
      ],
    );
  }

  Widget _abbrText(
    String keyText,
    String valueText, {
    Color keyColor = Colors.white70,
  }) {
    return RichText(
      text: TextSpan(
        style: GoogleFonts.quicksand(fontSize: 12.5),
        children: [
          TextSpan(
            text: '$keyText ',
            style: TextStyle(color: keyColor, fontWeight: FontWeight.w700),
          ),
          TextSpan(
            text: valueText,
            style: const TextStyle(
              color: Colors.white38,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _teamAvatar(_StandingRow row) {
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Color(0xFF28241C),
        shape: BoxShape.circle,
      ),
      clipBehavior: Clip.antiAlias,
      child: row.logoUrl != null && row.logoUrl!.startsWith('http')
          ? Image.network(
              row.logoUrl!,
              width: 26,
              height: 26,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Text(
                row.initials,
                style: GoogleFonts.quicksand(
                  color: AppColors.amberAccent,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          : Text(
              row.initials,
              style: GoogleFonts.quicksand(
                color: AppColors.amberAccent,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}

enum _FormResult { win, lose, tie, yet }

class _StandingRow {
  const _StandingRow({
    required this.name,
    required this.initials,
    this.logoUrl,
    required this.played,
    required this.won,
    required this.lost,
    required this.nr,
    required this.nrr,
    required this.pts,
    required this.form,
  });

  final String name;
  final String initials;
  final String? logoUrl;
  final int played;
  final int won;
  final int lost;
  final int nr;
  final String nrr;
  final int pts;
  final List<_FormResult> form;
}
