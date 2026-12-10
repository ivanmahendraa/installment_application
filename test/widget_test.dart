import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:installment_application/main.dart';

const _nikField = ValueKey('nik-field');
const _whatsAppField = ValueKey('whatsapp-field');
const _priceField = ValueKey('price-field');
const _submitButton = ValueKey('submit-application');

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
    expect(find.text('Uang muka wajib diisi.'), findsOneWidget);
  });

  testWidgets('filters NIK input and validates its length in real time', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byKey(_nikField), '1234abcd56789012');
    expect(_fieldText(tester, _nikField), '123456789012');

    await tester.enterText(find.byKey(_nikField), '123456789012345678');
    expect(_fieldText(tester, _nikField), '123456789012345678');
    await tester.pump();
    expect(
      find.text('NIK harus terdiri dari tepat 16 digit angka.'),
      findsOneWidget,
    );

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

  testWidgets('updates the installment summary from valid inputs', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Ringkasan Simulasi'), findsNothing);
    await tester.enterText(find.byKey(_priceField), '10000000');
    await tester.enterText(find.byType(TextFormField).last, '3000000');
    await tester.pump();

    expect(find.text('Ringkasan Simulasi'), findsOneWidget);
    expect(find.text('Rp 7.000.000'), findsOneWidget);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '3 bulan'))
          .selected,
      isTrue,
    );

    final sixMonthChip = find.widgetWithText(ChoiceChip, '6 bulan');
    await tester.ensureVisible(sixMonthChip);
    await tester.tap(sixMonthChip);
    await tester.pump();
    expect(find.text('Rp 630.000'), findsOneWidget);
    expect(find.text('Rp 7.630.000'), findsOneWidget);
    expect(find.text('Rp 1.271.667'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).last, '4000000');
    await tester.pump();
    expect(find.text('Rp 6.000.000'), findsOneWidget);
    expect(find.text('Rp 540.000'), findsOneWidget);

    await tester.enterText(find.byKey(_priceField), '12000000');
    await tester.pump();
    expect(find.text('Rp 8.000.000'), findsOneWidget);
    expect(find.text('Rp 720.000'), findsOneWidget);

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final twelveMonthChip = find.widgetWithText(ChoiceChip, '12 bulan');
    await tester.ensureVisible(twelveMonthChip);
    await tester.tap(twelveMonthChip);
    await tester.pump();
    expect(find.text('Rp 1.440.000'), findsOneWidget);
    expect(find.text('Rp 786.667'), findsOneWidget);
  });

  testWidgets('hides the installment summary when calculation is invalid', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byKey(_priceField), '10000000');
    await tester.enterText(find.byType(TextFormField).last, '2000000');
    await tester.pump();
    expect(find.text('Ringkasan Simulasi'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).last, '1000000');
    await tester.pump();
    expect(find.text('Ringkasan Simulasi'), findsNothing);

    await tester.enterText(find.byType(TextFormField).last, '2000000');
    await tester.enterText(find.byKey(_priceField), '500000');
    await tester.pump();
    expect(find.text('Ringkasan Simulasi'), findsNothing);
  });

  testWidgets('rejects invalid applications without opening a dialog', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    final submitButton = find.byKey(_submitButton);
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi Pengajuan Cicilan'), findsNothing);
    expect(find.text('NIK wajib diisi.'), findsOneWidget);
    expect(find.text('Nomor WhatsApp wajib diisi.'), findsOneWidget);
    expect(find.text('Harga barang wajib diisi.'), findsOneWidget);
    expect(find.text('Uang muka wajib diisi.'), findsOneWidget);
  });

  testWidgets('shows and closes confirmation for a valid application', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byKey(_nikField), '1234567890123456');
    await tester.enterText(find.byKey(_whatsAppField), '081234567890');
    await tester.enterText(find.byKey(_priceField), '10000000');
    await tester.enterText(find.byType(TextFormField).last, '3000000');

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final submitButton = find.byKey(_submitButton);
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    final confirmationDialog = find.byType(AlertDialog);
    expect(find.text('Konfirmasi Pengajuan Cicilan'), findsOneWidget);
    expect(find.text('NIK: 1234567890123456'), findsOneWidget);
    expect(find.text('WhatsApp: 081234567890'), findsOneWidget);
    for (final summaryText in [
      'Harga Barang',
      'Rp 10.000.000',
      'Uang Muka (DP)',
      'Rp 3.000.000',
      'Pokok Pinjaman',
      'Rp 7.000.000',
      'Tenor Cicilan',
      '3 bulan',
      'Total Bunga',
      'Rp 315.000',
      'Total Pembayaran',
      'Rp 7.315.000',
      'Estimasi Cicilan per Bulan',
      'Rp 2.438.333',
    ]) {
      expect(
        find.descendant(
          of: confirmationDialog,
          matching: find.text(summaryText),
        ),
        findsOneWidget,
        reason: 'Expected confirmation dialog to show "$summaryText".',
      );
    }

    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();
    expect(find.text('Konfirmasi Pengajuan Cicilan'), findsNothing);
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

    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'down-payment');

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(
      tester
          .widget<EditableText>(
            find.descendant(
              of: find.byType(TextFormField).last,
              matching: find.byType(EditableText),
            ),
          )
          .focusNode
          .hasFocus,
      isFalse,
    );
  });

  testWidgets('tapping outside the form dismisses field focus', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.showKeyboard(find.byKey(_nikField));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);

    final nikEditable = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(_nikField),
        matching: find.byType(EditableText),
      ),
    );
    expect(nikEditable.focusNode.hasFocus, isTrue);

    await tester.tap(find.text('Pengajuan Cicilan'));
    await tester.pumpAndSettle();
    expect(nikEditable.focusNode.hasFocus, isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('form remains scrollable with a short viewport and keyboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    await tester.pumpWidget(const MyApp());
    final downPaymentField = find.byType(TextFormField).last;
    await tester.ensureVisible(downPaymentField);
    await tester.tap(downPaymentField);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('disposes controllers and focus nodes when page is removed', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    final controllers = <TextEditingController>[];
    for (final field in tester.widgetList<TextFormField>(
      find.byType(TextFormField),
    )) {
      final controller = field.controller;
      if (controller == null) {
        fail('Expected every form field to expose its controller.');
      }
      controllers.add(controller);
    }

    final focusNodes = tester
        .widgetList<EditableText>(find.byType(EditableText))
        .map((field) => field.focusNode)
        .toList();
    expect(controllers, hasLength(4));
    expect(focusNodes, hasLength(4));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    for (final controller in controllers) {
      expect(() => controller.addListener(() {}), throwsA(isA<FlutterError>()));
    }
    for (final focusNode in focusNodes) {
      expect(() => focusNode.addListener(() {}), throwsA(isA<FlutterError>()));
    }
  });
}

String _fieldText(WidgetTester tester, ValueKey<String> fieldKey) {
  final editableField = find.descendant(
    of: find.byKey(fieldKey),
    matching: find.byType(EditableText),
  );
  return tester.widget<EditableText>(editableField).controller.text;
}
