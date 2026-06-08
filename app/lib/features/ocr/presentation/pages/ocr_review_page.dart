import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../providers/ocr_provider.dart';
import '../widgets/ocr_confidence_banner.dart';

class OcrReviewPage extends ConsumerStatefulWidget {
  const OcrReviewPage({super.key, required this.groupId});
  final String groupId;

  @override
  ConsumerState<OcrReviewPage> createState() => _OcrReviewPageState();
}

class _OcrReviewPageState extends ConsumerState<OcrReviewPage> {
  late final TextEditingController _totalController;
  late final TextEditingController _titleController;

  @override
  void initState() {
    super.initState();
    _totalController = TextEditingController();
    _titleController = TextEditingController();
  }

  @override
  void dispose() {
    _totalController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final receiptAsync = ref.watch(ocrProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Review Receipt')),
      body: receiptAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (receipt) {
          if (receipt == null) {
            return const Center(child: Text('No receipt data'));
          }

          if (_totalController.text.isEmpty) {
            _totalController.text = CurrencyFormatter.paiseTwRupees(receipt.totalPaise).toString();
          }
          if (_titleController.text.isEmpty && receipt.merchantName != null) {
            _titleController.text = receipt.merchantName!;
          }

          return Column(
            children: [
              OcrConfidenceBanner(confidence: receipt.overallConfidence),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Expense Title',
                        prefixIcon: Icon(Icons.storefront_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _totalController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Total Amount',
                        prefixText: '₹ ',
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('Line Items', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    ...receipt.items.map(
                      (item) => ListTile(
                        title: Text(item.name),
                        trailing: Text(CurrencyFormatter.fromPaise(item.amountPaise)),
                        dense: true,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: () => _useReceipt(context),
                  child: const Text('Use for Expense'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _useReceipt(BuildContext context) {
    final receipt = ref.read(ocrProvider).value;
    if (receipt == null) return;
    final amountStr = _totalController.text;
    final title = _titleController.text;
    context.go(
      '${Routes.addExpense}?groupId=${widget.groupId}&title=${Uri.encodeComponent(title)}&amount=${Uri.encodeComponent(amountStr)}',
    );
  }
}
