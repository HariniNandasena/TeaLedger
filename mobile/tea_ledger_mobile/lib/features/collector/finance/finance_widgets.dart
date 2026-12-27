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

class FinanceCard extends StatelessWidget {
  const FinanceCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(12),

        border: Border.all(color: financeBorder),
      ),

      child: child,
    );
  }
}

class FinanceValueRow extends StatelessWidget {
  const FinanceValueRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor = const Color(0xFF17212C),
    this.bold = false,
    this.large = false,
  });

  final String label;
  final String value;
  final Color valueColor;
  final bool bold;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Expanded(
            child: Text(
              label,

              style: const TextStyle(fontSize: 13, color: financeSecondary),
            ),
          ),

          const SizedBox(width: 12),

          Flexible(
            child: Text(
              value,

              textAlign: TextAlign.end,

              style: TextStyle(
                color: valueColor,

                fontSize: large ? 20 : 14,

                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FinanceStatusBadge extends StatelessWidget {
  const FinanceStatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final active = status.toLowerCase() == 'active';

    final closed = status.toLowerCase() == 'closed';

    final background = active
        ? const Color(0xFFFAEFD9)
        : closed
        ? const Color(0xFFDCF2E7)
        : const Color(0xFFEDF0F3);

    final foreground = active
        ? const Color(0xFF9A640B)
        : closed
        ? financeGreen
        : financeSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),

      decoration: BoxDecoration(
        color: background,

        borderRadius: BorderRadius.circular(20),
      ),

      child: Text(
        status,

        style: TextStyle(
          fontSize: 11,
          color: foreground,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class FinancePrimaryButton extends StatelessWidget {
  const FinancePrimaryButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,

      child: ElevatedButton.icon(
        onPressed: loading ? null : onPressed,

        icon: loading
            ? const SizedBox(
                height: 18,
                width: 18,

                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Icon(icon, size: 20),

        label: Text(
          label,

          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),

        style: ElevatedButton.styleFrom(
          backgroundColor: financeNavy,
          foregroundColor: Colors.white,

          disabledBackgroundColor: const Color(0xFF91A0B5),

          disabledForegroundColor: Colors.white,

          elevation: 0,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}

class FinanceInformation extends StatelessWidget {
  const FinanceInformation({
    super.key,
    required this.message,
    this.error = false,
  });

  final String message;
  final bool error;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: error ? const Color(0xFFFDE4E1) : financeBlueLight,

        borderRadius: BorderRadius.circular(10),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(
            error ? Icons.error_outline : Icons.info_outline,

            color: error ? financeRed : financeNavy,

            size: 20,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              message,

              style: TextStyle(
                fontSize: 12,
                height: 1.4,

                color: error ? financeRed : financeNavy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

InputDecoration financeInputDecoration({required String hint, String? suffix}) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),

    borderSide: const BorderSide(color: financeBorder),
  );

  return InputDecoration(
    hintText: hint,

    suffixText: suffix,

    filled: true,
    fillColor: Colors.white,

    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),

    border: border,
    enabledBorder: border,

    focusedBorder: border.copyWith(
      borderSide: const BorderSide(color: financeNavy),
    ),

    errorMaxLines: 3,
  );
}

class FinanceFormField extends StatelessWidget {
  const FinanceFormField({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    this.validator,
    this.keyboardType,
    this.suffix,
    this.maxLines = 1,
    this.maxLength,
    this.enabled = true,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String hint;

  final String? Function(String?)? validator;

  final TextInputType? keyboardType;

  final String? suffix;

  final int maxLines;
  final int? maxLength;

  final bool enabled;

  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          label,

          style: const TextStyle(color: financeSecondary, fontSize: 12),
        ),

        const SizedBox(height: 6),

        TextFormField(
          controller: controller,

          validator: validator,

          keyboardType: keyboardType,

          enabled: enabled,

          maxLines: maxLines,
          maxLength: maxLength,

          onChanged: onChanged,

          decoration: financeInputDecoration(hint: hint, suffix: suffix),
        ),
      ],
    );
  }
}

class FinanceDateField extends StatelessWidget {
  const FinanceDateField({
    super.key,
    required this.label,
    required this.date,
    required this.onPressed,
  });

  final String label;
  final DateTime date;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          label,

          style: const TextStyle(fontSize: 12, color: financeSecondary),
        ),

        const SizedBox(height: 6),

        InkWell(
          onTap: onPressed,

          borderRadius: BorderRadius.circular(10),

          child: Container(
            padding: const EdgeInsets.all(14),

            decoration: BoxDecoration(
              color: Colors.white,

              borderRadius: BorderRadius.circular(10),

              border: Border.all(color: financeBorder),
            ),

            child: Row(
              children: [
                Expanded(
                  child: Text(
                    financeDate(date),

                    style: const TextStyle(fontSize: 14),
                  ),
                ),

                const Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: financeSecondary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
