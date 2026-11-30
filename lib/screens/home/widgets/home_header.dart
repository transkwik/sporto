import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../auth/providers/auth_provider.dart';
import '../../profile/wallet/providers/wallet_provider.dart';
import '../../profile/notifications/providers/notification_provider.dart';

/// Top greeting row: time-of-day greeting + username on the left, wallet
/// balance chip and notification bell on the right.
class HomeHeader extends StatefulWidget {
  const HomeHeader({
    super.key,
    required this.onAddFunds,
    required this.onNotificationsTap,
  });

  final VoidCallback onAddFunds;
  final VoidCallback onNotificationsTap;

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<WalletProvider>().fetchBalanceOnly();
      context.read<NotificationProvider>().fetchUnreadCount();
    });
  }

  String _getGreeting() {
    var hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final data = authProvider.checkResponse;
    final user = data?['user'];
    final profile = data?['profile'] ?? (user is Map ? user['profile'] : null);
    final userName =
        (profile is Map ? profile['full_name'] : null) ??
        (user is Map ? user['name'] : null) ??
        'Guest';
    final greeting = _getGreeting();
    final walletBalance = context.watch<WalletProvider>().balanceLabel;
    final unreadCount = context.watch<NotificationProvider>().unreadCount ?? 0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: GoogleFonts.quicksand(
                  color: AppColors.amberAccent,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                userName,
                style: GoogleFonts.quicksand(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.only(left: 12, right: 0, top: 0, bottom: 0),
          decoration: BoxDecoration(
            color: AppColors.glassFillLighter,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                walletBalance,
                style: GoogleFonts.quicksand(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: widget.onAddFunds,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(7),
                      bottomRight: Radius.circular(7),
                    ),

                    color: Color.fromARGB(255, 254, 148, 19),
                    // shape: BoxShape.circle
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: Colors.black,
                    size: 17,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        const Icon(Icons.search_rounded, color: Colors.white70, size: 20),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: widget.onNotificationsTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Icons.notifications_none_rounded,
                color: Colors.white70,
                size: 20,
              ),
              if (unreadCount > 0)
                Positioned(
                  right: -7,
                  top: -7,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: const BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      unreadCount > 99 ? '99+' : '$unreadCount',
                      style: const TextStyle(color: Colors.white, fontSize: 9),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
