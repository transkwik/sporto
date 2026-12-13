import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../dummy_volleyball_data.dart';

/// Venue draft entry used in Step 4 of the Create Volleyball Tournament flow.
class VbVenueDraft {
  VbVenueDraft({
    required this.index,
    this.name = '',
    this.location = '',
    this.dailyCapacity = '20',
    this.groundType = 'Indoor',
    this.date,
    this.startTime,
  });

  final int index;
  String name;
  String location;
  String dailyCapacity;
  String groundType;
  DateTime? date;
  TimeOfDay? startTime;

  bool get hasDetails => name.trim().isNotEmpty || location.trim().isNotEmpty;

  String get formattedDate =>
      date != null ? DateFormat('dd MMM yyyy').format(date!) : 'Select date';

  String get formattedTime {
    if (startTime == null) return 'Select time';
    final h = startTime!.hourOfPeriod == 0 ? 12 : startTime!.hourOfPeriod;
    final m = startTime!.minute.toString().padLeft(2, '0');
    final period = startTime!.period == DayPeriod.am ? 'AM' : 'PM';
    return '${h.toString().padLeft(2, '0')}:$m $period';
  }
}

/// Complete mutable draft state shared across all 6 steps of
/// [VolleyballCreateTournamentScreen].
class VbCreateTournamentDraft {
  // Step 1
  String tournamentType = 'Community Tournament';

  // Step 2
  String sportVariant = 'Volleyball';
  String format = 'Knockout';
  String ballType = 'Natural Leather';
  int setsPerMatch = 3;
  int pointsPerSet = 25;
  int playersPerTeam = 6;

  // Step 3
  String tournamentName = '';
  String titleSponsor = '';
  DateTime? startDate;
  DateTime? registrationDeadlineDate;
  TimeOfDay? registrationDeadlineTime;
  String matchDurationMins = '30';
  TimeOfDay? matchStartTime;
  String breakBetweenMatchesMins = '10';
  TimeOfDay? lunchFrom;
  TimeOfDay? lunchTo;
  int numberOfTeams = 32;

  // Step 4
  bool multipleVenues = false;
  final List<VbVenueDraft> venues = [VbVenueDraft(index: 1)];

  // Step 5
  bool isPaid = true;
  String entryFee = '400';
  String totalPrizeMoney = '15000';
  String winnerPrize = '10000';
  String runnerUpPrize = '5000';
  String semiFinalistsPrize = '2500';
  String quarterFinalistsPrize = '1000';
  String roundOf16Prize = '';
  String roundOf32Prize = '';
  final List<String> mvpPrizes = ['2000', '1500', '1000', '500'];
  final List<String> audiencePrizes = ['2000'];
  final List<Map<String, String>> sponsors = [
    {'label': 'Sponsor Contribution', 'amount': '5000'},
    {'label': 'Co-Sponsor', 'amount': '2500'},
  ];

  // Step 6
  bool confirmed = true;

  int _parseAmount(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }

  int get entryFeeValue => isPaid ? _parseAmount(entryFee) : 0;
  int get estimatedCollection => numberOfTeams * entryFeeValue;
  int get prizeMoneyValue => _parseAmount(totalPrizeMoney);
  int get platformFee => (estimatedCollection * 0.10).round();
  int get sponsorTotal =>
      sponsors.fold(0, (sum, s) => sum + _parseAmount(s['amount'] ?? ''));
  int get netEarnings =>
      estimatedCollection + sponsorTotal - prizeMoneyValue - platformFee;

  String formatCurrency(int amount) {
    final absVal = amount.abs();
    final formatted = NumberFormat('#,##,###').format(absVal);
    return amount < 0 ? '-₹$formatted' : '₹$formatted';
  }

  List<String> get bracketStages {
    final stages = <String>[];
    int n = numberOfTeams;
    while (n > 8) {
      stages.add('$n Teams');
      n ~/= 2;
    }
    if (numberOfTeams >= 8) stages.add('Quarter Finals');
    if (numberOfTeams >= 4) stages.add('Semi Finals');
    stages.add('Final');
    return stages;
  }

  String roundLabelForVenue(int idx) {
    int n = numberOfTeams;
    for (int i = 0; i < idx && n > 2; i++) {
      n ~/= 2;
    }
    if (n <= 2) return 'Final';
    if (n == 4) return 'Semi Finals';
    if (n == 8) return 'Quarter Finals';
    return 'Round of $n';
  }

  int matchesForVenue(int idx) {
    int n = numberOfTeams;
    for (int i = 0; i < idx && n > 2; i++) {
      n ~/= 2;
    }
    return (n ~/ 2).clamp(1, 64);
  }

  VolleyballTournamentItem toTournamentItem() {
    final primaryVenue = venues.first;
    final city = primaryVenue.location.trim().isNotEmpty
        ? primaryVenue.location.trim()
        : 'Hyderabad';
    final startStr = startDate != null
        ? DateFormat('dd MMM yyyy').format(startDate!)
        : '03 Aug 2026';
    final deadlineStr = registrationDeadlineDate != null
        ? DateFormat('dd MMM yyyy').format(registrationDeadlineDate!)
        : '01 Aug 2026';

    return VolleyballTournamentItem(
      id: 'vb-c-${DateTime.now().millisecondsSinceEpoch}',
      title: tournamentName.trim().isNotEmpty
          ? tournamentName.trim()
          : 'Volleyball Community Cup',
      city: city,
      distanceKm: '2.5 km',
      startLabel: startStr,
      prizeLabel: formatCurrency(prizeMoneyValue > 0 ? prizeMoneyValue : 15000),
      registeredTeams: 1,
      maxTeams: numberOfTeams,
      registrationEndsLabel: deadlineStr,
    );
  }
}
