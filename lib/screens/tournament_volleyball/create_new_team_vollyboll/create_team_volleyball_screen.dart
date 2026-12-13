import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:sporto/core/constants/app_colors.dart';
import 'package:sporto/core/globalefunction/global_functions.dart';
import 'package:sporto/core/widgets/glass_back_button.dart';
import 'package:sporto/models/team_player_info.dart';
import 'package:sporto/screens/auth/providers/auth_provider.dart';
import 'package:sporto/screens/onboarding/widgets/profile_photo_picker.dart';
import 'package:sporto/screens/onboarding/widgets/profile_text_field.dart';
import 'package:sporto/screens/team/widgets/add_player_sheet.dart';
import 'package:sporto/screens/team/widgets/player_entry_card.dart';
import 'package:sporto/screens/team/widgets/remove_player_dialog.dart';
import '../dummy_volleyball_data.dart';
import 'team_created_volleyball_screen.dart';

/// Form for building out a volleyball team's squad: name, sport, logo, and
/// players, then continuing to [VolleyballTeamCreatedScreen].
/// Currently operates in local/demo mode matching [VolleyballTeamSelectedScreen].
class VolleyballCreateTeamScreen extends StatefulWidget {
  const VolleyballCreateTeamScreen({
    super.key,
    this.initialTeamName,
    this.initialPlayers,
    this.existingTeamId,
    this.isEditMode = false,
    this.maxPlayers = 5,
    this.tournament,
    this.popCountOnDone,
    this.openTeamSelectionOnDone = false,
    this.onTeamCreated,
  });

  final String? initialTeamName;
  final List<TeamPlayerInfo>? initialPlayers;
  final int? existingTeamId;
  final bool isEditMode;
  final int maxPlayers;
  final Map<String, dynamic>? tournament;
  final int? popCountOnDone;
  final bool openTeamSelectionOnDone;
  final void Function(String teamName, List<TeamPlayerInfo> players)?
      onTeamCreated;

  @override
  State<VolleyballCreateTeamScreen> createState() =>
      _VolleyballCreateTeamScreenState();
}

class _VolleyballCreateTeamScreenState
    extends State<VolleyballCreateTeamScreen> {
  late final TextEditingController _teamNameController = TextEditingController(
    text: widget.initialTeamName ?? '',
  );

  final List<TeamPlayerInfo> _players = [];

  final List<Map<String, dynamic>> _sports = const [
    {'id': 2, 'name': 'Volleyball'},
    {'id': 3, 'name': 'Beach Volleyball'},
    {'id': 4, 'name': 'Indoor Volleyball'},
  ];

  late Map<String, dynamic> _selectedSport;

  bool _hasPickedLogo = false;
  bool _isUploadingLogo = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedSport = _sports.first;
    _teamNameController.addListener(_handleTeamNameChanged);

    // Pre-populate existing players (when completing an incomplete team) or
    // add logged-in user as captain by default.
    if (widget.initialPlayers != null && widget.initialPlayers!.isNotEmpty) {
      _players.addAll(widget.initialPlayers!);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final authProvider = context.read<AuthProvider>();
        final userMap =
            authProvider.checkResponse?['user'] as Map<String, dynamic>?;
        final profileMap = userMap?['profile'] as Map<String, dynamic>?;

        final fullName =
            (profileMap?['full_name'] ?? userMap?['name'])?.toString().trim();
        final phone = userMap?['mobile_number']?.toString() ?? '9876543210';

        setState(() {
          _players.add(
            TeamPlayerInfo(
              name: (fullName != null && fullName.isNotEmpty)
                  ? fullName
                  : 'Demo Captain',
              phone: phone,
              isCaptain: true,
            ),
          );
        });
      });
    }
  }

  Future<void> _pickLogo() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 60,
      maxWidth: 800,
      maxHeight: 800,
    );

    if (pickedFile != null && mounted) {
      setState(() => _isUploadingLogo = true);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;
      setState(() {
        _hasPickedLogo = true;
        _isUploadingLogo = false;
      });
    }
  }

  void _handleTeamNameChanged() => setState(() {});

  void _addPlayer({bool asCaptain = false}) {
    if (_players.length >= widget.maxPlayers) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      builder: (_) => AddPlayerSheet(
        playerNumber: asCaptain ? 1 : _players.length + 1,
        onSend: (name, phone) {
          setState(
            () => _players.add(
              TeamPlayerInfo(name: name, phone: phone, isCaptain: asCaptain),
            ),
          );
        },
      ),
    );
  }

  void _editPlayer(int index) {
    final player = _players[index];
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      builder: (_) => AddPlayerSheet(
        playerNumber: index + 1,
        isEdit: true,
        initialName: player.name,
        initialPhone: player.phone,
        onSend: (name, phone) {
          setState(
            () => _players[index] = TeamPlayerInfo(
              name: name,
              phone: phone,
              isCaptain: player.isCaptain,
            ),
          );
        },
      ),
    );
  }

  Future<void> _removePlayer(int index) async {
    if (_players[index].isCaptain) return;
    final player = _players[index];
    final teamName = _teamNameController.text.trim().isEmpty
        ? 'your team'
        : _teamNameController.text.trim();
    final confirmed = await RemovePlayerDialog.show(
      context,
      playerName: player.name,
      teamName: teamName,
    );
    if (confirmed && mounted) {
      setState(() => _players.removeAt(index));
    }
  }

  Future<void> _handleSaveTeam() async {
    if (!_isSquadFull || !_isTeamReady || _isSaving) return;

    setState(() => _isSaving = true);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: AppColors.mintGreen),
      ),
    );

    // Demo delay (replace with real createTeam + inviteTeamPlayersList API)
    await Future<void>.delayed(const Duration(milliseconds: 400));

    if (!mounted) return;
    Navigator.of(context).pop(); // Close loading dialog

    final teamName = _teamNameController.text.trim();
    final savedPlayers = List<TeamPlayerInfo>.from(_players);

    VolleyballTeamStore.saveTeam(
      existingTeamId: widget.existingTeamId,
      teamName: teamName,
      players: savedPlayers,
    );
    widget.onTeamCreated?.call(teamName, savedPlayers);

    MCP.showMessage(
      context,
      widget.existingTeamId != null
          ? 'Volleyball team updated successfully!'
          : 'Volleyball team created successfully!',
      backgroundColor: Colors.green.shade600,
      icon: Icons.check_circle_rounded,
    );

    if (widget.isEditMode) {
      Navigator.of(context).pop();
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => VolleyballTeamCreatedScreen(
          players: savedPlayers,
          popCount: widget.popCountOnDone ?? (widget.tournament != null ? 2 : 1),
          openTeamSelectionOnDone: widget.openTeamSelectionOnDone,
          tournament: widget.tournament,
        ),
      ),
    );
  }

  bool get _isSquadFull => _players.length >= widget.maxPlayers;

  bool get _isTeamReady => _teamNameController.text.trim().isNotEmpty;

  @override
  void dispose() {
    _teamNameController.removeListener(_handleTeamNameChanged);
    _teamNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.authBackgroundBottom,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.authBackgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  children: [
                    GlassBackButton(onTap: () => Navigator.of(context).pop()),
                    const SizedBox(width: 14),
                    Text(
                      widget.isEditMode ? 'Edit Team' : 'Create New Team',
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
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                  children: [
                    Text(
                      '${widget.maxPlayers} Players Per Team',
                      style: GoogleFonts.quicksand(
                        color: AppColors.mintGreen,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Build your volleyball team. Play together.',
                      style: GoogleFonts.quicksand(
                        color: Colors.white54,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 26),
                    ProfileTextField(
                      label: 'Team Name',
                      hint: 'Enter your team name',
                      controller: _teamNameController,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Select Sport',
                      style: GoogleFonts.quicksand(
                        color: Colors.white60,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.glassFillLighter,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.glassBorder),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<Map<String, dynamic>>(
                          value: _selectedSport,
                          dropdownColor: const Color(0xFF1C1C1E),
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Colors.white60,
                          ),
                          style: GoogleFonts.quicksand(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                          isExpanded: true,
                          items: _sports.map((sport) {
                            return DropdownMenuItem<Map<String, dynamic>>(
                              value: sport,
                              child: Text(sport['name']?.toString() ?? ''),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedSport = val);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Team Logo or Photo',
                      style: GoogleFonts.quicksand(
                        color: Colors.white60,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ProfilePhotoPicker(
                      hasPhoto: _hasPickedLogo,
                      isUploading: _isUploadingLogo,
                      onUpload: _pickLogo,
                      onClear: () {
                        setState(() => _hasPickedLogo = false);
                      },
                    ),
                    const SizedBox(height: 16),
                    for (var i = 0; i < _players.length; i++) ...[
                      Row(
                        children: [
                          Text(
                            _players[i].isCaptain
                                ? 'Player ${i + 1} Captain'
                                : 'Player ${i + 1}',
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.mintGreen.withValues(
                                alpha: 0.16,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.mintGreen.withValues(
                                  alpha: 0.4,
                                ),
                              ),
                            ),
                            child: Text(
                              'Active',
                              style: GoogleFonts.quicksand(
                                color: AppColors.mintGreen,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      PlayerEntryCard(
                        player: _players[i],
                        onEdit: () => _editPlayer(i),
                        onRemove: () => _removePlayer(i),
                      ),
                      const SizedBox(height: 16),
                    ],
                    Row(
                      children: [
                        if (_isSquadFull) ...[
                          const Icon(
                            Icons.check_rounded,
                            color: AppColors.mintGreen,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          '${_players.length}/${widget.maxPlayers}',
                          style: GoogleFonts.quicksand(
                            color: Colors.white54,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (_isSquadFull) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.mintGreen.withValues(
                                alpha: 0.16,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.mintGreen.withValues(
                                  alpha: 0.4,
                                ),
                              ),
                            ),
                            child: Text(
                              'Team Completed',
                              style: GoogleFonts.quicksand(
                                color: AppColors.mintGreen,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                        const Spacer(),
                        if (!_isSquadFull)
                          GestureDetector(
                            onTap: _addPlayer,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.primaryLight.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.add_rounded,
                                    color: AppColors.primaryLight,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Add New Player',
                                    style: GoogleFonts.quicksand(
                                      color: AppColors.primaryLight,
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
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: GestureDetector(
                  onTap: _isSquadFull && _isTeamReady ? _handleSaveTeam : null,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    width: double.infinity,
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: (_isSquadFull && _isTeamReady)
                          ? AppColors.bannerGradient
                          : null,
                      color: (_isSquadFull && _isTeamReady)
                          ? null
                          : AppColors.glassFillLighter,
                      borderRadius: BorderRadius.circular(16),
                      border: (_isSquadFull && _isTeamReady)
                          ? null
                          : Border.all(color: AppColors.glassBorder),
                      boxShadow: (_isSquadFull && _isTeamReady)
                          ? [
                              BoxShadow(
                                color: const Color(
                                  0xFFFF7A1E,
                                ).withValues(alpha: 0.4),
                                blurRadius: 22,
                                offset: const Offset(0, 10),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      widget.isEditMode ? 'Save Changes' : 'Save Team',
                      style: GoogleFonts.quicksand(
                        color: (_isSquadFull && _isTeamReady)
                            ? Colors.white
                            : Colors.white38,
                        fontSize: 15.5,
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
}
