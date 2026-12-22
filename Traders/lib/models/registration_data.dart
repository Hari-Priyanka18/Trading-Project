class RegistrationData {
  String accountType; // 'INDIVIDUAL' or 'CORPORATE'
  String fullName;
  String companyName;
  String industry;
  String registrationNumber;
  String incorporationDate;
  String address;
  String gender;
  String nationality;
  String dateOfBirth;
  String country;
  String panNumber;
  String panFullName;
  String aadhaarNumber;
  String countryCode;
  String mobileNumber;
  String emailAddress;
  String password;
  String confirmPassword;
  String referralCode;
  bool agreedToTerms;
  String? profilePhotoPath;
  // Bank details
  String bankName;
  String accountHolderName;
  String accountNumber;
  String reEnterAccountNumber;
  String ifscCode;
  String branchName;
  // Uploaded documents
  String? addressProofPath;
  String? addressProofName;
  String? identityProofPath;
  String? identityProofName;
  String? bankProofPath;
  String? bankProofName;
  String verificationMethod; // 'mobile' or 'email'
  String otpCode;
  String emailOtpCode;
  bool isAccountCreated;
  bool isMobileVerified;
  bool isEmailVerified;

  RegistrationData({
    this.accountType = 'INDIVIDUAL',
    this.fullName = '',
    this.companyName = '',
    this.industry = '',
    this.registrationNumber = '',
    this.incorporationDate = '',
    this.address = '',
    this.gender = '',
    this.nationality = 'Indian',
    this.dateOfBirth = '',
    this.country = 'India',
    this.panNumber = '',
    this.panFullName = '',
    this.aadhaarNumber = '',
    this.countryCode = '+91',
    this.mobileNumber = '',
    this.emailAddress = '',
    this.password = '',
    this.confirmPassword = '',
    this.referralCode = '',
    this.agreedToTerms = false,
    this.profilePhotoPath,
    this.bankName = '',
    this.accountHolderName = '',
    this.accountNumber = '',
    this.reEnterAccountNumber = '',
    this.ifscCode = '',
    this.branchName = '',
    this.addressProofPath,
    this.addressProofName,
    this.identityProofPath,
    this.identityProofName,
    this.bankProofPath,
    this.bankProofName,
    this.verificationMethod = 'mobile',
    this.otpCode = '',
    this.emailOtpCode = '',
    this.isAccountCreated = false,
    this.isMobileVerified = false,
    this.isEmailVerified = false,
  });

  // Password validation checks
  bool get hasMinLength => password.length >= 8;
  bool get hasUpperAndLower =>
      password.contains(RegExp(r'[A-Z]')) && password.contains(RegExp(r'[a-z]'));
  bool get hasNumber => password.contains(RegExp(r'[0-9]'));
  bool get hasSpecialChar => password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
  bool get isPasswordValid =>
      hasMinLength && hasUpperAndLower && hasNumber && hasSpecialChar;
  bool get passwordsMatch =>
      password.isNotEmpty && password == confirmPassword;

  String get formattedMobile => '$countryCode $mobileNumber';
}
