import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:data_table_2/data_table_2.dart';

const _adminPrimary = Color(0xFF1A1A2E);

class _PromoCodeRecord {
  final String code;
  final String promotion;
  final int maxUses;
  final int currentUses;
  final bool isActive;
  final DateTime createdAt;

  const _PromoCodeRecord({
    required this.code,
    required this.promotion,
    required this.maxUses,
    required this.currentUses,
    required this.isActive,
    required this.createdAt,
  });
}

final _promoCodesProvider = StateProvider<List<_PromoCodeRecord>>((ref) {
  return const [
    _PromoCodeRecord(code: 'RAYA2024', promotion: 'Hari Raya Special', maxUses: 10000, currentUses: 4500, isActive: true, createdAt: null!),
    _PromoCodeRecord(code: 'WELCOME5', promotion: 'New User Welcome', maxUses: 50000, currentUses: 8900, isActive: true, createdAt: null!),
    _PromoCodeRecord(code: 'FOOD15', promotion: 'Weekend Food Fest', maxUses: 5000, currentUses: 3200, isActive: true, createdAt: null!),
    _PromoCodeRecord(code: 'RIDE3OFF', promotion: 'Flash Sale Rides', maxUses: 2000, currentUses: 0, isActive: false, createdAt: null!),
    _PromoCodeRecord(code: 'CNY10', promotion: 'CNY Promo', maxUses: 20000, currentUses: 19800, isActive: false, createdAt: null!),
  ];
});

class PromoCodeScreen extends ConsumerStatefulWidget {
  const PromoCodeScreen({super.key});

  @override
  ConsumerState<PromoCodeScreen> createState() => _PromoCodeScreenState();
}

class _PromoCodeScreenState extends ConsumerState<PromoCodeScreen> {
  final _codeController = TextEditingController();
  final _quantityController = TextEditingController(text: '100');
  final _prefixController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    _quantityController.dispose();
    _prefixController.dispose();
    super.dispose();
  }

  void _showGenerateDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Generate Promo Codes'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _prefixController,
                decoration: const InputDecoration(labelText: 'Code Prefix', hintText: 'e.g., SUMMER'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _quantityController,
                decoration: const InputDecoration(labelText: 'Quantity'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: 'p-1',
                decoration: const InputDecoration(labelText: 'Linked Promotion'),
                items: const [
                  DropdownMenuItem(value: 'p-1', child: Text('Hari Raya Special')),
                  DropdownMenuItem(value: 'p-2', child: Text('New User Welcome')),
                  DropdownMenuItem(value: 'p-3', child: Text('Weekend Food Fest')),
                ],
                onChanged: (_) {},
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Promo codes generated')),
              );
            },
            child: const Text('Generate'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final codes = ref.watch(_promoCodesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Promo Codes'),
        actions: [
          ElevatedButton.icon(
            onPressed: _showGenerateDialog,
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Generate Codes'),
          ),
          const SizedBox(width: 24),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _codeController,
                        decoration: const InputDecoration(
                          hintText: 'Enter a single code...',
                          prefixIcon: Icon(Icons.code),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: () {
                        if (_codeController.text.isNotEmpty) {
                          final current = ref.read(_promoCodesProvider);
                          ref.read(_promoCodesProvider.notifier).state = [
                            ...current,
                            _PromoCodeRecord(
                              code: _codeController.text.toUpperCase(),
                              promotion: 'Manual Code',
                              maxUses: 100,
                              currentUses: 0,
                              isActive: true,
                              createdAt: DateTime.now(),
                            ),
                          ];
                          _codeController.clear();
                        }
                      },
                      child: const Text('Add Code'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: DataTable2(
                  columnSpacing: 16,
                  horizontalMargin: 16,
                  minWidth: 800,
                  headingRowHeight: 48,
                  dataRowHeight: 52,
                  columns: const [
                    DataColumn2(label: Text('Code'), size: ColumnSize.L),
                    DataColumn2(label: Text('Promotion'), size: ColumnSize.L),
                    DataColumn(label: Text('Uses')),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: codes.map((c) {
                    return DataRow(cells: [
                      DataCell(Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(c.code, style: const TextStyle(fontWeight: FontWeight.w600, fontFamily: 'monospace')),
                      )),
                      DataCell(Text(c.promotion)),
                      DataCell(Text('${c.currentUses} / ${c.maxUses}')),
                      DataCell(Switch(
                        value: c.isActive,
                        onChanged: (v) {
                          final current = ref.read(_promoCodesProvider);
                          ref.read(_promoCodesProvider.notifier).state = current.map((item) {
                            if (item.code != c.code) return item;
                            return _PromoCodeRecord(
                              code: item.code,
                              promotion: item.promotion,
                              maxUses: item.maxUses,
                              currentUses: item.currentUses,
                              isActive: v,
                              createdAt: item.createdAt,
                            );
                          }).toList();
                        },
                      )),
                      DataCell(IconButton(
                        icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                        onPressed: () {
                          final current = ref.read(_promoCodesProvider);
                          ref.read(_promoCodesProvider.notifier).state =
                              current.where((item) => item.code != c.code).toList();
                        },
                      )),
                    ]);
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
