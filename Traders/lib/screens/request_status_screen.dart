import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Screen 8.4: Request Status (Figma Reference: 08 — External Member Requests / 8.4 Request Status)
class RequestStatusScreen extends StatelessWidget {
  final String requestId;
  final String organization;

  const RequestStatusScreen({
    super.key,
    this.requestId = 'EXT-2024-000142',
    this.organization = 'Patel Capital Ventures',
  });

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
          'Request Status',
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
              // 1. Centered Status Hero (Figma 8.4)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.2)),
                      ),
                      alignment: Alignment.center,
                      child: const Text('🔍', style: TextStyle(fontSize: 24)),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'REQUEST SUBMITTED',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryBlue,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      requestId,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navyText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      organization,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 2. Request Timeline Card (Figma 8.4)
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
                      'Request Timeline',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.navyText),
                    ),
                    const SizedBox(height: 14),

                    _buildTimelineStep(
                      step: 'Submitted',
                      subtext: 'Sep 20, 2026 — 2:30 PM',
                      status: _StepStatus.completed,
                    ),
                    _buildTimelineStep(
                      step: 'Under Review',
                      subtext: 'Assigned to compliance team',
                      status: _StepStatus.completed,
                    ),
                    _buildTimelineStep(
                      step: 'KYC Pending',
                      subtext: '3/4 documents verified',
                      status: _StepStatus.current,
                    ),
                    _buildTimelineStep(
                      step: 'Final Verification',
                      subtext: '',
                      status: _StepStatus.upcoming,
                    ),
                    _buildTimelineStep(
                      step: 'Decision',
                      subtext: '',
                      status: _StepStatus.upcoming,
                      isLast: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 3. Status Checklist Card (Figma 8.4)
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
                      'Status Checklist',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.navyText),
                    ),
                    const SizedBox(height: 12),

                    _buildChecklistItem('Application Received', isDone: true),
                    const Divider(height: 16, color: AppColors.divider),
                    _buildChecklistItem('Compliance Review', isDone: true),
                    const Divider(height: 16, color: AppColors.divider),
                    _buildChecklistItem('KYC Verification', isActive: true),
                    const Divider(height: 16, color: AppColors.divider),
                    _buildChecklistItem('Admin Approval'),
                    const Divider(height: 16, color: AppColors.divider),
                    _buildChecklistItem('Account Activation'),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              const Center(
                child: Text(
                  'Expected decision within 5–10 business days',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineStep({
    required String step,
    required String subtext,
    required _StepStatus status,
    bool isLast = false,
  }) {
    final bool isCompleted = status == _StepStatus.completed;
    final bool isCurrent = status == _StepStatus.current;

    final Color dotColor = isCompleted
        ? AppColors.stockGreen
        : isCurrent
            ? const Color(0xFFD97706)
            : const Color(0xFFCBD5E1);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted
                      ? AppColors.stockGreen
                      : isCurrent
                          ? const Color(0xFFFEF3C7)
                          : const Color(0xFFF1F5F9),
                  border: Border.all(color: dotColor, width: 2),
                ),
                alignment: Alignment.center,
                child: isCompleted
                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
                    : isCurrent
                        ? const Text('⏳', style: TextStyle(fontSize: 10))
                        : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isCompleted ? AppColors.stockGreen : const Color(0xFFE2E8F0),
                    margin: const EdgeInsets.symmetric(vertical: 2),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isCompleted || isCurrent ? AppColors.navyText : AppColors.textSecondary,
                    ),
                  ),
                  if (subtext.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtext,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistItem(String label, {bool isDone = false, bool isActive = false}) {
    final Color badgeBg = isDone
        ? AppColors.stockGreen
        : isActive
            ? const Color(0xFFFEF3C7)
            : const Color(0xFFF1F5F9);

    final Color textColor = isDone
        ? AppColors.stockGreen
        : isActive
            ? const Color(0xFFD97706)
            : AppColors.textSecondary;

    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: badgeBg,
            border: Border.all(
              color: isDone
                  ? AppColors.stockGreen
                  : isActive
                      ? const Color(0xFFD97706)
                      : AppColors.borderSubtle,
            ),
          ),
          alignment: Alignment.center,
          child: isDone
              ? const Icon(Icons.check_rounded, color: Colors.white, size: 13)
              : isActive
                  ? const Text('⏳', style: TextStyle(fontSize: 9))
                  : null,
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      ],
    );
  }
}

enum _StepStatus { completed, current, upcoming }
