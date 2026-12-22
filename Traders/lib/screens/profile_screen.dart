import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../core/app_colors.dart';
import '../core/auth_service.dart';
import '../widgets/brand_logo.dart';
import 'biometric_setup_screen.dart';
import 'main_navigation_shell.dart';
import 'notification_center_screen.dart';
import 'profile_subscreens.dart';
import 'kyc_screen.dart';
import '../models/mobile_portfolio_models.dart';
import '../models/mobile_profile_models.dart';
import '../services/mobile_notification_api_service.dart';
import '../services/mobile_portfolio_api_service.dart';
import '../services/mobile_profile_api_service.dart';

/// Screen 9: User Profile Screen.
/// Supports both:
/// 1. Header Profile Click (`isFigmaScreen9 = false`): Original detailed profile ("mundhu em undho adey")
/// 2. More Screen Profile Click (`isFigmaScreen9 = true`): Figma Screen 9 layout with white color background ("present unnadhi with white background")
class ProfileScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;
  final bool isFigmaScreen9;
  final ScrollController? scrollController;

  const ProfileScreen({
    super.key,
    this.onSwitchTab,
    this.isFigmaScreen9 = false,
    this.scrollController,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  MobilePortfolioData? _portfolioData;
  MobileProfileOverviewData? _profileOverview;
  MobileSecuritySettings? _securitySettings;
  MobileAppSettings? _appSettings;
  bool _isLoadingOverview = true;
  final ImagePicker _imagePicker = ImagePicker();
  bool _isTakingPhoto = false;

  Future<void> _takeAndUploadProfilePhoto() async {
    if (_isTakingPhoto) return;
    setState(() => _isTakingPhoto = true);
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1024,
        maxHeight: 1024,
      );
      if (photo == null) return;

      final current = AuthService.instance.currentUser;
      AuthService.instance.setCurrentUser(
        current.copyWith(profilePhotoPath: photo.path),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text('Profile photo uploaded successfully'),
                ),
              ],
            ),
            backgroundColor: AppColors.stockGreen,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to take photo: $e'),
            backgroundColor: AppColors.stockRed,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isTakingPhoto = false);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProfileOverview();
      AuthService.instance.fetchProfile();
      _loadPortfolioStats();
      _loadSecuritySettings();
      _loadAppSettings();
      MobileNotificationApiService.instance.refreshUnreadCount();
    });
  }

  Future<void> _loadSecuritySettings() async {
    try {
      final resp = await MobileProfileApiService.instance.getSecuritySettings();
      if (mounted && resp.success && resp.data != null) {
        setState(() {
          _securitySettings = resp.data;
        });
      }
    } catch (_) {}
  }

  Future<void> _loadAppSettings() async {
    try {
      final resp = await MobileProfileApiService.instance.getAppSettings();
      if (mounted && resp.success && resp.data != null) {
        setState(() {
          _appSettings = resp.data;
        });
      }
    } catch (_) {}
  }

  Future<void> _loadProfileOverview() async {
    setState(() => _isLoadingOverview = true);
    try {
      final resp = await MobileProfileApiService.instance.getProfileOverview();
      if (mounted && resp.success && resp.data != null) {
        setState(() {
          _profileOverview = resp.data;
          _isLoadingOverview = false;
        });
      } else {
        if (mounted) {
          setState(() => _isLoadingOverview = false);
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingOverview = false);
      }
    }
  }

  Future<void> _loadPortfolioStats() async {
    try {
      final resp = await MobilePortfolioApiService.instance.getMobilePortfolio();
      if (mounted && resp.success && resp.data != null) {
        setState(() {
          _portfolioData = resp.data;
        });
      }
    } catch (_) {}
  }

  void _openKycScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const KycScreen()),
    ).then((_) {
      _loadProfileOverview();
    });
  }

  Future<void> _handleRefresh() async {
    await Future.wait([
      _loadProfileOverview(),
      AuthService.instance.fetchProfile(),
      _loadPortfolioStats(),
      _loadSecuritySettings(),
      _loadAppSettings(),
      MobileNotificationApiService.instance.refreshUnreadCount(),
    ]);
  }

  Future<void> _handleBiometricToggle() async {
    final isEnabled = AuthService.instance.isBiometricEnabled;
    if (isEnabled) {
      final confirmDisable = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Biometric Login',
            style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.navyText),
          ),
          content: const Text(
            'Do you want to disable biometric login on this device?',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep Enabled', style: TextStyle(color: AppColors.primaryBlue)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Disable', style: TextStyle(color: AppColors.stockRed)),
            ),
          ],
        ),
      );

      if (confirmDisable == true) {
        await AuthService.instance.disableBiometric();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Biometric login disabled.'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } else {
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => const BiometricSetupScreen(isFromSettings: true),
        ),
      );
      if (result == true && mounted) {
        setState(() {});
      }
    }
  }

  void _showEditSheet(String title) {
    if (title == 'Personal Information' || title == 'Profile Information') {
      _showEditPersonalInfoSheet();
    } else if (title == 'Contact Information') {
      _showEditContactInfoSheet();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Edit $title is available in verified mode.'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showEditPersonalInfoSheet() {
    final user = AuthService.instance.currentUser;
    final nameCtrl = TextEditingController(text: user.fullName);
    final dobCtrl = TextEditingController(text: user.dateOfBirth);
    final panCtrl = TextEditingController(text: user.panNumber);
    final countryCtrl = TextEditingController(text: user.country);
    String selectedAccountType =
        user.accountType.isNotEmpty ? user.accountType : 'INDIVIDUAL';

    // In Figma Screen 9, Email and Mobile are presented inside the personal information card
    final emailCtrl = TextEditingController(text: user.email);
    final phoneCtrl = TextEditingController(text: user.mobileNumber);

    String? nameError;
    String? dobError;
    String? panError;
    String? countryError;
    String? emailError;
    String? phoneError;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 12,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(ctx).size.height * 0.85,
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 38,
                            height: 4,
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: AppColors.borderSubtle,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Edit Personal Information',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.navyText,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Update your identity details below',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: AppColors.textSecondary, size: 20),
                              onPressed: () => Navigator.pop(ctx),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildEditTextField(
                          label: 'Full Name',
                          controller: nameCtrl,
                          hintText: 'Enter your full name',
                          prefixIcon: Icons.person_outline,
                          textCapitalization: TextCapitalization.words,
                          errorText: nameError,
                          onChanged: (_) {
                            if (nameError != null) setModalState(() => nameError = null);
                          },
                        ),
                        if (widget.isFigmaScreen9) ...[
                          const SizedBox(height: 14),
                          _buildEditTextField(
                            label: 'Email Address',
                            controller: emailCtrl,
                            hintText: 'name@example.com',
                            prefixIcon: Icons.mail_outline,
                            keyboardType: TextInputType.emailAddress,
                            errorText: emailError,
                            onChanged: (_) {
                              if (emailError != null) setModalState(() => emailError = null);
                            },
                          ),
                          const SizedBox(height: 14),
                          _buildEditTextField(
                            label: 'Mobile Number',
                            controller: phoneCtrl,
                            hintText: '9876543210',
                            prefixWidget: Padding(
                              padding: const EdgeInsets.only(left: 12, right: 8),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.smartphone_outlined, color: AppColors.primaryBlue, size: 20),
                                  SizedBox(width: 6),
                                  Text(
                                    '+91',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.navyText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            errorText: phoneError,
                            onChanged: (_) {
                              if (phoneError != null) setModalState(() => phoneError = null);
                            },
                          ),
                        ] else ...[
                          const SizedBox(height: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Account Type',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.navyText,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  _buildAccountTypeOption(
                                    'INDIVIDUAL',
                                    'Individual',
                                    selectedAccountType,
                                    (val) => setModalState(() => selectedAccountType = val),
                                  ),
                                  const SizedBox(width: 12),
                                  _buildAccountTypeOption(
                                    'CORPORATE',
                                    'Corporate',
                                    selectedAccountType,
                                    (val) => setModalState(() => selectedAccountType = val),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 14),
                        _buildEditTextField(
                          label: 'Date of Birth',
                          controller: dobCtrl,
                          hintText: '12 Mar 2000',
                          prefixIcon: Icons.calendar_today_outlined,
                          readOnly: true,
                          onTap: () => _pickDateForController(ctx, dobCtrl, setModalState),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.calendar_month_outlined, color: AppColors.primaryBlue, size: 20),
                            onPressed: () => _pickDateForController(ctx, dobCtrl, setModalState),
                          ),
                          errorText: dobError,
                        ),
                        const SizedBox(height: 14),
                        _buildEditTextField(
                          label: 'Country',
                          controller: countryCtrl,
                          hintText: 'e.g. India',
                          prefixIcon: Icons.public_outlined,
                          textCapitalization: TextCapitalization.words,
                          errorText: countryError,
                          onChanged: (_) {
                            if (countryError != null) setModalState(() => countryError = null);
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildEditTextField(
                          label: 'PAN Number',
                          controller: panCtrl,
                          hintText: 'ABCDE1234F',
                          prefixIcon: Icons.credit_card_outlined,
                          textCapitalization: TextCapitalization.characters,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(10),
                          ],
                          errorText: panError,
                          onChanged: (_) {
                            if (panError != null) setModalState(() => panError = null);
                          },
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(ctx),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  side: const BorderSide(color: AppColors.borderSubtle, width: 1.2),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  backgroundColor: AppColors.scaffoldBg,
                                ),
                                child: const Text(
                                  'Cancel',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.navyText,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  bool valid = true;
                                  final name = nameCtrl.text.trim();
                                  final dob = dobCtrl.text.trim();
                                  final pan = panCtrl.text.trim().toUpperCase();
                                  final country = countryCtrl.text.trim();

                                  String? nErr;
                                  String? dErr;
                                  String? pErr;
                                  String? cErr;
                                  String? eErr;
                                  String? phErr;

                                  if (name.isEmpty) {
                                    nErr = 'Please enter your full name';
                                    valid = false;
                                  } else if (name.length < 3) {
                                    nErr = 'Full name must be at least 3 characters';
                                    valid = false;
                                  }

                                  if (dob.isEmpty) {
                                    dErr = 'Please enter date of birth';
                                    valid = false;
                                  }

                                  if (pan.isEmpty) {
                                    pErr = 'Please enter your PAN number';
                                    valid = false;
                                  } else if (pan.length != 10) {
                                    pErr = 'PAN number must be 10 characters';
                                    valid = false;
                                  }

                                  if (country.isEmpty) {
                                    cErr = 'Please enter country';
                                    valid = false;
                                  }

                                  if (widget.isFigmaScreen9) {
                                    final em = emailCtrl.text.trim();
                                    final emailRegex = RegExp(
                                        r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                                    if (em.isEmpty) {
                                      eErr = 'Please enter email address';
                                      valid = false;
                                    } else if (!emailRegex.hasMatch(em)) {
                                      eErr = 'Please enter a valid email address';
                                      valid = false;
                                    }

                                    final ph = phoneCtrl.text.replaceAll(' ', '').trim();
                                    if (ph.isEmpty) {
                                      phErr = 'Please enter mobile number';
                                      valid = false;
                                    } else if (ph.length != 10 || !RegExp(r'^\d{10}$').hasMatch(ph)) {
                                      phErr = 'Please enter a valid 10-digit mobile number';
                                      valid = false;
                                    }
                                  }

                                  if (!valid) {
                                    setModalState(() {
                                      nameError = nErr;
                                      dobError = dErr;
                                      panError = pErr;
                                      countryError = cErr;
                                      emailError = eErr;
                                      phoneError = phErr;
                                    });
                                    return;
                                  }

                                  final current = AuthService.instance.currentUser;
                                  final updated = current.copyWith(
                                    fullName: name,
                                    dateOfBirth: dob,
                                    panNumber: pan,
                                    country: country,
                                    accountType: selectedAccountType,
                                    email: widget.isFigmaScreen9 ? emailCtrl.text.trim() : current.email,
                                    mobileNumber: widget.isFigmaScreen9
                                        ? phoneCtrl.text.replaceAll(' ', '').trim()
                                        : current.mobileNumber,
                                  );

                                  AuthService.instance.setCurrentUser(updated);
                                  if (_profileOverview != null) {
                                    final currentOverview = _profileOverview!;
                                    final updatedOverview = MobileProfileOverviewData(
                                      userId: currentOverview.userId,
                                      memberId: currentOverview.memberId,
                                      fullName: updated.fullName,
                                      email: widget.isFigmaScreen9 ? updated.email : currentOverview.email,
                                      mobileNumber: widget.isFigmaScreen9
                                          ? updated.mobileNumber
                                          : currentOverview.mobileNumber,
                                      accountType: updated.accountType,
                                      status: currentOverview.status,
                                      memberSince: currentOverview.memberSince,
                                      avatarInitials: updated.initials,
                                      kycCompleted: currentOverview.kycCompleted,
                                      kycStatus: currentOverview.kycStatus,
                                      kycBadgeText: currentOverview.kycBadgeText,
                                      kycBadgeColor: currentOverview.kycBadgeColor,
                                      tradingEligible: currentOverview.tradingEligible,
                                      panNumber: updated.panNumber,
                                      maskedAadhaarNumber: currentOverview.maskedAadhaarNumber,
                                      dateOfBirth: updated.dateOfBirth,
                                      bankAdded: currentOverview.bankAdded,
                                      bankName: currentOverview.bankName,
                                      maskedAccountNumber: currentOverview.maskedAccountNumber,
                                      ifscCode: currentOverview.ifscCode,
                                      primaryBankDisplay: currentOverview.primaryBankDisplay,
                                      companyName: currentOverview.companyName,
                                      designation: currentOverview.designation,
                                    );
                                    setState(() {
                                      _profileOverview = updatedOverview;
                                    });
                                    MobileProfileApiService.instance.profileNotifier.value = updatedOverview;
                                  }
                                  Navigator.pop(ctx);

                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Row(
                                          children: const [
                                            Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                                            SizedBox(width: 10),
                                            Expanded(
                                              child: Text('Personal information saved successfully'),
                                            ),
                                          ],
                                        ),
                                        backgroundColor: AppColors.stockGreen,
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  backgroundColor: AppColors.primaryBlue,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  elevation: 0,
                                ),
                                child: const Text(
                                  'Save Changes',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showEditContactInfoSheet() {
    final user = AuthService.instance.currentUser;
    final phoneCtrl = TextEditingController(text: user.mobileNumber);
    final emailCtrl = TextEditingController(text: user.email);
    final addressCtrl = TextEditingController(text: user.address);

    String? phoneError;
    String? emailError;
    String? addressError;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 12,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(ctx).size.height * 0.85,
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 38,
                            height: 4,
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: AppColors.borderSubtle,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Edit Contact Information',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.navyText,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Update your phone, email, and address',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: AppColors.textSecondary, size: 20),
                              onPressed: () => Navigator.pop(ctx),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildEditTextField(
                          label: 'Mobile Number',
                          controller: phoneCtrl,
                          hintText: '9876543210',
                          prefixWidget: Padding(
                            padding: const EdgeInsets.only(left: 12, right: 8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(Icons.smartphone_outlined, color: AppColors.primaryBlue, size: 20),
                                SizedBox(width: 6),
                                Text(
                                  '+91',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.navyText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(10),
                          ],
                          errorText: phoneError,
                          onChanged: (_) {
                            if (phoneError != null) setModalState(() => phoneError = null);
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildEditTextField(
                          label: 'Email Address',
                          controller: emailCtrl,
                          hintText: 'name@example.com',
                          prefixIcon: Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                          errorText: emailError,
                          onChanged: (_) {
                            if (emailError != null) setModalState(() => emailError = null);
                          },
                        ),
                        const SizedBox(height: 14),
                        _buildEditTextField(
                          label: 'Residential Address',
                          controller: addressCtrl,
                          hintText: 'Plot / Flat No, Street, City, State – PIN',
                          prefixIcon: Icons.location_on_outlined,
                          keyboardType: TextInputType.multiline,
                          maxLines: 3,
                          textCapitalization: TextCapitalization.sentences,
                          errorText: addressError,
                          onChanged: (_) {
                            if (addressError != null) setModalState(() => addressError = null);
                          },
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(ctx),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  side: const BorderSide(color: AppColors.borderSubtle, width: 1.2),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  backgroundColor: AppColors.scaffoldBg,
                                ),
                                child: const Text(
                                  'Cancel',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.navyText,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  bool valid = true;
                                  final ph = phoneCtrl.text.replaceAll(' ', '').trim();
                                  final em = emailCtrl.text.trim();
                                  final addr = addressCtrl.text.trim();

                                  String? phErr;
                                  String? emErr;
                                  String? addrErr;

                                  if (ph.isEmpty) {
                                    phErr = 'Please enter your mobile number';
                                    valid = false;
                                  } else if (ph.length != 10 || !RegExp(r'^\d{10}$').hasMatch(ph)) {
                                    phErr = 'Please enter a valid 10-digit mobile number';
                                    valid = false;
                                  }

                                  final emailRegex = RegExp(
                                      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
                                  if (em.isEmpty) {
                                    emErr = 'Please enter your email address';
                                    valid = false;
                                  } else if (!emailRegex.hasMatch(em)) {
                                    emErr = 'Please enter a valid email address';
                                    valid = false;
                                  }

                                  if (addr.isEmpty) {
                                    addrErr = 'Please enter your address';
                                    valid = false;
                                  } else if (addr.length < 5) {
                                    addrErr = 'Please enter a complete address';
                                    valid = false;
                                  }

                                  if (!valid) {
                                    setModalState(() {
                                      phoneError = phErr;
                                      emailError = emErr;
                                      addressError = addrErr;
                                    });
                                    return;
                                  }

                                  final current = AuthService.instance.currentUser;
                                  final updated = current.copyWith(
                                    mobileNumber: ph,
                                    email: em,
                                    address: addr,
                                  );

                                  AuthService.instance.setCurrentUser(updated);
                                  if (_profileOverview != null) {
                                    final currentOverview = _profileOverview!;
                                    final updatedOverview = MobileProfileOverviewData(
                                      userId: currentOverview.userId,
                                      memberId: currentOverview.memberId,
                                      fullName: currentOverview.fullName,
                                      email: updated.email,
                                      mobileNumber: updated.mobileNumber,
                                      accountType: currentOverview.accountType,
                                      status: currentOverview.status,
                                      memberSince: currentOverview.memberSince,
                                      avatarInitials: currentOverview.avatarInitials,
                                      kycCompleted: currentOverview.kycCompleted,
                                      kycStatus: currentOverview.kycStatus,
                                      kycBadgeText: currentOverview.kycBadgeText,
                                      kycBadgeColor: currentOverview.kycBadgeColor,
                                      tradingEligible: currentOverview.tradingEligible,
                                      panNumber: currentOverview.panNumber,
                                      maskedAadhaarNumber: currentOverview.maskedAadhaarNumber,
                                      dateOfBirth: currentOverview.dateOfBirth,
                                      bankAdded: currentOverview.bankAdded,
                                      bankName: currentOverview.bankName,
                                      maskedAccountNumber: currentOverview.maskedAccountNumber,
                                      ifscCode: currentOverview.ifscCode,
                                      primaryBankDisplay: currentOverview.primaryBankDisplay,
                                      companyName: currentOverview.companyName,
                                      designation: currentOverview.designation,
                                    );
                                    setState(() {
                                      _profileOverview = updatedOverview;
                                    });
                                    MobileProfileApiService.instance.profileNotifier.value = updatedOverview;
                                  }
                                  Navigator.pop(ctx);

                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Row(
                                          children: const [
                                            Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                                            SizedBox(width: 10),
                                            Expanded(
                                              child: Text('Contact information saved successfully'),
                                            ),
                                          ],
                                        ),
                                        backgroundColor: AppColors.stockGreen,
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  backgroundColor: AppColors.primaryBlue,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  elevation: 0,
                                ),
                                child: const Text(
                                  'Save Changes',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _pickDateForController(
    BuildContext ctx,
    TextEditingController controller,
    StateSetter setModalState,
  ) async {
    DateTime initialDate = DateTime(2000, 3, 12);
    try {
      final parts = controller.text.trim().split(RegExp(r'\s+'));
      if (parts.length == 3) {
        final day = int.tryParse(parts[0]);
        final monthMap = {
          'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6,
          'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12
        };
        final m = monthMap[parts[1].toLowerCase()];
        final y = int.tryParse(parts[2]);
        if (day != null && m != null && y != null) {
          initialDate = DateTime(y, m, day);
        }
      }
    } catch (_) {}

    final now = DateTime.now();
    final picked = await showDatePicker(
      context: ctx,
      initialDate: initialDate,
      firstDate: DateTime(1940),
      lastDate: DateTime(now.year - 15, now.month, now.day),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryBlue,
              onPrimary: Colors.white,
              onSurface: AppColors.navyText,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      final formatted = '${picked.day} ${months[picked.month - 1]} ${picked.year}';
      setModalState(() {
        controller.text = formatted;
      });
    }
  }

  Widget _buildAccountTypeOption(
    String value,
    String label,
    String selectedValue,
    ValueChanged<String> onSelected,
  ) {
    final isSelected = selectedValue.toUpperCase() == value.toUpperCase();
    return Expanded(
      child: InkWell(
        onTap: () => onSelected(value),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryBlue : AppColors.scaffoldBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppColors.primaryBlue : AppColors.borderSubtle,
              width: 1.2,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: isSelected ? Colors.white : AppColors.navyText,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEditTextField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    IconData? prefixIcon,
    Widget? prefixWidget,
    Widget? suffixIcon,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    TextCapitalization textCapitalization = TextCapitalization.none,
    int maxLines = 1,
    VoidCallback? onTap,
    bool readOnly = false,
    ValueChanged<String>? onChanged,
    String? errorText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.navyText,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: errorText != null ? AppColors.stockRed : AppColors.borderSubtle,
              width: 1.2,
            ),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            textCapitalization: textCapitalization,
            maxLines: maxLines,
            readOnly: readOnly,
            onTap: onTap,
            onChanged: onChanged,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.navyText,
            ),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: InputBorder.none,
              hintText: hintText,
              hintStyle: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textMuted,
                fontWeight: FontWeight.w400,
              ),
              prefixIcon: prefixWidget ??
                  (prefixIcon != null
                      ? Icon(prefixIcon, color: AppColors.primaryBlue, size: 20)
                      : null),
              prefixIconConstraints: const BoxConstraints(minWidth: 42, minHeight: 20),
              suffixIcon: suffixIcon,
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              errorText,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.stockRed,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ],
    );
  }

  void _signOut() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Sign Out',
          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.navyText),
        ),
        content: const Text(
          'Are you sure you want to sign out from your trading account?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.primaryBlue)),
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
    if (widget.isFigmaScreen9) {
      return _buildFigmaScreen9White(context);
    }
    return _buildOriginalProfile(context);
  }

  // =========================================================================
  // MODE 1: ORIGINAL DETAILED PROFILE ("mundhu em undho adey")
  // Used when clicking Profile Avatar from Top Header Bar
  // =========================================================================
  Widget _buildOriginalProfile(BuildContext context) {
    return AnimatedBuilder(
      animation: AuthService.instance,
      builder: (context, _) {
        final user = AuthService.instance.currentUser;

        final scrollableBody = RefreshIndicator(
          onRefresh: _handleRefresh,
          color: AppColors.primaryBlue,
          child: SingleChildScrollView(
            controller: widget.scrollController,
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Profile Title Row
                _buildProfileTitleRow(),
                if (_isLoadingOverview && _profileOverview == null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: LinearProgressIndicator(
                      minHeight: 2,
                      backgroundColor: Colors.transparent,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
                    ),
                  ),
                const SizedBox(height: 14),

                // 1. User Profile Header Card
                _buildUserProfileCard(user),
                const SizedBox(height: 14),

                // 2. Account Status Banner
                _buildAccountActiveBanner(user),
                const SizedBox(height: 20),

                // 3. Personal Information Section
                _buildSectionHeader(
                  title: 'Personal Information',
                  onEdit: () => _showEditSheet('Personal Information'),
                ),
                const SizedBox(height: 8),
                _buildPersonalInfoCard(user),
                const SizedBox(height: 20),

                // 4. Contact Information Section
                _buildSectionHeader(
                  title: 'Contact Information',
                  onEdit: () => _showEditSheet('Contact Information'),
                ),
                const SizedBox(height: 8),
                _buildContactInfoCard(user),
                const SizedBox(height: 20),

                // 5. Security & Account Section
                _buildSectionHeader(
                  title: 'Security & Account',
                  showEdit: false,
                ),
                const SizedBox(height: 8),
                _buildSecurityCard(),
                const SizedBox(height: 28),
              ],
            ),
          ),
        );

        if (widget.onSwitchTab != null) {
          return scrollableBody;
        }

        return Scaffold(
          backgroundColor: AppColors.scaffoldLight,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  color: AppColors.scaffoldLight,
                  padding: const EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 6.0),
                  child: _buildTopBar(user),
                ),
                Expanded(child: scrollableBody),
              ],
            ),
          ),
          bottomNavigationBar: _buildBottomNav(context),
        );
      },
    );
  }

  Widget _buildTopBar(UserModel user) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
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
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: AppColors.navyText,
                    size: 26,
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const NotificationCenterScreen()),
                    ).then((_) => MobileNotificationApiService.instance.refreshUnreadCount());
                  },
                ),
                ValueListenableBuilder<int>(
                  valueListenable: MobileNotificationApiService.instance.unreadCountNotifier,
                  builder: (context, unreadCount, _) {
                    if (unreadCount <= 0) return const SizedBox.shrink();
                    return Positioned(
                      right: 8,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.primaryRed,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          unreadCount > 99 ? '99+' : '$unreadCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(width: 4),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.blueRoyal,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primaryBlue, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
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
          ],
        ),
      ],
    );
  }

  Widget _buildProfileTitleRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Profile',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navyText,
                  letterSpacing: -0.3,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Manage your personal information',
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
        InkWell(
          onTap: () => _showEditSheet('Profile Information'),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.graySurface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.borderContainer),
            ),
            child: const Icon(
              Icons.edit_outlined,
              color: AppColors.navyText,
              size: 18,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileAvatarContent(String? photoPath, String initials) {
    final initialsWidget = Text(
      initials,
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: Colors.white,
        letterSpacing: -0.5,
      ),
    );

    if (photoPath == null || photoPath.trim().isEmpty) {
      return initialsWidget;
    }

    if (kIsWeb) {
      return ClipOval(
        child: Image.network(
          photoPath,
          width: 64,
          height: 64,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => initialsWidget,
        ),
      );
    }

    final file = File(photoPath);
    if (!file.existsSync()) {
      return initialsWidget;
    }

    return ClipOval(
      child: Image.file(
        file,
        width: 64,
        height: 64,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => initialsWidget,
      ),
    );
  }

  Widget _buildUserProfileCard(UserModel user) {
    final initials = _profileOverview?.avatarInitials.isNotEmpty == true
        ? _profileOverview!.avatarInitials
        : user.initials;
    final fullName = _profileOverview?.fullName.isNotEmpty == true
        ? _profileOverview!.fullName
        : user.fullName;
    final email = _profileOverview?.email.isNotEmpty == true
        ? _profileOverview!.email
        : user.email;
    final mobile = _profileOverview?.mobileNumber.isNotEmpty == true
        ? _profileOverview!.mobileNumber
        : user.formattedMobile;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.iceWhiteBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderInfoBox, width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: AppColors.navyDark,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: _buildProfileAvatarContent(user.profilePhotoPath, initials),
              ),
              Positioned(
                right: -6,
                bottom: -6,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _takeAndUploadProfilePhoto,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: AppColors.navyDark,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      alignment: Alignment.center,
                      child: _isTakingPhoto
                          ? const SizedBox(
                              width: 10,
                              height: 10,
                              child: CircularProgressIndicator(
                                strokeWidth: 1.5,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 11,
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fullName,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navyText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  email,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSlate,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  mobile,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSlate,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    if ((_profileOverview?.kycBadgeText ?? '').isNotEmpty)
                      _buildVerificationBadge(_profileOverview!.kycBadgeText)
                    else
                      _buildVerificationBadge(user.kycCompleted ? 'KYC Verified' : 'Mobile Verified'),
                    if (_profileOverview?.tradingEligible == true)
                      _buildVerificationBadge('Trading Eligible')
                    else
                      _buildVerificationBadge('Email Verified'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(
            Icons.chevron_right,
            color: AppColors.textSlate,
            size: 22,
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.softMintBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(1.5),
            decoration: const BoxDecoration(
              color: AppColors.stockGreenVibrant,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, size: 8, color: Colors.white),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.greenDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountActiveBanner(UserModel user) {
    final isKycDone = _profileOverview?.kycCompleted ?? user.kycCompleted;
    final status = _profileOverview?.status ?? user.status;
    final badgeText = _profileOverview?.kycBadgeText;
    final memberId = _profileOverview?.memberId;

    return InkWell(
      onTap: _openKycScreen,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.profileBlueTint,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderBlueSubtle, width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: AppColors.blueIceTint,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                isKycDone ? Icons.verified_user_rounded : Icons.pending_actions_rounded,
                color: isKycDone ? AppColors.stockGreenVibrant : AppColors.blueRoyal,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    memberId != null && memberId.isNotEmpty
                        ? '$status Account · $memberId'
                        : (isKycDone ? 'Your account is active' : 'Account: $status'),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    badgeText != null && badgeText.isNotEmpty
                        ? '$badgeText · ${_profileOverview?.tradingEligible == true ? 'Trading Eligible' : 'Trading Inactive'}'
                        : (isKycDone
                            ? 'KYC & Bank Verified'
                            : 'Tap to complete KYC & Bank verification'),
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSlate,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.blueRoyal,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    bool showEdit = true,
    VoidCallback? onEdit,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.navyText,
              letterSpacing: -0.2,
            ),
          ),
          if (showEdit)
            GestureDetector(
              onTap: onEdit,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      'Edit',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.blueVibrant,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: AppColors.blueVibrant,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoCard(UserModel user) {
    final memberId = _profileOverview?.memberId;
    final fullName = _profileOverview?.fullName.isNotEmpty == true
        ? _profileOverview!.fullName
        : user.fullName;
    final accountType = _profileOverview?.accountType.isNotEmpty == true
        ? _profileOverview!.accountType
        : user.accountType;
    final accountStatus = _profileOverview?.status.isNotEmpty == true
        ? _profileOverview!.status
        : user.status;
    final memberSince = _profileOverview?.memberSince;
    final dob = _profileOverview?.dateOfBirth.isNotEmpty == true
        ? _profileOverview!.dateOfBirth
        : user.dateOfBirth;
    final country = user.country;
    final pan = _profileOverview?.panNumber.isNotEmpty == true
        ? _profileOverview!.panNumber
        : user.panNumber;
    final aadhaar = _profileOverview?.maskedAadhaarNumber ?? user.maskedAadhaarNumber;
    final tradingEligible = _profileOverview != null
        ? (_profileOverview!.tradingEligible ? 'Eligible to Trade' : 'Trading Inactive')
        : null;
    final bankDisplay = _profileOverview?.primaryBankDisplay ??
        (_profileOverview?.bankName != null
            ? '${_profileOverview!.bankName} (${_profileOverview!.maskedAccountNumber})'
            : (user.bankName != null
                ? '${user.bankName} (${user.maskedAccountNumber ?? ''})'
                : null));
    final ifsc = _profileOverview?.ifscCode;
    final company = _profileOverview?.companyName;
    final designation = _profileOverview?.designation;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle, width: 1.2),
      ),
      child: Column(
        children: [
          if (memberId != null && memberId.isNotEmpty) ...[
            _buildInfoRow(
              icon: Icons.tag,
              label: 'Member ID',
              value: memberId,
            ),
            const Divider(height: 1, color: AppColors.grayLightBg),
          ],
          _buildInfoRow(
            icon: Icons.person_outline,
            label: 'Full Name',
            value: fullName,
          ),
          if (designation != null && designation.isNotEmpty) ...[
            const Divider(height: 1, color: AppColors.grayLightBg),
            _buildInfoRow(
              icon: Icons.work_outline,
              label: 'Designation',
              value: designation,
            ),
          ],
          if (company != null && company.isNotEmpty) ...[
            const Divider(height: 1, color: AppColors.grayLightBg),
            _buildInfoRow(
              icon: Icons.business_outlined,
              label: 'Company',
              value: company,
            ),
          ],
          const Divider(height: 1, color: AppColors.grayLightBg),
          _buildInfoRow(
            icon: Icons.badge_outlined,
            label: 'Account Type',
            value: accountType,
          ),
          if (accountStatus.isNotEmpty) ...[
            const Divider(height: 1, color: AppColors.grayLightBg),
            _buildInfoRow(
              icon: Icons.verified_outlined,
              label: 'Account Status',
              value: accountStatus,
            ),
          ],
          if (memberSince != null && memberSince.isNotEmpty) ...[
            const Divider(height: 1, color: AppColors.grayLightBg),
            _buildInfoRow(
              icon: Icons.access_time_outlined,
              label: 'Member Since',
              value: memberSince,
            ),
          ],
          const Divider(height: 1, color: AppColors.grayLightBg),
          _buildInfoRow(
            icon: Icons.calendar_today_outlined,
            label: 'Date of Birth',
            value: dob,
          ),
          if (country.isNotEmpty) ...[
            const Divider(height: 1, color: AppColors.grayLightBg),
            _buildInfoRow(
              icon: Icons.location_on_outlined,
              label: 'Country',
              value: country,
            ),
          ],
          const Divider(height: 1, color: AppColors.grayLightBg),
          _buildInfoRow(
            icon: Icons.credit_card_outlined,
            label: 'PAN Number',
            value: pan,
          ),
          if (aadhaar != null && aadhaar.isNotEmpty) ...[
            const Divider(height: 1, color: AppColors.grayLightBg),
            _buildInfoRow(
              icon: Icons.fingerprint,
              label: 'Aadhaar (Masked)',
              value: aadhaar,
            ),
          ],
          if (tradingEligible != null) ...[
            const Divider(height: 1, color: AppColors.grayLightBg),
            _buildInfoRow(
              icon: Icons.trending_up,
              label: 'Trading Status',
              value: tradingEligible,
            ),
          ],
          if (bankDisplay != null && bankDisplay.isNotEmpty) ...[
            const Divider(height: 1, color: AppColors.grayLightBg),
            _buildInfoRow(
              icon: Icons.account_balance_outlined,
              label: 'Bank Account',
              value: bankDisplay,
            ),
          ],
          if (ifsc != null && ifsc.isNotEmpty) ...[
            const Divider(height: 1, color: AppColors.grayLightBg),
            _buildInfoRow(
              icon: Icons.numbers_outlined,
              label: 'IFSC Code',
              value: ifsc,
            ),
          ],
          if (user.referralCode != null && user.referralCode!.isNotEmpty) ...[
            const Divider(height: 1, color: AppColors.grayLightBg),
            _buildInfoRow(
              icon: Icons.card_giftcard_outlined,
              label: 'Referral Code',
              value: user.referralCode!,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildContactInfoCard(UserModel user) {
    final mobile = _profileOverview?.mobileNumber.isNotEmpty == true
        ? _profileOverview!.mobileNumber
        : user.formattedMobile;
    final email = _profileOverview?.email.isNotEmpty == true
        ? _profileOverview!.email
        : user.email;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle, width: 1.2),
      ),
      child: Column(
        children: [
          _buildInfoRow(
            icon: Icons.smartphone_outlined,
            label: 'Mobile Number',
            value: mobile,
          ),
          const Divider(height: 1, color: AppColors.grayLightBg),
          _buildInfoRow(
            icon: Icons.mail_outline,
            label: 'Email Address',
            value: email,
          ),
          const Divider(height: 1, color: AppColors.grayLightBg),
          _buildInfoRow(
            icon: Icons.location_on_outlined,
            label: 'Address',
            value: user.address,
            isMultiLine: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle, width: 1.2),
      ),
      child: Column(
        children: [
          _buildSecurityRow(
            icon: Icons.lock_outline,
            label: 'Password',
            value: '••••••••',
            onTap: () => _showEditSheet('Password'),
          ),
          const Divider(height: 1, color: AppColors.grayLightBg),
          _buildSecurityRow(
            icon: Icons.fingerprint,
            label: 'Biometric Login',
            value: AuthService.instance.isBiometricEnabled ? 'Enabled' : 'Disabled',
            valueColor: AuthService.instance.isBiometricEnabled
                ? AppColors.stockGreenVibrant
                : AppColors.textSlate,
            onTap: _handleBiometricToggle,
          ),
          const Divider(height: 1, color: AppColors.grayLightBg),
          _buildSecurityRow(
            icon: Icons.shield_outlined,
            label: 'Two-Factor Authentication',
            value: _securitySettings != null
                ? (_securitySettings!.twoFactorEnabled ? 'Enabled' : 'Disabled')
                : '—',
            valueColor: _securitySettings?.twoFactorEnabled == true
                ? AppColors.stockGreenVibrant
                : AppColors.textSlate,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FigmaSecurityScreen()),
              ).then((_) => _loadSecuritySettings());
            },
          ),
          const Divider(height: 1, color: AppColors.grayLightBg),
          InkWell(
            onTap: _signOut,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
              child: Row(
                children: const [
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: Center(
                      child: Icon(Icons.logout_rounded, size: 19, color: AppColors.stockRed),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Sign Out',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.stockRed,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: AppColors.stockRed,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    bool isMultiLine = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      child: Row(
        crossAxisAlignment:
            isMultiLine ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(top: isMultiLine ? 2.0 : 0.0),
            child: SizedBox(
              width: 22,
              height: 22,
              child: Center(
                child: Icon(icon, size: 19, color: AppColors.textSlate),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textSlate,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.navyText,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: Center(
                child: Icon(icon, size: 19, color: AppColors.textSlate),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSlate,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: valueColor ?? AppColors.navyText,
                letterSpacing: value.contains('•') ? 2.5 : 0.0,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_right,
              size: 18,
              color: AppColors.slateGray400,
            ),
          ],
        ),
      ),
    );
  }

  Widget? _buildBottomNav(BuildContext context) {
    if (widget.onSwitchTab != null) return null;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
        border: const Border(
          top: BorderSide(color: AppColors.divider, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStandaloneNavItem(context, 0, Icons.home_rounded, 'Home'),
              _buildStandaloneNavItem(context, 1, Icons.bar_chart_rounded, 'Market'),
              _buildStandaloneNavItem(context, 2, Icons.swap_horiz_rounded, 'Trade'),
              _buildStandaloneNavItem(context, 3, Icons.pie_chart_outline_rounded, 'Portfolio'),
              _buildStandaloneNavItem(context, 4, Icons.more_horiz_rounded, 'More'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStandaloneNavItem(BuildContext context, int index, IconData icon, String label) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => MainNavigationShell(initialIndex: index)),
          (route) => false,
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: AppColors.textMuted),
            const SizedBox(height: 3),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // MODE 2: FIGMA SCREEN 9 LAYOUT WITH WHITE COLOR BACKGROUND
  // Used when clicking Profile inside the More Screen ("present unnadhi with white background")
  // =========================================================================
  Widget _buildFigmaScreen9White(BuildContext context) {
    return AnimatedBuilder(
      animation: AuthService.instance,
      builder: (context, _) {
        final user = AuthService.instance.currentUser;

        return LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final double horizontalPadding = screenWidth < 360
                ? 12.0
                : (screenWidth < 400 ? 16.0 : 20.0);

            final scrollableBody = Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: RefreshIndicator(
                  onRefresh: _handleRefresh,
                  color: AppColors.primaryBlue,
                  backgroundColor: Colors.white,
                  child: SingleChildScrollView(
                    controller: widget.scrollController,
                    physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: 14.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_isLoadingOverview && _profileOverview == null)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 8),
                            child: LinearProgressIndicator(
                              minHeight: 2,
                              backgroundColor: Colors.transparent,
                              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
                            ),
                          ),
                        // Figma 9.1: Top Profile Header Row (Avatar with initials, details, edit pen)
                        _buildWhiteFigmaProfileHeader(user),
                        const SizedBox(height: 16),

                        // Figma 9.1: 3-Metrics Stat Grid (Portfolio, Holdings, Trades)
                        _buildWhiteFigmaStatGrid(),
                        const SizedBox(height: 16),

                        // Figma 9.1: Personal Information Card (Email, Mobile, DOB, PAN, KYC Status)
                        _buildWhiteFigmaPersonalInfoCard(user),
                        const SizedBox(height: 16),

                        // Figma 9.1: Action Menu List (6 tiles: KYC, Bank, Security, Devices, Docs, Settings)
                        _buildWhiteFigmaActionMenu(user),
                        const SizedBox(height: 20),

                        // Figma 9.1: Sign Out Button
                        _buildWhiteFigmaSignOutButton(),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            );

            return Scaffold(
              backgroundColor: AppColors.scaffoldBg,
              appBar: AppBar(
                backgroundColor: Colors.white,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.navyText, size: 18),
                  onPressed: () => Navigator.pop(context),
                ),
                title: const Text(
                  'My Profile',
                  style: TextStyle(
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navyText,
                  ),
                ),
                centerTitle: false,
                actions: [
                  IconButton(
                    icon: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(Icons.notifications_none_rounded, color: AppColors.navyText, size: 24),
                        ValueListenableBuilder<int>(
                          valueListenable: MobileNotificationApiService.instance.unreadCountNotifier,
                          builder: (context, unreadCount, _) {
                            if (unreadCount <= 0) return const SizedBox.shrink();
                            return Positioned(
                              right: -2,
                              top: -2,
                              child: Container(
                                padding: const EdgeInsets.all(3.5),
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryRed,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  unreadCount > 99 ? '99+' : '$unreadCount',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const NotificationCenterScreen()),
                      ).then((_) => MobileNotificationApiService.instance.refreshUnreadCount());
                    },
                  ),
                  const SizedBox(width: 8),
                ],
              ),
              body: scrollableBody,
            );
          },
        );
      },
    );
  }

  Widget _buildWhiteFigmaProfileHeader(UserModel user) {
    final initials = _profileOverview?.avatarInitials.isNotEmpty == true
        ? _profileOverview!.avatarInitials
        : user.initials;
    final fullName = _profileOverview?.fullName.isNotEmpty == true
        ? _profileOverview!.fullName
        : user.fullName;
    final memberId = _profileOverview?.memberId.isNotEmpty == true
        ? _profileOverview!.memberId
        : (user.referralCode?.isNotEmpty == true
            ? 'ATR-MBR-${user.referralCode}'
            : '');
    final memberSince = _profileOverview?.memberSince.isNotEmpty == true
        ? 'Member since ${_profileOverview!.memberSince}'
        : '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderSubtle, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryBlue.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  initials,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              Positioned(
                right: -3,
                bottom: -3,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppColors.stockGreen,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.check,
                    size: 12,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fullName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navyText,
                    letterSpacing: -0.2,
                  ),
                ),
                if (memberId.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    memberId,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (memberSince.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    memberSince,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () => _showEditSheet('Profile Information'),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.softBlueBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderSubtle, width: 1),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.edit_outlined,
                size: 18,
                color: AppColors.primaryBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWhiteFigmaStatGrid() {
    final portfolioVal = _portfolioData != null
        ? _portfolioData!.formattedTotalPortfolioValue
        : '—';
    final holdingsCount = _portfolioData != null
        ? '${_portfolioData!.holdings.length} Cos'
        : '—';
    final tradesCount = _portfolioData != null
        ? '${_portfolioData!.orders.length}'
        : '—';

    return Row(
      children: [
        _buildWhiteStatCard(value: portfolioVal, label: 'PORTFOLIO'),
        const SizedBox(width: 8),
        _buildWhiteStatCard(value: holdingsCount, label: 'HOLDINGS'),
        const SizedBox(width: 8),
        _buildWhiteStatCard(value: tradesCount, label: 'TRADES'),
      ],
    );
  }

  Widget _buildWhiteStatCard({required String value, required String label}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderSubtle, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'monospace',
                  color: AppColors.navyText,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWhiteFigmaPersonalInfoCard(UserModel user) {
    final email = _profileOverview?.email.isNotEmpty == true ? _profileOverview!.email : user.email;
    final mobile = _profileOverview?.mobileNumber.isNotEmpty == true ? _profileOverview!.mobileNumber : user.formattedMobile;
    final dob = _profileOverview?.dateOfBirth.isNotEmpty == true ? _profileOverview!.dateOfBirth : user.dateOfBirth;
    final pan = _profileOverview?.panNumber.isNotEmpty == true ? _profileOverview!.panNumber : user.panNumber;
    final aadhaar = _profileOverview?.maskedAadhaarNumber ?? user.maskedAadhaarNumber;
    final bank = _profileOverview?.primaryBankDisplay ??
        (_profileOverview?.bankName != null ? '${_profileOverview!.bankName} (${_profileOverview!.maskedAccountNumber})' : null);
    final kycBadge = _profileOverview?.kycBadgeText ??
        _profileOverview?.kycStatus ??
        (user.kycCompleted ? 'VERIFIED' : 'PENDING');
    final isVerified = _profileOverview?.kycCompleted == true ||
        _profileOverview?.kycStatus == 'VERIFIED' ||
        user.kycCompleted;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'PERSONAL INFORMATION',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textSecondary,
                  letterSpacing: 1.2,
                ),
              ),
              GestureDetector(
                onTap: () => _showEditSheet('Personal Information'),
                child: const Text(
                  'Edit',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _buildWhitePersonalRow('Email', email),
          _buildWhitePersonalRow('Mobile', mobile),
          _buildWhitePersonalRow('Date of Birth', dob),
          _buildWhitePersonalRow('PAN', pan),
          if (aadhaar != null && aadhaar.isNotEmpty)
            _buildWhitePersonalRow('Aadhaar', aadhaar),
          if (bank != null && bank.isNotEmpty)
            _buildWhitePersonalRow('Bank', bank),
          if (_profileOverview != null)
            _buildWhitePersonalRow('Trading Eligible', _profileOverview!.tradingEligible ? 'Yes' : 'No'),
          if ((_profileOverview?.designation ?? '').isNotEmpty)
            _buildWhitePersonalRow('Designation', _profileOverview!.designation),
          if ((_profileOverview?.companyName ?? '').isNotEmpty)
            _buildWhitePersonalRow('Company', _profileOverview!.companyName ?? ''),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 9.5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'KYC Status',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: isVerified ? AppColors.greenLightTint : AppColors.stockAmberBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isVerified ? AppColors.stockGreenBorder : AppColors.stockAmberBorder,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isVerified ? Icons.check : Icons.access_time,
                        size: 10,
                        color: isVerified ? AppColors.stockGreen : AppColors.stockAmber,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        kycBadge.toUpperCase(),
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: isVerified ? AppColors.stockGreen : AppColors.stockAmber,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWhitePersonalRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9.5),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.divider, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.navyText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWhiteFigmaActionMenu(UserModel user) {
    final isBiometricOn = AuthService.instance.isBiometricEnabled;
    final isKycVerified = _profileOverview?.kycCompleted == true ||
        _profileOverview?.kycStatus == 'VERIFIED' ||
        user.kycCompleted;
    final kycBadge = _profileOverview != null
        ? (_profileOverview!.kycStatus.isNotEmpty
            ? _profileOverview!.kycStatus
            : (_profileOverview!.kycCompleted ? 'VERIFIED' : 'PENDING'))
        : (user.kycCompleted ? 'VERIFIED' : 'PENDING');
    final kycSub = _profileOverview?.kycBadgeText ?? '';
    final bankSub = (_profileOverview?.primaryBankDisplay ?? '').isNotEmpty
        ? _profileOverview!.primaryBankDisplay
        : (_profileOverview != null && _profileOverview!.bankName.isNotEmpty
            ? '${_profileOverview!.bankName} (${_profileOverview!.maskedAccountNumber})'
            : (user.bankName != null && user.bankName!.isNotEmpty
                ? '${user.bankName} (${user.maskedAccountNumber ?? ''})'
                : ''));
    final devicesSub = _securitySettings != null
        ? (_securitySettings!.activeDevicesSummary.isNotEmpty
            ? _securitySettings!.activeDevicesSummary
            : '${_securitySettings!.activeDevicesCount} device(s)')
        : '';
    final settingsSub = _appSettings != null
        ? [
            if (_appSettings!.theme.isNotEmpty) 'Theme: ${_appSettings!.theme}',
            if (_appSettings!.language.isNotEmpty) _appSettings!.language,
          ].join(' · ')
        : '';

    return Column(
      children: [
        _buildWhiteActionTile(
          emoji: '🪪',
          title: 'KYC & Verification',
          subtitle: kycSub,
          badgeText: kycBadge,
          badgeColor: isKycVerified ? AppColors.stockGreen : AppColors.stockAmber,
          badgeBg: isKycVerified ? AppColors.greenLightTint : AppColors.stockAmberBg,
          onTap: _openKycScreen,
        ),
        const SizedBox(height: 8),
        _buildWhiteActionTile(
          emoji: '🏦',
          title: 'Bank & Settlement Accounts',
          subtitle: bankSub,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FigmaBankAccountsScreen()),
            ).then((_) => _loadProfileOverview());
          },
        ),
        const SizedBox(height: 8),
        _buildWhiteActionTile(
          emoji: '🔒',
          title: 'Security Settings',
          subtitle: 'Biometric Login',
          statusText: isBiometricOn ? 'Enabled' : 'Disabled',
          statusColor: isBiometricOn ? AppColors.stockGreen : AppColors.textSecondary,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FigmaSecurityScreen()),
            ).then((_) {
              _loadSecuritySettings();
              if (mounted) setState(() {});
            });
          },
        ),
        const SizedBox(height: 8),
        _buildWhiteActionTile(
          emoji: '📱',
          title: 'Active Devices',
          subtitle: devicesSub,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FigmaActiveDevicesScreen()),
            ).then((_) => _loadSecuritySettings());
          },
        ),
        const SizedBox(height: 8),
        _buildWhiteActionTile(
          emoji: '📄',
          title: 'Documents',
          subtitle: 'KYC, Agreements, Statements',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FigmaDocumentsScreen()),
            );
          },
        ),
        const SizedBox(height: 8),
        _buildWhiteActionTile(
          emoji: '⚙️',
          title: 'App Settings',
          subtitle: settingsSub,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FigmaSettingsScreen()),
            ).then((_) => _loadAppSettings());
          },
        ),
      ],
    );
  }

  Widget _buildWhiteActionTile({
    required String emoji,
    required String title,
    required String subtitle,
    String? statusText,
    Color? statusColor,
    String? badgeText,
    Color? badgeColor,
    Color? badgeBg,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderSubtle, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Text(
              emoji,
              style: const TextStyle(fontSize: 20),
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
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (statusText != null) ...[
              const SizedBox(width: 6),
              Text(
                statusText,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: statusColor ?? AppColors.stockGreen,
                ),
              ),
            ],
            if (badgeText != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeBg ?? AppColors.greenLightTint,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    color: badgeColor ?? AppColors.stockGreen,
                  ),
                ),
              ),
            ],
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right,
              size: 18,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWhiteFigmaSignOutButton() {
    return InkWell(
      onTap: _signOut,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.redBorderLight,
            width: 1.2,
          ),
          color: AppColors.redLightSurface,
        ),
        alignment: Alignment.center,
        child: const Text(
          'Sign Out',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColors.stockRed,
          ),
        ),
      ),
    );
  }
}
