import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/glass_back_button.dart';
import '../../home/team_invitations_screen.dart';
import '../tournaments/captain_registrations_screen.dart';
import 'providers/notification_provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String? _kind;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<NotificationProvider>().fetch(refresh: true);
    });
  }

  Future<void> _open(Map<String, dynamic> item) async {
    final provider = context.read<NotificationProvider>();
    final id = item['id']?.toString();
    if (id != null && item['read_at'] == null) {
      final error = await provider.markRead(id);
      if (error != null && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
        return;
      }
    }
    if (!mounted) return;
    final data = item['data'];
    final kind = data is Map ? data['kind']?.toString() : null;
    if (kind == 'TEAM_INVITATION') {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const TeamInvitationsScreen()));
    } else if (kind == 'REGISTRATION_UPDATE') {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => CaptainRegistrationsScreen(
            initialRegistrationId: int.tryParse(
              data is Map ? data['resource_id']?.toString() ?? '' : '',
            ),
          ),
        ),
      );
    }
    if (mounted) provider.fetch(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    final items = provider.items.where((item) {
      if (_kind == null) return true;
      final data = item['data'];
      return data is Map && data['kind'] == _kind;
    }).toList();
    return Scaffold(
      backgroundColor: AppColors.authBackgroundBottom,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.authBackgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                child: Row(
                  children: [
                    GlassBackButton(onTap: () => Navigator.of(context).pop()),
                    const SizedBox(width: 10),
                    Text(
                      'Notifications',
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    if (provider.unreadCount != null &&
                        provider.unreadCount! > 0)
                      Text(
                        '${provider.unreadCount} unread',
                        style: GoogleFonts.quicksand(
                          color: AppColors.mintGreen,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    for (final filter in const [
                      (null, 'All'),
                      ('TEAM_INVITATION', 'Teams'),
                      ('REGISTRATION_UPDATE', 'Tournaments'),
                    ]) ...[
                      _filterChip(filter.$1, filter.$2),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => provider.fetch(refresh: true),
                  color: AppColors.mintGreen,
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (scroll) {
                      if (scroll.metrics.extentAfter < 240 &&
                          provider.hasMore &&
                          !provider.loading) {
                        provider.fetch();
                      }
                      return false;
                    },
                    child: provider.loading && provider.items.isEmpty
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.mintGreen,
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount:
                                items.length +
                                (provider.hasMore && items.isNotEmpty ? 1 : 0) +
                                (items.isEmpty ? 1 : 0),
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              if (items.isEmpty) {
                                return Padding(
                                  padding: const EdgeInsets.only(top: 100),
                                  child: Column(
                                    children: [
                                      Text(
                                        provider.error ?? (_kind == null ? 'No notifications yet.' : 'No matching notifications on loaded pages.'),
                                        style: GoogleFonts.quicksand(color: Colors.white54),
                                      ),
                                      if (provider.hasMore) TextButton(
                                        onPressed: provider.loading ? null : provider.fetch,
                                        child: Text(provider.loading ? 'Loading…' : 'Load more'),
                                      ),
                                    ],
                                  ),
                                );
                              }
                              if (index == items.length) {
                                return Center(
                                  child: TextButton(
                                    onPressed: provider.loading ? null : provider.fetch,
                                    child: Text(provider.loading ? 'Loading…' : 'Load more'),
                                  ),
                                );
                              }
                              final item = items[index];
                              final raw = item['data'];
                              final data = raw is Map
                                  ? raw
                                  : <String, dynamic>{};
                              final kind = data['kind']?.toString();
                              final icon = kind == 'TEAM_INVITATION'
                                  ? Icons.groups_outlined
                                  : kind == 'REGISTRATION_UPDATE'
                                  ? Icons.emoji_events_outlined
                                  : Icons.notifications_outlined;
                              return InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () => _open(item),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: item['read_at'] == null
                                        ? const Color(0xFF12261E)
                                        : const Color(0xFF1A1E28),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: item['read_at'] == null
                                          ? const Color(0xFF1F4A38)
                                          : AppColors.glassBorder,
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        icon,
                                        color: item['read_at'] == null
                                            ? AppColors.mintGreen
                                            : Colors.white54,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              data['title']?.toString() ??
                                                  'Notification',
                                              style: GoogleFonts.quicksand(
                                                color: Colors.white,
                                                fontSize: 14.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              data['body']?.toString() ?? '',
                                              style: GoogleFonts.quicksand(
                                                color: Colors.white70,
                                                fontSize: 13.5,
                                              ),
                                            ),
                                            if (item['created_at'] != null) ...[
                                              const SizedBox(height: 8),
                                              Text(
                                                _dateLabel(item['created_at']),
                                                style: GoogleFonts.quicksand(
                                                  color: Colors.white38,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      if (item['read_at'] == null)
                                        const CircleAvatar(
                                          radius: 4,
                                          backgroundColor: AppColors.mintGreen,
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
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

  Widget _filterChip(String? kind, String label) {
    final selected = _kind == kind;
    return GestureDetector(
      onTap: () => setState(() => _kind = kind),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.mintGreen : const Color(0xFF1A1E28),
          borderRadius: BorderRadius.circular(18),
          border: selected ? null : Border.all(color: AppColors.glassBorder),
        ),
        child: Text(
          label,
          style: GoogleFonts.quicksand(
            color: selected ? Colors.black87 : Colors.white70,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  String _dateLabel(dynamic value) {
    final date = DateTime.tryParse(value.toString())?.toLocal();
    if (date == null) return '';
    return '${date.day}/${date.month}/${date.year} • ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
