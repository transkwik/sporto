import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/apiServices/user_api.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';
import 'providers/home_provider.dart';

class CaptainJoinRequestsScreen extends StatefulWidget {
  const CaptainJoinRequestsScreen({super.key});
  @override
  State<CaptainJoinRequestsScreen> createState() =>
      _CaptainJoinRequestsScreenState();
}

class _CaptainJoinRequestsScreenState extends State<CaptainJoinRequestsScreen> {
  List<Map<String, dynamic>> _requests = [];
  bool _loading = true;
  int? _acting;
  String? _error;
  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await UserApis().getCaptainJoinRequests();
      if (!mounted) return;
      if (response is Map &&
          response['success'] == true &&
          response['data'] is List) {
        setState(
          () => _requests = [
            for (final row in response['data'])
              if (row is Map) Map<String, dynamic>.from(row),
          ],
        );
        context.read<HomeProvider>().fetchCaptainJoinRequests();
      } else {
        setState(
          () => _error = response is Map
              ? (response['message'] ?? response['error'])?.toString()
              : 'Could not load requests.',
        );
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not load requests.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _act(int id, bool accept) async {
    if (_acting != null) return;
    setState(() => _acting = id);
    try {
      final response = accept
          ? await UserApis().acceptCaptainJoinRequest(id)
          : await UserApis().rejectCaptainJoinRequest(id);
      if (!mounted) return;
      if (response is Map && response['success'] == true) {
        await _fetch();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response is Map
                  ? (response['message'] ??
                            response['error'] ??
                            'Action failed.')
                        .toString()
                  : 'Action failed.',
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Action failed.')));
      }
    } finally {
      if (mounted) setState(() => _acting = null);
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
                    'Team Join Requests',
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
                    if (!_loading && _requests.isEmpty && _error == null)
                      const Text(
                        'No pending join requests.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    for (final row in _requests)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A2230),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                (row['user']?['profile']?['full_name'] ??
                                        row['user']?['name'] ??
                                        row['player_name'] ??
                                        'Player')
                                    .toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                (row['team']?['name'] ?? '').toString(),
                                style: const TextStyle(color: Colors.white54),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  TextButton(
                                    onPressed: _acting == null
                                        ? () => _act(
                                            int.tryParse(
                                                  row['id']?.toString() ?? '',
                                                ) ??
                                                0,
                                            false,
                                          )
                                        : null,
                                    child: const Text('Reject'),
                                  ),
                                  const SizedBox(width: 12),
                                  FilledButton(
                                    onPressed: _acting == null
                                        ? () => _act(
                                            int.tryParse(
                                                  row['id']?.toString() ?? '',
                                                ) ??
                                                0,
                                            true,
                                          )
                                        : null,
                                    child: const Text('Accept'),
                                  ),
                                ],
                              ),
                            ],
                          ),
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
