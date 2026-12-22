import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Screen 8.3: KYC Review (Figma Reference: 08 — External Member Requests / 8.3 KYC Review)
class KycReviewScreen extends StatefulWidget {
  final String applicantName;

  const KycReviewScreen({
    super.key,
    this.applicantName = 'Suresh Patel',
  });

  @override
  State<KycReviewScreen> createState() => _KycReviewScreenState();
}

class _KycReviewScreenState extends State<KycReviewScreen> {
  final TextEditingController _notesController = TextEditingController();

  final List<Map<String, dynamic>> _kycDocs = [
    {
      'label': 'PAN Card',
      'status': 'verified',
      'detail': 'ABCSP1234R — Matches NSDL records',
      'doc': 'PAN_SureshPatel.pdf',
    },
    {
      'label': 'Aadhaar Card',
      'status': 'verified',
      'detail': '****  ****  1234 — Verified via UIDAI',
      'doc': 'Aadhaar_SureshPatel.pdf',
    },
    {
      'label': 'Bank Statement',
      'status': 'pending',
      'detail': 'Under review — 3 months',
      'doc': 'BankStmt_Q3_2026.pdf',
    },
    {
      'label': 'Net Worth Certificate',
      'status': 'required',
      'detail': 'Not yet uploaded',
      'doc': null,
    },
  ];

  @override
  void dispose() {
    _notesController.dispose();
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
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'KYC Review',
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
              // 1. Applicant Header & Status (Figma 8.3)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      widget.applicantName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navyText,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0x1AF59E0B),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0x33F59E0B)),
                    ),
                    child: const Text(
                      'KYC Pending',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFD97706),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 2. KYC Verification Cards (Figma 8.3)
              ..._kycDocs.map((item) {
                final status = item['status'] as String;
                final bool isVerified = status == 'verified';
                final bool isPending = status == 'pending';

                final Color iconBg = isVerified
                    ? const Color(0x1A10B981)
                    : isPending
                        ? const Color(0x1AF59E0B)
                        : const Color(0xFFF1F5F9);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left status circle/box
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: iconBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: isVerified
                              ? const Icon(Icons.check_rounded, color: AppColors.stockGreen, size: 20)
                              : isPending
                                  ? const Text('⏳', style: TextStyle(fontSize: 15))
                                  : const Icon(Icons.upload_file_rounded, color: AppColors.textSecondary, size: 20),
                        ),
                        const SizedBox(width: 12),

                        // Middle Content
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    item['label'] as String,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.navyText,
                                    ),
                                  ),
                                  _buildItemStatusPill(status),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item['detail'] as String,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              if (item['doc'] != null) ...[
                                const SizedBox(height: 8),
                                InkWell(
                                  onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Opening document ${item['doc']}...'),
                                        backgroundColor: AppColors.navyDark,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.visibility_outlined, size: 14, color: AppColors.primaryBlue),
                                      const SizedBox(width: 4),
                                      const Text(
                                        'View Document',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primaryBlue,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 6),

              // 3. Review Notes (Figma 8.3)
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
                      'Review Notes',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.navyText),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Add review notes...',
                        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.borderSubtle),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.borderSubtle),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
                        ),
                      ),
                      style: const TextStyle(fontSize: 13, color: AppColors.navyText),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 4. Action Buttons (Figma 8.3)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('KYC Approved for Suresh Patel!'),
                            backgroundColor: AppColors.stockGreen,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: AppColors.stockGreen.withValues(alpha: 0.15),
                        foregroundColor: AppColors.stockGreen,
                        elevation: 0,
                        side: BorderSide(color: AppColors.stockGreen.withValues(alpha: 0.3)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Approve KYC',
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Resubmission requested from applicant.'),
                            backgroundColor: AppColors.stockRed,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: AppColors.stockRed.withValues(alpha: 0.12),
                        foregroundColor: AppColors.stockRed,
                        elevation: 0,
                        side: BorderSide(color: AppColors.stockRed.withValues(alpha: 0.3)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Request Resubmission',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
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

  Widget _buildItemStatusPill(String status) {
    final s = status.toLowerCase();
    final bool isVerified = s == 'verified';
    final bool isPending = s == 'pending';

    final Color color = isVerified
        ? AppColors.stockGreen
        : isPending
            ? const Color(0xFFD97706)
            : AppColors.textSecondary;

    final Color bg = isVerified
        ? const Color(0x1A10B981)
        : isPending
            ? const Color(0x1AF59E0B)
            : const Color(0xFFF1F5F9);

    final String label = isVerified
        ? 'Verified'
        : isPending
            ? 'Pending'
            : 'Required';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
