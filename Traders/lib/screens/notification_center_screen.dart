import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/stock_model.dart';
import '../models/mobile_notification_models.dart';
import '../models/mobile_negotiation_models.dart';
import '../services/mobile_notification_api_service.dart';
import '../services/mobile_negotiation_api_service.dart';
import 'escrow_screen.dart';
import 'my_holdings_screen.dart';
import 'negotiation_screen.dart';
import 'order_details_screen.dart';
import 'profile_subscreens.dart';

class NotificationCenterScreen extends StatefulWidget {
  final String? initialFilter;

  const NotificationCenterScreen({super.key, this.initialFilter});

  @override
  State<NotificationCenterScreen> createState() => _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends State<NotificationCenterScreen> {
  // Tabs: ['All', 'Unread', 'Trade', 'Negotiations', 'System']
  int _selectedFilter = 0;
  final List<String> _filters = ['All', 'Unread', 'Trade', 'Negotiations', 'System'];

  List<MobileNotificationModel> _notifications = [];
  List<NegotiationNotificationItem> _negotiationNotifications = [];
  int _negotiationUnreadCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialFilter != null) {
      final idx = _filters.indexWhere((f) => f.toLowerCase() == widget.initialFilter!.toLowerCase());
      if (idx != -1) {
        _selectedFilter = idx;
      }
    }
    _loadNotifications();
  }

  // A. Get Negotiation Notifications (when on Negotiations filter)
  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);
    final filter = _filters[_selectedFilter];

    if (filter == 'Negotiations') {
      try {
        final resp = await MobileNegotiationApiService.instance.getNotifications();
        if (!mounted) return;
        if (resp.success && resp.data != null) {
          setState(() {
            _negotiationNotifications = resp.data!.notifications;
            _negotiationUnreadCount = resp.data!.unreadCount;
            _isLoading = false;
          });
        } else {
          setState(() {
            _negotiationNotifications = [];
            _negotiationUnreadCount = 0;
            _isLoading = false;
          });
        }
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _negotiationNotifications = [];
          _negotiationUnreadCount = 0;
          _isLoading = false;
        });
      }
      return;
    }

    try {
      final resp = await MobileNotificationApiService.instance.getMobileNotifications(
        filter: filter == 'All' ? null : filter.toLowerCase(),
      );
      if (!mounted) return;
      if (resp.success && resp.data != null) {
        setState(() {
          _notifications = resp.data!.notifications;
          _isLoading = false;
        });
      } else {
        setState(() {
          _notifications = [];
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _notifications = [];
          _isLoading = false;
        });
      }
    }
  }

  void _onFilterTap(int i) {
    if (_selectedFilter != i) {
      setState(() => _selectedFilter = i);
      _loadNotifications();
    }
  }

  Future<void> _markAllAsRead() async {
    final filter = _filters[_selectedFilter];
    if (filter == 'Negotiations') {
      for (final n in _negotiationNotifications) {
        if (n.isUnread) {
          await MobileNegotiationApiService.instance.markNotificationAsRead(n.notificationId);
        }
      }
      if (mounted) {
        setState(() {
          _negotiationNotifications = _negotiationNotifications
              .map((n) => n.copyWith(isUnread: false))
              .toList();
          _negotiationUnreadCount = 0;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All negotiation notifications marked as read.'),
            duration: Duration(seconds: 2),
          ),
        );
      }
      return;
    }

    final success = await MobileNotificationApiService.instance.markAllAsRead();
    if (mounted) {
      setState(() {
        _notifications = _notifications.map((n) => n.copyWith(read: true)).toList();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'All notifications marked as read.' : 'Updated notifications.'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _markAsRead(int id) async {
    await MobileNotificationApiService.instance.markAsRead(id);
    if (mounted) {
      setState(() {
        final idx = _notifications.indexWhere((n) => n.id == id);
        if (idx != -1) {
          _notifications[idx] = _notifications[idx].copyWith(read: true);
        }
      });
    }
  }

  // B. Mark Notification as Read
  Future<void> _handleNegotiationNotificationTap(NegotiationNotificationItem item) async {
    if (item.isUnread) {
      await MobileNegotiationApiService.instance.markNotificationAsRead(item.notificationId);
      if (mounted) {
        setState(() {
          final idx = _negotiationNotifications.indexWhere((n) => n.notificationId == item.notificationId);
          if (idx != -1) {
            _negotiationNotifications[idx] = _negotiationNotifications[idx].copyWith(isUnread: false);
          }
          if (_negotiationUnreadCount > 0) {
            _negotiationUnreadCount--;
          }
        });
      }
    }
    if (!mounted) return;
    // 6. Navigate to corresponding negotiation details when a notification is selected
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NegotiationDetailsScreen(negotiationId: item.negotiationId > 0 ? item.negotiationId : 101),
      ),
    ).then((_) {
      if (mounted && _filters[_selectedFilter] == 'Negotiations') {
        _loadNotifications();
      }
    });
  }

  void _handleNotificationTap(MobileNotificationModel item) {
    if (!item.read) {
      _markAsRead(item.id);
    }
    final type = item.type.toLowerCase();
    final title = item.title.toLowerCase();

    if (type == 'trade' || type == 'order' || title.contains('order')) {
      if (item.details != null) {
        final orderMap = Map<String, dynamic>.from(item.details!);
        if (!orderMap.containsKey('stock')) {
          orderMap['stock'] = Stock.fromDto({
            'symbol': (orderMap['symbol'] ?? '').toString(),
            'name': (orderMap['company'] ?? '').toString(),
          });
        }
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OrderDetailsScreen(order: orderMap),
          ),
        );
      }
    } else if (type == 'negotiation') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const NegotiationScreen()),
      );
    } else if (type == 'escrow') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const EscrowScreen()),
      );
    } else if (type == 'portfolio') {
      final symbol = (item.details?['symbol'] ?? item.refTyp ?? 'ATL').toString();
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => MyHoldingsScreen(filterSymbol: symbol)),
      );
    } else if (type == 'system') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const FigmaActiveDevicesScreen()),
      );
    }
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'order':
      case 'trade':
        return Icons.trending_up_rounded;
      case 'negotiation':
        return Icons.swap_horiz_rounded;
      case 'escrow':
        return Icons.account_balance_rounded;
      case 'portfolio':
        return Icons.business_center_rounded;
      case 'system':
      default:
        return Icons.lock_outline_rounded;
    }
  }

  Color _getColorForType(String type) {
    switch (type) {
      case 'order':
      case 'trade':
        return AppColors.stockGreen;
      case 'negotiation':
        return AppColors.primaryBlue;
      case 'escrow':
        return AppColors.stockAmber;
      case 'portfolio':
        return AppColors.violetAccent;
      case 'system':
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNegotiationsTab = _filters[_selectedFilter] == 'Negotiations';
    final hasUnread = isNegotiationsTab
        ? (_negotiationNotifications.any((n) => n.isUnread) || _negotiationUnreadCount > 0)
        : _notifications.any((n) => !n.read);

    final isEmpty = isNegotiationsTab
        ? _negotiationNotifications.isEmpty
        : _notifications.isEmpty;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.navyText),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notifications',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
          ),
        ),
        actions: [
          if (hasUnread)
            TextButton(
              onPressed: _markAllAsRead,
              child: const Text(
                'Mark all read',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryBlue,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Filter Bar matching Figma Screen 2.6
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.softBlueBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderSubtle, width: 1),
              ),
              child: Row(
                children: List.generate(_filters.length, (i) {
                  final isSelected = _selectedFilter == i;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => _onFilterTap(i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 7.5),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ]
                              : null,
                        ),
                        child: Text(
                          _filters[i],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                            color: isSelected ? AppColors.primaryBlue : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),

          // Notifications List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primaryBlue),
                  )
                : isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.notifications_none_rounded,
                                size: 48,
                                color: AppColors.neutralIcon,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'No notifications',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navyText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isNegotiationsTab
                                    ? 'No negotiation notifications found.'
                                    : 'You have no notifications in this category.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        color: AppColors.primaryBlue,
                        onRefresh: _loadNotifications,
                        child: isNegotiationsTab
                            ? _buildNegotiationsListView()
                            : _buildGeneralNotificationsListView(),
                      ),
          ),
        ],
      ),
    );
  }

  // 1, 2, 3, 4, 5. Negotiations Notification List
  Widget _buildNegotiationsListView() {
    final items = _negotiationNotifications;

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      itemCount: items.length,
      separatorBuilder: (_, index) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) {
        final item = items[i];
        final isUnread = item.isUnread;

        return InkWell(
          onTap: () => _handleNegotiationNotificationTap(item),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isUnread ? AppColors.blueSoftBg : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isUnread ? AppColors.borderBlueLight : AppColors.borderSubtle,
                width: isUnread ? 1.2 : 1.0,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.swap_horiz_rounded, color: AppColors.primaryBlue, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isUnread ? FontWeight.w800 : FontWeight.w600,
                                color: AppColors.navyText,
                              ),
                            ),
                          ),
                          if (isUnread)
                            Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(left: 6),
                              decoration: const BoxDecoration(
                                color: AppColors.primaryBlue,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.message,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.timeAgo,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.slateGray400,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGeneralNotificationsListView() {
    final items = _notifications;
    final hasUnread = items.any((n) => !n.read);

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      itemCount: hasUnread ? items.length + 1 : items.length,
      separatorBuilder: (_, index) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) {
        if (i == items.length) {
          return Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 20),
            child: TextButton(
              onPressed: _markAllAsRead,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
              child: const Text(
                'Mark all as read',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          );
        }

        final item = items[i];
        final isUnread = !item.read;
        final type = item.type;
        final icon = _getIconForType(type);
        final color = _getColorForType(type);

        return InkWell(
          onTap: () => _handleNotificationTap(item),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isUnread ? AppColors.blueSoftBg : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isUnread ? AppColors.borderBlueLight : AppColors.borderSubtle,
                width: isUnread ? 1.2 : 1.0,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isUnread ? FontWeight.w800 : FontWeight.w600,
                                color: AppColors.navyText,
                              ),
                            ),
                          ),
                          if (isUnread)
                            Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(left: 6),
                              decoration: const BoxDecoration(
                                color: AppColors.primaryBlue,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.body,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.time,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.slateGray400,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
