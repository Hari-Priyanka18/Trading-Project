import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/api_response_model.dart';
import '../models/mobile_action_models.dart';
import '../models/mobile_trade_models.dart';
import '../services/mobile_action_api_service.dart';
import '../services/mobile_trade_api_service.dart';
import 'escrow_screen.dart';
import 'negotiation_screen.dart';
import 'kyc_screen.dart';
import 'kyc_flow_screen.dart';
import 'trade_screen.dart';
import 'my_orders_screen.dart';
import 'notification_center_screen.dart';
import 'profile_screen.dart';
import 'profile_subscreens.dart';

class PendingActionsScreen extends StatefulWidget {
  const PendingActionsScreen({super.key});

  @override
  State<PendingActionsScreen> createState() => _PendingActionsScreenState();
}

class _PendingActionsScreenState extends State<PendingActionsScreen> {
  MobileActionsPageData? _actionsData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadActions();
  }

  Future<void> _loadActions() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        MobileActionApiService.instance.getMobileActions(),
        MobileTradeApiService.instance.getMergedOrders(),
      ]);
      if (!mounted) return;

      final resp = results[0] as ApiResponse<MobileActionsPageData>;
      final mergedOrders = results[1] as List<MobileOrderCardData>?;

      if (resp.success && resp.data != null) {
        var data = resp.data!;
        if (mergedOrders != null && data.actions.isNotEmpty) {
          final ordersCount = mergedOrders.length;
          data = MobileActionsPageData(
            totalCount: data.totalCount,
            bannerText: data.bannerText,
            bannerType: data.bannerType,
            actions: data.actions
                .map((a) => isOrdersPendingAction(
                      targetRoute: a.targetRoute,
                      title: a.title,
                      actionLabel: a.actionLabel,
                    )
                        ? a.copyWith(
                            title: formatOrderCountActionTitle(a.title, ordersCount),
                          )
                        : a)
                .toList(),
          );
        }
        setState(() {
          _actionsData = data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _actionsData = MobileActionsPageData.empty();
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _actionsData = MobileActionsPageData.empty();
          _isLoading = false;
        });
      }
    }
  }

  void _onActionTap(MobileActionItemModel action) {
    final route = action.targetRoute.toUpperCase();
    final title = action.title.toUpperCase();

    if (route.contains('KYC') || title.contains('KYC')) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const KycScreen()),
      ).then((_) => _loadActions());
    } else if (route.contains('ESCROW') || title.contains('ESCROW') || title.contains('SETTLEMENT')) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const EscrowScreen()),
      ).then((_) => _loadActions());
    } else if (route.contains('NEGOTIAT') || title.contains('NEGOTIAT') || title.contains('OFFER')) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const NegotiationScreen()),
      ).then((_) => _loadActions());
    } else if (route.contains('ORDER') || title.contains('ORDER')) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const MyOrdersScreen()),
      ).then((_) => _loadActions());
    } else if (route.contains('TRADE')) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const TradeScreen()),
      ).then((_) => _loadActions());
    } else if (route.contains('NOTIF') || title.contains('NOTIF')) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const NotificationCenterScreen()),
      ).then((_) => _loadActions());
    } else if (route.contains('BANK') || title.contains('BANK')) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const FigmaBankAccountsScreen()),
      ).then((_) => _loadActions());
    } else if (route.contains('SECURITY') || title.contains('SECURITY') || title.contains('PASSWORD')) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const FigmaSecurityScreen()),
      ).then((_) => _loadActions());
    } else if (route.contains('PROFILE') || title.contains('PROFILE')) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ProfileScreen()),
      ).then((_) => _loadActions());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Opening ${action.title}...'), duration: const Duration(seconds: 1)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final actions = _actionsData?.actions ?? [];
    final bannerText = _actionsData?.bannerText ??
        'Your account is in good standing. No pending actions require your immediate attention.';
    final isWarning = (_actionsData?.bannerType ?? 'INFO').toUpperCase() != 'INFO';

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.navyText),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Pending Actions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
          : RefreshIndicator(
              color: AppColors.primaryBlue,
              onRefresh: _loadActions,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Alert Banner (Figma 2.5)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isWarning ? AppColors.amberLightSurface : AppColors.greenLightTint,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isWarning ? AppColors.stockAmberBorder : AppColors.stockGreenBorder,
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(isWarning ? '⚠️' : '✅', style: const TextStyle(fontSize: 18)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              bannerText,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isWarning ? AppColors.deepAmber : AppColors.stockGreen,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Section: Active Tasks
                    const Text(
                      'Action Required',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navyText,
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (actions.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppColors.greenLightTint,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.check_circle_outline_rounded, color: AppColors.stockGreen, size: 28),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'All Caught Up!',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navyText,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'There are no pending actions or approvals waiting for you.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...actions.map((act) => Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: _buildActionCard(
                              context: context,
                              icon: act.resolvedIcon,
                              iconColor: act.resolvedIconColor,
                              iconBgColor: act.resolvedIconBgColor,
                              title: act.title,
                              subtitle: act.subtitle,
                              urgency: act.urgency,
                              urgencyColor: act.resolvedUrgencyColor,
                              urgencyBgColor: act.resolvedUrgencyBgColor,
                              actionLabel: act.actionLabel,
                              onTap: () => _onActionTap(act),
                            ),
                          )),

                    const SizedBox(height: 24),

                    // Section: Platform Status
                    const Text(
                      'Account Verification Status',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navyText,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                      ),
                      child: Column(
                        children: [
                          _buildCompletedItem(
                            title: 'Member Identity Verification',
                            subtitle: 'PAN and Identity credentials verified for trading',
                            date: 'Active',
                          ),
                          const Divider(height: 16, color: AppColors.divider),
                          _buildCompletedItem(
                            title: 'Escrow Settlement Protection',
                            subtitle: 'Bank-grade internal escrow active for all orders',
                            date: 'Active',
                          ),
                          const Divider(height: 16, color: AppColors.divider),
                          _buildCompletedItem(
                            title: 'Group Demat Repository',
                            subtitle: 'Share transfer records linked with corporate depository',
                            date: 'Active',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildActionCard({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String subtitle,
    required String urgency,
    required Color urgencyColor,
    required Color urgencyBgColor,
    required String actionLabel,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle, width: 1.2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navyText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: urgencyBgColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            urgency,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: urgencyColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 8),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onTap,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: Text(
                actionLabel,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryBlue,
                ),
              ),
              label: const Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.primaryBlue),
            ),
          ),
        ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompletedItem({
    required String title,
    required String subtitle,
    required String date,
  }) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.greenLightTint,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.check_rounded, color: AppColors.stockGreen, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.navyText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          date,
          style: const TextStyle(
            fontSize: 10,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
