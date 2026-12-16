import 'package:sporto/screens/referees/providers/referee_booking_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth/providers/auth_provider.dart';
import '../../models/booking_service.dart';
import '../../core/widgets/referee_otp.dart';

/// Roster context controls visibility only. Issuance is authorized by the server.
Set<int> captainSides(Json match, int userId) {
  final source = field(
    match['booking_source'] ?? obj(match['referee_booking'])['booking_source'],
  );
  if (source != null && source.toUpperCase() != 'PARTNER') return {};
  if (!preMatch(match)) return {};
  final sides = <int>{};
  for (final t in [
    obj(match['team_a']),
    obj(match['team_b']),
    ...rows(match['teams']),
  ]) {
    final id = validId(t['team_id'] ?? t['id']);
    if (id == null) continue;
    final players = [...rows(t['players']), ...rows(t['members'])];
    final roster = players.where(
      (p) => validId(p['user_id'] ?? obj(p['user'])['id']) == userId,
    );
    final captain =
        validId(t['captain_user_id'] ?? obj(t['captain'])['user_id']) == userId;
    if (roster.isEmpty
        ? captain
        : roster.any(
            (p) =>
                (p['is_captain'] == true || p['is_captain'] == 1 || captain) &&
                p['is_active'] != false &&
                !{
                  'INACTIVE',
                  'REJECTED',
                  'PENDING',
                  'REMOVED',
                }.contains(field(p['status'])?.toUpperCase()),
          )) {
      sides.add(id);
    }
  }
  return sides;
}

class CaptainAction extends StatefulWidget {
  const CaptainAction({
    super.key,
    required this.matchId,
    required this.score,
    this.refreshParent,
  });
  final Future<void> Function()? refreshParent;
  final int matchId;
  final Json score;
  @override
  State<CaptainAction> createState() => _CaptainActionState();
}

class _CaptainActionState extends State<CaptainAction> {
  Json detail = {};
  int? _fallback;
  int? _session;
  int? _identity(AuthProvider provider) {
    final auth = obj(provider.checkResponse);
    return validId(obj(auth['user'])['id']) ??
        validId(auth['user_id']) ??
        validId(obj(auth['profile'])['user_id']) ??
        validId(auth['id']);
  }

  Future<void> _refreshAfterConflict() async {
    await widget.refreshParent?.call();
    if (mounted) await refresh();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) refresh();
    });
  }

  Future<void> refresh() async {
    final provider = context.read<RefereeBookingProvider>();
    final auth = context.read<AuthProvider>();
    final session = auth.logoutGeneration;
    final run = ++_version;
    final user = _identity(auth) ?? await provider.captainUserId();
    if (!mounted || run != _version || session != auth.logoutGeneration) return;
    final match = await provider.captainMatch(widget.matchId, widget.score);
    if (!mounted || run != _version) return;
    setState(() {
      detail = match;
      _session = session;
      _fallback = user;
    });
  }

  int _version = 0;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (_session != auth.logoutGeneration) return const SizedBox.shrink();
    final user = _identity(auth) ?? _fallback;
    if (user == null || detail.isEmpty) return const SizedBox.shrink();
    final match = {...widget.score, ...detail};
    final teams = captainSides(match, user);
    if (teams.length != 1) return const SizedBox.shrink();
    return RefereeOtp(
      key: ValueKey('$user-${widget.matchId}-${teams.single}'),
      id: widget.matchId,
      captainTeams: teams,
      refresh: _refreshAfterConflict,
    );
  }
}
