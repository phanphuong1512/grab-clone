import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum VerificationStatus { pending, approved, rejected }

class VerificationStatusScreen extends StatelessWidget {
  const VerificationStatusScreen({super.key});

  // TODO: Replace with actual status from API/state
  static const _currentStatus = VerificationStatus.pending;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              _buildStatusIcon(),
              const SizedBox(height: 24),
              _buildStatusTitle(context),
              const SizedBox(height: 12),
              _buildStatusDescription(context),
              const SizedBox(height: 32),
              _buildStatusSteps(context),
              const Spacer(),
              _buildBottomAction(context),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIcon() {
    final config = switch (_currentStatus) {
      VerificationStatus.pending => (
          icon: Icons.hourglass_top_rounded,
          color: Colors.orange,
          bgColor: Colors.orange.withAlpha(25),
        ),
      VerificationStatus.approved => (
          icon: Icons.check_circle_rounded,
          color: const Color(0xFF00B14F),
          bgColor: const Color(0xFF00B14F).withAlpha(25),
        ),
      VerificationStatus.rejected => (
          icon: Icons.cancel_rounded,
          color: const Color(0xFFFF4444),
          bgColor: const Color(0xFFFF4444).withAlpha(25),
        ),
    };

    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: config.bgColor,
      ),
      child: Icon(
        config.icon,
        size: 64,
        color: config.color,
      ),
    );
  }

  Widget _buildStatusTitle(BuildContext context) {
    final title = switch (_currentStatus) {
      VerificationStatus.pending => 'Verification in Progress',
      VerificationStatus.approved => 'Verification Approved!',
      VerificationStatus.rejected => 'Verification Rejected',
    };

    return Text(
      title,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildStatusDescription(BuildContext context) {
    final description = switch (_currentStatus) {
      VerificationStatus.pending =>
        'We are reviewing your documents. This usually takes 24-48 hours.',
      VerificationStatus.approved =>
        'Your account has been verified. You can now start accepting rides and deliveries!',
      VerificationStatus.rejected =>
        'Unfortunately, your verification was not approved. Please check the details below.',
    };

    return Text(
      description,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Colors.grey,
          ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildStatusSteps(BuildContext context) {
    final steps = [
      _StepData(
        title: 'Personal Information',
        isCompleted: true,
      ),
      _StepData(
        title: 'Vehicle Information',
        isCompleted: true,
      ),
      _StepData(
        title: 'Document Review',
        isCompleted: _currentStatus != VerificationStatus.pending,
        isRejected: _currentStatus == VerificationStatus.rejected,
      ),
      _StepData(
        title: 'Account Activated',
        isCompleted: _currentStatus == VerificationStatus.approved,
        isLast: true,
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: steps.map((step) => _buildStepRow(context, step)).toList(),
        ),
      ),
    );
  }

  Widget _buildStepRow(BuildContext context, _StepData step) {
    final iconColor = step.isRejected
        ? const Color(0xFFFF4444)
        : step.isCompleted
            ? const Color(0xFF00B14F)
            : Colors.grey.shade600;

    final icon = step.isRejected
        ? Icons.close
        : step.isCompleted
            ? Icons.check
            : Icons.circle_outlined;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: step.isCompleted || step.isRejected
                      ? iconColor.withAlpha(25)
                      : Colors.grey.shade800,
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              if (!step.isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: step.isCompleted
                        ? const Color(0xFF00B14F)
                        : Colors.grey.shade700,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: step.isCompleted || step.isRejected
                          ? Colors.white
                          : Colors.grey,
                    ),
                  ),
                  if (!step.isLast) const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomAction(BuildContext context) {
    return switch (_currentStatus) {
      VerificationStatus.pending => const Text(
          'We\'ll notify you once the review is complete',
          style: TextStyle(color: Colors.grey),
        ),
      VerificationStatus.approved => SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => context.go('/'),
            child: const Text('Start Driving'),
          ),
        ),
      VerificationStatus.rejected => Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.go('/register'),
                child: const Text('Re-submit Documents'),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                // TODO: Open support chat
              },
              child: const Text('Contact Support'),
            ),
          ],
        ),
    };
  }
}

class _StepData {
  final String title;
  final bool isCompleted;
  final bool isRejected;
  final bool isLast;

  const _StepData({
    required this.title,
    required this.isCompleted,
    this.isRejected = false,
    this.isLast = false,
  });
}
