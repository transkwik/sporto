import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
  int? _acting;
  final _scroll = ScrollController();
  void _more() {
    final provider = context.read<HomeProvider>();
    if (provider.captainHasMore && !provider.captainLoadingMore) {
      provider.fetchCaptainJoinRequests(isRefresh: false);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter <= 200 &&
          context.read<HomeProvider>().captainError == null) {
        _more();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fetch();
    });
  }

  Future<void> _fetch() =>
      context.read<HomeProvider>().fetchCaptainJoinRequests();

  Future<void> _act(int id, bool accept) async {
    if (_acting != null) return;
    setState(() => _acting = id);
    try {
      final response = await context.read<HomeProvider>().respondToJoinRequest(
        id,
        accept,
      );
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
  Widget build(BuildContext context) {
    final provider = context.watch<HomeProvider>();
    final requests = provider.captainRequests;
    final loading = provider.captainLoading;
    final error = provider.captainError;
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
                    controller: _scroll,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    children: [
                      if (loading)
                        const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.mintGreen,
                          ),
                        ),
                      if (error != null)
                        Text(
                          error,
                          style: const TextStyle(color: Colors.orangeAccent),
                        ),
                      if (error != null)
                        TextButton(
                          onPressed: requests.isEmpty ? _fetch : _more,
                          child: const Text('Retry'),
                        ),
                      if (!loading && requests.isEmpty && error == null)
                        const Text(
                          'No pending join requests.',
                          style: TextStyle(color: Colors.white70),
                        ),
                      for (final row in requests)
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
                                  (row['team']?['team_name'] ??
                                          row['team']?['name'] ??
                                          row['team_name'] ??
                                          'No data')
                                      .toString(),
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
                      if (provider.captainLoadingMore)
                        const Center(child: CircularProgressIndicator())
                      else if (provider.captainHasMore && error == null)
                        TextButton(
                          onPressed: _more,
                          child: const Text('Load more'),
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
}
