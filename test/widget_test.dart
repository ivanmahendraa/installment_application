import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:installment_application/main.dart';

const _nikField = ValueKey('nik-field');
const _whatsAppField = ValueKey('whatsapp-field');
const _priceField = ValueKey('price-field');

void main() {
  testWidgets('shows the basic installment application fields', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Formulir Pengajuan Cicilan'), findsOneWidget);
    expect(find.byKey(_nikField), findsOneWidget);
    expect(find.byKey(_whatsAppField), findsOneWidget);
    expect(find.byKey(_priceField), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(4));
  });

  testWidgets('shows required errors for all empty fields', (tester) async {
    await tester.pumpWidget(const MyApp());

    final form = tester.state<FormState>(find.byType(Form));
    expect(form.validate(), isFalse);
    await tester.pump();

    expect(find.text('NIK wajib diisi.'), findsOneWidget);
    expect(find.text('Nomor WhatsApp wajib diisi.'), findsOneWidget);
    expect(find.text('Harga barang wajib diisi.'), findsOneWidget);
  });

  testWidgets('filters NIK input and validates its length in real time', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byKey(_nikField), '1234abcd56789012');
    expect(_fieldText(tester, _nikField), '123456789012');

    await tester.enterText(find.byKey(_nikField), '123456789012345678');
    expect(_fieldText(tester, _nikField), '1234567890123456');

    await tester.enterText(find.byKey(_nikField), '12345');
    await tester.pump();
    expect(
      find.text('NIK harus terdiri dari tepat 16 digit angka.'),
      findsOneWidget,
    );

    await tester.enterText(find.byKey(_nikField), '1234567890123456');
    await tester.pump();
    expect(
      find.text('NIK harus terdiri dari tepat 16 digit angka.'),
      findsNothing,
    );
  });

  testWidgets('validates WhatsApp prefixes and formats', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byKey(_whatsAppField), '123');
    await tester.pump();
    expect(find.text('Nomor harus diawali 08 atau +628.'), findsOneWidget);

    await tester.enterText(find.byKey(_whatsAppField), '081234567');
    await tester.pump();
    expect(find.text('Format nomor WhatsApp tidak valid.'), findsOneWidget);

    await tester.enterText(find.byKey(_whatsAppField), '081234567890');
    await tester.pump();
    expect(find.text('Format nomor WhatsApp tidak valid.'), findsNothing);
  });

  testWidgets('accepts valid NIK, WhatsApp, and minimum price', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byKey(_nikField), '1234567890123456');
    await tester.enterText(find.byKey(_whatsAppField), '+6281234567890');
    await tester.enterText(find.byKey(_priceField), '1000000');
    await tester.pump();

    expect(
      find.text('NIK harus terdiri dari tepat 16 digit angka.'),
      findsNothing,
    );
    expect(find.text('Format nomor WhatsApp tidak valid.'), findsNothing);
    expect(find.text('Harga barang minimal Rp1.000.000.'), findsNothing);
    expect(find.text('Nomor WhatsApp wajib diisi.'), findsNothing);
  });

  testWidgets('formats price as Rupiah and enforces the minimum', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byKey(_priceField), '900000');
    await tester.pump();
    expect(_fieldText(tester, _priceField), '900.000');
    expect(find.text('Harga barang minimal Rp1.000.000.'), findsOneWidget);

    await tester.enterText(find.byKey(_priceField), '1000000');
    await tester.pump();
    expect(_fieldText(tester, _priceField), '1.000.000');
    expect(find.text('Harga barang minimal Rp1.000.000.'), findsNothing);
  });

  testWidgets('validates required and minimum down payment', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byKey(_priceField), '10000000');
    final form = tester.state<FormState>(find.byType(Form));
    expect(form.validate(), isFalse);
    await tester.pump();
    expect(find.text('Uang muka wajib diisi.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).last, '1999999');
    await tester.pump();
    expect(find.text('DP minimal 20% dari harga barang.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).last, '2000000');
    await tester.pump();
    expect(find.text('DP minimal 20% dari harga barang.'), findsNothing);
  });

  testWidgets('requires down payment to be less than product price', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byKey(_priceField), '10000000');
    await tester.enterText(find.byType(TextFormField).last, '10000000');
    await tester.pump();
    expect(
      find.text('DP harus lebih kecil dari harga barang.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextFormField).last, '11000000');
    await tester.pump();
    expect(
      find.text('DP harus lebih kecil dari harga barang.'),
      findsOneWidget,
    );
  });

  testWidgets('revalidates down payment when product price changes', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byKey(_priceField), '10000000');
    await tester.enterText(find.byType(TextFormField).last, '2000000');
    await tester.pump();
    expect(find.text('DP minimal 20% dari harga barang.'), findsNothing);

    await tester.enterText(find.byKey(_priceField), '15000000');
    await tester.pump();
    expect(find.text('DP minimal 20% dari harga barang.'), findsOneWidget);

    await tester.enterText(find.byKey(_priceField), '9000000');
    await tester.pump();
    expect(find.text('DP minimal 20% dari harga barang.'), findsNothing);
  });

  testWidgets('Next moves focus through NIK, WhatsApp, and price', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byKey(_nikField));
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'whatsapp');

    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'price');
  });
}

String _fieldText(WidgetTester tester, ValueKey<String> fieldKey) {
  final editableField = find.descendant(
    of: find.byKey(fieldKey),
    matching: find.byType(EditableText),
  );
  return tester.widget<EditableText>(editableField).controller.text;
}
