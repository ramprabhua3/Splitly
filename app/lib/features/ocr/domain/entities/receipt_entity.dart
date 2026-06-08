import 'package:equatable/equatable.dart';

class ReceiptLineItem extends Equatable {
  const ReceiptLineItem({
    required this.name,
    required this.amountPaise,
    required this.confidence,
    this.quantity = 1,
  });

  final String name;
  final int amountPaise;
  final double confidence;
  final int quantity;

  @override
  List<Object?> get props => [name, amountPaise];
}

class ReceiptEntity extends Equatable {
  const ReceiptEntity({
    required this.rawText,
    required this.items,
    required this.totalPaise,
    required this.overallConfidence,
    this.merchantName,
    this.date,
  });

  final String rawText;
  final List<ReceiptLineItem> items;
  final int totalPaise;
  final double overallConfidence;
  final String? merchantName;
  final DateTime? date;

  bool get isHighConfidence => overallConfidence >= 0.8;
  bool get hasTotalMatch {
    final sum = items.fold(0, (acc, i) => acc + i.amountPaise * i.quantity);
    return (sum - totalPaise).abs() < 200; // 2 rupee tolerance
  }

  @override
  List<Object?> get props => [rawText, totalPaise, overallConfidence];
}
