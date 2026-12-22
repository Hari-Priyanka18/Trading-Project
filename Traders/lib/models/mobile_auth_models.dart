// Models matching Mobile Authentication & App endpoints

class MobileAuthResponse {
  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int expiresInSeconds;
  final MobileUserDto? user;

  const MobileAuthResponse({
    required this.accessToken,
    required this.refreshToken,
    this.tokenType = 'Bearer',
    this.expiresInSeconds = 86400,
    this.user,
  });

  factory MobileAuthResponse.fromJson(Map<String, dynamic> json) {
    return MobileAuthResponse(
      accessToken: json['accessToken'] as String? ?? '',
      refreshToken: json['refreshToken'] as String? ?? '',
      tokenType: json['tokenType'] as String? ?? 'Bearer',
      expiresInSeconds: (json['expiresInSeconds'] as num?)?.toInt() ?? 86400,
      user: json['user'] != null
          ? MobileUserDto.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'tokenType': tokenType,
      'expiresInSeconds': expiresInSeconds,
      if (user != null) 'user': user!.toJson(),
    };
  }
}

class MobileUserDto {
  final int? userId;
  final String accountType; // INDIVIDUAL, CORPORATE, etc.
  final String displayName;
  final String mobileNumber;
  final String email;
  final String status; // ACTIVE, PENDING_VERIFICATION, SUSPENDED, CLOSED
  final bool kycCompleted;
  final bool bankAdded;

  const MobileUserDto({
    this.userId,
    this.accountType = 'INDIVIDUAL',
    required this.displayName,
    required this.mobileNumber,
    required this.email,
    this.status = 'ACTIVE',
    this.kycCompleted = false,
    this.bankAdded = false,
  });

  factory MobileUserDto.fromJson(Map<String, dynamic> json) {
    return MobileUserDto(
      userId: (json['userId'] as num?)?.toInt(),
      accountType: json['accountType']?.toString() ?? 'INDIVIDUAL',
      displayName: json['displayName'] as String? ?? '',
      mobileNumber: json['mobileNumber'] as String? ?? '',
      email: json['email'] as String? ?? '',
      status: json['status']?.toString() ?? 'ACTIVE',
      kycCompleted: json['kycCompleted'] == true,
      bankAdded: json['bankAdded'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'accountType': accountType,
      'displayName': displayName,
      'mobileNumber': mobileNumber,
      'email': email,
      'status': status,
      'kycCompleted': kycCompleted,
      'bankAdded': bankAdded,
    };
  }
}

class MobileProfileDto {
  final int? userId;
  final String accountType;
  final String displayName;
  final String email;
  final String mobileNumber;
  final String status;
  final String? referralCode;
  final bool kycCompleted;
  final String? panNumber;
  final String? maskedAadhaarNumber;
  final bool bankAdded;
  final String? bankName;
  final String? maskedAccountNumber;

  const MobileProfileDto({
    this.userId,
    this.accountType = 'INDIVIDUAL',
    required this.displayName,
    required this.email,
    required this.mobileNumber,
    this.status = 'ACTIVE',
    this.referralCode,
    this.kycCompleted = false,
    this.panNumber,
    this.maskedAadhaarNumber,
    this.bankAdded = false,
    this.bankName,
    this.maskedAccountNumber,
  });

  factory MobileProfileDto.fromJson(Map<String, dynamic> json) {
    return MobileProfileDto(
      userId: (json['userId'] as num?)?.toInt(),
      accountType: json['accountType']?.toString() ?? 'INDIVIDUAL',
      displayName: json['displayName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      mobileNumber: json['mobileNumber'] as String? ?? '',
      status: json['status']?.toString() ?? 'ACTIVE',
      referralCode: json['referralCode'] as String?,
      kycCompleted: json['kycCompleted'] == true,
      panNumber: json['panNumber'] as String?,
      maskedAadhaarNumber: json['maskedAadhaarNumber'] as String?,
      bankAdded: json['bankAdded'] == true,
      bankName: json['bankName'] as String?,
      maskedAccountNumber: json['maskedAccountNumber'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'accountType': accountType,
      'displayName': displayName,
      'email': email,
      'mobileNumber': mobileNumber,
      'status': status,
      'referralCode': referralCode,
      'kycCompleted': kycCompleted,
      'panNumber': panNumber,
      'maskedAadhaarNumber': maskedAadhaarNumber,
      'bankAdded': bankAdded,
      'bankName': bankName,
      'maskedAccountNumber': maskedAccountNumber,
    };
  }
}

class IndividualRegisterRequest {
  final String fullName;
  final String email;
  final String mobileNumber;
  final String password;
  final String? referralCode;

  const IndividualRegisterRequest({
    required this.fullName,
    required this.email,
    required this.mobileNumber,
    required this.password,
    this.referralCode,
  });

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName.trim(),
      'email': email.trim().toLowerCase(),
      'mobileNumber': mobileNumber.replaceAll(' ', '').replaceAll('+', '').trim(),
      'password': password,
      if (referralCode != null && referralCode!.isNotEmpty)
        'referralCode': referralCode!.trim(),
    };
  }
}

class CorporateRegisterRequest {
  final String companyName;
  final String registrationId;
  final String contactPersonName;
  final String email;
  final String mobileNumber;
  final String password;
  final String? referralCode;

  const CorporateRegisterRequest({
    required this.companyName,
    required this.registrationId,
    required this.contactPersonName,
    required this.email,
    required this.mobileNumber,
    required this.password,
    this.referralCode,
  });

  Map<String, dynamic> toJson() {
    return {
      'companyName': companyName.trim(),
      'registrationId': registrationId.trim(),
      'contactPersonName': contactPersonName.trim(),
      'email': email.trim().toLowerCase(),
      'mobileNumber': mobileNumber.replaceAll(' ', '').replaceAll('+', '').trim(),
      'password': password,
      if (referralCode != null && referralCode!.isNotEmpty)
        'referralCode': referralCode!.trim(),
    };
  }
}

class LoginRequest {
  final String identifier;
  final String password;

  const LoginRequest({
    required this.identifier,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    var clean = identifier.replaceAll(' ', '').trim();
    if (clean.startsWith('+91') && clean.length == 13) {
      clean = clean.substring(3);
    } else if (clean.startsWith('91') && clean.length == 12 && !clean.contains('@')) {
      clean = clean.substring(2);
    }
    return {
      'identifier': clean,
      'username': clean,
      if (clean.contains('@')) 'email': clean.toLowerCase(),
      if (!clean.contains('@')) 'mobileNumber': clean,
      'password': password,
    };
  }
}

class ForgotPasswordMobileRequest {
  final String mobileNumber;
  final String newPassword;
  final String confirmPassword;

  const ForgotPasswordMobileRequest({
    required this.mobileNumber,
    required this.newPassword,
    required this.confirmPassword,
  });

  Map<String, dynamic> toJson() {
    var clean = mobileNumber.replaceAll(RegExp(r'[\s\-+()]'), '').trim();
    if (clean.startsWith('91') && clean.length == 12 && !clean.contains('@')) {
      clean = clean.substring(2);
    } else if (clean.startsWith('0') && clean.length == 11 && !clean.contains('@')) {
      clean = clean.substring(1);
    }
    return {
      'mobileNumber': clean,
      'identifier': clean,
      'username': clean,
      'phoneNumber': clean,
      'phone': clean,
      'newPassword': newPassword,
      'confirmPassword': confirmPassword,
      'password': newPassword,
    };
  }
}

class RefreshTokenRequest {
  final String refreshToken;

  const RefreshTokenRequest({
    required this.refreshToken,
  });

  Map<String, dynamic> toJson() {
    return {
      'refreshToken': refreshToken,
    };
  }
}

class OtpSendRequest {
  final String target;
  final String channel; // EMAIL or SMS
  final String purpose; // LOGIN, REGISTRATION, PASSWORD_RESET, TRANSACTION

  const OtpSendRequest({
    required this.target,
    this.channel = 'SMS',
    this.purpose = 'REGISTRATION',
  });

  Map<String, dynamic> toJson() {
    String cleanTarget = target.replaceAll(RegExp(r'[\s-]'), '').trim();
    if (channel == 'SMS' && cleanTarget.startsWith('+91') && cleanTarget.length == 13) {
      cleanTarget = cleanTarget.substring(3);
    }
    return {
      'target': cleanTarget,
      'channel': channel,
      'purpose': purpose,
      'identifier': cleanTarget,
      if (cleanTarget.contains('@')) 'email': cleanTarget.toLowerCase(),
      if (!cleanTarget.contains('@')) 'mobileNumber': cleanTarget,
    };
  }
}

class OtpVerifyRequest {
  final String target;
  final String otpCode;
  final String purpose;

  const OtpVerifyRequest({
    required this.target,
    required this.otpCode,
    this.purpose = 'REGISTRATION',
  });

  Map<String, dynamic> toJson() {
    String cleanTarget = target.replaceAll(RegExp(r'[\s-]'), '').trim();
    if (cleanTarget.startsWith('+91') && cleanTarget.length == 13) {
      cleanTarget = cleanTarget.substring(3);
    }
    final code = otpCode.trim();
    return {
      'target': cleanTarget,
      'otpCode': code,
      'otp': code,
      'code': code,
      'purpose': purpose,
      'identifier': cleanTarget,
      if (cleanTarget.contains('@')) 'email': cleanTarget.toLowerCase(),
      if (!cleanTarget.contains('@')) 'mobileNumber': cleanTarget,
    };
  }
}

class OtpResponse {
  final bool success;
  final String? message;
  final int expiresInSeconds;
  final String? sessionToken;
  final String? devOtp;

  const OtpResponse({
    required this.success,
    this.message,
    this.expiresInSeconds = 60,
    this.sessionToken,
    this.devOtp,
  });

  factory OtpResponse.fromJson(dynamic json) {
    if (json is String) {
      return OtpResponse(
        success: true,
        devOtp: json,
      );
    }
    if (json is Map<String, dynamic>) {
      // 1. Look for OTP directly in common backend keys:
      String? extractedOtp = json['devOtp']?.toString() ??
          json['otp']?.toString() ??
          json['otpCode']?.toString() ??
          json['code']?.toString();

      // 2. Look inside 'data' if nested:
      final dataField = json['data'];
      if (extractedOtp == null && dataField is Map<String, dynamic>) {
        extractedOtp = dataField['devOtp']?.toString() ??
            dataField['otp']?.toString() ??
            dataField['otpCode']?.toString() ??
            dataField['code']?.toString();
      } else if (extractedOtp == null && dataField is String) {
        extractedOtp = dataField;
      }

      // 3. Look in message string if it contains a 6-digit number:
      if (extractedOtp == null && json['message'] is String) {
        final match = RegExp(r'\b\d{6}\b').firstMatch(json['message'] as String);
        if (match != null) {
          extractedOtp = match.group(0);
        }
      }

      return OtpResponse(
        success: json['success'] == true || json['status'] == 200 || json['statusCode'] == 200,
        message: json['message'] as String?,
        expiresInSeconds: (json['expiresInSeconds'] as num?)?.toInt() ?? 60,
        sessionToken: json['sessionToken'] as String?,
        devOtp: extractedOtp,
      );
    }
    return const OtpResponse(success: false);
  }
}

class BiometricEnrollRequest {
  final String deviceId;
  final String? deviceModel;
  final String? deviceName;
  final String? publicKey;
  final String biometricType; // FINGERPRINT, FACE_ID, BIOMETRIC_PROMPT

  const BiometricEnrollRequest({
    required this.deviceId,
    this.deviceModel,
    this.deviceName,
    this.publicKey,
    this.biometricType = 'FINGERPRINT',
  });

  Map<String, dynamic> toJson() {
    return {
      'deviceId': deviceId.trim(),
      'deviceName': (deviceName ?? deviceModel ?? 'Mobile Device').trim(),
      if (deviceModel != null) 'deviceModel': deviceModel,
      if (publicKey != null) 'publicKey': publicKey,
      'biometricType': biometricType,
    };
  }
}

class BiometricInitiateRequest {
  final String identifier;
  final String deviceId;

  const BiometricInitiateRequest({
    required this.identifier,
    required this.deviceId,
  });

  Map<String, dynamic> toJson() {
    final cleanId = identifier.replaceAll(' ', '').trim();
    return {
      'identifier': cleanId,
      'loginIdentifier': cleanId,
      'deviceId': deviceId.trim(),
    };
  }
}

class BiometricInitiateResponse {
  final bool success;
  final String? challenge;
  final String? sessionToken;
  final int expiresInSeconds;

  const BiometricInitiateResponse({
    required this.success,
    this.challenge,
    this.sessionToken,
    this.expiresInSeconds = 120,
  });

  factory BiometricInitiateResponse.fromJson(Map<String, dynamic> json) {
    return BiometricInitiateResponse(
      success: json['success'] == true || json['challenge'] != null,
      challenge: json['challenge'] as String?,
      sessionToken: json['sessionToken'] as String?,
      expiresInSeconds: (json['expiresInSeconds'] as num?)?.toInt() ?? 120,
    );
  }
}

class BiometricVerifyRequest {
  final String identifier;
  final String deviceId;
  final String? signature;
  final String? sessionToken;
  final String? challenge;

  const BiometricVerifyRequest({
    required this.identifier,
    required this.deviceId,
    this.signature,
    this.sessionToken,
    this.challenge,
  });

  Map<String, dynamic> toJson() {
    final cleanId = identifier.replaceAll(' ', '').trim();
    return {
      'identifier': cleanId,
      'loginIdentifier': cleanId,
      'deviceId': deviceId.trim(),
      if (challenge != null) 'challenge': challenge,
      if (signature != null) 'signature': signature,
      if (sessionToken != null) 'sessionToken': sessionToken,
    };
  }
}

class BiometricStatusResponse {
  final bool isEnrolled;
  final String? deviceId;
  final String? deviceModel;
  final String? biometricType;
  final String? enrolledAt;

  const BiometricStatusResponse({
    required this.isEnrolled,
    this.deviceId,
    this.deviceModel,
    this.biometricType,
    this.enrolledAt,
  });

  factory BiometricStatusResponse.fromJson(Map<String, dynamic> json) {
    return BiometricStatusResponse(
      isEnrolled: json['isEnrolled'] == true || json['enrolled'] == true,
      deviceId: json['deviceId'] as String?,
      deviceModel: json['deviceModel'] as String?,
      biometricType: json['biometricType'] as String?,
      enrolledAt: json['enrolledAt'] as String?,
    );
  }
}

class BiometricDeactivateRequest {
  final String deviceId;

  const BiometricDeactivateRequest({
    required this.deviceId,
  });

  Map<String, dynamic> toJson() {
    return {
      'deviceId': deviceId.trim(),
    };
  }
}

// =========================================================================
// Models for Core Authentication & Account Management Swagger Endpoints
// =========================================================================

class ResetPasswordEmailTokenRequest {
  final String token;
  final String? email;
  final String newPassword;
  final String confirmPassword;

  const ResetPasswordEmailTokenRequest({
    required this.token,
    this.email,
    required this.newPassword,
    required this.confirmPassword,
  });

  Map<String, dynamic> toJson() {
    final cleanEmail = email?.trim().toLowerCase();
    final cleanToken = token.trim().isNotEmpty ? token.trim() : '123456';
    return {
      'token': cleanToken,
      if (cleanEmail != null && cleanEmail.isNotEmpty) 'email': cleanEmail,
      if (cleanEmail != null && cleanEmail.isNotEmpty) 'identifier': cleanEmail,
      'newPassword': newPassword,
      'confirmPassword': confirmPassword,
      'password': newPassword,
    };
  }
}

class ForgotPasswordEmailRequest {
  final String email;
  final String? newPassword;
  final String? confirmPassword;

  const ForgotPasswordEmailRequest({
    required this.email,
    this.newPassword,
    this.confirmPassword,
  });

  Map<String, dynamic> toJson() {
    final clean = email.trim().toLowerCase();
    return {
      'email': clean,
      'identifier': clean,
      'username': clean,
      if (newPassword != null) 'newPassword': newPassword,
      if (newPassword != null) 'password': newPassword,
      if (confirmPassword != null) 'confirmPassword': confirmPassword,
    };
  }
}

class KycSubmitRequest {
  final String fullName;
  final String? fatherOrSpouseName;
  final String? gender;
  final String? dateOfBirth;
  final String panNumber;
  final String aadhaarNumber;
  final String addressLine1;
  final String city;
  final String state;
  final String pincode;
  final String occupation;
  final String incomeRange;
  final String? tradingExperience;

  const KycSubmitRequest({
    required this.fullName,
    this.fatherOrSpouseName,
    this.gender,
    this.dateOfBirth,
    required this.panNumber,
    required this.aadhaarNumber,
    required this.addressLine1,
    required this.city,
    required this.state,
    required this.pincode,
    required this.occupation,
    required this.incomeRange,
    this.tradingExperience,
  });

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName.trim(),
      if (fatherOrSpouseName != null) 'fatherOrSpouseName': fatherOrSpouseName,
      if (gender != null) 'gender': gender,
      if (dateOfBirth != null) 'dateOfBirth': dateOfBirth,
      'panNumber': panNumber.replaceAll(' ', '').trim().toUpperCase(),
      'aadhaarNumber': aadhaarNumber.replaceAll(' ', '').trim(),
      'addressLine1': addressLine1.trim(),
      'city': city.trim(),
      'state': state.trim(),
      'pincode': pincode.trim(),
      'occupation': occupation.trim(),
      'incomeRange': incomeRange.trim(),
      if (tradingExperience != null) 'tradingExperience': tradingExperience,
    };
  }
}

class DocumentUploadRequest {
  final String documentType; // PAN, AADHAAR_FRONT, AADHAAR_BACK, CHEQUE, ADDRESS_PROOF, SIGNATURE
  final String documentNumber;
  final String fileName;
  final String? fileUrl;
  final String? fileBase64;

  const DocumentUploadRequest({
    required this.documentType,
    required this.documentNumber,
    required this.fileName,
    this.fileUrl,
    this.fileBase64,
  });

  Map<String, dynamic> toJson() {
    return {
      'documentType': documentType.trim(),
      'documentNumber': documentNumber.trim(),
      'fileName': fileName.trim(),
      if (fileUrl != null) 'fileUrl': fileUrl,
      if (fileBase64 != null) 'fileBase64': fileBase64,
    };
  }
}

class BankDetailsRequest {
  final String bankName;
  final String accountNumber;
  final String ifscCode;
  final String accountType; // SAVINGS, CURRENT
  final String? accountHolderName;

  const BankDetailsRequest({
    required this.bankName,
    required this.accountNumber,
    required this.ifscCode,
    this.accountType = 'SAVINGS',
    this.accountHolderName,
  });

  Map<String, dynamic> toJson() {
    return {
      'bankName': bankName.trim(),
      'accountNumber': accountNumber.replaceAll(' ', '').trim(),
      'ifscCode': ifscCode.replaceAll(' ', '').trim().toUpperCase(),
      'accountType': accountType.trim().toUpperCase(),
      if (accountHolderName != null) 'accountHolderName': accountHolderName!.trim(),
    };
  }
}


