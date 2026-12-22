import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class MobileActionItemModel {
  final String id;
  final String iconType;
  final String title;
  final String subtitle;
  final String urgency;
  final String urgencyColor;
  final String actionLabel;
  final String targetRoute;

  const MobileActionItemModel({
    required this.id,
    required this.iconType,
    required this.title,
    required this.subtitle,
    required this.urgency,
    required this.urgencyColor,
    required this.actionLabel,
    required this.targetRoute,
  });

  MobileActionItemModel copyWith({String? title}) {
    return MobileActionItemModel(
      id: id,
      iconType: iconType,
      title: title ?? this.title,
      subtitle: subtitle,
      urgency: urgency,
      urgencyColor: urgencyColor,
      actionLabel: actionLabel,
      targetRoute: targetRoute,
    );
  }

  factory MobileActionItemModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? json['actionId'] ?? json['pendingActionId'] ?? '';
    final rawTitle = json['title'] ?? json['actionTitle'] ?? json['name'] ?? json['heading'] ?? json['subject'] ?? '';
    final rawSub = json['subtitle'] ?? json['description'] ?? json['desc'] ?? json['body'] ?? json['message'] ?? json['detail'] ?? '';
    final rawIcon = json['iconType'] ?? json['icon'] ?? json['type'] ?? json['category'] ?? 'alert';
    final rawUrgency = json['urgency'] ?? json['priority'] ?? json['level'] ?? json['severity'] ?? 'NORMAL';
    final rawColor = json['urgencyColor'] ?? json['color'] ?? json['statusColor'] ?? 'BLUE';
    final rawLabel = json['actionLabel'] ?? json['buttonText'] ?? json['buttonLabel'] ?? json['cta'] ?? json['actionText'] ?? 'View';
    final rawRoute = json['targetRoute'] ??
        json['route'] ??
        json['actionRoute'] ??
        json['actionUrl'] ??
        json['target'] ??
        json['action'] ??
        json['screen'] ??
        json['targetScreen'] ??
        json['actionType'] ??
        'DASHBOARD';

    return MobileActionItemModel(
      id: rawId.toString(),
      iconType: rawIcon.toString(),
      title: rawTitle.toString(),
      subtitle: rawSub.toString(),
      urgency: rawUrgency.toString(),
      urgencyColor: rawColor.toString(),
      actionLabel: rawLabel.toString(),
      targetRoute: rawRoute.toString(),
    );
  }

  Color get resolvedUrgencyColor {
    final u = urgency.toUpperCase();
    final c = urgencyColor.toUpperCase();
    if (c == 'RED' || u == 'HIGH' || u == 'CRITICAL' || u == 'URGENT') {
      return AppColors.stockRed;
    }
    if (c == 'AMBER' || c == 'ORANGE' || u == 'MEDIUM' || u == 'MODERATE') {
      return AppColors.stockAmber;
    }
    if (c == 'GREEN' || u == 'LOW') {
      return AppColors.stockGreen;
    }
    return AppColors.primaryBlue;
  }

  Color get resolvedUrgencyBgColor {
    final u = urgency.toUpperCase();
    final c = urgencyColor.toUpperCase();
    if (c == 'RED' || u == 'HIGH' || u == 'CRITICAL' || u == 'URGENT') {
      return AppColors.redWarningBg;
    }
    if (c == 'AMBER' || c == 'ORANGE' || u == 'MEDIUM' || u == 'MODERATE') {
      return AppColors.stockAmberBg;
    }
    if (c == 'GREEN' || u == 'LOW') {
      return AppColors.greenLightTint;
    }
    return AppColors.metricCardBgBlue;
  }

  IconData get resolvedIcon {
    final t = '${iconType}_${targetRoute}_$title'.toLowerCase();
    if (t.contains('kyc') || t.contains('shield') || t.contains('verify') || t.contains('identity')) {
      return Icons.verified_user_outlined;
    }
    if (t.contains('escrow') || t.contains('settle') || t.contains('bank')) {
      return Icons.account_balance_outlined;
    }
    if (t.contains('negot') || t.contains('counter') || t.contains('handshake') || t.contains('offer')) {
      return Icons.handshake_outlined;
    }
    if (t.contains('order') || t.contains('trade') || t.contains('share') || t.contains('stock')) {
      return Icons.shopping_bag_outlined;
    }
    if (t.contains('security') || t.contains('password') || t.contains('2fa') || t.contains('device')) {
      return Icons.security_outlined;
    }
    return Icons.notifications_active_outlined;
  }

  Color get resolvedIconColor {
    final t = '${iconType}_${targetRoute}_$title'.toLowerCase();
    if (t.contains('kyc') || t.contains('shield') || t.contains('security')) {
      return AppColors.stockRed;
    }
    if (t.contains('escrow') || t.contains('settle') || t.contains('bank')) {
      return AppColors.stockAmber;
    }
    if (t.contains('negot') || t.contains('counter') || t.contains('offer')) {
      return AppColors.primaryBlue;
    }
    return AppColors.primaryBlue;
  }

  Color get resolvedIconBgColor {
    final t = '${iconType}_${targetRoute}_$title'.toLowerCase();
    if (t.contains('kyc') || t.contains('shield') || t.contains('security')) {
      return AppColors.redLightSurface;
    }
    if (t.contains('escrow') || t.contains('settle') || t.contains('bank')) {
      return AppColors.stockAmberBg;
    }
    return AppColors.metricCardBgBlue;
  }
}

class MobileActionsPageData {
  final int totalCount;
  final String bannerText;
  final String bannerType;
  final List<MobileActionItemModel> actions;

  const MobileActionsPageData({
    required this.totalCount,
    required this.bannerText,
    required this.bannerType,
    required this.actions,
  });

  factory MobileActionsPageData.fromJson(Map<String, dynamic> json) {
    final list = <MobileActionItemModel>[];
    final rawList = json['actions'] ??
        json['pendingActions'] ??
        json['content'] ??
        json['items'] ??
        json['data'] ??
        json['list'];

    if (rawList is List) {
      for (final it in rawList) {
        if (it is Map<String, dynamic>) {
          list.add(MobileActionItemModel.fromJson(it));
        }
      }
    }

    final total = (json['totalCount'] ?? json['totalElements'] ?? json['total'] ?? list.length);
    final text = json['bannerText'] ??
        json['message'] ??
        (list.isNotEmpty
            ? 'You have ${list.length} pending action(s) requiring your attention.'
            : 'Your account is in good standing. No pending actions require your immediate attention.');
    final type = json['bannerType'] ??
        (list.any((a) =>
                a.urgency.toUpperCase() == 'HIGH' ||
                a.urgencyColor.toUpperCase() == 'RED' ||
                a.urgency.toUpperCase() == 'CRITICAL' ||
                a.urgency.toUpperCase() == 'URGENT')
            ? 'WARNING'
            : (list.isNotEmpty ? 'INFO' : 'SUCCESS'));

    return MobileActionsPageData(
      totalCount: (total is num) ? total.toInt() : list.length,
      bannerText: text.toString(),
      bannerType: type.toString(),
      actions: list,
    );
  }

  factory MobileActionsPageData.empty() {
    return const MobileActionsPageData(
      totalCount: 0,
      bannerText: 'Your account is in good standing. No pending actions require your immediate attention.',
      bannerType: 'INFO',
      actions: [],
    );
  }
}

/// Returns true if a pending action routes to the orders screen.
bool isOrdersPendingAction({
  required String targetRoute,
  required String title,
  required String actionLabel,
}) {
  final r = targetRoute.toUpperCase();
  final t = title.toUpperCase();
  final a = actionLabel.toUpperCase();
  if (r.contains('ESCROW') ||
      r.contains('SETTLE') ||
      r.contains('NEGOTIAT') ||
      r.contains('OFFER') ||
      r.contains('KYC') ||
      r.contains('NOTIF') ||
      r.contains('ALERT') ||
      t.contains('NOTIF') ||
      t.contains('ALERT') ||
      a.contains('ALERT')) {
    return false;
  }
  return r.contains('ORDER') || t.contains('ORDER') || a.contains('ORDER');
}

/// Replaces the numeric order count in an orders pending action title with [ordersCount].
String formatOrderCountActionTitle(String title, int ordersCount) {
  final numberRegex = RegExp(r'\d+');
  if (numberRegex.hasMatch(title)) {
    return title.replaceFirst(numberRegex, '$ordersCount');
  }
  return '$ordersCount $title';
}
