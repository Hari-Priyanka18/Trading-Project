class KycData {
  // 1. Personal Details & DOB
  String fullName;
  String fatherOrSpouseName;
  String gender;
  DateTime? dateOfBirth;

  // 2. PAN
  String panNumber;
  String? panDocumentName;
  bool isPanUploaded;

  // 3. Aadhaar / Identity Verification
  String aadhaarNumber;
  String? aadhaarDocumentName;
  bool isAadhaarVerified;

  // 4. Address Details
  String addressLine1;
  String city;
  String state;
  String pincode;
  String addressProofType; // Aadhaar, Passport, Voter ID, Driving License
  String? addressDocumentName;
  bool isAddressProofUploaded;

  // 5. Occupation & Income Range
  String occupation; // Salaried, Business, Professional, Agriculture, Student
  String incomeRange; // Below 1L, 1L - 5L, 5L - 10L, 10L - 25L, 25L+
  String tradingExperience; // None, 1-3 Years, 3-5 Years, 5+ Years

  // 6. Bank Account
  String bankName;
  String accountNumber;
  String ifscCode;
  String accountType; // Savings, Current
  String? chequeDocumentName;

  // 7. Nominee
  bool addNominee;
  String nomineeName;
  String nomineeRelation;
  DateTime? nomineeDob;
  int nomineeSharePercent;

  // 8. Selfie / Video KYC
  bool isSelfieCaptured;
  String? selfieImageUri;
  bool isVideoKycCompleted;

  // Status
  bool isSubmitted;
  String applicationNumber;

  KycData({
    this.fullName = '',
    this.fatherOrSpouseName = '',
    this.gender = '',
    this.dateOfBirth,
    this.panNumber = '',
    this.panDocumentName = '',
    this.isPanUploaded = false,
    this.aadhaarNumber = '',
    this.aadhaarDocumentName = '',
    this.isAadhaarVerified = false,
    this.addressLine1 = '',
    this.city = '',
    this.state = '',
    this.pincode = '',
    this.addressProofType = '',
    this.addressDocumentName = '',
    this.isAddressProofUploaded = false,
    this.occupation = '',
    this.incomeRange = '',
    this.tradingExperience = '',
    this.bankName = '',
    this.accountNumber = '',
    this.ifscCode = '',
    this.accountType = 'Savings Account',
    this.chequeDocumentName = '',
    this.addNominee = false,
    this.nomineeName = '',
    this.nomineeRelation = '',
    this.nomineeDob,
    this.nomineeSharePercent = 100,
    this.isSelfieCaptured = false,
    this.selfieImageUri,
    this.isVideoKycCompleted = false,
    this.isSubmitted = false,
    this.applicationNumber = '',
  });
}
