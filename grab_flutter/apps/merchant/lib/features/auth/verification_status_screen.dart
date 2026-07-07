import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum VerificationStatus { pending, approved, rejected }

final _verificationStatusProvider =
    StateProvider<VerificationStatus>((ref) => VerificationStatus.pending);

class VerificationStatusScreen extends ConsumerWidget {
  const VerificationStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(_verificationStatusProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _StatusIcon(status: status),
                const SizedBox(height: 24),
                Text(
                  _title(status),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  _message(status),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
                const SizedBox(height: 32),
                if (status == VerificationStatus.approved)
                  ElevatedButton(
                    onPressed: () => context.go('/dashboard'),
                    child: const Text('Go to Dashboard'),
                  ),
                if (status == VerificationStatus.rejected)
                  ElevatedButton(
                    onPressed: () => context.go('/register'),
                    child: const Text('Re-submit Documents'),
                  ),
                if (status == VerificationStatus.pending)
                  TextButton(
                    onPressed: () => context.go('/login'),
                    child: const Text('Back to Login'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _title(VerificationStatus status) {
    switch (status) {
      case VerificationStatus.pending:
        return 'Verification In Progress';
      case VerificationStatus.approved:
        return 'Verification Approved!';
      case VerificationStatus.rejected:
        return 'Verification Rejected';
    }
  }

  String _message(VerificationStatus status) {
    switch (status) {
      case VerificationStatus.pending:
        return 'We are reviewing your documents. This usually takes 1-2 business days.';
      case VerificationStatus.approved:
        return 'Your business has been verified. You can now start managing your store.';
      case VerificationStatus.rejected:
        return 'Your documents could not be verified. Please re-submit with valid documents.';
    }
  }
}

class _StatusIcon extends StatelessWidget {
  final VerificationStatus status;

  const _StatusIcon({required this.status});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case VerificationStatus.pending:
        return const SizedBox(
          width: 80,
          height: 80,
          child: CircularProgressIndicator(strokeWidth: 4),
        );
      case VerificationStatus.approved:
        return const Icon(
          Icons.check_circle,
          size: 80,
          color: Colors.green,
        );
      case VerificationStatus.rejected:
        return const Icon(
          Icons.cancel,
          size: 80,
          color: Colors.red,
        );
    }
  }
}
