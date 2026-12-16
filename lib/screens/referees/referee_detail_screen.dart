import 'package:sporto/screens/referees/providers/referee_booking_provider.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';
import '../../models/referee_info.dart';
import 'referee_booking_summary_screen.dart';
import 'referee_schedule_screen.dart';
import 'widgets/referee_venue_card.dart';

class RefereeDetailScreen extends StatefulWidget {
  const RefereeDetailScreen({super.key, required this.official, this.draft});

  final RefereeOfficial official;
  final RefereeBookingDraft? draft;

  @override
  State<RefereeDetailScreen> createState() => _RefereeDetailScreenState();
}

class _RefereeDetailScreenState extends State<RefereeDetailScreen> {
  static const _pageBg = Color(0xFF0B0D12);
  static const _mint = Color(0xFF3DDC97);
  static const _card = Color(0xFF141820);
  static const _pricePink = Color(0xFFE056C1);

  late RefereeOfficial _official = widget.official;
  bool _isLoading = false;

  /// Draft from the booking flow, or a default one when opened from the hub.
  RefereeBookingDraft get _bookingDraft =>
      widget.draft ??
      RefereeBookingDraft(
        sport: _official.sport,
        location: _official.preferredCity?.isNotEmpty == true
            ? _official.preferredCity!
            : 'Not found',
        city: _official.preferredCity ?? 'Not found',
      );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fetchRefereeDetails();
    });
  }

  Future<void> _fetchRefereeDetails() async {
    final baseDraft = widget.draft;
    if (baseDraft == null ||
        baseDraft.sportId == null ||
        baseDraft.bookingDate == null ||
        baseDraft.startTime == null ||
        baseDraft.durationMinutes == null) {
      return;
    }

    setState(() => _isLoading = true);
    try {
      final result = await context.read<RefereeBookingProvider>().readOfficial(
        _official.id,
        baseDraft,
      );
      if (mounted) {
        setState(() {
          _official = result;
          _isLoading = false;
        });
      }
    } on FormatException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          action: SnackBarAction(
            label: 'Retry',
            onPressed: () {
              if (mounted) _fetchRefereeDetails();
            },
          ),
        ),
      );
    }
  }

  void _bookReferee() {
    if (_isLoading) return;
    if (_official.available == false) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This referee is unavailable.')),
      );
      return;
    }
    final base = _bookingDraft;
    final next = base.copyWith(
      autoMatch: false,
      official: _official,
      sport: _official.sport.isNotEmpty ? _official.sport : base.sport,
      hourly: _official.priceBookingType != null
          ? _official.priceBookingType!.toUpperCase() != 'DAILY'
          : base.hourly,
      durationMinutes: _official.priceDurationMinutes ?? base.durationMinutes,
      timezone: _official.priceTimezone ?? base.timezone,
    );
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => next.startAt == null
            ? RefereeScheduleScreen(draft: next)
            : RefereeBookingSummaryScreen(draft: next),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final official = _official;
    return Scaffold(
      backgroundColor: _pageBg,
      body: ColoredBox(
        color: _pageBg,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                child: Row(
                  children: [
                    GlassBackButton(onTap: () => Navigator.of(context).pop()),
                    const SizedBox(width: 10),
                    Text(
                      'Referee Profile',
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    if (_isLoading)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.amberAccent,
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.amberAccent,
                  backgroundColor: _card,
                  onRefresh: _fetchRefereeDetails,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    children: [
                      // Referee Header Card
                      Container(
                        padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
                        decoration: BoxDecoration(
                          color: _card,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFF252A33)),
                        ),
                        child: Row(
                          children: [
                            _RoundedSquareAvatar(official: official, size: 52),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    official.name,
                                    style: GoogleFonts.quicksand(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text: official.sport,
                                          style: GoogleFonts.quicksand(
                                            color: _mint,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        TextSpan(
                                          text:
                                              '  •  ${official.experienceYears ?? '—'} yrs  •  ${official.level}',
                                          style: GoogleFonts.quicksand(
                                            color: Colors.white54,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: official.available == true
                                        ? _mint
                                        : Colors.white38,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  official.availabilityLabel,
                                  style: GoogleFonts.quicksand(
                                    color: official.available == true
                                        ? _mint
                                        : Colors.white38,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 3 Stat Boxes
                      Row(
                        children: [
                          Expanded(
                            child: _StatBox(
                              icon: Icons.star_rounded,
                              iconColor: const Color(0xFFE3A93D),
                              value: official.ratingDisplayLabel,
                              label:
                                  '${official.reviewCount ?? '—'} ${official.reviewCount == 1 ? 'review' : 'reviews'}',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _StatBox(
                              value: '${official.matches ?? '—'}',
                              label: 'Matches',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _StatBox(
                              icon: Icons.push_pin_rounded,
                              iconColor: const Color(0xFFE35A4A),
                              value: official.shortDistanceLabel,
                              label: official.distanceStatSubtitle,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // About Card
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        decoration: BoxDecoration(
                          color: _card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF252A33)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'About',
                              style: GoogleFonts.quicksand(
                                color: Colors.white54,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              official.about,
                              style: GoogleFonts.quicksand(
                                color: Colors.white,
                                fontSize: 13.5,
                                height: 1.4,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Pricing Section
                      Text(
                        'Pricing',
                        style: GoogleFonts.quicksand(
                          color: Colors.white54,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF23132C), Color(0xFF15111D)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF6B357B)),
                        ),
                        child: Column(
                          children: [
                            _PriceRow(
                              'Hourly',
                              official.unitAmountLabel ?? '0',
                              valueColor: _pricePink,
                            ),
                            const Divider(color: Color(0xFF3A2444), height: 1),
                            _PriceRow(
                              'Daily',
                              official.dailyBaseFeeLabel ?? '0',
                              valueColor: _pricePink,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Reviews Section
                      Row(
                        children: [
                          Text(
                            'Reviews  •  ',
                            style: GoogleFonts.quicksand(
                              color: Colors.white54,
                              fontSize: 13,
                            ),
                          ),
                          const Icon(
                            Icons.star_rounded,
                            color: Color(0xFFE3A93D),
                            size: 15,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${official.ratingDisplayLabel} ',
                            style: GoogleFonts.quicksand(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '(${official.reviewCount ?? '—'})',
                            style: GoogleFonts.quicksand(
                              color: Colors.white54,
                              fontSize: 13,
                            ),
                          ),
                          if (official.reviews.isNotEmpty) ...[
                            const Spacer(),
                            Text(
                              'View All >',
                              style: GoogleFonts.quicksand(
                                color: const Color(0xFF4EB4E8),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (official.reviews.isEmpty)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                          decoration: BoxDecoration(
                            color: _card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFF252A33)),
                          ),
                          child: Text(
                            'Not found',
                            style: GoogleFonts.quicksand(
                              color: Colors.white54,
                              fontSize: 12.5,
                            ),
                          ),
                        )
                      else
                        for (final review in official.reviews)
                          Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                            decoration: BoxDecoration(
                              color: _card,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFF252A33),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        review.author,
                                        style: GoogleFonts.quicksand(
                                          color: Colors.white,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const Text(
                                      '⭐⭐⭐⭐⭐',
                                      style: TextStyle(fontSize: 11),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '“${review.text}”',
                                  style: GoogleFonts.quicksand(
                                    color: Colors.white54,
                                    fontSize: 12.5,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      const SizedBox(height: 8),
                      RefereeVenueCard(draft: _bookingDraft),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 20),
                child: GestureDetector(
                  onTap: _bookReferee,
                  child: Container(
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: AppColors.bannerGradient,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF7A1E).withValues(alpha: 0.4),
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Text(
                      'Book This Referee',
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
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

class _RoundedSquareAvatar extends StatelessWidget {
  const _RoundedSquareAvatar({required this.official, this.size = 52});

  final RefereeOfficial official;
  final double size;

  @override
  Widget build(BuildContext context) {
    final parts = official.name.trim().split(RegExp(r'\s+'));
    final initials = parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'
        : official.name.isNotEmpty
        ? official.name[0]
        : 'R';
    final fallback = Container(
      width: size,
      height: size,
      color: const Color(0xFF2A241C),
      alignment: Alignment.center,
      child: Text(
        initials.toUpperCase(),
        style: GoogleFonts.quicksand(
          color: AppColors.amberAccent,
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: official.photoUrl != null
          ? Image.network(
              official.photoUrl!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback,
            )
          : fallback,
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    this.icon,
    this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData? icon;
  final Color? iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1D1B18),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2E2820)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: iconColor, size: 15),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.quicksand(
                    color: Colors.white,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.quicksand(color: Colors.white54, fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow(this.label, this.value, {this.valueColor = Colors.white});

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Text(
            label,
            style: GoogleFonts.quicksand(
              color: Colors.white,
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.quicksand(
              color: valueColor,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
