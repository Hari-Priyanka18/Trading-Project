import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import 'external_requests_screen.dart';

/// Screen 8.1: External Access Request (Figma Reference: 08 — External Member Requests / 8.1 External Access Request)
class ExternalAccessRequestScreen extends StatefulWidget {
  const ExternalAccessRequestScreen({super.key});

  @override
  State<ExternalAccessRequestScreen> createState() => _ExternalAccessRequestScreenState();
}

class _ExternalAccessRequestScreenState extends State<ExternalAccessRequestScreen> {
  int _currentStep = 1; // 1, 2, 3

  // Form Controllers
  final _nameController = TextEditingController(text: 'Suresh Patel');
  final _emailController = TextEditingController(text: 'suresh@patelcapital.com');
  final _phoneController = TextEditingController(text: '9900122334');
  final _orgController = TextEditingController(text: 'Patel Capital Ventures');
  final _designationController = TextEditingController(text: 'Managing Director');
  final _panController = TextEditingController(text: 'ABCDE1234F');
  final _amountController = TextEditingController(text: '₹5,00,000+');

  String _selectedPurpose = 'Strategic Investment';
  final List<String> _purposes = [
    'Strategic Investment',
    'Portfolio Diversification',
    'Long-term Holdings',
    'Other',
  ];

  final Map<String, bool> _uploadedDocs = {
    'PAN Card': true,
    'Aadhaar / Passport': true,
    'Bank Statement (3 months)': true,
    'Net Worth Certificate': true,
  };

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _orgController.dispose();
    _designationController.dispose();
    _panController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.navyText, size: 18),
          tooltip: 'Back',
          onPressed: () {
            if (_currentStep > 1) {
              setState(() => _currentStep--);
            } else {
              Navigator.pop(context);
            }
          },
        ),
        title: const Text(
          'Access Request',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            children: [
              // 1. Stepper Progress Indicator (Figma 8.1)
              _buildStepIndicator(),
              const SizedBox(height: 8),

              Text(
                ['Applicant Details', 'Purpose & Documents', 'Review & Submit'][_currentStep - 1],
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),

              // 2. Step Specific Content
              if (_currentStep == 1) _buildStep1ApplicantInfo(),
              if (_currentStep == 2) _buildStep2PurposeAndDocs(),
              if (_currentStep == 3) _buildStep3ReviewAndSubmit(),

              const SizedBox(height: 24),

              // 3. Navigation Buttons
              Row(
                children: [
                  if (_currentStep > 1) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => _currentStep--),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: AppColors.borderSubtle),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          backgroundColor: Colors.white,
                        ),
                        child: const Text(
                          'Back',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.navyText),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_currentStep == 1) {
                          final phone = _phoneController.text.trim();
                          if (phone.length != 10) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please enter a valid 10-digit mobile number'),
                                backgroundColor: AppColors.navyDark,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                            return;
                          }
                          setState(() => _currentStep++);
                        } else if (_currentStep < 3) {
                          setState(() => _currentStep++);
                        } else {
                          // Submit Request -> Save to ExternalRequestsScreen.requestsList
                          final name = _nameController.text.trim().isNotEmpty ? _nameController.text.trim() : 'Suresh Patel';
                          final org = _orgController.text.trim().isNotEmpty ? _orgController.text.trim() : 'Patel Capital Ventures';
                          final email = _emailController.text.trim().isNotEmpty ? _emailController.text.trim() : 'suresh@patelcapital.com';
                          final phone = '+91 ${_phoneController.text.trim()}';

                          final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
                          final now = DateTime.now();
                          final dateStr = '${months[now.month - 1]} ${now.day}, ${now.year}';
                          final nextNum = 143 + ExternalRequestsScreen.requestsList.length;
                          final newId = 'EXT-2024-000$nextNum';

                          final newRequest = {
                            'id': newId,
                            'name': name,
                            'org': org,
                            'purpose': _selectedPurpose,
                            'status': 'under_review',
                            'submitted': dateStr,
                            'kyc': 'pending',
                            'email': email,
                            'phone': phone,
                            'designation': _designationController.text.trim(),
                            'pan': _panController.text.trim(),
                            'amount': _amountController.text.trim(),
                          };

                          ExternalRequestsScreen.requestsList.insert(0, newRequest);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Access Request $newId submitted and saved!'),
                              backgroundColor: AppColors.stockGreen,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );

                          // Navigates to Request Status Screen (Figma 8.4)
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RequestStatusScreen(
                                requestId: newId,
                                organization: org,
                              ),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: Text(
                        _currentStep < 3 ? 'Continue' : 'Submit Request',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Row(
      children: [1, 2, 3].map((step) {
        final isPassed = step < _currentStep;
        final isCurrent = step == _currentStep;

        return Expanded(
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isPassed
                      ? AppColors.stockGreen
                      : isCurrent
                          ? AppColors.primaryBlue
                          : const Color(0xFFE2E8F0),
                ),
                alignment: Alignment.center,
                child: isPassed
                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                    : Text(
                        '$step',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isCurrent ? Colors.white : AppColors.textSecondary,
                        ),
                      ),
              ),
              if (step < 3)
                Expanded(
                  child: Container(
                    height: 2,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    color: isPassed ? AppColors.stockGreen : const Color(0xFFE2E8F0),
                  ),
                ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStep1ApplicantInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Applicant Information',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
        const SizedBox(height: 14),
        _buildTextField('Full Name', _nameController, 'Suresh Patel'),
        _buildTextField('Email Address', _emailController, 'suresh@patelcapital.com'),
        _buildTextField(
          'Mobile Number',
          _phoneController,
          '9900122334',
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          prefixText: '+91 ',
        ),
        _buildTextField('Organization / Company', _orgController, 'Patel Capital Ventures'),
        _buildTextField('Designation', _designationController, 'Managing Director'),
        _buildTextField('PAN Number', _panController, 'ABCDE1234F'),
      ],
    );
  }

  Widget _buildStep2PurposeAndDocs() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Access Purpose',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
        const SizedBox(height: 14),
        const Text(
          'PURPOSE OF ACCESS',
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textSecondary, letterSpacing: 0.5),
        ),
        const SizedBox(height: 8),

        // Radio List for Purpose
        ..._purposes.map((p) {
          final isSelected = _selectedPurpose == p;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () => setState(() => _selectedPurpose = p),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryBlue.withValues(alpha: 0.08) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppColors.primaryBlue : AppColors.borderSubtle,
                    width: isSelected ? 1.4 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? AppColors.primaryBlue : AppColors.borderSubtle,
                          width: 2,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: isSelected
                          ? Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.primaryBlue,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      p,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? AppColors.primaryBlue : AppColors.navyText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 10),

        _buildTextField('Investment Amount (Indicative)', _amountController, '₹5,00,000+'),
        const SizedBox(height: 6),

        const Text(
          'SUPPORTING DOCUMENTS',
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textSecondary, letterSpacing: 0.5),
        ),
        const SizedBox(height: 8),

        ..._uploadedDocs.keys.map((doc) {
          final isDone = _uploadedDocs[doc] ?? false;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Row(
                children: [
                  const Icon(Icons.upload_file_rounded, size: 20, color: AppColors.primaryBlue),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      doc,
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.navyText),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      setState(() {
                        _uploadedDocs[doc] = !isDone;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Text(
                        isDone ? 'Uploaded ✓' : 'Upload',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isDone ? AppColors.stockGreen : AppColors.primaryBlue,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStep3ReviewAndSubmit() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Review & Submit',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
        const SizedBox(height: 14),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSubtle, width: 1.2),
          ),
          child: Column(
            children: [
              _buildReviewRow('Name', _nameController.text),
              const Divider(height: 16, color: AppColors.divider),
              _buildReviewRow('Mobile', '+91 ${_phoneController.text}'),
              const Divider(height: 16, color: AppColors.divider),
              _buildReviewRow('Organization', _orgController.text),
              const Divider(height: 16, color: AppColors.divider),
              _buildReviewRow('Purpose', _selectedPurpose),
              const Divider(height: 16, color: AppColors.divider),
              _buildReviewRow('Documents', '4 uploaded'),
            ],
          ),
        ),
        const SizedBox(height: 14),

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Icon(Icons.info_outline_rounded, color: Color(0xFFD97706), size: 18),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Submission is subject to internal review and KYC verification. Approval may take 5–10 business days.',
                  style: TextStyle(fontSize: 11.5, color: Color(0xFF92400E), height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    String placeholder, {
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? prefixText,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            decoration: InputDecoration(
              hintText: placeholder,
              prefixText: prefixText,
              prefixStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyText),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.borderSubtle),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.borderSubtle),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
              ),
            ),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.navyText),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.navyText),
        ),
      ],
    );
  }
}
