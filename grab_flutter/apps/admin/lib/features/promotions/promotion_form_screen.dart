import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _adminAccent = Color(0xFF0F3460);

final _promoTypeProvider = StateProvider<String>((ref) => 'percentage');
final _startDateProvider = StateProvider<DateTime?>((ref) => null);
final _endDateProvider = StateProvider<DateTime?>((ref) => null);

class PromotionFormScreen extends ConsumerStatefulWidget {
  const PromotionFormScreen({super.key, this.promotionId});

  final String? promotionId;

  @override
  ConsumerState<PromotionFormScreen> createState() => _PromotionFormScreenState();
}

class _PromotionFormScreenState extends ConsumerState<PromotionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _valueController = TextEditingController();
  final _maxUsageController = TextEditingController(text: '10000');
  final _maxDiscountController = TextEditingController();
  final _minOrderController = TextEditingController();

  bool get isEditing => widget.promotionId != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _nameController.text = 'Hari Raya Special';
      _valueController.text = '20';
      _maxDiscountController.text = '10';
      _minOrderController.text = '25';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _valueController.dispose();
    _maxUsageController.dispose();
    _maxDiscountController.dispose();
    _minOrderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final promoType = ref.watch(_promoTypeProvider);
    final startDate = ref.watch(_startDateProvider);
    final endDate = ref.watch(_endDateProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Promotion' : 'Create Promotion'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Basic Information', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(labelText: 'Promotion Name'),
                        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: promoType,
                        decoration: const InputDecoration(labelText: 'Discount Type'),
                        items: const [
                          DropdownMenuItem(value: 'percentage', child: Text('Percentage')),
                          DropdownMenuItem(value: 'flat', child: Text('Flat Amount')),
                          DropdownMenuItem(value: 'free_delivery', child: Text('Free Delivery')),
                        ],
                        onChanged: (v) => ref.read(_promoTypeProvider.notifier).state = v ?? 'percentage',
                      ),
                      if (promoType != 'free_delivery') ...[
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _valueController,
                          decoration: InputDecoration(
                            labelText: promoType == 'percentage' ? 'Discount (%)' : 'Discount Amount (\$)',
                            suffixText: promoType == 'percentage' ? '%' : '\$',
                          ),
                          keyboardType: TextInputType.number,
                          validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                        ),
                      ],
                      if (promoType == 'percentage') ...[
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _maxDiscountController,
                          decoration: const InputDecoration(labelText: 'Max Discount (\$)', prefixText: '\$'),
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Limits & Dates', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _maxUsageController,
                              decoration: const InputDecoration(labelText: 'Max Total Usage'),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _minOrderController,
                              decoration: const InputDecoration(labelText: 'Min Order Amount (\$)', prefixText: '\$'),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now().add(const Duration(days: 365)),
                                );
                                if (date != null) ref.read(_startDateProvider.notifier).state = date;
                              },
                              child: InputDecorator(
                                decoration: const InputDecoration(labelText: 'Start Date'),
                                child: Text(startDate != null
                                    ? '${startDate.day}/${startDate.month}/${startDate.year}'
                                    : 'Select date'),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: InkWell(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: startDate ?? DateTime.now(),
                                  firstDate: startDate ?? DateTime.now(),
                                  lastDate: DateTime.now().add(const Duration(days: 365)),
                                );
                                if (date != null) ref.read(_endDateProvider.notifier).state = date;
                              },
                              child: InputDecorator(
                                decoration: const InputDecoration(labelText: 'End Date'),
                                child: Text(endDate != null
                                    ? '${endDate.day}/${endDate.month}/${endDate.year}'
                                    : 'Select date'),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Targeting', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: 'all',
                        decoration: const InputDecoration(labelText: 'Target Audience'),
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('All Users')),
                          DropdownMenuItem(value: 'new', child: Text('New Users Only')),
                          DropdownMenuItem(value: 'returning', child: Text('Returning Users')),
                          DropdownMenuItem(value: 'vip', child: Text('VIP Users')),
                        ],
                        onChanged: (_) {},
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: 'all',
                        decoration: const InputDecoration(labelText: 'Service Type'),
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('All Services')),
                          DropdownMenuItem(value: 'ride', child: Text('Ride')),
                          DropdownMenuItem(value: 'food', child: Text('Food')),
                          DropdownMenuItem(value: 'express', child: Text('Express')),
                          DropdownMenuItem(value: 'mart', child: Text('Mart')),
                          DropdownMenuItem(value: 'hotel', child: Text('Hotel')),
                        ],
                        onChanged: (_) {},
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        Navigator.pop(context);
                      }
                    },
                    child: Text(isEditing ? 'Update Promotion' : 'Create Promotion'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
