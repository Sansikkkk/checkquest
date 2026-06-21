import '../services/receipt_parser.dart';

/// Simple in-memory store to pass scan result from ScanScreen to ReceiptDetailScreen
class ScanResultStore {
  static ParsedReceiptData? lastResult;
}
