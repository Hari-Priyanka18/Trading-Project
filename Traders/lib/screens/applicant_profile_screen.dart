import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import 'kyc_review_screen.dart';
import 'approval_rejection_screen.dart';

/// Screen 8.2: Applicant Profile (Figma Reference: 08 — External Member Requests / 8.2 Applicant Profile)
class ApplicantProfileScreen extends StatelessWidget {
  final Map<String, dynamic>? applicantData;

  const ApplicantProfileScreen({
    super.key,
    this.applicantData,
  });

  @override
  Widget build(BuildContext context) {
    final applicant = applicantData ?? {
      'id': 'EXT-2024-000142',
      'name': 'Suresh Patel',
      'org': 'Patel Capital Ventures',
      'purpose': 'Strategic Investment',
      'status': 'under_review',
      'submitted': 'Sep 20, 2026',
      'email': 'suresh@patelcapital.com',
      'phone': '+91 99001 22334',
    };

    final String name = applicant['name'] as String;
    final String org = applicant['org'] as String;
    final String id = applicant['id'] as String;
    final String initials = name.split(' ').map((e) => e.isNotEmpty ? e[0] : '').join();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.navyText, size: 18),
          tooltip: 'Back',
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Applicant Profile',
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
              // 1. Avatar & Profile Header (Figma 8.2)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: const Color(0xFF112347),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        initials,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navyText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            org,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          _buildStatusPill(applicant['status'] as String),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 2. Applicant Information Card (Figma 8.2)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Applicant Information',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.navyText),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow('Request ID', id),
                    const Divider(height: 16, color: AppColors.divider),
                    _buildInfoRow('Full Name', name),
                    const Divider(height: 16, color: AppColors.divider),
                    _buildInfoRow('Organization', org),
                    const Divider(height: 16, color: AppColors.divider),
                    _buildInfoRow('Purpose', applicant['purpose'] as String),
                    const Divider(height: 16, color: AppColors.divider),
                    _buildInfoRow('Email', applicant['email'] as String? ?? 'suresh@patelcapital.com'),
                    const Divider(height: 16, color: AppColors.divider),
                    _buildInfoRow('Mobile', applicant['phone'] as String? ?? '+91 99001 22334'),
                    const Divider(height: 16, color: AppColors.divider),
                    _buildInfoRow('Submitted', applicant['submitted'] as String),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 3. Documents Card (Figma 8.2)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Documents',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.navyText),
                    ),
                    const SizedBox(height: 12),
                    _buildDocRow('PAN Card', isVerified: true),
                    const Divider(height: 16, color: AppColors.divider),
                    _buildDocRow('Aadhaar Card', isVerified: true),
                    const Divider(height: 16, color: AppColors.divider),
                    _buildDocRow('Bank Statements', isVerified: true),
                    const Divider(height: 16, color: AppColors.divider),
                    _buildDocRow('Net Worth Certificate', isVerified: false),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 4. Action Buttons (Figma 8.2)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => KycReviewScreen(applicantName: name),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: AppColors.primaryBlue.withValues(alpha: 0.3)),
                        backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.08),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Review KYC',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ApprovalRejectionScreen(applicant: applicant),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: AppColors.stockGreen.withValues(alpha: 0.12),
                        foregroundColor: AppColors.stockGreen,
                        elevation: 0,
                        side: BorderSide(color: AppColors.stockGreen.withValues(alpha: 0.3)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Review Request',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.stockGreen,
                        ),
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

  Widget _buildStatusPill(String status) {
    final s = status.toLowerCase();
    final bool isApproved = s == 'approved';
    final bool isRejected = s == 'rejected';

    final Color color = isApproved
        ? AppColors.stockGreen
        : isRejected
            ? AppColors.stockRed
            : const Color(0xFFD97706);

    final Color bg = isApproved
        ? const Color(0x1A10B981)
        : isRejected
            ? const Color(0x1AE11D48)
            : const Color(0x1AF59E0B);

    final String label = isApproved
        ? 'Approved'
        : isRejected
            ? 'Rejected'
            : 'Under Review';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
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

  Widget _buildDocRow(String title, {required bool isVerified}) {
    return Row(
      children: [
        const Icon(Icons.description_outlined, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.navyText),
          ),
        ),
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isVerified
                ? AppColors.stockGreen.withValues(alpha: 0.15)
                : const Color(0xFFFEF3C7),
          ),
          alignment: Alignment.center,
          child: isVerified
              ? const Icon(Icons.check_rounded, color: AppColors.stockGreen, size: 14)
              : const Text(
                  '!',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFD97706),
                  ),
                ),
        ),
      ],
    );
  }
}
