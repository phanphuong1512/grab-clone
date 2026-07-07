import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class OperatingHours {
  final String day;
  final bool isOpen;
  final TimeOfDay openTime;
  final TimeOfDay closeTime;

  const OperatingHours({
    required this.day,
    required this.isOpen,
    required this.openTime,
    required this.closeTime,
  });

  OperatingHours copyWith({
    String? day,
    bool? isOpen,
    TimeOfDay? openTime,
    TimeOfDay? closeTime,
  }) {
    return OperatingHours(
      day: day ?? this.day,
      isOpen: isOpen ?? this.isOpen,
      openTime: openTime ?? this.openTime,
      closeTime: closeTime ?? this.closeTime,
    );
  }
}

// State providers
final _storeNameProvider = StateProvider<String>((ref) => 'My Restaurant');
final _storeDescriptionProvider =
    StateProvider<String>((ref) => 'Best food in town');
final _phoneProvider = StateProvider<String>((ref) => '+1 555-0100');
final _addressProvider =
    StateProvider<String>((ref) => '123 Main Street, New York, NY 10001');

final _bankNameProvider = StateProvider<String>((ref) => 'Chase Bank');
final _accountNumberProvider = StateProvider<String>((ref) => '****1234');
final _routingNumberProvider = StateProvider<String>((ref) => '****5678');

final _operatingHoursProvider =
    StateProvider<List<OperatingHours>>((ref) => [
          const OperatingHours(
            day: 'Monday',
            isOpen: true,
            openTime: TimeOfDay(hour: 9, minute: 0),
            closeTime: TimeOfDay(hour: 22, minute: 0),
          ),
          const OperatingHours(
            day: 'Tuesday',
            isOpen: true,
            openTime: TimeOfDay(hour: 9, minute: 0),
            closeTime: TimeOfDay(hour: 22, minute: 0),
          ),
          const OperatingHours(
            day: 'Wednesday',
            isOpen: true,
            openTime: TimeOfDay(hour: 9, minute: 0),
            closeTime: TimeOfDay(hour: 22, minute: 0),
          ),
          const OperatingHours(
            day: 'Thursday',
            isOpen: true,
            openTime: TimeOfDay(hour: 9, minute: 0),
            closeTime: TimeOfDay(hour: 22, minute: 0),
          ),
          const OperatingHours(
            day: 'Friday',
            isOpen: true,
            openTime: TimeOfDay(hour: 9, minute: 0),
            closeTime: TimeOfDay(hour: 23, minute: 0),
          ),
          const OperatingHours(
            day: 'Saturday',
            isOpen: true,
            openTime: TimeOfDay(hour: 10, minute: 0),
            closeTime: TimeOfDay(hour: 23, minute: 0),
          ),
          const OperatingHours(
            day: 'Sunday',
            isOpen: false,
            openTime: TimeOfDay(hour: 10, minute: 0),
            closeTime: TimeOfDay(hour: 20, minute: 0),
          ),
        ]);

final _isLoadingProvider = StateProvider<bool>((ref) => false);

class StoreSettingsScreen extends ConsumerWidget {
  const StoreSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Store Settings'),
        actions: [
          TextButton(
            onPressed: () => context.push('/settings/notifications'),
            child: const Text('Notifications',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StoreProfileSection(),
            const SizedBox(height: 24),
            _OperatingHoursSection(),
            const SizedBox(height: 24),
            _BankDetailsSection(),
            const SizedBox(height: 24),
            _SaveButton(),
          ],
        ),
      ),
    );
  }
}

class _StoreProfileSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storeName = ref.watch(_storeNameProvider);
    final description = ref.watch(_storeDescriptionProvider);
    final phone = ref.watch(_phoneProvider);
    final address = ref.watch(_addressProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Store Profile',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Divider(),
            const SizedBox(height: 8),
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.grey[200],
                    child: const Icon(Icons.store, size: 40, color: Colors.grey),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: const Icon(Icons.edit, size: 14, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: storeName,
              onChanged: (v) =>
                  ref.read(_storeNameProvider.notifier).state = v,
              decoration: const InputDecoration(labelText: 'Store Name'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: description,
              onChanged: (v) =>
                  ref.read(_storeDescriptionProvider.notifier).state = v,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: phone,
              onChanged: (v) =>
                  ref.read(_phoneProvider.notifier).state = v,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: address,
              onChanged: (v) =>
                  ref.read(_addressProvider.notifier).state = v,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Address'),
            ),
          ],
        ),
      ),
    );
  }
}

class _OperatingHoursSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hours = ref.watch(_operatingHoursProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Operating Hours',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Divider(),
            ...List.generate(hours.length, (index) {
              final entry = hours[index];
              return _OperatingHoursTile(
                hours: entry,
                onToggle: () {
                  final updated = List<OperatingHours>.from(hours);
                  updated[index] = entry.copyWith(isOpen: !entry.isOpen);
                  ref.read(_operatingHoursProvider.notifier).state = updated;
                },
                onTimeChanged: (openTime, closeTime) {
                  final updated = List<OperatingHours>.from(hours);
                  updated[index] = entry.copyWith(
                    openTime: openTime,
                    closeTime: closeTime,
                  );
                  ref.read(_operatingHoursProvider.notifier).state = updated;
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _OperatingHoursTile extends StatelessWidget {
  final OperatingHours hours;
  final VoidCallback onToggle;
  final void Function(TimeOfDay open, TimeOfDay close) onTimeChanged;

  const _OperatingHoursTile({
    required this.hours,
    required this.onToggle,
    required this.onTimeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final openStr = _formatTime(hours.openTime);
    final closeStr = _formatTime(hours.closeTime);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              hours.day,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: hours.isOpen ? null : Colors.grey,
              ),
            ),
          ),
          Switch(
            value: hours.isOpen,
            onChanged: (_) => onToggle(),
          ),
          const SizedBox(width: 8),
          if (hours.isOpen) ...[
            _TimeButton(
              label: openStr,
              onTap: () => _pickTime(
                context,
                initial: hours.openTime,
                isOpen: true,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Text('to'),
            ),
            _TimeButton(
              label: closeStr,
              onTap: () => _pickTime(
                context,
                initial: hours.closeTime,
                isOpen: false,
              ),
            ),
          ] else
            const Text('Closed', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Future<void> _pickTime(
    BuildContext context, {
    required TimeOfDay initial,
    required bool isOpen,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked != null) {
      if (isOpen) {
        onTimeChanged(picked, hours.closeTime);
      } else {
        onTimeChanged(hours.openTime, picked);
      }
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }
}

class _TimeButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _TimeButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label),
      ),
    );
  }
}

class _BankDetailsSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bankName = ref.watch(_bankNameProvider);
    final accountNumber = ref.watch(_accountNumberProvider);
    final routingNumber = ref.watch(_routingNumberProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bank Account Details',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Divider(),
            const SizedBox(height: 8),
            TextFormField(
              initialValue: bankName,
              onChanged: (v) =>
                  ref.read(_bankNameProvider.notifier).state = v,
              decoration: const InputDecoration(labelText: 'Bank Name'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: accountNumber,
              onChanged: (v) =>
                  ref.read(_accountNumberProvider.notifier).state = v,
              decoration: const InputDecoration(labelText: 'Account Number'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: routingNumber,
              onChanged: (v) =>
                  ref.read(_routingNumberProvider.notifier).state = v,
              decoration: const InputDecoration(labelText: 'Routing Number'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SaveButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(_isLoadingProvider);

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading
            ? null
            : () => _handleSave(context, ref),
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Save Settings'),
      ),
    );
  }

  Future<void> _handleSave(
    BuildContext context,
    WidgetRef ref,
  ) async {
    ref.read(_isLoadingProvider.notifier).state = true;

    try {
      // TODO: Save settings via API
      await Future.delayed(const Duration(seconds: 1));

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings saved successfully')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: $e')),
        );
      }
    } finally {
      ref.read(_isLoadingProvider.notifier).state = false;
    }
  }
}
