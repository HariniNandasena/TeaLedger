import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

const financeNavy = Color(0xFF193358);
const financeBackground = Color(0xFFF5F7FA);
const financeBorder = Color(0xFFE1E5EB);
const financeSecondary = Color(0xFF64748B);
const financeGreen = Color(0xFF19764C);
const financeRed = Color(0xFFB42318);
const financeBlueLight = Color(0xFFE9EEFA);

String financeMoney(num amount) {
  return 'Rs. ${NumberFormat('#,##0.##', 'en').format(amount)}';
}

String financeDate(DateTime date) {
  return DateFormat('dd/MM/yyyy', 'en').format(date.toLocal());
}

String financeInitials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();

  if (parts.isEmpty) return '?';

  return parts.take(2).map((part) => part[0].toUpperCase()).join();
}

String? validateFinanceAmount(String? value, {double maximum = 1000000000}) {
  final text = value?.trim() ?? '';

  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text)) {
    return 'Enter a valid amount with up to 2 decimals.';
  }

  final amount = double.tryParse(text);

  if (amount == null || !amount.isFinite || amount <= 0) {
    return 'Amount must be greater than zero.';
  }

  if (amount > maximum) {
    return 'Amount cannot exceed ${financeMoney(maximum)}.';
  }

  return null;
}
