class InstallmentCalculation {
  const InstallmentCalculation({
    required this.productPrice,
    required this.downPayment,
    required this.principal,
    required this.totalInterest,
    required this.totalPayment,
    required this.monthlyPayment,
  });

  final BigInt productPrice;
  final BigInt downPayment;
  final BigInt principal;
  final BigInt totalInterest;
  final BigInt totalPayment;
  final BigInt monthlyPayment;
}

InstallmentCalculation calculateInstallment({
  required BigInt productPrice,
  required BigInt downPayment,
  required int tenorMonths,
}) {
  final principal = productPrice - downPayment;
  final tenor = BigInt.from(tenorMonths);
  final totalInterest = _roundToRupiah(
    principal * BigInt.from(3) * tenor,
    BigInt.from(200),
  );
  final totalPayment = principal + totalInterest;
  final monthlyPayment = _roundToRupiah(
    principal * (BigInt.from(200) + BigInt.from(3) * tenor),
    BigInt.from(200) * tenor,
  );

  return InstallmentCalculation(
    productPrice: productPrice,
    downPayment: downPayment,
    principal: principal,
    totalInterest: totalInterest,
    totalPayment: totalPayment,
    monthlyPayment: monthlyPayment,
  );
}

BigInt _roundToRupiah(BigInt numerator, BigInt denominator) {
  final doubledDenominator = denominator * BigInt.from(2);
  return (numerator * BigInt.from(2) + denominator) ~/ doubledDenominator;
}
