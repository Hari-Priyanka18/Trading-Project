import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/auth_service.dart';
import '../widgets/app_header_bar.dart';
import '../widgets/app_bottom_nav_bar.dart';
import 'biometric_setup_screen.dart';
import 'kyc_flow_screen.dart';
import 'profile_screen.dart';
import 'negotiation_screen.dart';
import 'escrow_screen.dart';
import 'external_requests_screen.dart';
import 'notification_center_screen.dart';
import 'documents_screen.dart';

class MoreScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;
  final ScrollController? scrollController;

  const MoreScreen({
    super.key,
    this.onSwitchTab,
    this.scrollController,
  });

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  bool _biometricsEnabled = true;
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _biometricsEnabled = AuthService.instance.isBiometricEnabled;
  }

  void _openProfileDetails() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ProfileScreen(isFigmaScreen9: true),
      ),
    );
  }

  void _openHeaderProfile() {
    if (widget.onSwitchTab != null) {
      widget.onSwitchTab!(5);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ProfileScreen(isFigmaScreen9: false)),
      );
    }
  }

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const NotificationCenterScreen()),
    );
  }

  void _signOut() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('Are you sure you want to sign out from your trading account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await AuthService.instance.logout();
              if (mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil('/signin', (r) => false);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.stockRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AuthService.instance,
      builder: (context, _) {
        final user = AuthService.instance.currentUser;

        final scrollableBody = SingleChildScrollView(
          controller: widget.scrollController,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title Row
              _buildTitleRow(),
                  const SizedBox(height: 14),

                  // User Shareholder Card
                  _buildUserCard(user),
                  const SizedBox(height: 18),

              // Section 1: Main Services & Desk (from Figma Make App)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.0, vertical: 4.0),
                child: Text(
                  'MAIN SERVICES & DESK',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                ),
                child: Column(
                  children: [
                    _buildServiceItem(
                      icon: Icons.handshake_outlined,
                      iconBg: AppColors.stockBlueBg,
                      iconColor: AppColors.primaryBlue,
                      title: 'Negotiations',
                      subtitle: '1 active · 1 pending response',
                      badge: '1 New',
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const NegotiationScreen()));
                      },
                    ),
                    const Divider(height: 1, color: AppColors.grayLightBg),
                    _buildServiceItem(
                      icon: Icons.account_balance_rounded,
                      iconBg: AppColors.softMintBg,
                      iconColor: AppColors.stockGreen,
                      title: 'Escrow & Settlement',
                      subtitle: '1 active escrow • Funds received',
                      badge: 'Active',
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const EscrowScreen()));
                      },
                    ),
                    const Divider(height: 1, color: AppColors.grayLightBg),
                    _buildServiceItem(
                      icon: Icons.vpn_key_outlined,
                      iconBg: AppColors.amberLightSurface,
                      iconColor: AppColors.stockAmber,
                      title: 'External Member Requests',
                      subtitle: '1 pending review • Suresh Patel',
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const ExternalRequestsScreen()));
                      },
                    ),
                    const Divider(height: 1, color: AppColors.grayLightBg),
                    _buildServiceItem(
                      icon: Icons.person_outline_rounded,
                      iconBg: AppColors.stockPurpleBg,
                      iconColor: AppColors.stockPurple,
                      title: 'My Profile Details',
                      subtitle: 'Personal info, PAN, KYC, Security',
                      onTap: _openProfileDetails,
                    ),
                    const Divider(height: 1, color: AppColors.grayLightBg),
                    _buildServiceItem(
                      icon: Icons.notifications_none_rounded,
                      iconBg: AppColors.stockBlueBg,
                      iconColor: AppColors.primaryBlue,
                      title: 'Notification Center',
                      subtitle: '3 unread announcements & alerts',
                      badge: '3',
                      onTap: _openNotifications,
                    ),
                    const Divider(height: 1, color: AppColors.grayLightBg),
                    _buildServiceItem(
                      icon: Icons.description_outlined,
                      iconBg: AppColors.grayLightBg,
                      iconColor: AppColors.textSlateDark,
                      title: 'Documents & Statements',
                      subtitle: 'KYC proof, Trade agreements, Tax certs',
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const DocumentsScreen()));
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Section 2: Security & Preferences
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.0, vertical: 4.0),
                child: Text(
                  'SECURITY & PREFERENCES',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.metricCardBgBlue,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.fingerprint_rounded, color: AppColors.primaryBlue, size: 20),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Biometric Unlock',
                                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.navyText),
                                ),
                                SizedBox(height: 1),
                                Text(
                                  'Fingerprint / Face ID unlock before trading',
                                  style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _biometricsEnabled,
                            activeThumbColor: AppColors.primaryBlue,
                            onChanged: (val) async {
                              if (val) {
                                await Navigator.of(context).push<bool>(
                                  MaterialPageRoute(
                                    builder: (_) => const BiometricSetupScreen(isFromSettings: true),
                                  ),
                                );
                                setState(() {
                                  _biometricsEnabled = AuthService.instance.isBiometricEnabled;
                                });
                              } else {
                                await AuthService.instance.disableBiometric();
                                setState(() {
                                  _biometricsEnabled = false;
                                });
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Biometric unlock disabled.'),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.grayLightBg),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.metricCardBgBlue,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.notifications_active_outlined, color: AppColors.primaryBlue, size: 20),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Trade Alerts & Notifications',
                                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.navyText),
                                ),
                                SizedBox(height: 1),
                                Text(
                                  'Real-time order execution SMS & push',
                                  style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _notificationsEnabled,
                            activeThumbColor: AppColors.primaryBlue,
                            onChanged: (val) => setState(() => _notificationsEnabled = val),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.grayLightBg),
                    InkWell(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const KycFlowScreen()));
                      },
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.softMintBg,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.verified_user_rounded, color: AppColors.stockGreen, size: 20),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'KYC Verification Status',
                                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.navyText),
                                  ),
                                  SizedBox(height: 1),
                                  Text(
                                    'Tier-1 Shareholder Verified • Tap to view',
                                    style: TextStyle(fontSize: 11.5, color: AppColors.greenDark, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: AppColors.slateGray400, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Sign Out Button
              OutlinedButton.icon(
                onPressed: _signOut,
                icon: const Icon(Icons.logout_rounded, size: 18, color: AppColors.stockRed),
                label: const Text(
                  'Sign Out of Trading Desk',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.stockRed),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.stockRed,
                  minimumSize: const Size(double.infinity, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  side: const BorderSide(color: AppColors.redMuted),
                  backgroundColor: AppColors.redAlertSurface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );

        return Scaffold(
          backgroundColor: AppColors.scaffoldBg,
          body: SafeArea(
            child: widget.onSwitchTab != null
                ? scrollableBody
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        color: AppColors.scaffoldBg,
                        padding: const EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 6.0),
                        child: AppHeaderBar(
                          onSwitchTab: widget.onSwitchTab,
                          onOpenNotifications: _openNotifications,
                          onOpenProfile: _openHeaderProfile,
                        ),
                      ),
                      Expanded(child: scrollableBody),
                    ],
                  ),
          ),
          bottomNavigationBar: widget.onSwitchTab == null
              ? const AppBottomNavBar(currentIndex: 4)
              : null,
        );
      },
    );
  }

  // Title Row
  Widget _buildTitleRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'More Services',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navyText,
                  letterSpacing: -0.3,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Internal desk, negotiations, escrow & settings',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSlate,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.stockBlueBg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.stockBlueBorder),
          ),
          child: const Text(
            'Atirath Desk',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryBlue),
          ),
        ),
      ],
    );
  }

  // User Card
  Widget _buildUserCard(UserModel user) {
    return InkWell(
      onTap: _openProfileDetails,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderSubtle, width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: AppColors.blueRoyal,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                user.initials,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.fullName,
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navyText,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Senior Shareholder • Atirath Group',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Member ID: #ATR-MBR-20248417',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primaryBlue),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.slateGray400, size: 20),
          ],
        ),
      ),
    );
  }

  // Custom high-precision service item
  Widget _buildServiceItem({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    String? badge,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSlate,
                    ),
                  ),
                ],
              ),
            ),
            if (badge != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.stockBlueBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.stockBlueBorder),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            const Icon(Icons.chevron_right, color: AppColors.slateGray400, size: 20),
          ],
        ),
      ),
    );
  }
}
