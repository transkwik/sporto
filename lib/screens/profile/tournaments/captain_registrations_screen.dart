import 'package:flutter/material.dart';
import '../../../core/apiServices/user_api.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/glass_back_button.dart';

class CaptainRegistrationsScreen extends StatefulWidget {
  const CaptainRegistrationsScreen({super.key, this.initialRegistrationId});
  final int? initialRegistrationId;
  @override
  State<CaptainRegistrationsScreen> createState() =>
      _CaptainRegistrationsScreenState();
}

class _CaptainRegistrationsScreenState
    extends State<CaptainRegistrationsScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String? _error;
  @override
  void initState() {
    super.initState();
    _fetch().then((_) {
      if (mounted && widget.initialRegistrationId != null) {
        _open(widget.initialRegistrationId!);
      }
    });
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await UserApis().getRegistrations();
      if (!mounted) return;
      if (response is Map &&
          response['success'] == true &&
          response['data'] is List) {
        setState(
          () => _items = [
            for (final row in response['data'])
              if (row is Map) Map<String, dynamic>.from(row),
          ],
        );
      } else {
        setState(
          () => _error = response is Map
              ? (response['message'] ?? response['error'])?.toString()
              : 'Registrations unavailable.',
        );
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Registrations unavailable.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _open(int id) async {
    try {
      final response = await UserApis().getRegistrationDetail(id);
      if (!mounted) return;
      if (response is! Map ||
          response['success'] != true ||
          response['data'] is! Map) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response is Map
                  ? (response['message'] ??
                            response['error'] ??
                            'Registration unavailable.')
                        .toString()
                  : 'Registration unavailable.',
            ),
          ),
        );
        return;
      }
      final data = response['data'] as Map;
      final registration = data['registration'] is Map
          ? data['registration'] as Map
          : {};
      final players = data['players'] is List ? data['players'] as List : [];
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: const Color(0xFF18222D),
        builder: (context) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Registration ${registration['registration_number'] ?? id}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Status: ${registration['registration_status_label'] ?? registration['status_label'] ?? '—'}',
                  style: const TextStyle(color: Colors.white70),
                ),
                Text(
                  'Payment: ${registration['payment_status_label'] ?? '—'}',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 12),
                Text(
                  'Roster: ${players.length} players',
                  style: const TextStyle(color: AppColors.mintGreen),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration unavailable.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.authBackgroundBottom,
    body: Container(
      decoration: const BoxDecoration(
        gradient: AppColors.authBackgroundGradient,
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  GlassBackButton(onTap: () => Navigator.pop(context)),
                  const SizedBox(width: 12),
                  const Text(
                    'Registrations',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetch,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    if (_loading)
                      const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.mintGreen,
                        ),
                      ),
                    if (_error != null)
                      Text(
                        _error!,
                        style: const TextStyle(color: Colors.orangeAccent),
                      ),
                    if (!_loading && _items.isEmpty && _error == null)
                      const Text(
                        'No team registrations yet.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    for (final row in _items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          tileColor: const Color(0xFF1A2230),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          title: Text(
                            (row['tournament']?['name'] ?? 'Tournament')
                                .toString(),
                            style: const TextStyle(color: Colors.white),
                          ),
                          subtitle: Text(
                            '${row['team']?['name'] ?? 'Team'} · ${row['registration_status_label'] ?? row['status_label'] ?? 'Status unavailable'}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          trailing: const Icon(
                            Icons.chevron_right,
                            color: AppColors.mintGreen,
                          ),
                          onTap: () {
                            final id = int.tryParse(
                              row['id']?.toString() ?? '',
                            );
                            if (id != null) _open(id);
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
