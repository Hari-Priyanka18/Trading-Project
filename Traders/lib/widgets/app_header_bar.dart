import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/auth_service.dart';
import '../screens/notification_center_screen.dart';
import '../screens/profile_screen.dart';
import '../services/mobile_notification_api_service.dart';
import 'brand_logo.dart';

/// Uniform Top Header Bar matching Home Dashboard across the entire application:
/// Left: Atirath Group Brand Logo
/// Right: Notification Bell with dynamic badge + User Profile Avatar with user initials
class AppHeaderBar extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenProfile;

  const AppHeaderBar({
    super.key,
    this.onSwitchTab,
    this.onOpenNotifications,
    this.onOpenProfile,
  });

  @override
  State<AppHeaderBar> createState() => _AppHeaderBarState();
}

class _AppHeaderBarState extends State<AppHeaderBar> {
  @override
  void initState() {
    super.initState();
    // Fetch real unread notifications count for logged in user
    WidgetsBinding.instance.addPostFrameCallback((_) {
      MobileNotificationApiService.instance.refreshUnreadCount();
    });
  }

  Future<void> _handleOpenNotifications(BuildContext context) async {
    if (widget.onOpenNotifications != null) {
      widget.onOpenNotifications!();
    } else {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const NotificationCenterScreen(),
        ),
      );
      // Refresh notification badge on return
      if (mounted) {
        MobileNotificationApiService.instance.refreshUnreadCount();
      }
    }
  }

  void _handleOpenProfile(BuildContext context) {
    if (widget.onOpenProfile != null) {
      widget.onOpenProfile!();
    } else if (widget.onSwitchTab != null) {
      widget.onSwitchTab!(5); // Profile screen tab index in MainNavigationShell
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ProfileScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AuthService.instance,
      builder: (context, _) {
        final user = AuthService.instance.currentUser;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left: Atirath Brand Logo (matching Home exactly)
            GestureDetector(
              onTap: widget.onSwitchTab != null ? () => widget.onSwitchTab!(0) : null,
              child: Image.asset(
                'assets/images/home_logo.png',
                height: 38,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                errorBuilder: (context, error, stackTrace) {
                  return const BrandLogo(height: 44, showUnderline: false);
                },
              ),
            ),

            // Right: Notification Bell with dynamic badge + User Avatar
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Notification Bell with dynamic unread badge (Figma 2.1)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        color: AppColors.navyText,
                        size: 26,
                      ),
                      tooltip: 'Notifications',
                      onPressed: () => _handleOpenNotifications(context),
                    ),
                    ValueListenableBuilder<int>(
                      valueListenable: MobileNotificationApiService.instance.unreadCountNotifier,
                      builder: (context, unreadCount, _) {
                        if (unreadCount <= 0) return const SizedBox.shrink();
                        final countText = unreadCount > 9 ? '9+' : '$unreadCount';
                        return Positioned(
                          right: 8,
                          top: 6,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColors.primaryRed,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              countText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                height: 1.0,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(width: 4),

                // User Avatar (e.g. 'KU') -> Opens profile
                GestureDetector(
                  onTap: () => _handleOpenProfile(context),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: AppColors.blueRoyal,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      user.initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
