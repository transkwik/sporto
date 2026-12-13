import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sporto/core/constants/app_colors.dart';
import 'package:sporto/core/globalefunction/global_functions.dart';
import 'package:sporto/core/widgets/glass_back_button.dart';
import '../dummy_volleyball_data.dart';

/// Squad selection screen opened when tapping "Start Match" on an upcoming
/// volleyball match card or detail screen. Submitting the squad returns `true`
/// (or navigates to the OTP screen) so the Start Match OTP is revealed.
class VolleyballUpcomingSelectSquadScreen extends StatefulWidget {
  const VolleyballUpcomingSelectSquadScreen({
    super.key,
    required this.item,
    this.requiredPlayers = 4,
  });

  final VolleyballMatchItem item;
  final int requiredPlayers;

  @override
  State<VolleyballUpcomingSelectSquadScreen> createState() =>
      _VolleyballUpcomingSelectSquadScreenState();
}

class _VolleyballUpcomingSelectSquadScreenState
    extends State<VolleyballUpcomingSelectSquadScreen> {
  final List<Map<String, String>> _players = const [
    {'id': '1', 'name': 'Rahul Sharma', 'role': 'Outside Hitter'},
    {'id': '2', 'name': 'Nikhil Rao', 'role': 'Setter'},
    {'id': '3', 'name': 'Karthik Reddy', 'role': 'Middle Blocker'},
    {'id': '4', 'name': 'Arjun Reddy', 'role': 'Opposite Hitter'},
    {'id': '5', 'name': 'Kiran B', 'role': 'Middle Blocker'},
    {'id': '6', 'name': 'Sandeep L', 'role': 'Libero'},
  ];

  late final Set<String> _selectedIds = {
    for (int i = 0; i < widget.requiredPlayers && i < _players.length; i++)
      _players[i]['id']!,
  };

  String _initials(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.length >= 2 && words[0].isNotEmpty && words[1].isNotEmpty) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    final t = name.trim();
    return t.isEmpty ? 'VB' : t.substring(0, t.length >= 2 ? 2 : 1).toUpperCase();
  }

  void _togglePlayer(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else if (_selectedIds.length < widget.requiredPlayers) {
        _selectedIds.add(id);
      } else {
        MCP.showMessage(
          context,
          'You can select only ${widget.requiredPlayers} players.',
        );
      }
    });
  }

  void _submitTeam() {
    if (_selectedIds.length != widget.requiredPlayers) {
      MCP.showMessage(
        context,
        'Please select exactly ${widget.requiredPlayers} players.',
      );
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final teamName = widget.item.teamA;

    return Scaffold(
      backgroundColor: AppColors.authBackgroundBottom,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.authBackgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    GlassBackButton(onTap: () => Navigator.of(context).pop()),
                    const SizedBox(width: 14),
                    Text(
                      'Select Your Team',
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                  children: [
                    Text(
                      'Select Squad',
                      style: GoogleFonts.quicksand(
                        color: AppColors.amberAccent,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Selected team hero card
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF472512),
                            Color(0xFF281812),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: const Color(0xFFB55D26).withValues(alpha: 0.55),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE85A14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _initials(teamName),
                                  style: GoogleFonts.quicksand(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      teamName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.quicksand(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Captain: Shravan Prajapati',
                                      style: GoogleFonts.quicksand(
                                        color: Colors.white70,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${widget.requiredPlayers}/${widget.requiredPlayers} Players · 12 Tournaments Played',
                                      style: GoogleFonts.quicksand(
                                        color: Colors.white54,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.more_vert_rounded,
                                color: Colors.white70,
                                size: 20,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Text(
                                'Updated 2 hours ago',
                                style: GoogleFonts.quicksand(
                                  color: Colors.white54,
                                  fontSize: 11.5,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  gradient: AppColors.bannerGradient,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: 14,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Selected',
                                      style: GoogleFonts.quicksand(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Players Available header
                    Row(
                      children: [
                        Text(
                          'Players Available',
                          style: GoogleFonts.quicksand(
                            color: Colors.white70,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${_selectedIds.length}/${widget.requiredPlayers}',
                          style: GoogleFonts.quicksand(
                            color: AppColors.mintGreen,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    for (final p in _players) _buildPlayerTile(p),
                  ],
                ),
              ),

              // Submit Team CTA
              Padding(
                padding: const EdgeInsets.fromLTRB(36, 8, 36, 18),
                child: GestureDetector(
                  onTap: _submitTeam,
                  child: Container(
                    width: double.infinity,
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: AppColors.bannerGradient,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF7A1E).withValues(alpha: 0.4),
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Text(
                      'Submit Team',
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerTile(Map<String, String> player) {
    final id = player['id']!;
    final name = player['name']!;
    final role = player['role']!;
    final selected = _selectedIds.contains(id);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF141820),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF2A241C),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _initials(name),
              style: GoogleFonts.quicksand(
                color: AppColors.amberAccent,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.quicksand(
                    color: Colors.white,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  role,
                  style: GoogleFonts.quicksand(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _togglePlayer(id),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: selected ? AppColors.bannerGradient : null,
                color: selected ? null : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: selected
                    ? null
                    : Border.all(color: AppColors.glassBorderStrong),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected) ...[
                    const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    selected ? 'Selected' : 'Select',
                    style: GoogleFonts.quicksand(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
