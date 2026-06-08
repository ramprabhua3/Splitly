import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../domain/entities/receipt_entity.dart';
import '../../../../core/errors/failures.dart';
import 'package:dartz/dartz.dart';

final ocrProvider = AsyncNotifierProvider<OcrNotifier, ReceiptEntity?>(OcrNotifier.new);

class OcrNotifier extends AsyncNotifier<ReceiptEntity?> {
  final _recognizer = TextRecognizer(script: TextRecognitionScript.devanagari);

  @override
  Future<ReceiptEntity?> build() async => null;

  Future<Either<Failure, ReceiptEntity>> processImage(String imagePath) async {
    state = const AsyncLoading();
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognized = await _recognizer.processImage(inputImage);
      final receipt = _parseRecognizedText(recognized);
      state = AsyncData(receipt);
      return Right(receipt);
    } catch (e) {
      final failure = OcrFailure(e.toString());
      state = AsyncError(failure, StackTrace.current);
      return Left(failure);
    }
  }

  ReceiptEntity _parseRecognizedText(RecognizedText rt) {
    final lines = rt.text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
    final items = <ReceiptLineItem>[];
    int totalPaise = 0;
    String? merchantName;
    DateTime? date;

    // First non-empty line is often the merchant name
    if (lines.isNotEmpty) merchantName = lines.first;

    final amountRegex = RegExp(r'[₹Rs.]*\s*(\d+[.,]\d{2})');
    final dateRegex = RegExp(r'\b(\d{1,2}[\/\-]\d{1,2}[\/\-]\d{2,4})\b');

    for (final line in lines) {
      final dateMatch = dateRegex.firstMatch(line);
      if (dateMatch != null && date == null) {
        try {
          final parts = dateMatch.group(1)!.replaceAll('-', '/').split('/');
          date = DateTime(int.parse(parts[2].length == 2 ? '20${parts[2]}' : parts[2]),
              int.parse(parts[1]), int.parse(parts[0]));
        } catch (_) {}
      }

      final amountMatch = amountRegex.firstMatch(line);
      if (amountMatch != null) {
        final amountStr = amountMatch.group(1)!.replaceAll(',', '');
        final amountPaise = (double.parse(amountStr) * 100).round();

        final lowerLine = line.toLowerCase();
        final isTotal = lowerLine.contains('total') || lowerLine.contains('grand') ||
            lowerLine.contains('amount') || lowerLine.contains('bill');

        if (isTotal) {
          totalPaise = amountPaise;
        } else {
          final name = line.replaceAll(amountMatch.group(0)!, '').trim();
          if (name.length > 2 && amountPaise > 0) {
            items.add(ReceiptLineItem(
              name: name,
              amountPaise: amountPaise,
              confidence: 0.85,
            ));
          }
        }
      }
    }

    if (totalPaise == 0 && items.isNotEmpty) {
      totalPaise = items.fold(0, (acc, i) => acc + i.amountPaise);
    }

    return ReceiptEntity(
      rawText: rt.text,
      items: items,
      totalPaise: totalPaise,
      overallConfidence: items.isEmpty ? 0.3 : 0.8,
      merchantName: merchantName,
      date: date,
    );
  }

  @override
  void dispose() {
    _recognizer.close();
  }
}
