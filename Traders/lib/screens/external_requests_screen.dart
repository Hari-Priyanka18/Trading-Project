import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import 'external_access_request_screen.dart';
import 'applicant_profile_screen.dart';
import 'kyc_review_screen.dart';
import 'request_status_screen.dart';
import 'approval_rejection_screen.dart';

export 'external_access_request_screen.dart';
export 'applicant_profile_screen.dart';
export 'kyc_review_screen.dart';
export 'request_status_screen.dart';
export 'approval_rejection_screen.dart';

/// Module 08: External Member Requests (Figma Reference: 08 — External Member Requests)
/// Unified Module Hub providing direct access to all 5 Figma 8.x screens:
/// - 8.1 External Access Request
/// - 8.2 Applicant Profile
/// - 8.3 KYC Review
/// - 8.4 Request Status
/// - 8.5 Approval / Rejection
class ExternalRequestsScreen extends StatefulWidget {
  const ExternalRequestsScreen({super.key});

  /// Exact Figma Module 8 dataset (`Se`) with dynamic additions
  static final List<Map<String, dynamic>> requestsList = [
    {
      'id': 'EXT-2024-000142',
      'name': 'Suresh Patel',
      'org': 'Patel Capital Ventures',
      'purpose': 'Strategic Investment',
      'status': 'under_review',
      'submitted': 'Sep 20, 2026',
      'kyc': 'pending',
      'email': 'suresh@patelcapital.com',
      'phone': '+91 99001 22334',
    },
    {
      'id': 'EXT-2024-000138',
      'name': 'Meera Joshi',
      'org': 'JSW Investment Group',
      'purpose': 'Portfolio Diversification',
      'status': 'approved',
      'submitted': 'Sep 14, 2026',
      'kyc': 'verified',
      'email': 'meera@jswinvest.com',
      'phone': '+91 98220 44556',
    },
    {
      'id': 'EXT-2024-000125',
      'name': 'Anand Krishnan',
      'org': 'AK Family Office',
      'purpose': 'Long-term Holdings',
      'status': 'rejected',
      'submitted': 'Sep 5, 2026',
      'kyc': 'rejected',
      'email': 'anand@akfo.com',
      'phone': '+91 97110 88990',
    },
  ];

  @override
  State<ExternalRequestsScreen> createState() => _ExternalRequestsScreenState();
}

class _ExternalRequestsScreenState extends State<ExternalRequestsScreen> {
  int _selectedFilterIndex = 0;
  final List<String> _filters = ['All Requests', 'Under Review', 'Approved', 'Rejected'];

  @override
  Widget build(BuildContext context) {
    final filtered = ExternalRequestsScreen.requestsList.where((r) {
      if (_selectedFilterIndex == 0) return true;
      if (_selectedFilterIndex == 1) return r['status'] == 'under_review';
      if (_selectedFilterIndex == 2) return r['status'] == 'approved';
      if (_selectedFilterIndex == 3) return r['status'] == 'rejected';
      return true;
    }).toList();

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
          'External Member Requests',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primaryBlue),
            tooltip: '8.1 New Request',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ExternalAccessRequestScreen()),
              );
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            children: [
              // 1. Module Screen Quick Navigation Bar (Figma Section 08)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'SECTION 08 — FIGMA SCREENS',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: [
                          _buildScreenChip('8.1 Access Request', () async {
                            await Navigator.push(context, MaterialPageRoute(builder: (_) => const ExternalAccessRequestScreen()));
                            if (mounted) setState(() {});
                          }),
                          const SizedBox(width: 8),
                          _buildScreenChip('8.2 Profile', () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const ApplicantProfileScreen()));
                          }),
                          const SizedBox(width: 8),
                          _buildScreenChip('8.3 KYC Review', () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const KycReviewScreen()));
                          }),
                          const SizedBox(width: 8),
                          _buildScreenChip('8.4 Request Status', () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const RequestStatusScreen()));
                          }),
                          const SizedBox(width: 8),
                          _buildScreenChip('8.5 Decision', () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const ApprovalRejectionScreen()));
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 2. Filter Pills
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: _filters.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final label = entry.value;
                    final isSelected = _selectedFilterIndex == idx;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () => setState(() => _selectedFilterIndex = idx),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primaryBlue : Colors.white,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: isSelected ? Colors.transparent : AppColors.borderSubtle,
                            ),
                          ),
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),

              // 3. Requests Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${filtered.length} Member Requests',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyText),
                  ),
                  InkWell(
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ExternalAccessRequestScreen()),
                      );
                      if (mounted) setState(() {});
                    },
                    child: Row(
                      children: const [
                        Icon(Icons.add_rounded, size: 16, color: AppColors.primaryBlue),
                        SizedBox(width: 2),
                        Text(
                          'New Request',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primaryBlue),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // 4. Requests List (Figma dataset `Se`)
              ...filtered.map((item) {
                final status = item['status'] as String;
                final bool isUnderReview = status == 'under_review';
                final bool isApproved = status == 'approved';
                final Color statusColor = isUnderReview
                    ? const Color(0xFFD97706)
                    : isApproved
                        ? AppColors.stockGreen
                        : AppColors.stockRed;

                final Color statusBg = isUnderReview
                    ? const Color(0x1AF59E0B)
                    : isApproved
                        ? const Color(0x1A10B981)
                        : const Color(0x1AE11D48);

                final String statusLabel = isUnderReview
                    ? 'Under Review'
                    : isApproved
                        ? 'Approved'
                        : 'Rejected';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.025),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          // Tap opens Applicant Profile Screen (Figma 8.2)
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ApplicantProfileScreen(applicantData: item),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item['name'] as String,
                                          style: const TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.navyText,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          item['org'] as String,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                                    decoration: BoxDecoration(
                                      color: statusBg,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                                    ),
                                    child: Text(
                                      statusLabel,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: statusColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              const Divider(height: 1, color: AppColors.divider),
                              const SizedBox(height: 12),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'PURPOSE',
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item['purpose'] as String,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.navyText,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      const Text(
                                        'SUBMITTED',
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item['submitted'] as String,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.navyText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScreenChip(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.primaryBlue.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.2)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryBlue,
          ),
        ),
      ),
    );
  }
}
