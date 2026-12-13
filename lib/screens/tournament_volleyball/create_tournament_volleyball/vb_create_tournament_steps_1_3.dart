import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sporto/core/constants/app_colors.dart';
import '../tournament_overview_volleyball/vb_overview_common.dart';
import 'create_volleyball_tournament_model.dart';

/// Shared bracket preview card used in Steps 3 & 4.
class VbBracketPreviewCard extends StatelessWidget {
  const VbBracketPreviewCard({super.key, required this.stages});

  final List<String> stages;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1C15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: VbColors.green.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tournament Bracket',
            style: vbText(13.5, color: VbColors.green, weight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (int i = 0; i < stages.length; i++) ...[
                Text(
                  stages[i],
                  style: vbText(12, color: Colors.white70, weight: FontWeight.w600),
                ),
                if (i != stages.length - 1)
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: AppColors.amberAccent,
                    size: 13,
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Shared primary amber CTA button for Create Tournament steps.
class VbCreatePrimaryButton extends StatelessWidget {
  const VbCreatePrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: double.infinity,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: enabled ? AppColors.bannerGradient : null,
          color: enabled ? null : const Color(0xFF1A1F2B),
          borderRadius: BorderRadius.circular(18),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: const Color(0xFFFF7A1E).withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: vbText(
            15.5,
            color: enabled ? Colors.white : Colors.white38,
            weight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// Shared labeled dark text input.
class VbCreateTextField extends StatelessWidget {
  const VbCreateTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.initialValue,
    required this.onChanged,
    this.keyboardType = TextInputType.text,
    this.optional = false,
  });

  final String label;
  final String hint;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final TextInputType keyboardType;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          RichText(
            text: TextSpan(
              style: vbText(12.5, color: Colors.white70, weight: FontWeight.w500),
              children: [
                TextSpan(text: label),
                if (optional)
                  TextSpan(
                    text: ' (Optional)',
                    style: vbText(11.5, color: Colors.white38, weight: FontWeight.w500),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        TextFormField(
          initialValue: initialValue,
          keyboardType: keyboardType,
          onChanged: onChanged,
          style: vbText(13.5),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: vbText(13, color: Colors.white30, weight: FontWeight.w500),
            filled: true,
            fillColor: const Color(0xFF171B24),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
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
              borderSide: const BorderSide(color: VbColors.green),
            ),
          ),
        ),
      ],
    );
  }
}

/// Shared dark tappable date/time picker box.
class VbPickerFieldBox extends StatelessWidget {
  const VbPickerFieldBox({
    super.key,
    this.label,
    required this.value,
    required this.isPlaceholder,
    required this.onTap,
  });

  final String? label;
  final String value;
  final bool isPlaceholder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: vbText(12, color: Colors.white70, weight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
        ],
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: const Color(0xFF171B24),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: vbText(
                13,
                color: isPlaceholder ? Colors.white30 : Colors.white,
                weight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Shared [- | value | +] stepper row.
class VbStepperRow extends StatelessWidget {
  const VbStepperRow({
    super.key,
    required this.label,
    required this.displayValue,
    required this.onDecrement,
    required this.onIncrement,
  });

  final String label;
  final String displayValue;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: vbText(12.5, color: Colors.white70, weight: FontWeight.w500)),
        const SizedBox(height: 8),
        Row(
          children: [
            _stepBtn(Icons.remove_rounded, onDecrement),
            const SizedBox(width: 10),
            Container(
              height: 40,
              constraints: const BoxConstraints(minWidth: 132),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF181C26),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Text(displayValue, style: vbText(13.5, weight: FontWeight.w700)),
            ),
            const SizedBox(width: 10),
            _stepBtn(Icons.add_rounded, onIncrement),
          ],
        ),
      ],
    );
  }

  Widget _stepBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF141822),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Icon(icon, color: Colors.white70, size: 18),
      ),
    );
  }
}

// =============================================================================
// STEP 1: Choose Tournament Type
// =============================================================================
class VbCreateStep1Type extends StatelessWidget {
  const VbCreateStep1Type({
    super.key,
    required this.onSelectType,
  });

  final ValueChanged<String> onSelectType;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Text(
          'Choose Tournament Type',
          style: vbText(17, color: VbColors.green, weight: FontWeight.w700),
        ),
        const SizedBox(height: 18),
        _typeCard(
          title: 'Community Tournament',
          titleColor: AppColors.amberAccent,
          gradient: const [Color(0xFF281F26), Color(0xFF1A1922)],
          bulletsLeft: const ['Independent', 'You Manage Revenue'],
          bulletsRight: const ['Up to 64 Teams', 'Create Instantly'],
          buttonLabel: 'Create Tournament',
          buttonGradient: AppColors.bannerGradient,
          onTap: () => onSelectType('Community Tournament'),
        ),
        const SizedBox(height: 16),
        _typeCard(
          title: 'Mega Championship',
          titleColor: VbColors.blue,
          gradient: const [Color(0xFF251A1C), Color(0xFF163223)],
          bulletsLeft: const ['Official Event', 'Multi Venue'],
          bulletsRight: const ['Featured by Sporto', 'Approval Required'],
          buttonLabel: 'Request to Host',
          buttonGradient: const LinearGradient(
            colors: [Color(0xFF33B96A), Color(0xFF3FD17A)],
          ),
          onTap: () => onSelectType('Mega Championship'),
        ),
      ],
    );
  }

  Widget _typeCard({
    required String title,
    required Color titleColor,
    required List<Color> gradient,
    required List<String> bulletsLeft,
    required List<String> bulletsRight,
    required String buttonLabel,
    required Gradient buttonGradient,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: vbText(17, color: titleColor, weight: FontWeight.w700)),
          const SizedBox(height: 10),
          Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final b in bulletsLeft) ...[
                      Text('•  $b', style: vbText(12.5, color: Colors.white70, weight: FontWeight.w500)),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final b in bulletsRight) ...[
                      Text('•  $b', style: vbText(12.5, color: Colors.white70, weight: FontWeight.w500)),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: onTap,
            child: Container(
              width: double.infinity,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: buttonGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(buttonLabel, style: vbText(15, weight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// STEP 2: Create Community Tournament (Format & Match Settings)
// =============================================================================
class VbCreateStep2Format extends StatelessWidget {
  const VbCreateStep2Format({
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
          'Create ${draft.tournamentType}',
          style: vbText(17, color: VbColors.green, weight: FontWeight.w700),
        ),
        const SizedBox(height: 18),
        Text('Choose Sport', style: vbText(14, color: Colors.white70)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            color: const Color(0xFF141D1A),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: VbColors.green.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Text('Volleyball', style: vbText(14, color: VbColors.green, weight: FontWeight.w700)),
              const Spacer(),
              Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: VbColors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded, color: Colors.black, size: 15),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text('Tournament Variant', style: vbText(14, color: Colors.white70)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _formatOptionCard(
                title: 'Volleyball',
                bullets: const [
                  'Indoor court 6v6',
                  'Standard FIVB net',
                  'Official rules',
                ],
                selected: draft.sportVariant == 'Volleyball',
                onTap: () {
                  draft.sportVariant = 'Volleyball';
                  onChanged();
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _formatOptionCard(
                title: 'Beach Volleyball',
                bullets: const [
                  'Sand court 2v2 / 4v4',
                  'Fast rallies',
                  'Outdoor arena',
                ],
                selected: draft.sportVariant == 'Beach Volleyball',
                onTap: () {
                  draft.sportVariant = 'Beach Volleyball';
                  onChanged();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text('Tournament Format', style: vbText(14, color: Colors.white70)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _formatOptionCard(
                title: 'Knockout',
                bullets: const [
                  'Single elimination.',
                  'Fastest tournament.',
                  'Winner advances.',
                ],
                selected: draft.format == 'Knockout',
                onTap: () {
                  draft.format = 'Knockout';
                  onChanged();
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _formatOptionCard(
                title: 'League + Knockout',
                bullets: const [
                  'League stage first.',
                  'Top teams qualify.',
                  'Best for larger events.',
                ],
                selected: draft.format == 'League + Knockout',
                onTap: () {
                  draft.format = 'League + Knockout';
                  onChanged();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Text('Match Settings', style: vbText(15, weight: FontWeight.w700)),
        const SizedBox(height: 14),
        Text('Ball Type', style: vbText(12.5, color: Colors.white70, weight: FontWeight.w500)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            _choicePill(
              label: 'Natural Leather',
              selected: draft.ballType == 'Natural Leather',
              onTap: () {
                draft.ballType = 'Natural Leather';
                onChanged();
              },
            ),
            _choicePill(
              label: 'PU Leather Ball',
              selected: draft.ballType == 'PU Leather Ball',
              onTap: () {
                draft.ballType = 'PU Leather Ball';
                onChanged();
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        VbStepperRow(
          label: 'Sets Per Match',
          displayValue: '${draft.setsPerMatch} Sets',
          onDecrement: () {
            if (draft.setsPerMatch > 1) {
              draft.setsPerMatch--;
              onChanged();
            }
          },
          onIncrement: () {
            if (draft.setsPerMatch < 5) {
              draft.setsPerMatch++;
              onChanged();
            }
          },
        ),
        const SizedBox(height: 16),
        VbStepperRow(
          label: 'Points Per Set',
          displayValue: '${draft.pointsPerSet} Points',
          onDecrement: () {
            if (draft.pointsPerSet > 15) {
              draft.pointsPerSet -= 5;
              onChanged();
            }
          },
          onIncrement: () {
            if (draft.pointsPerSet < 30) {
              draft.pointsPerSet += 5;
              onChanged();
            }
          },
        ),
        const SizedBox(height: 16),
        VbStepperRow(
          label: 'Players Per Team',
          displayValue: '${draft.playersPerTeam} Players',
          onDecrement: () {
            if (draft.playersPerTeam > 2) {
              draft.playersPerTeam--;
              onChanged();
            }
          },
          onIncrement: () {
            if (draft.playersPerTeam < 12) {
              draft.playersPerTeam++;
              onChanged();
            }
          },
        ),
        const SizedBox(height: 26),
        VbCreatePrimaryButton(label: 'Continue', onTap: onContinue),
      ],
    );
  }

  Widget _formatOptionCard({
    required String title,
    required List<String> bullets,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF13201B) : const Color(0xFF131720),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? VbColors.green.withValues(alpha: 0.45)
                : Colors.white.withValues(alpha: 0.06),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: vbText(
                13.5,
                color: selected ? VbColors.green : Colors.white70,
                weight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            for (final b in bullets)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '• $b',
                  style: vbText(11, color: Colors.white54, weight: FontWeight.w500),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _choicePill({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF13221C) : const Color(0xFF151923),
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
                12.5,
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
}

// =============================================================================
// STEP 3: Tournament Details
// =============================================================================
class VbCreateStep3Details extends StatelessWidget {
  const VbCreateStep3Details({
    super.key,
    required this.draft,
    required this.onChanged,
    required this.onContinue,
  });

  final VbCreateTournamentDraft draft;
  final VoidCallback onChanged;
  final VoidCallback onContinue;

  static const List<int> _teamOptions = [8, 16, 32, 64, 128];

  String _fmtDate(DateTime? d) =>
      d != null ? DateFormat('dd MMM yyyy').format(d) : 'Select date';

  String _fmtTime(TimeOfDay? t) {
    if (t == null) return 'Select time';
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m = t.minute.toString().padLeft(2, '0');
    final p = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '${h.toString().padLeft(2, '0')}:$m $p';
  }

  Future<void> _pickDate(
    BuildContext context,
    DateTime? current,
    ValueChanged<DateTime> onPicked,
  ) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null) {
      onPicked(picked);
      onChanged();
    }
  }

  Future<void> _pickTime(
    BuildContext context,
    TimeOfDay? current,
    ValueChanged<TimeOfDay> onPicked,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: current ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) {
      onPicked(picked);
      onChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Text(
          'Tournament Details',
          style: vbText(17, color: VbColors.green, weight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Tell players about your tournament.',
          style: vbText(12.5, color: Colors.white54, weight: FontWeight.w500),
        ),
        const SizedBox(height: 18),
        VbCreateTextField(
          label: 'Tournament Name',
          hint: 'e.g. Hyderabad Volleyball Super Cup',
          initialValue: draft.tournamentName,
          onChanged: (v) => draft.tournamentName = v,
        ),
        const SizedBox(height: 14),
        VbCreateTextField(
          label: 'Title Sponsor',
          optional: true,
          hint: 'e.g. CoolBreeze Beverages',
          initialValue: draft.titleSponsor,
          onChanged: (v) => draft.titleSponsor = v,
        ),
        const SizedBox(height: 14),
        VbPickerFieldBox(
          label: 'Tournament Start',
          value: _fmtDate(draft.startDate),
          isPlaceholder: draft.startDate == null,
          onTap: () => _pickDate(
            context,
            draft.startDate,
            (d) => draft.startDate = d,
          ),
        ),
        const SizedBox(height: 18),
        Text('Registration Deadline', style: vbText(14, color: Colors.white70)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: vbCardDecoration(radius: 14),
          child: Row(
            children: [
              Expanded(
                child: VbPickerFieldBox(
                  value: _fmtDate(draft.registrationDeadlineDate),
                  isPlaceholder: draft.registrationDeadlineDate == null,
                  onTap: () => _pickDate(
                    context,
                    draft.registrationDeadlineDate,
                    (d) => draft.registrationDeadlineDate = d,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: VbPickerFieldBox(
                  value: _fmtTime(draft.registrationDeadlineTime),
                  isPlaceholder: draft.registrationDeadlineTime == null,
                  onTap: () => _pickTime(
                    context,
                    draft.registrationDeadlineTime,
                    (t) => draft.registrationDeadlineTime = t,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text('Match Configuration', style: vbText(14, color: Colors.white70)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: vbCardDecoration(radius: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: VbCreateTextField(
                      label: 'Match Duration (mins)',
                      hint: 'e.g. 30',
                      keyboardType: TextInputType.number,
                      initialValue: draft.matchDurationMins,
                      onChanged: (v) => draft.matchDurationMins = v,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: VbPickerFieldBox(
                      label: 'Start Time',
                      value: _fmtTime(draft.matchStartTime),
                      isPlaceholder: draft.matchStartTime == null,
                      onTap: () => _pickTime(
                        context,
                        draft.matchStartTime,
                        (t) => draft.matchStartTime = t,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              VbCreateTextField(
                label: 'Break Between Matches (mins)',
                hint: 'e.g. 10',
                keyboardType: TextInputType.number,
                initialValue: draft.breakBetweenMatchesMins,
                onChanged: (v) => draft.breakBetweenMatchesMins = v,
              ),
              const SizedBox(height: 16),
              Text('Lunch Break', style: vbText(13.5, color: Colors.white70)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: VbPickerFieldBox(
                      label: 'From',
                      value: _fmtTime(draft.lunchFrom),
                      isPlaceholder: draft.lunchFrom == null,
                      onTap: () => _pickTime(
                        context,
                        draft.lunchFrom,
                        (t) => draft.lunchFrom = t,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: VbPickerFieldBox(
                      label: 'To',
                      value: _fmtTime(draft.lunchTo),
                      isPlaceholder: draft.lunchTo == null,
                      onTap: () => _pickTime(
                        context,
                        draft.lunchTo,
                        (t) => draft.lunchTo = t,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        VbStepperRow(
          label: 'Number of Teams',
          displayValue: '${draft.numberOfTeams} Teams',
          onDecrement: () {
            final idx = _teamOptions.indexOf(draft.numberOfTeams);
            if (idx > 0) {
              draft.numberOfTeams = _teamOptions[idx - 1];
              onChanged();
            }
          },
          onIncrement: () {
            final idx = _teamOptions.indexOf(draft.numberOfTeams);
            if (idx >= 0 && idx < _teamOptions.length - 1) {
              draft.numberOfTeams = _teamOptions[idx + 1];
              onChanged();
            }
          },
        ),
        const SizedBox(height: 16),
        VbBracketPreviewCard(stages: draft.bracketStages),
        const SizedBox(height: 24),
        VbCreatePrimaryButton(label: 'Continue', onTap: onContinue),
      ],
    );
  }
}
