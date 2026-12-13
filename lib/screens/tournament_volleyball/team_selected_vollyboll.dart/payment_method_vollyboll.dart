import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sporto/core/constants/app_colors.dart';
import 'package:sporto/core/widgets/glass_back_button.dart';
import 'package:sporto/screens/payment/widgets/payment_method_tabs.dart';
import 'package:sporto/screens/payment/widgets/payment_option_tile.dart';
import 'tournament_registered_volleyball_screen.dart';

/// Payment Method screen for the Volleyball tournament registration flow.
/// Shown after tapping "Team Ready" on [VolleyballTeamSelectedScreen].
class VolleyballPaymentMethodScreen extends StatefulWidget {
  const VolleyballPaymentMethodScreen({
    super.key,
    required this.tournament,
    required this.team,
    required this.selectedPlayerIds,
  });

  final Map<String, dynamic> tournament;
  final Map<String, dynamic> team;
  final List<int> selectedPlayerIds;

  @override
  State<VolleyballPaymentMethodScreen> createState() =>
      _VolleyballPaymentMethodScreenState();
}

class _VolleyballPaymentMethodScreenState
    extends State<VolleyballPaymentMethodScreen> {
  int _tabIndex = 1;
  int _selectedOption = 0;
  bool _paying = false;

  int get _registrationFee {
    final raw = widget.tournament['registration_fee']?.toString() ?? '999';
    final digits = RegExp(r'\d+').firstMatch(raw)?.group(0);
    return int.tryParse(digits ?? '') ?? 999;
  }

  int get _platformFee {
    final raw = widget.tournament['platform_fee']?.toString() ?? '';
    final parsed = int.tryParse(raw) ?? 0;
    return parsed > 0 ? parsed : 15;
  }

  int get _total => _registrationFee + _platformFee;

  Future<void> _pay() async {
    if (_paying) return;
    setState(() => _paying = true);

    // Demo payment processing delay
    await Future<void>.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;
    setState(() => _paying = false);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => VolleyballTournamentRegisteredScreen(
          tournament: widget.tournament,
          team: widget.team,
          selectedPlayerIds: widget.selectedPlayerIds,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sport = widget.tournament['sport']?.toString() ?? 'Volleyball';
    final title =
        widget.tournament['name']?.toString() ?? 'Beachside Volleyball Rally';
    final location = widget.tournament['location']?.toString() ??
        'ABC Sports Arena, Madhapur, Hyderabad';
    final startDate = widget.tournament['start_date']?.toString() ?? '';
    final startTime = widget.tournament['start_time']?.toString() ?? '';
    final scheduleLabel = (startDate.isNotEmpty && startTime.isNotEmpty)
        ? '$startDate, $startTime'
        : 'Tomorrow, 06:30 PM';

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
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    GlassBackButton(
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Payment Method',
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
                  children: [
                    _VolleyballPaymentBanner(
                      sport: sport,
                      scheduleLabel: scheduleLabel,
                      title: title,
                      location: location,
                    ),
                    const SizedBox(height: 16),
                    _FeeCard(
                      registrationFee: _registrationFee,
                      platformFee: _platformFee,
                      total: _total,
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Select Your Payment Method',
                      style: GoogleFonts.quicksand(
                        color: Colors.white54,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 14),
                    PaymentMethodTabs(
                      selectedIndex: _tabIndex,
                      onSelect: (i) => setState(() => _tabIndex = i),
                    ),
                    const SizedBox(height: 18),
                    PaymentOptionTile(
                      label: 'G Pay',
                      selected: _selectedOption == 0,
                      onTap: () => setState(() => _selectedOption = 0),
                    ),
                    const SizedBox(height: 12),
                    PaymentOptionTile(
                      label: 'Add UPI',
                      trailing: PaymentOptionTrailing.add,
                      onTap: () =>
                          _showDemoMessage('UPI adding is disabled in demo mode.'),
                    ),
                    const SizedBox(height: 12),
                    PaymentOptionTile(
                      label: 'Add New Wallet',
                      trailing: PaymentOptionTrailing.add,
                      onTap: () => _showDemoMessage(
                        'Wallet adding is disabled in demo mode.',
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(44, 8, 44, 20),
                child: GestureDetector(
                  onTap: _paying ? null : _pay,
                  child: Container(
                    width: double.infinity,
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: AppColors.bannerGradient,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF8A1E)
                              .withValues(alpha: 0.35),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: _paying
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Pay ₹$_total',
                            style: GoogleFonts.quicksand(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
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

  void _showDemoMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF252A33),
        ),
      );
  }
}

class _VolleyballPaymentBanner extends StatelessWidget {
  const _VolleyballPaymentBanner({
    required this.sport,
    required this.scheduleLabel,
    required this.title,
    required this.location,
  });

  final String sport;
  final String scheduleLabel;
  final String title;
  final String location;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2D5B2F),
            Color(0xFF476926),
            Color(0xFF5A7324),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF7FA63C).withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                sport,
                style: GoogleFonts.quicksand(
                  color: const Color(0xFFD6CE3F),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                scheduleLabel,
                style: GoogleFonts.quicksand(
                  color: Colors.white70,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: GoogleFonts.quicksand(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: Colors.white60,
                size: 16,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.quicksand(
                    color: Colors.white60,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeeCard extends StatelessWidget {
  const _FeeCard({
    required this.registrationFee,
    required this.platformFee,
    required this.total,
  });

  final int registrationFee;
  final int platformFee;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        color: const Color(0xFF161A22),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        children: [
          _row('Registration Fee', '₹$registrationFee'),
          const SizedBox(height: 12),
          _row('Platform Fee', '₹$platformFee'),
          const SizedBox(height: 14),
          const Divider(
            color: Color(0xFF2A2E38),
            height: 1,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                'Total',
                style: GoogleFonts.quicksand(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '$total',
                style: GoogleFonts.quicksand(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      children: [
        Text(
          label,
          style: GoogleFonts.quicksand(
            color: Colors.white54,
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: GoogleFonts.quicksand(
            color: Colors.white,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
