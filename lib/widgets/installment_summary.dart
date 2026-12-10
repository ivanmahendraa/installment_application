import 'package:material_ui/material_ui.dart';

import '../utils/currency_formatter.dart';
import '../utils/installment_calculator.dart';

class InstallmentSummary extends StatelessWidget {
  const InstallmentSummary({
    required this.calculation,
    required this.tenorMonths,
    super.key,
  });

  final InstallmentCalculation calculation;
  final int tenorMonths;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Ringkasan Simulasi',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _SummaryRow(
              label: 'Harga Barang',
              value: formatRupiah(calculation.productPrice),
            ),
            _SummaryRow(
              label: 'Uang Muka (DP)',
              value: formatRupiah(calculation.downPayment),
            ),
            _SummaryRow(
              label: 'Pokok Pinjaman',
              value: formatRupiah(calculation.principal),
            ),
            _SummaryRow(label: 'Tenor Cicilan', value: '$tenorMonths bulan'),
            _SummaryRow(
              label: 'Total Bunga',
              value: formatRupiah(calculation.totalInterest),
            ),
            _SummaryRow(
              label: 'Total Pembayaran',
              value: formatRupiah(calculation.totalPayment),
            ),
            _SummaryRow(
              label: 'Estimasi Cicilan per Bulan',
              value: formatRupiah(calculation.monthlyPayment),
              isEmphasized: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isEmphasized = false,
  });

  final String label;
  final String value;
  final bool isEmphasized;

  @override
  Widget build(BuildContext context) {
    final style = isEmphasized
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyMedium;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(value, style: style, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}
