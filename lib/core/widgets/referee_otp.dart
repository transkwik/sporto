import '../../screens/auth/providers/auth_provider.dart';
import 'package:sporto/screens/referees/providers/referee_booking_provider.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/booking_service.dart';

class RefereeOtp extends StatefulWidget {
  const RefereeOtp({
    super.key,
    required this.id,
    required this.refresh,
    this.captainTeams,
  });
  final int id;
  final Future<void> Function() refresh;
  final Set<int>? captainTeams;
  @override
  State<RefereeOtp> createState() => _RefereeOtpState();
}

class _RefereeOtpState extends State<RefereeOtp> with WidgetsBindingObserver {
  Timer? timer;
  String? code, slot, error;
  DateTime? expiry;
  bool busy = false;
  int generation = 0;
  bool get captain => widget.captainTeams != null;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void clear() {
    generation++;
    timer?.cancel();
    code = null;
    expiry = null;
    busy = false;
  }

  @override
  void dispose() {
    clear();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if ({
          AppLifecycleState.paused,
          AppLifecycleState.hidden,
          AppLifecycleState.detached,
        }.contains(state) ||
        (expiry != null && !expiry!.isAfter(DateTime.now()))) {
      setState(clear);
    }
  }

  int? _logoutGeneration;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final generation = Provider.of<AuthProvider?>(context)?.logoutGeneration;
    if (ModalRoute.isCurrentOf(context) == false ||
        (_logoutGeneration != null && generation != _logoutGeneration)) {
      clear();
    }
    _logoutGeneration = generation;
  }

  Future<void> issue() async {
    if (busy || code != null) return;
    setState(() {
      busy = true;
      error = null;
    });
    final run = ++generation;
    final res = captain
        ? await context.read<RefereeBookingProvider>().requestCaptainOtp(
            widget.id,
          )
        : await context.read<RefereeBookingProvider>().requestStartOtp(
            widget.id,
          );
    if (!mounted || run != generation) return;
    try {
      final d = checked(res, 'Could not issue a code. Try again later.');
      final value = d['otp'];
      final until = stamp(d['expires_at']);
      final valid = captain
          ? validId(d['match_id']) == widget.id &&
                {'A', 'B'}.contains(d['team_slot']) &&
                widget.captainTeams!.contains(validId(d['team_id'])) &&
                d['verified'] == false
          : validId(d['booking_id']) == widget.id && d['phase'] == 'start';
      if (!valid ||
          value is! String ||
          !RegExp(r'^\d{6}$').hasMatch(value) ||
          until == null ||
          !until.isAfter(DateTime.now())) {
        throw const FormatException(
          'No valid code returned. Refresh and try again.',
        );
      }
      code = value;
      expiry = until;
      slot = field(d['team_slot']);
      timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {
          if (!until.isAfter(DateTime.now())) {
            clear();
            error = 'Code expired.';
          }
        });
      });
    } on FormatException catch (e) {
      error = e.message;
      if ({404, 409}.contains(obj(res)['httpStatus'])) {
        unawaited(widget.refresh());
      }
    } finally {
      if (mounted && run == generation) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final seconds = expiry?.difference(DateTime.now()).inSeconds ?? 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (code == null)
          TextButton(
            onPressed: busy ? null : issue,
            child: Text(
              busy
                  ? 'Requesting…'
                  : captain
                  ? 'Get Captain OTP'
                  : 'Get Start Session OTP',
              style: const TextStyle(color: Colors.lightBlueAccent),
            ),
          ),
        if (error != null)
          Text(error!, style: const TextStyle(color: Colors.orangeAccent)),
        if (code != null && seconds >= 0) ...[
          Text(
            captain ? 'Team $slot · Captain OTP' : 'Start Session OTP',
            style: const TextStyle(color: Colors.white70),
          ),
          Text(
            code!,
            style: const TextStyle(
              color: Colors.lightBlueAccent,
              fontSize: 24,
              letterSpacing: 4,
            ),
          ),
          Text(
            'Show the referee · Expires in ${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ],
    );
  }
}
