import 'package:flutter_test/flutter_test.dart';
import 'package:installment_application/utils/currency_formatter.dart';
import 'package:installment_application/utils/installment_calculator.dart';

void main() {
  test('calculates the PRD sample using flat interest', () {
    final calculation = calculateInstallment(
      productPrice: BigInt.from(10000000),
      downPayment: BigInt.from(3000000),
      tenorMonths: 6,
    );

    expect(calculation.principal, BigInt.from(7000000));
    expect(calculation.totalInterest, BigInt.from(630000));
    expect(calculation.totalPayment, BigInt.from(7630000));
    expect(calculation.monthlyPayment, BigInt.from(1271667));
    expect(formatRupiah(calculation.monthlyPayment), 'Rp 1.271.667');
  });
}
