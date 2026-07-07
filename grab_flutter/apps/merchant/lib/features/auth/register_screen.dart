import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

final _currentStepProvider = StateProvider<int>((ref) => 0);
final _storeNameProvider = StateProvider<String>((ref) => '');
final _ownerNameProvider = StateProvider<String>((ref) => '');
final _emailProvider = StateProvider<String>((ref) => '');
final _phoneProvider = StateProvider<String>((ref) => '');
final _passwordProvider = StateProvider<String>((ref) => '');
final _businessTypeProvider = StateProvider<String>((ref) => 'restaurant');
final _addressProvider = StateProvider<String>((ref) => '');
final _businessLicenseProvider = StateProvider<XFile?>((ref) => null);
final _idDocumentProvider = StateProvider<XFile?>((ref) => null);
final _isLoadingProvider = StateProvider<bool>((ref) => false);

const _businessTypes = ['restaurant', 'store', 'hotel'];

class RegisterScreen extends ConsumerWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentStep = ref.watch(_currentStepProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Register Your Business'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (currentStep > 0) {
              ref.read(_currentStepProvider.notifier).state = currentStep - 1;
            } else {
              context.go('/login');
            }
          },
        ),
      ),
      body: Stepper(
        currentStep: currentStep,
        onStepContinue: () => _handleContinue(context, ref),
        onStepCancel: () {
          if (currentStep > 0) {
            ref.read(_currentStepProvider.notifier).state = currentStep - 1;
          }
        },
        steps: [
          Step(
            title: const Text('Account Details'),
            content: _AccountDetailsStep(),
            isActive: currentStep >= 0,
          ),
          Step(
            title: const Text('Business Information'),
            content: _BusinessInfoStep(),
            isActive: currentStep >= 1,
          ),
          Step(
            title: const Text('Document Upload'),
            content: _DocumentUploadStep(),
            isActive: currentStep >= 2,
          ),
        ],
      ),
    );
  }

  Future<void> _handleContinue(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final currentStep = ref.read(_currentStepProvider);

    if (currentStep < 2) {
      ref.read(_currentStepProvider.notifier).state = currentStep + 1;
      return;
    }

    ref.read(_isLoadingProvider.notifier).state = true;

    try {
      // TODO: Call registration API
      await Future.delayed(const Duration(seconds: 2));

      if (context.mounted) {
        context.go('/verification-status');
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registration failed: $e')),
        );
      }
    } finally {
      ref.read(_isLoadingProvider.notifier).state = false;
    }
  }
}

class _AccountDetailsStep extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        TextFormField(
          initialValue: ref.read(_ownerNameProvider),
          onChanged: (v) =>
              ref.read(_ownerNameProvider.notifier).state = v,
          decoration: const InputDecoration(labelText: 'Owner Name'),
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: ref.read(_emailProvider),
          onChanged: (v) =>
              ref.read(_emailProvider.notifier).state = v,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email'),
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: ref.read(_phoneProvider),
          onChanged: (v) =>
              ref.read(_phoneProvider.notifier).state = v,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Phone Number'),
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: ref.read(_passwordProvider),
          onChanged: (v) =>
              ref.read(_passwordProvider.notifier).state = v,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Password'),
        ),
      ],
    );
  }
}

class _BusinessInfoStep extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final businessType = ref.watch(_businessTypeProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          initialValue: ref.read(_storeNameProvider),
          onChanged: (v) =>
              ref.read(_storeNameProvider.notifier).state = v,
          decoration: const InputDecoration(labelText: 'Store Name'),
        ),
        const SizedBox(height: 12),
        Text(
          'Business Type',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: _businessTypes.map((type) {
            final isSelected = type == businessType;
            return ChoiceChip(
              label: Text(type[0].toUpperCase() + type.substring(1)),
              selected: isSelected,
              onSelected: (_) =>
                  ref.read(_businessTypeProvider.notifier).state = type,
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: ref.read(_addressProvider),
          onChanged: (v) =>
              ref.read(_addressProvider.notifier).state = v,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'Business Address'),
        ),
      ],
    );
  }
}

class _DocumentUploadStep extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final businessLicense = ref.watch(_businessLicenseProvider);
    final idDocument = ref.watch(_idDocumentProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Upload Business License',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        _DocumentUploadCard(
          label: 'Business License',
          file: businessLicense,
          onPick: () => _pickDocument(ref, isLicense: true),
        ),
        const SizedBox(height: 16),
        Text(
          'Upload ID Document',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        _DocumentUploadCard(
          label: 'ID Document',
          file: idDocument,
          onPick: () => _pickDocument(ref, isLicense: false),
        ),
      ],
    );
  }

  Future<void> _pickDocument(
    WidgetRef ref, {
    required bool isLicense,
  }) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      if (isLicense) {
        ref.read(_businessLicenseProvider.notifier).state = file;
      } else {
        ref.read(_idDocumentProvider.notifier).state = file;
      }
    }
  }
}

class _DocumentUploadCard extends StatelessWidget {
  final String label;
  final XFile? file;
  final VoidCallback onPick;

  const _DocumentUploadCard({
    required this.label,
    required this.file,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPick,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              file != null ? Icons.check_circle : Icons.cloud_upload,
              size: 48,
              color: file != null ? Colors.green : Colors.grey,
            ),
            const SizedBox(height: 8),
            Text(
              file != null ? file!.name : 'Tap to upload $label',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
