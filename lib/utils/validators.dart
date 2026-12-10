String? validateNik(String? value) {
  if (value == null || value.isEmpty) {
    return 'NIK wajib diisi.';
  }
  if (!RegExp(r'^[0-9]{16}$').hasMatch(value)) {
    return 'NIK harus terdiri dari tepat 16 digit angka.';
  }
  return null;
}

String? validateWhatsApp(String? value) {
  if (value == null || value.isEmpty) {
    return 'Nomor WhatsApp wajib diisi.';
  }
  if (!value.startsWith('08') && !value.startsWith('+628')) {
    return 'Nomor harus diawali 08 atau +628.';
  }
  if (!RegExp(r'^(\+62|0)8[1-9][0-9]{7,10}$').hasMatch(value)) {
    return 'Format nomor WhatsApp tidak valid.';
  }
  return null;
}

String? validatePrice(String? value) {
  if (value == null || value.isEmpty) {
    return 'Harga barang wajib diisi.';
  }

  final price = _parseRupiahAmount(value);
  if (price == null) {
    return 'Masukkan harga barang yang valid.';
  }
  if (price < BigInt.from(1000000)) {
    return 'Harga barang minimal Rp1.000.000.';
  }
  return null;
}

String? validateDownPayment(String? value, {required String productPrice}) {
  if (value == null || value.isEmpty) {
    return 'Uang muka wajib diisi.';
  }

  final price = _parseRupiahAmount(productPrice);
  if (price == null) {
    return null;
  }

  final downPayment = _parseRupiahAmount(value);
  if (downPayment == null) {
    return 'DP minimal 20% dari harga barang.';
  }
  if (downPayment >= price) {
    return 'DP harus lebih kecil dari harga barang.';
  }
  if (downPayment * BigInt.from(100) < price * BigInt.from(20)) {
    return 'DP minimal 20% dari harga barang.';
  }
  return null;
}

BigInt? _parseRupiahAmount(String? value) {
  if (value == null || value.isEmpty) {
    return null;
  }

  final digits = value.replaceAll('.', '');
  if (!RegExp(r'^[0-9]+$').hasMatch(digits)) {
    return null;
  }
  return BigInt.tryParse(digits);
}
