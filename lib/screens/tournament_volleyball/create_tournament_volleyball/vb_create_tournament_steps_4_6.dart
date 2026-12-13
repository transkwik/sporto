import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sporto/core/constants/app_colors.dart';
import '../tournament_overview_volleyball/vb_overview_common.dart';
import 'create_volleyball_tournament_model.dart';
import 'vb_create_tournament_steps_1_3.dart';

// =============================================================================
// STEP 4: Venue Setup & Schedule + Venue Details Bottom Sheet
// =============================================================================
class VbCreateStep4Venues extends StatelessWidget {
  const VbCreateStep4Venues({
    super.key,
    required this.draft,
    required this.onChanged,
    required this.onContinue,
  });

  final VbCreateTournamentDraft draft;
  final VoidCallback onChanged;
  final VoidCallback onContinue;

  Future<void> _openVenueSheet(BuildContext context, int venueIndex) async {
    final venue = draft.venues[venueIndex];
    final nameCtrl = TextEditingController(text: venue.name);
    final locCtrl = TextEditingController(text: venue.location);
    final capCtrl = TextEditingController(text: venue.dailyCapacity);
    String groundType = venue.groundType;
    DateTime? date = venue.date;
    TimeOfDay? time = venue.startTime;

    final addNext = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF151923),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final dateLabel = date != null
              ? DateFormat('dd MMM yyyy').format(date!)
              : 'Select date';
          final timeLabel = time != null
              ? '${(time!.hourOfPeriod == 0 ? 12 : time!.hourOfPeriod).toString().padLeft(2, '0')}:${time!.minute.toString().padLeft(2, '0')} ${time!.period == DayPeriod.am ? 'AM' : 'PM'}'
              : 'Select time';

          void persist() {
            venue.name = nameCtrl.text.trim();
            venue.location = locCtrl.text.trim();
            venue.dailyCapacity = capCtrl.text.trim();
            venue.groundType = groundType;
            venue.date = date;
            venue.startTime = time;
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(
              18,
              18,
              18,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Venue ${venue.index}',
                              style: vbText(
                                17,
                                color: VbColors.blue,
                                weight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${draft.roundLabelForVenue(venueIndex)}  ·  ${draft.matchesForVenue(venueIndex)} Matches',
                              style: vbText(
                                12.5,
                                color: Colors.white54,
                                weight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(ctx, false),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: const Color(0xFF202533),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            color: Colors.white70,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _sheetField('Venue Name', 'e.g. Hyderabad Indoor Arena', nameCtrl),
                  const SizedBox(height: 14),
                  _sheetField('Location', 'e.g. Kondapur, Hyderabad', locCtrl),
                  const SizedBox(height: 14),
                  _sheetField(
                    'Daily Match Capacity',
                    'e.g. 20',
                    capCtrl,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 14),
                  Text('Ground Type', style: vbText(12.5, color: Colors.white70, weight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _groundPill(
                        'Indoor',
                        groundType == 'Indoor',
                        () => setModalState(() => groundType = 'Indoor'),
                      ),
                      const SizedBox(width: 10),
                      _groundPill(
                        'Outdoor',
                        groundType == 'Outdoor',
                        () => setModalState(() => groundType = 'Outdoor'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: VbPickerFieldBox(
                          label: 'Date',
                          value: dateLabel,
                          isPlaceholder: date == null,
                          onTap: () async {
                            final now = DateTime.now();
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: date ?? now.add(const Duration(days: 7)),
                              firstDate: now,
                              lastDate: DateTime(now.year + 3),
                            );
                            if (picked != null) {
                              setModalState(() => date = picked);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: VbPickerFieldBox(
                          label: 'Start Time',
                          value: timeLabel,
                          isPlaceholder: time == null,
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: ctx,
                              initialTime: time ?? const TimeOfDay(hour: 9, minute: 0),
                            );
                            if (picked != null) {
                              setModalState(() => time = picked);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: GestureDetector(
                          onTap: () {
                            persist();
                            Navigator.pop(ctx, false);
                          },
                          child: Container(
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFF202533),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text('Save', style: vbText(14.5, weight: FontWeight.w700)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: GestureDetector(
                          onTap: () {
                            persist();
                            Navigator.pop(ctx, true);
                          },
                          child: Container(
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFF66C7FF),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              'Save & Add Next',
                              style: vbText(
                                14.5,
                                color: const Color(0xFF0A1018),
                                weight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    nameCtrl.dispose();
    locCtrl.dispose();
    capCtrl.dispose();
    onChanged();

    if (addNext == true && context.mounted) {
      draft.multipleVenues = true;
      draft.venues.add(VbVenueDraft(index: draft.venues.length + 1));
      onChanged();
      await _openVenueSheet(context, draft.venues.length - 1);
    }
  }

  Widget _sheetField(
    String label,
    String hint,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: vbText(12.5, color: Colors.white70, weight: FontWeight.w500)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: vbText(13.5),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: vbText(13, color: Colors.white30, weight: FontWeight.w500),
            filled: true,
            fillColor: const Color(0xFF1A1F2B),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: VbColors.blue),
            ),
          ),
        ),
      ],
    );
  }

  Widget _groundPill(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF13221C) : const Color(0xFF1A1F2B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? VbColors.green.withValues(alpha: 0.45)
                : Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: vbText(
                13,
                color: selected ? VbColors.green : Colors.white54,
                weight: FontWeight.w700,
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              const Icon(Icons.check_rounded, color: VbColors.green, size: 15),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Text(
          'Venue Setup & Schedule',
          style: vbText(17, color: VbColors.green, weight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Where will the tournament be played?',
          style: vbText(12.5, color: Colors.white54, weight: FontWeight.w500),
        ),
        const SizedBox(height: 16),
        VbBracketPreviewCard(stages: draft.bracketStages),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tournament Format', style: vbText(15.5, weight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    draft.multipleVenues ? 'Multiple Venues' : 'Single Venue',
                    style: vbText(12.5, color: VbColors.green),
                  ),
                ],
              ),
            ),
            VbPickerLink(
              label: 'Change Venue',
              onTap: () => showVbOptionSheet(
                context: context,
                title: 'Venue Mode',
                options: const ['Single Venue', 'Multiple Venues'],
                selected: draft.multipleVenues ? 'Multiple Venues' : 'Single Venue',
                onSelected: (v) {
                  draft.multipleVenues = v == 'Multiple Venues';
                  onChanged();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (int i = 0; i < draft.venues.length; i++) ...[
          GestureDetector(
            onTap: () => _openVenueSheet(context, i),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: vbCardDecoration(radius: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    draft.venues[i].name.isNotEmpty
                        ? 'Venue ${draft.venues[i].index} · ${draft.venues[i].name}'
                        : 'Venue ${draft.venues[i].index}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: vbText(15.5, color: VbColors.blue, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              draft.roundLabelForVenue(i),
                              style: vbText(14, color: Colors.white70, weight: FontWeight.w600),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              draft.venues[i].location.isNotEmpty
                                  ? '${draft.matchesForVenue(i)} Matches · ${draft.venues[i].location}'
                                  : '${draft.matchesForVenue(i)} Matches',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: vbText(12, color: Colors.white38, weight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        draft.venues[i].hasDetails
                            ? 'Edit Details >'
                            : 'Add Venue Details >',
                        style: vbText(12.5, color: VbColors.blue, weight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: () {
              draft.multipleVenues = true;
              draft.venues.add(VbVenueDraft(index: draft.venues.length + 1));
              onChanged();
              _openVenueSheet(context, draft.venues.length - 1);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF121824),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: VbColors.blue.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add_rounded, color: VbColors.blue, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Add another venue',
                    style: vbText(12.5, color: VbColors.blue, weight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 28),
        VbCreatePrimaryButton(label: 'Continue', onTap: onContinue),
      ],
    );
  }
}

// =============================================================================
// STEP 5: Budget & Registration
// =============================================================================
class VbCreateStep5Budget extends StatelessWidget {
  const VbCreateStep5Budget({
    super.key,
    required this.draft,
    required this.onChanged,
    required this.onContinue,
  });

  final VbCreateTournamentDraft draft;
  final VoidCallback onChanged;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Text(
          'Budget & Registration',
          style: vbText(17, color: VbColors.green, weight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Set entry fees, prize money and registration details.',
          style: vbText(12.5, color: Colors.white54, weight: FontWeight.w500),
        ),
        const SizedBox(height: 18),
        Text('Registration Type', style: vbText(13, color: Colors.white70)),
        const SizedBox(height: 10),
        Row(
          children: [
            _radioOption(
              label: 'Paid',
              selected: draft.isPaid,
              onTap: () {
                draft.isPaid = true;
                onChanged();
              },
            ),
            const SizedBox(width: 48),
            _radioOption(
              label: 'Free',
              selected: !draft.isPaid,
              onTap: () {
                draft.isPaid = false;
                onChanged();
              },
            ),
          ],
        ),
        if (draft.isPaid) ...[
          const SizedBox(height: 14),
          VbCreateTextField(
            label: 'Entry Fee Per Team',
            hint: 'e.g. ₹400',
            keyboardType: TextInputType.number,
            initialValue: draft.entryFee,
            onChanged: (v) {
              draft.entryFee = v;
              onChanged();
            },
          ),
        ],
        const SizedBox(height: 20),
        Text('Prize Pool', style: vbText(15.5, color: VbColors.blue, weight: FontWeight.w700)),
        const SizedBox(height: 12),

        // Teams Prize Pool card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: vbCardDecoration(radius: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Teams', style: vbText(14, color: VbColors.green, weight: FontWeight.w700)),
              const SizedBox(height: 12),
              VbCreateTextField(
                label: 'Total Prize Money',
                hint: 'e.g. ₹20,000',
                keyboardType: TextInputType.number,
                initialValue: draft.totalPrizeMoney,
                onChanged: (v) {
                  draft.totalPrizeMoney = v;
                  onChanged();
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: VbCreateTextField(
                      label: 'Winner Prize',
                      hint: 'e.g. ₹15,000',
                      keyboardType: TextInputType.number,
                      initialValue: draft.winnerPrize,
                      onChanged: (v) => draft.winnerPrize = v,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: VbCreateTextField(
                      label: 'Runner-up Prize',
                      hint: 'e.g. ₹5,000',
                      keyboardType: TextInputType.number,
                      initialValue: draft.runnerUpPrize,
                      onChanged: (v) => draft.runnerUpPrize = v,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: VbCreateTextField(
                      label: 'Semi-finalists',
                      hint: 'e.g. ₹2,500',
                      keyboardType: TextInputType.number,
                      initialValue: draft.semiFinalistsPrize,
                      onChanged: (v) => draft.semiFinalistsPrize = v,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: VbCreateTextField(
                      label: 'Quarter-finalists',
                      hint: 'e.g. ₹1,000',
                      keyboardType: TextInputType.number,
                      initialValue: draft.quarterFinalistsPrize,
                      onChanged: (v) => draft.quarterFinalistsPrize = v,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // MVP card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: vbCardDecoration(radius: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('MVP', style: vbText(14, color: VbColors.green, weight: FontWeight.w700)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: VbCreateTextField(
                      label: 'MVP 1',
                      hint: 'e.g. ₹2,000',
                      keyboardType: TextInputType.number,
                      initialValue: draft.mvpPrizes[0],
                      onChanged: (v) => draft.mvpPrizes[0] = v,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: VbCreateTextField(
                      label: 'MVP 2',
                      hint: 'e.g. ₹1,500',
                      keyboardType: TextInputType.number,
                      initialValue: draft.mvpPrizes[1],
                      onChanged: (v) => draft.mvpPrizes[1] = v,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: VbCreateTextField(
                      label: 'MVP 3',
                      hint: 'e.g. ₹1,000',
                      keyboardType: TextInputType.number,
                      initialValue: draft.mvpPrizes[2],
                      onChanged: (v) => draft.mvpPrizes[2] = v,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: VbCreateTextField(
                      label: 'MVP 4',
                      hint: 'e.g. ₹500',
                      keyboardType: TextInputType.number,
                      initialValue: draft.mvpPrizes[3],
                      onChanged: (v) => draft.mvpPrizes[3] = v,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Audience Leaderboard card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: vbCardDecoration(radius: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Audience Leaderboard',
                style: vbText(14, color: VbColors.green, weight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < draft.audiencePrizes.length; i++) ...[
                VbCreateTextField(
                  label: 'Prize ${i + 1}',
                  hint: 'e.g. ₹2,000',
                  keyboardType: TextInputType.number,
                  initialValue: draft.audiencePrizes[i],
                  onChanged: (v) => draft.audiencePrizes[i] = v,
                ),
                const SizedBox(height: 10),
              ],
              Align(
                alignment: Alignment.centerRight,
                child: _addSmallBtn('+ Add more', () {
                  draft.audiencePrizes.add('');
                  onChanged();
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Sponsor card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: vbCardDecoration(radius: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sponsor', style: vbText(14, color: VbColors.blue, weight: FontWeight.w700)),
              const SizedBox(height: 12),
              for (int i = 0; i < draft.sponsors.length; i++) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: VbCreateTextField(
                        label: draft.sponsors[i]['label'] ?? 'Sponsor ${i + 1}',
                        hint: 'e.g. ₹5,000',
                        keyboardType: TextInputType.number,
                        initialValue: draft.sponsors[i]['amount'] ?? '',
                        onChanged: (v) {
                          draft.sponsors[i]['amount'] = v;
                          onChanged();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        draft.sponsors.removeAt(i);
                        onChanged();
                      },
                      child: Container(
                        width: 38,
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A1F2B),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Colors.white54,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              Align(
                alignment: Alignment.centerRight,
                child: _addSmallBtn('+ Add More', () {
                  draft.sponsors.add({
                    'label': 'Sponsor ${draft.sponsors.length + 1}',
                    'amount': '',
                  });
                  onChanged();
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Your Earnings live summary
        VbFinancialSummaryCard(title: 'Your Earnings', draft: draft),

        const SizedBox(height: 22),
        VbCreatePrimaryButton(label: 'Continue', onTap: onContinue),
      ],
    );
  }

  Widget _radioOption({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18,
            height: 18,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? VbColors.green : Colors.white38,
                width: 1.5,
              ),
            ),
            child: selected
                ? const DecoratedBox(
                    decoration: BoxDecoration(
                      color: VbColors.green,
                      shape: BoxShape.circle,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: vbText(
              13.5,
              color: selected ? VbColors.green : Colors.white60,
              weight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _addSmallBtn(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF141B29),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: VbColors.blue.withValues(alpha: 0.3)),
        ),
        child: Text(label, style: vbText(12, color: VbColors.blue, weight: FontWeight.w700)),
      ),
    );
  }
}

/// Reusable Financial Summary / Your Earnings card used in Steps 5 & 6.
class VbFinancialSummaryCard extends StatelessWidget {
  const VbFinancialSummaryCard({
    super.key,
    required this.title,
    required this.draft,
  });

  final String title;
  final VbCreateTournamentDraft draft;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1B16),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VbColors.green.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: vbText(14, color: VbColors.green, weight: FontWeight.w700)),
          const SizedBox(height: 12),
          _finRow('Estimated Collection', draft.formatCurrency(draft.estimatedCollection)),
          const SizedBox(height: 8),
          _finRow('Prize Money', '-${draft.formatCurrency(draft.prizeMoneyValue)}'),
          const SizedBox(height: 8),
          _finRow('Platform Fee', draft.formatCurrency(draft.platformFee)),
          const SizedBox(height: 12),
          Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                'Net Earnings',
                style: vbText(13.5, color: AppColors.amberAccent, weight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                draft.formatCurrency(draft.netEarnings),
                style: vbText(14.5, color: AppColors.amberAccent, weight: FontWeight.w800),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _finRow(String label, String value) {
    return Row(
      children: [
        Text(label, style: vbText(12.5, color: Colors.white60, weight: FontWeight.w500)),
        const Spacer(),
        Text(value, style: vbText(12.5, color: Colors.white, weight: FontWeight.w600)),
      ],
    );
  }
}

// =============================================================================
// STEP 6: Review Your Tournament
// =============================================================================
class VbCreateStep6Review extends StatelessWidget {
  const VbCreateStep6Review({
    super.key,
    required this.draft,
    required this.onEditStep,
    required this.onToggleConfirm,
    required this.onBack,
    required this.onSubmit,
  });

  final VbCreateTournamentDraft draft;
  final ValueChanged<int> onEditStep;
  final VoidCallback onToggleConfirm;
  final VoidCallback onBack;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final primaryVenue = draft.venues.first;
    final title = draft.tournamentName.trim().isNotEmpty
        ? draft.tournamentName.trim()
        : 'Beachside Volleyball Cup';
    final sponsor = draft.titleSponsor.trim().isNotEmpty
        ? draft.titleSponsor.trim()
        : 'CoolBreeze Beverages';
    final venueName = primaryVenue.name.trim().isNotEmpty
        ? primaryVenue.name.trim()
        : 'KPHB Indoor Volleyball Arena';
    final location = primaryVenue.location.trim().isNotEmpty
        ? primaryVenue.location.trim()
        : 'Madhapur, Hyderabad';
    final dateStr = draft.startDate != null
        ? DateFormat('dd MMM yyyy').format(draft.startDate!)
        : '03 Aug 2026';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Text(
          'Review Your Tournament',
          style: vbText(17, color: VbColors.green, weight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Review all details before submitting for approval.',
          style: vbText(12.5, color: Colors.white54, weight: FontWeight.w500),
        ),
        const SizedBox(height: 16),

        // Hero card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF231A2C), Color(0xFF161923)],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                draft.tournamentType,
                style: vbText(12, color: AppColors.amberAccent, weight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(title, style: vbText(18, weight: FontWeight.w800)),
              const SizedBox(height: 4),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Presented by: ',
                      style: vbText(12, color: Colors.white54, weight: FontWeight.w500),
                    ),
                    TextSpan(
                      text: sponsor,
                      style: vbText(12, color: VbColors.blue),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, color: VbColors.green, size: 15),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      venueName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: vbText(13, color: VbColors.green),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(dateStr, style: vbText(12.5, color: Colors.white70)),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Tournament Details review card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: vbCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Tournament Details', style: vbText(12.5, color: Colors.white54)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => onEditStep(1),
                    child: Text('Edit →', style: vbText(12.5, color: VbColors.blue)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),
              const SizedBox(height: 12),
              Text('${draft.format} Format', style: vbText(14, weight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(
                '${draft.ballType} · ${draft.setsPerMatch} Sets · ${draft.pointsPerSet} Pts/Set · ${draft.playersPerTeam} Players · ${draft.matchDurationMins} mins Match · ${draft.breakBetweenMatchesMins} mins Buffer',
                style: vbText(12, color: Colors.white54, weight: FontWeight.w500, height: 1.45),
              ),
              const SizedBox(height: 12),
              Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),
              const SizedBox(height: 12),
              VbKeyValueRow(label: 'Maximum Teams', value: '${draft.numberOfTeams}'),
              const SizedBox(height: 8),
              VbKeyValueRow(
                label: 'Registration Fee',
                value: draft.isPaid ? draft.formatCurrency(draft.entryFeeValue) : 'Free',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Venue & Schedule review card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: vbCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Venue & Schedule (${draft.venues.length} ${draft.venues.length == 1 ? 'Venue' : 'Venues'})',
                    style: vbText(12.5, color: Colors.white54),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => onEditStep(3),
                    child: Text('Edit →', style: vbText(12.5, color: VbColors.blue)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Divider(color: Colors.white.withValues(alpha: 0.06), height: 1),
              const SizedBox(height: 12),
              VbKeyValueRow(label: 'Location', value: location),
              const SizedBox(height: 8),
              VbKeyValueRow(
                label: 'Daily Match Capacity',
                value: primaryVenue.dailyCapacity.isNotEmpty
                    ? primaryVenue.dailyCapacity
                    : '20',
              ),
              const SizedBox(height: 8),
              VbKeyValueRow(
                label: 'Max Duration',
                value: '${draft.matchDurationMins} mins',
              ),
              const SizedBox(height: 8),
              VbKeyValueRow(label: 'Tournament Date', value: dateStr),
              const SizedBox(height: 8),
              VbKeyValueRow(
                label: 'Start Time',
                value: primaryVenue.startTime != null
                    ? primaryVenue.formattedTime
                    : '09:00 AM',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        VbFinancialSummaryCard(title: 'Financial Summary', draft: draft),
        const SizedBox(height: 16),

        // Confirmation checkbox
        GestureDetector(
          onTap: onToggleConfirm,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: vbCardDecoration(radius: 14),
            child: Row(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: draft.confirmed ? VbColors.green : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: draft.confirmed ? VbColors.green : Colors.white38,
                      width: 1.5,
                    ),
                  ),
                  child: draft.confirmed
                      ? const Icon(Icons.check_rounded, color: Colors.black, size: 15)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "I confirm that all tournament information is correct and I agree to Sporto's Partner Guidelines.",
                    style: vbText(12, color: Colors.white70, weight: FontWeight.w500, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),

        // Back + Submit for Approval
        Row(
          children: [
            Expanded(
              flex: 2,
              child: GestureDetector(
                onTap: onBack,
                child: Container(
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1F2B),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                  ),
                  child: Text('Back', style: vbText(15, color: Colors.white70, weight: FontWeight.w700)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 4,
              child: VbCreatePrimaryButton(
                label: 'Submit for Approval',
                enabled: draft.confirmed,
                onTap: onSubmit,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
