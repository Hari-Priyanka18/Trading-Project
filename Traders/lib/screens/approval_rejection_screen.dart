import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import 'request_status_screen.dart';

/// Screen 8.5: Approval / Rejection (Figma Reference: 08 — External Member Requests / 8.5 Approval / Rejection)
class ApprovalRejectionScreen extends StatefulWidget {
  final Map<String, dynamic>? applicant;

  const ApprovalRejectionScreen({
    super.key,
    this.applicant,
  });

  @override
  State<ApprovalRejectionScreen> createState() => _ApprovalRejectionScreenState();
}

class _ApprovalRejectionScreenState extends State<ApprovalRejectionScreen> {
  String? _selectedDecision; // 'approve' or 'reject'
  String _selectedReason = 'Incomplete KYC';
  final TextEditingController _commentsController = TextEditingController();

  final List<String> _rejectionReasons = [
    'Incomplete KYC',
    'Ineligible entity',
    'Risk profile mismatch',
    'Board decision — no new members',
  ];

  @override
  void dispose() {
    _commentsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.applicant ?? {
      'id': 'EXT-2024-000142',
      'name': 'Suresh Patel',
      'org': 'Patel Capital Ventures',
      'purpose': 'Strategic Investment',
      'status': 'under_review',
      'submitted': 'Sep 20, 2026',
    };

    final String name = data['name'] as String;
    final String org = data['org'] as String;
    final String id = data['id'] as String;
    final String purpose = data['purpose'] as String;
    final String submitted = data['submitted'] as String;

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
          'Review Decision',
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
              // 1. Applicant Header (Figma 8.5)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navyText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$org · $id',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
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
                      'Under Review',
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

              // 2. Request Summary Card (Figma 8.5)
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
                      'Request Summary',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.navyText),
                    ),
                    const SizedBox(height: 12),
                    _buildSummaryRow('Applicant', name),
                    const Divider(height: 16, color: AppColors.divider),
                    _buildSummaryRow('Organization', org),
                    const Divider(height: 16, color: AppColors.divider),
                    _buildSummaryRow('Purpose', purpose),
                    const Divider(height: 16, color: AppColors.divider),
                    _buildSummaryRow('KYC Status', '3/4 verified'),
                    const Divider(height: 16, color: AppColors.divider),
                    _buildSummaryRow('Submitted', submitted),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 3. Decision Toggle Buttons (Figma 8.5)
              const Text(
                'DECISION',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _selectedDecision = 'approve'),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: _selectedDecision == 'approve'
                              ? AppColors.stockGreen
                              : AppColors.stockGreen.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _selectedDecision == 'approve'
                                ? AppColors.stockGreen
                                : AppColors.stockGreen.withValues(alpha: 0.3),
                            width: 1.5,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Approve Access',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: _selectedDecision == 'approve' ? Colors.white : AppColors.stockGreen,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _selectedDecision = 'reject'),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: _selectedDecision == 'reject'
                              ? AppColors.stockRed
                              : AppColors.stockRed.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _selectedDecision == 'reject'
                                ? AppColors.stockRed
                                : AppColors.stockRed.withValues(alpha: 0.3),
                            width: 1.5,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Reject',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: _selectedDecision == 'reject' ? Colors.white : AppColors.stockRed,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 4. Rejection Reason List (Shown only if reject is selected)
              if (_selectedDecision == 'reject') ...[
                const Text(
                  'REJECTION REASON',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.stockRed,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),

                ..._rejectionReasons.map((reason) {
                  final isSelected = _selectedReason == reason;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () => setState(() => _selectedReason = reason),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFFEF2F2) : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? AppColors.stockRed : AppColors.borderSubtle,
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
                                  color: isSelected ? AppColors.stockRed : AppColors.borderSubtle,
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
                                        color: AppColors.stockRed,
                                      ),
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              reason,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? AppColors.stockRed : AppColors.navyText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
              ],

              // 5. Comments Box
              const Text(
                'COMMENTS',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),

              TextField(
                controller: _commentsController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Add decision comments...',
                  hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                  filled: true,
                  fillColor: Colors.white,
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
              const SizedBox(height: 20),

              // 6. Confirm Decision Button
              ElevatedButton(
                onPressed: _selectedDecision == null
                    ? null
                    : () {
                        final isApprove = _selectedDecision == 'approve';
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(isApprove
                                ? 'Decision Recorded: Approved!'
                                : 'Decision Recorded: Rejected ($selectedReason)'),
                            backgroundColor: isApprove ? AppColors.stockGreen : AppColors.stockRed,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RequestStatusScreen(),
                          ),
                        );
                      },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: _selectedDecision == 'approve'
                      ? AppColors.stockGreen
                      : _selectedDecision == 'reject'
                          ? AppColors.stockRed
                          : const Color(0xFFCBD5E1),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  _selectedDecision == null
                      ? 'Make Decision First'
                      : _selectedDecision == 'approve'
                          ? 'Confirm Approval'
                          : 'Confirm Rejection',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  String get selectedReason => _selectedReason;

  Widget _buildSummaryRow(String label, String value) {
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
