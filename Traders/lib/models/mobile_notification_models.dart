class MobileNotificationModel {
  final int id;
  final String type;
  final String title;
  final String body;
  final String time;
  final bool read;
  final String? createdAt;
  final int? refId;
  final String? refTyp;
  final Map<String, dynamic>? details;

  const MobileNotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.time,
    required this.read,
    this.createdAt,
    this.refId,
    this.refTyp,
    this.details,
  });

  factory MobileNotificationModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? json['notificationId'] ?? json['notifId'];
    int parsedId = 0;
    if (rawId is num) {
      parsedId = rawId.toInt();
    } else if (rawId != null) {
      final digits = rawId.toString().replaceAll(RegExp(r'\D'), '');
      parsedId = int.tryParse(digits) ?? 0;
    }

    final isRead = json['read'] == true ||
        json['isRead'] == true ||
        json['status']?.toString().toUpperCase() == 'READ';

    return MobileNotificationModel(
      id: parsedId,
      type: (json['type'] ?? json['notificationType'] ?? json['category'] ?? 'system').toString().toLowerCase(),
      title: (json['title'] ?? json['subject'] ?? '').toString(),
      body: (json['body'] ?? json['message'] ?? json['content'] ?? '').toString(),
      time: (json['time'] ?? json['timestamp'] ?? json['createdAt'] ?? json['date'] ?? 'Just now').toString(),
      read: isRead,
      createdAt: json['createdAt']?.toString() ?? json['timestamp']?.toString(),
      refId: (json['refId'] is num) ? (json['refId'] as num).toInt() : null,
      refTyp: (json['refTyp'] ?? json['refType'])?.toString(),
      details: json['details'] is Map<String, dynamic> ? json['details'] as Map<String, dynamic> : null,
    );
  }

  Map<String, dynamic> toLegacyMap() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'body': body,
      'time': time,
      'read': read,
      if (details != null) 'order': details,
    };
  }

  MobileNotificationModel copyWith({bool? read}) {
    return MobileNotificationModel(
      id: id,
      type: type,
      title: title,
      body: body,
      time: time,
      read: read ?? this.read,
      createdAt: createdAt,
      refId: refId,
      refTyp: refTyp,
      details: details,
    );
  }
}

class MobileNotificationsPageData {
  final int totalCount;
  final int unreadCount;
  final int tradeCount;
  final int systemCount;
  final List<MobileNotificationModel> notifications;

  const MobileNotificationsPageData({
    required this.totalCount,
    required this.unreadCount,
    required this.tradeCount,
    required this.systemCount,
    required this.notifications,
  });

  factory MobileNotificationsPageData.fromJson(Map<String, dynamic> json) {
    final list = <MobileNotificationModel>[];
    final rawList = json['notifications'] ?? json['content'] ?? json['items'] ?? json['data'] ?? json['list'];
    if (rawList is List) {
      for (final it in rawList) {
        if (it is Map<String, dynamic>) {
          list.add(MobileNotificationModel.fromJson(it));
        }
      }
    }

    final total = (json['totalCount'] ?? json['totalElements'] ?? json['total'] ?? list.length);
    final unread = json['unreadCount'] ?? json['unread'] ?? list.where((n) => !n.read).length;
    final trade = json['tradeCount'] ?? list.where((n) => n.type.contains('trade') || n.type.contains('order')).length;
    final system = json['systemCount'] ?? list.where((n) => !n.type.contains('trade') && !n.type.contains('order')).length;

    return MobileNotificationsPageData(
      totalCount: (total is num) ? total.toInt() : list.length,
      unreadCount: (unread is num) ? unread.toInt() : 0,
      tradeCount: (trade is num) ? trade.toInt() : 0,
      systemCount: (system is num) ? system.toInt() : 0,
      notifications: list,
    );
  }

  factory MobileNotificationsPageData.empty() {
    return const MobileNotificationsPageData(
      totalCount: 0,
      unreadCount: 0,
      tradeCount: 0,
      systemCount: 0,
      notifications: [],
    );
  }
}
