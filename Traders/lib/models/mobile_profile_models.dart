// Dedicated models for Profile Management (Module 3) & KYC Management (Module 4)

class MobileProfileOverviewData {
  final int userId;
  final String memberId;
  final String fullName;
  final String email;
  final String mobileNumber;
  final String accountType;
  final String status;
  final String memberSince;
  final String avatarInitials;
  final bool kycCompleted;
  final String kycStatus;
  final String kycBadgeText;
  final String kycBadgeColor;
  final bool tradingEligible;
  final String panNumber;
  final String maskedAadhaarNumber;
  final String dateOfBirth;
  final bool bankAdded;
  final String bankName;
  final String maskedAccountNumber;
  final String ifscCode;
  final String primaryBankDisplay;
  final String? companyName;
  final String designation;

  const MobileProfileOverviewData({
    required this.userId,
    required this.memberId,
    required this.fullName,
    required this.email,
    required this.mobileNumber,
    required this.accountType,
    required this.status,
    required this.memberSince,
    required this.avatarInitials,
    required this.kycCompleted,
    required this.kycStatus,
    required this.kycBadgeText,
    required this.kycBadgeColor,
    required this.tradingEligible,
    required this.panNumber,
    required this.maskedAadhaarNumber,
    required this.dateOfBirth,
    required this.bankAdded,
    required this.bankName,
    required this.maskedAccountNumber,
    required this.ifscCode,
    required this.primaryBankDisplay,
    this.companyName,
    required this.designation,
  });

  factory MobileProfileOverviewData.fromJson(Map<String, dynamic> json) {
    final fullName = (json['fullName'] ?? json['name'] ?? '').toString().trim();
    final initialsRaw = (json['avatarInitials'] ?? json['initials'] ?? '').toString().trim();
    final initials = initialsRaw.isNotEmpty ? initialsRaw : _deriveInitials(fullName);

    final bankName = (json['bankName'] ?? '').toString().trim();
    final maskedAcc = (json['maskedAccountNumber'] ?? json['accountNumber'] ?? '').toString().trim();
    final primaryBankDisplayRaw = (json['primaryBankDisplay'] ?? '').toString().trim();
    final primaryBankDisplay = primaryBankDisplayRaw.isNotEmpty
        ? primaryBankDisplayRaw
        : (bankName.isNotEmpty ? '$bankName ($maskedAcc) · Primary' : '');

    final kycDone = _toBool(json['kycCompleted']);

    return MobileProfileOverviewData(
      userId: _toInt(json['userId'] ?? json['id']),
      memberId: (json['memberId'] ?? '').toString().trim(),
      fullName: fullName,
      email: (json['email'] ?? '').toString().trim(),
      mobileNumber: (json['mobileNumber'] ?? json['mobile'] ?? json['phone'] ?? '').toString().trim(),
      accountType: (json['accountType'] ?? '').toString().trim(),
      status: (json['status'] ?? '').toString().trim(),
      memberSince: (json['memberSince'] ?? '').toString().trim(),
      avatarInitials: initials,
      kycCompleted: kycDone,
      kycStatus: (json['kycStatus'] ?? '').toString().trim(),
      kycBadgeText: (json['kycBadgeText'] ?? '').toString().trim(),
      kycBadgeColor: (json['kycBadgeColor'] ?? '').toString().trim(),
      tradingEligible: _toBool(json['tradingEligible']),
      panNumber: (json['panNumber'] ?? json['pan'] ?? '').toString().trim(),
      maskedAadhaarNumber: (json['maskedAadhaarNumber'] ?? json['aadhaarNumber'] ?? json['aadhaar'] ?? '').toString().trim(),
      dateOfBirth: (json['dateOfBirth'] ?? json['dob'] ?? '').toString().trim(),
      bankAdded: _toBool(json['bankAdded']),
      bankName: bankName,
      maskedAccountNumber: maskedAcc,
      ifscCode: (json['ifscCode'] ?? '').toString().trim(),
      primaryBankDisplay: primaryBankDisplay,
      companyName: json['companyName']?.toString().trim(),
      designation: (json['designation'] ?? '').toString().trim(),
    );
  }

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'memberId': memberId,
    'fullName': fullName,
    'email': email,
    'mobileNumber': mobileNumber,
    'accountType': accountType,
    'status': status,
    'memberSince': memberSince,
    'avatarInitials': avatarInitials,
    'kycCompleted': kycCompleted,
    'kycStatus': kycStatus,
    'kycBadgeText': kycBadgeText,
    'kycBadgeColor': kycBadgeColor,
    'tradingEligible': tradingEligible,
    'panNumber': panNumber,
    'maskedAadhaarNumber': maskedAadhaarNumber,
    'dateOfBirth': dateOfBirth,
    'bankAdded': bankAdded,
    'bankName': bankName,
    'maskedAccountNumber': maskedAccountNumber,
    'ifscCode': ifscCode,
    'primaryBankDisplay': primaryBankDisplay,
    'companyName': companyName,
    'designation': designation,
  };
}

class MobileKycData {
  final int userId;
  final String memberId;
  final String fullName;
  final String accountType;
  final String kycStatus;
  final String statusBadgeTitle;
  final String statusBadgeSubtitle;
  final String statusColor;
  final bool eligibleToTrade;
  final int completionPercentage;
  final String panNumberMasked;
  final String nameOnPan;
  final String panStatus;
  final bool panVerified;
  final String aadhaarNumberMasked;
  final String aadhaarAuthMethod;
  final String verifiedAddress;
  final bool aadhaarVerified;
  final String bankName;
  final String accountNumberMasked;
  final String ifscCode;
  final String internalDpId;
  final bool bankVerified;

  const MobileKycData({
    required this.userId,
    required this.memberId,
    required this.fullName,
    required this.accountType,
    required this.kycStatus,
    required this.statusBadgeTitle,
    required this.statusBadgeSubtitle,
    required this.statusColor,
    required this.eligibleToTrade,
    required this.completionPercentage,
    required this.panNumberMasked,
    required this.nameOnPan,
    required this.panStatus,
    required this.panVerified,
    required this.aadhaarNumberMasked,
    required this.aadhaarAuthMethod,
    required this.verifiedAddress,
    required this.aadhaarVerified,
    required this.bankName,
    required this.accountNumberMasked,
    required this.ifscCode,
    required this.internalDpId,
    required this.bankVerified,
  });

  factory MobileKycData.fromJson(Map<String, dynamic> json) {
    return MobileKycData(
      userId: _toInt(json['userId'] ?? json['id']),
      memberId: (json['memberId'] ?? '').toString(),
      fullName: (json['fullName'] ?? json['name'] ?? '').toString(),
      accountType: (json['accountType'] ?? '').toString(),
      kycStatus: (json['kycStatus'] ?? '').toString(),
      statusBadgeTitle: (json['statusBadgeTitle'] ?? '').toString(),
      statusBadgeSubtitle: (json['statusBadgeSubtitle'] ?? '').toString(),
      statusColor: (json['statusColor'] ?? '').toString(),
      eligibleToTrade: _toBool(json['eligibleToTrade']),
      completionPercentage: _toInt(json['completionPercentage'] ?? 0),
      panNumberMasked: (json['panNumberMasked'] ?? json['panNumber'] ?? '').toString(),
      nameOnPan: (json['nameOnPan'] ?? json['fullName'] ?? '').toString(),
      panStatus: (json['panStatus'] ?? '').toString(),
      panVerified: _toBool(json['panVerified']),
      aadhaarNumberMasked: (json['aadhaarNumberMasked'] ?? json['aadhaarNumber'] ?? '').toString(),
      aadhaarAuthMethod: (json['aadhaarAuthMethod'] ?? '').toString(),
      verifiedAddress: (json['verifiedAddress'] ?? json['address'] ?? '').toString(),
      aadhaarVerified: _toBool(json['aadhaarVerified']),
      bankName: (json['bankName'] ?? '').toString(),
      accountNumberMasked: (json['accountNumberMasked'] ?? json['accountNumber'] ?? '').toString(),
      ifscCode: (json['ifscCode'] ?? '').toString(),
      internalDpId: (json['internalDpId'] ?? '').toString(),
      bankVerified: _toBool(json['bankVerified']),
    );
  }

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'memberId': memberId,
    'fullName': fullName,
    'accountType': accountType,
    'kycStatus': kycStatus,
    'statusBadgeTitle': statusBadgeTitle,
    'statusBadgeSubtitle': statusBadgeSubtitle,
    'statusColor': statusColor,
    'eligibleToTrade': eligibleToTrade,
    'completionPercentage': completionPercentage,
    'panNumberMasked': panNumberMasked,
    'nameOnPan': nameOnPan,
    'panStatus': panStatus,
    'panVerified': panVerified,
    'aadhaarNumberMasked': aadhaarNumberMasked,
    'aadhaarAuthMethod': aadhaarAuthMethod,
    'verifiedAddress': verifiedAddress,
    'aadhaarVerified': aadhaarVerified,
    'bankName': bankName,
    'accountNumberMasked': accountNumberMasked,
    'ifscCode': ifscCode,
    'internalDpId': internalDpId,
    'bankVerified': bankVerified,
  };
}

class MobileKycSubmitRequest {
  final String panNumber;
  final String panFullName;
  final String aadhaarNumber;
  final String dateOfBirth;
  final String bankName;
  final String accountNumber;
  final String ifscCode;

  const MobileKycSubmitRequest({
    required this.panNumber,
    required this.panFullName,
    required this.aadhaarNumber,
    required this.dateOfBirth,
    required this.bankName,
    required this.accountNumber,
    required this.ifscCode,
  });

  Map<String, dynamic> toJson() => {
    'panNumber': panNumber,
    'panFullName': panFullName,
    'aadhaarNumber': aadhaarNumber,
    'dateOfBirth': dateOfBirth,
    'bankName': bankName,
    'accountNumber': accountNumber,
    'ifscCode': ifscCode,
  };
}

int _toInt(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString()) ?? 0;
}

bool _toBool(dynamic v) {
  if (v == null) return false;
  if (v is bool) return v;
  final s = v.toString().trim().toLowerCase();
  return s == 'true' || s == '1';
}

String _deriveInitials(String name) {
  final clean = name.trim();
  if (clean.isEmpty) return 'U';
  final parts = clean.split(RegExp(r'\s+'));
  if (parts.length >= 2) {
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
  return clean[0].toUpperCase();
}

class MobileBankAccountsPageData {
  final List<MobileBankAccount> accounts;
  final String settlementNote;
  final bool canAddAccount;

  const MobileBankAccountsPageData({
    required this.accounts,
    this.settlementNote = '',
    this.canAddAccount = true,
  });

  factory MobileBankAccountsPageData.fromJson(dynamic json) {
    if (json is List) {
      return MobileBankAccountsPageData(
        accounts: json
            .whereType<Map<String, dynamic>>()
            .map(MobileBankAccount.fromJson)
            .toList(),
      );
    }
    if (json is Map<String, dynamic>) {
      final rawList = json['accounts'];
      final accounts = rawList is List
          ? rawList
              .whereType<Map<String, dynamic>>()
              .map(MobileBankAccount.fromJson)
              .toList()
          : <MobileBankAccount>[];
      return MobileBankAccountsPageData(
        accounts: accounts,
        settlementNote: (json['settlementNote'] ?? '').toString().trim(),
        canAddAccount: json['canAddAccount'] == null ? true : _toBool(json['canAddAccount']),
      );
    }
    return const MobileBankAccountsPageData(accounts: []);
  }
}

class MobileBankAccount {
  final dynamic id;
  final String bankName;
  final String accountNumber;
  final String accountType;
  final String ifscCode;
  final String? upiId;
  final String? holderName;
  final bool isPrimary;
  final String status;

  const MobileBankAccount({
    required this.id,
    required this.bankName,
    required this.accountNumber,
    this.accountType = '',
    required this.ifscCode,
    this.upiId,
    this.holderName,
    this.isPrimary = false,
    this.status = '',
  });

  factory MobileBankAccount.fromJson(Map<String, dynamic> json) {
    return MobileBankAccount(
      id: json['accountId'] ?? json['id'] ?? json['bankAccountId'] ?? '',
      bankName: (json['bankName'] ?? '').toString().trim(),
      accountNumber: (json['accountNo'] ??
              json['accountNumber'] ??
              json['maskedAccountNumber'] ??
              json['accountNumberMasked'] ??
              '')
          .toString()
          .trim(),
      accountType: (json['accountType'] ?? json['type'] ?? '').toString().trim(),
      ifscCode: (json['ifscCode'] ?? json['ifsc'] ?? '').toString().trim(),
      upiId: json['upiId']?.toString().trim(),
      holderName: (json['holderName'] ?? json['accountHolderName'])?.toString().trim(),
      isPrimary: _toBool(json['isPrimary'] ?? json['primary']),
      status: (json['status'] ?? '').toString().trim(),
    );
  }
}

class MobileSecuritySettings {
  final bool twoFactorEnabled;
  final String twoFactorSubtitle;
  final bool loginAlertsEnabled;
  final String loginAlertsSubtitle;
  final bool biometricSupported;
  final bool biometricEnabled;
  final String lastPasswordChanged;
  final int activeDevicesCount;
  final String activeDevicesSummary;

  const MobileSecuritySettings({
    this.twoFactorEnabled = false,
    this.twoFactorSubtitle = '',
    this.loginAlertsEnabled = false,
    this.loginAlertsSubtitle = '',
    this.biometricSupported = false,
    this.biometricEnabled = false,
    this.lastPasswordChanged = '',
    this.activeDevicesCount = 0,
    this.activeDevicesSummary = '',
  });

  factory MobileSecuritySettings.fromJson(Map<String, dynamic> json) {
    return MobileSecuritySettings(
      twoFactorEnabled: _toBool(json['twoFactorEnabled'] ?? json['twoFactor'] ?? json['is2faEnabled']),
      twoFactorSubtitle: (json['twoFactorSubtitle'] ?? '').toString().trim(),
      loginAlertsEnabled: _toBool(json['loginAlertsEnabled'] ?? json['loginAlerts']),
      loginAlertsSubtitle: (json['loginAlertsSubtitle'] ?? '').toString().trim(),
      biometricSupported: _toBool(json['biometricSupported']),
      biometricEnabled: _toBool(json['biometricEnabled'] ?? json['biometric']),
      lastPasswordChanged: (json['lastPasswordChange'] ??
              json['lastPasswordChanged'] ??
              json['passwordLastChanged'] ??
              '')
          .toString()
          .trim(),
      activeDevicesCount: _toInt(json['activeDevicesCount']),
      activeDevicesSummary: (json['activeDevicesSummary'] ?? '').toString().trim(),
    );
  }
}

class MobileActiveDevicesPageData {
  final int totalDevices;
  final String infoText;
  final List<MobileActiveDevice> devices;

  const MobileActiveDevicesPageData({
    required this.totalDevices,
    this.infoText = '',
    required this.devices,
  });

  factory MobileActiveDevicesPageData.fromJson(dynamic json) {
    if (json is List) {
      final list = json
          .whereType<Map<String, dynamic>>()
          .map(MobileActiveDevice.fromJson)
          .toList();
      return MobileActiveDevicesPageData(totalDevices: list.length, devices: list);
    }
    if (json is Map<String, dynamic>) {
      final rawDevices = json['devices'];
      final devices = rawDevices is List
          ? rawDevices
              .whereType<Map<String, dynamic>>()
              .map(MobileActiveDevice.fromJson)
              .toList()
          : <MobileActiveDevice>[];
      return MobileActiveDevicesPageData(
        totalDevices: json['totalDevices'] != null ? _toInt(json['totalDevices']) : devices.length,
        infoText: (json['infoText'] ?? '').toString().trim(),
        devices: devices,
      );
    }
    return const MobileActiveDevicesPageData(totalDevices: 0, devices: []);
  }
}

class MobileActiveDevice {
  final dynamic deviceId;
  final String deviceName;
  final String os;
  final String deviceType;
  final String location;
  final String ipAddress;
  final String lastActive;
  final bool isCurrent;

  const MobileActiveDevice({
    required this.deviceId,
    required this.deviceName,
    required this.os,
    this.deviceType = '',
    required this.location,
    this.ipAddress = '',
    required this.lastActive,
    this.isCurrent = false,
  });

  factory MobileActiveDevice.fromJson(Map<String, dynamic> json) {
    return MobileActiveDevice(
      deviceId: json['deviceId'] ?? json['id'] ?? '',
      deviceName: (json['name'] ?? json['deviceName'] ?? json['device'] ?? '').toString().trim(),
      os: (json['os'] ?? json['deviceOs'] ?? json['platform'] ?? '').toString().trim(),
      deviceType: (json['deviceType'] ?? '').toString().trim(),
      location: (json['location'] ?? json['city'] ?? '').toString().trim(),
      ipAddress: (json['ipAddress'] ?? '').toString().trim(),
      lastActive: (json['lastActive'] ?? json['lastSeen'] ?? '').toString().trim(),
      isCurrent: _toBool(json['isCurrent'] ?? json['current']),
    );
  }
}

class MobileDocumentsPageData {
  final List<MobileDocumentGroup> groups;

  const MobileDocumentsPageData({required this.groups});

  factory MobileDocumentsPageData.fromJson(dynamic json) {
    if (json is Map<String, dynamic> && json['groups'] is List) {
      final groups = (json['groups'] as List)
          .whereType<Map<String, dynamic>>()
          .map(MobileDocumentGroup.fromJson)
          .toList();
      return MobileDocumentsPageData(groups: groups);
    }
    if (json is Map<String, dynamic> && json['documents'] is List) {
      final docs = (json['documents'] as List)
          .whereType<Map<String, dynamic>>()
          .map(MobileDocumentItem.fromJson)
          .toList();
      return MobileDocumentsPageData(
        groups: docs.isEmpty
            ? const []
            : [MobileDocumentGroup(categoryKey: 'DOCUMENTS', groupTitle: 'DOCUMENTS', documents: docs)],
      );
    }
    if (json is List) {
      final docs = json
          .whereType<Map<String, dynamic>>()
          .map(MobileDocumentItem.fromJson)
          .toList();
      return MobileDocumentsPageData(
        groups: docs.isEmpty
            ? const []
            : [MobileDocumentGroup(categoryKey: 'DOCUMENTS', groupTitle: 'DOCUMENTS', documents: docs)],
      );
    }
    return const MobileDocumentsPageData(groups: []);
  }
}

class MobileDocumentGroup {
  final String categoryKey;
  final String groupTitle;
  final List<MobileDocumentItem> documents;

  const MobileDocumentGroup({
    required this.categoryKey,
    required this.groupTitle,
    required this.documents,
  });

  factory MobileDocumentGroup.fromJson(Map<String, dynamic> json) {
    final rawDocs = json['documents'];
    final docs = rawDocs is List
        ? rawDocs
            .whereType<Map<String, dynamic>>()
            .map(MobileDocumentItem.fromJson)
            .toList()
        : <MobileDocumentItem>[];
    return MobileDocumentGroup(
      categoryKey: (json['categoryKey'] ?? '').toString().trim(),
      groupTitle: (json['groupTitle'] ?? json['categoryKey'] ?? '').toString().trim(),
      documents: docs,
    );
  }
}

class MobileDocumentItem {
  final dynamic id;
  final String name;
  final String subtitle;
  final String category;
  final String uploadDate;
  final String? fileUrl;
  final String fileType;
  final String fileSize;
  final bool verified;

  const MobileDocumentItem({
    required this.id,
    required this.name,
    this.subtitle = '',
    this.category = '',
    required this.uploadDate,
    this.fileUrl,
    this.fileType = '',
    this.fileSize = '',
    this.verified = false,
  });

  factory MobileDocumentItem.fromJson(Map<String, dynamic> json) {
    return MobileDocumentItem(
      id: json['documentId'] ?? json['id'] ?? '',
      name: (json['title'] ?? json['name'] ?? json['documentName'] ?? '').toString().trim(),
      subtitle: (json['subtitle'] ?? '').toString().trim(),
      category: (json['category'] ?? json['group'] ?? '').toString().trim(),
      uploadDate: (json['uploadDate'] ?? json['date'] ?? json['createdAt'] ?? json['subtitle'] ?? '').toString().trim(),
      fileUrl: (json['downloadUrl'] ?? json['fileUrl'] ?? json['url'])?.toString().trim(),
      fileType: (json['fileFormat'] ?? json['fileType'] ?? json['type'] ?? '').toString().trim(),
      fileSize: (json['fileSize'] ?? '').toString().trim(),
      verified: _toBool(json['verified']),
    );
  }
}

class MobileAppSettings {
  final String theme;
  final String language;
  final String currency;
  final bool tradeAlerts;
  final bool negotiationUpdates;
  final bool escrowAlerts;
  final bool portfolioAlerts;
  final bool marketUpdates;
  final bool securityAlerts;
  final String appVersion;

  const MobileAppSettings({
    this.theme = '',
    this.language = '',
    this.currency = '',
    this.tradeAlerts = false,
    this.negotiationUpdates = false,
    this.escrowAlerts = false,
    this.portfolioAlerts = false,
    this.marketUpdates = false,
    this.securityAlerts = false,
    this.appVersion = '',
  });

  factory MobileAppSettings.fromJson(Map<String, dynamic> json) {
    return MobileAppSettings(
      theme: (json['activeTheme'] ?? json['theme'] ?? '').toString().trim(),
      language: (json['language'] ?? '').toString().trim(),
      currency: (json['currency'] ?? '').toString().trim(),
      tradeAlerts: _toBool(json['tradeAlerts']),
      negotiationUpdates: _toBool(json['negotiationUpdates']),
      escrowAlerts: _toBool(json['escrowAlerts']),
      portfolioAlerts: _toBool(json['portfolioAlerts']),
      marketUpdates: _toBool(json['marketUpdates']),
      securityAlerts: _toBool(json['securityAlerts']),
      appVersion: (json['appVersion'] ?? '').toString().trim(),
    );
  }

  Map<String, dynamic> toJson() => {
    'activeTheme': theme,
    'tradeAlerts': tradeAlerts,
    'negotiationUpdates': negotiationUpdates,
    'escrowAlerts': escrowAlerts,
    'portfolioAlerts': portfolioAlerts,
    'marketUpdates': marketUpdates,
    'securityAlerts': securityAlerts,
  };
}
