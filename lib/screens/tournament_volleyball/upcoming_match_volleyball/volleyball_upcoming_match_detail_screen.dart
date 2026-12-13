import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sporto/core/constants/app_colors.dart';
import 'package:sporto/core/globalefunction/global_functions.dart';
import 'package:sporto/core/widgets/glass_back_button.dart';
import '../dummy_volleyball_data.dart';
import 'volleyball_upcoming_select_squad_screen.dart';

/// Upcoming volleyball match detail screen.
/// - Before squad submission: shows the "Start Match" button (tapping opens
///   [VolleyballUpcomingSelectSquadScreen]).
/// - After squad submission (or when opened with [showOtp] = true): reveals
///   the "Start Match OTP" card (`220788`) to share with the referee.
class VolleyballUpcomingMatchDetailScreen extends StatefulWidget {
  const VolleyballUpcomingMatchDetailScreen({
    super.key,
    required this.item,
    this.initialShowOtp = false,
  });

  final VolleyballMatchItem item;
  final bool initialShowOtp;

  @override
  State<VolleyballUpcomingMatchDetailScreen> createState() =>
      _VolleyballUpcomingMatchDetailScreenState();
}

class _VolleyballUpcomingMatchDetailScreenState
    extends State<VolleyballUpcomingMatchDetailScreen> {
  static const String _matchOtp = '220788';
  late bool _showOtp = widget.initialShowOtp;

  Future<void> _handleStartMatch() async {
    final submitted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => VolleyballUpcomingSelectSquadScreen(item: widget.item),
      ),
    );
    if (submitted == true && mounted) {
      setState(() => _showOtp = true);
      MCP.showMessage(
        context,
        'Team submitted! Share the OTP with your referee.',
        backgroundColor: Colors.green.shade600,
        icon: Icons.check_circle_rounded,
      );
    }
  }

  void _handleCancelBooking() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151923),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        title: Text(
          'Cancel Booking?',
          style: GoogleFonts.quicksand(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Are you sure you want to cancel this upcoming match booking?',
          style: GoogleFonts.quicksand(color: Colors.white70, fontSize: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Keep',
              style: GoogleFonts.quicksand(color: Colors.white54),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
              MCP.showMessage(
                context,
                'Booking cancelled.',
                backgroundColor: Colors.redAccent.shade400,
              );
            },
            child: Text(
              'Cancel Booking',
              style: GoogleFonts.quicksand(
                color: Colors.redAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.item;

    return Scaffold(
      backgroundColor: const Color(0xFF090D12),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  GlassBackButton(onTap: () => Navigator.of(context).pop()),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.tournamentTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.quicksand(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: Colors.white54,
                              size: 13,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                '${m.venue}  ·  8 Aug Today',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.quicksand(
                                  color: Colors.white54,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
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

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                children: [
                  _buildTournamentSummaryCard(m),
                  const SizedBox(height: 14),
                  _buildMatchupCountdownCard(m),
                  const SizedBox(height: 14),
                  _buildYourTeamCard(m),
                  const SizedBox(height: 14),
                  _buildRefereeCard(m),
                  const SizedBox(height: 14),
                  _buildLocationCard(),
                  const SizedBox(height: 22),
                  if (_showOtp)
                    _buildOtpCard()
                  else
                    _buildStartMatchButton(),
                  const SizedBox(height: 16),
                  Center(
                    child: GestureDetector(
                      onTap: _handleCancelBooking,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF151922),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                        child: Text(
                          'Cancel Booking',
                          style: GoogleFonts.quicksand(
                            color: Colors.white60,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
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

  Widget _buildTournamentSummaryCard(VolleyballMatchItem m) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B1B28), Color(0xFF141822)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                m.timeLabel,
                style: GoogleFonts.quicksand(
                  color: const Color(0xFF59B7FF),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A3127),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  m.roundLabel,
                  style: GoogleFonts.quicksand(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2B1E1B),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Upcoming',
                  style: GoogleFonts.quicksand(
                    color: const Color(0xFFE07D54),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF1D2726),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  m.initials,
                  style: GoogleFonts.quicksand(
                    color: const Color(0xFF4BE082),
                    fontSize: 14.5,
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
                      m.tournamentTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Text(
                          'Volleyball',
                          style: GoogleFonts.quicksand(
                            color: const Color(0xFFF5A623),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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
                            m.venue,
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
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMatchupCountdownCard(VolleyballMatchItem m) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF14151D),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF42261E),
                  Color(0xFF183123),
                  Color(0xFF34391A),
                ],
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    m.teamA,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.quicksand(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    'Vs',
                    style: GoogleFonts.quicksand(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    m.teamB,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: GoogleFonts.quicksand(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.quicksand(
                  color: const Color(0xFFB55EC4),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                children: const [
                  TextSpan(text: 'Match Starts in '),
                  TextSpan(
                    text: '1h 30m',
                    style: TextStyle(
                      color: Color(0xFFD964E8),
                      fontWeight: FontWeight.w800,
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

  Widget _buildYourTeamCard(VolleyballMatchItem m) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF121620),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Team',
            style: GoogleFonts.quicksand(
              color: Colors.white54,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  m.teamA,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.quicksand(
                    color: Colors.white,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(
                Icons.check_rounded,
                color: Color(0xFF46E67A),
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                "You're playing",
                style: GoogleFonts.quicksand(
                  color: const Color(0xFF46E67A),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRefereeCard(VolleyballMatchItem m) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF211424),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFC45AD4).withValues(alpha: 0.22),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Referee',
                style: GoogleFonts.quicksand(
                  color: Colors.white54,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF132A22),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF46E67A).withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      color: Color(0xFF46E67A),
                      size: 13,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Confirmed',
                      style: GoogleFonts.quicksand(
                        color: const Color(0xFF46E67A),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF332138),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: Colors.white70,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.refereeName,
                    style: GoogleFonts.quicksand(
                      color: const Color(0xFFD964E8),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Volleyball',
                    style: GoogleFonts.quicksand(
                      color: const Color(0xFF46E67A),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1B17),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF144B37)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Match Location  ·  8.4 km',
                  style: GoogleFonts.quicksand(
                    color: Colors.white54,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: Color(0xFF46E67A),
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'ABC Sports Arena, Madhapur, Hyderabad',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.quicksand(
                          color: Colors.white70,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFF222418),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.navigation_rounded,
              color: AppColors.amberAccent,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartMatchButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: GestureDetector(
        onTap: _handleStartMatch,
        child: Container(
          height: 54,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF66C7FF),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF66C7FF).withValues(alpha: 0.35),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Text(
            'Start Match',
            style: GoogleFonts.quicksand(
              color: const Color(0xFF090D12),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOtpCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1621),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFF59B7FF).withValues(alpha: 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF59B7FF).withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Start Match OTP',
            style: GoogleFonts.quicksand(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Share this OTP with your referee to start the Match.',
            textAlign: TextAlign.center,
            style: GoogleFonts.quicksand(
              color: Colors.white54,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: () {
              Clipboard.setData(const ClipboardData(text: _matchOtp));
              MCP.showMessage(
                context,
                'OTP $_matchOtp copied!',
                backgroundColor: Colors.green.shade600,
              );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF141F2D),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                _matchOtp,
                style: GoogleFonts.quicksand(
                  color: const Color(0xFF66C7FF),
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 6,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
