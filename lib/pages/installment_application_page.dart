import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/currency_formatter.dart';
import '../utils/installment_calculator.dart';
import '../utils/validators.dart';
import '../widgets/installment_summary.dart';
import '../widgets/tenor_selector.dart';

class InstallmentApplicationPage extends StatefulWidget {
  const InstallmentApplicationPage({super.key});

  @override
  State<InstallmentApplicationPage> createState() =>
      _InstallmentApplicationPageState();
}

class _InstallmentApplicationPageState
    extends State<InstallmentApplicationPage> {
  final _formKey = GlobalKey<FormState>();
  final _nikFocusNode = FocusNode(debugLabel: 'nik');
  final _whatsAppFocusNode = FocusNode(debugLabel: 'whatsapp');
  final _priceFocusNode = FocusNode(debugLabel: 'price');
  final _downPaymentFocusNode = FocusNode(debugLabel: 'down-payment');
  final _downPaymentFieldKey = GlobalKey<FormFieldState<String>>();
  final _nikController = TextEditingController();
  final _whatsAppController = TextEditingController();
  final _priceController = TextEditingController();
  final _downPaymentController = TextEditingController();
  int _selectedTenor = 3;

  @override
  void dispose() {
    _nikFocusNode.dispose();
    _whatsAppFocusNode.dispose();
    _priceFocusNode.dispose();
    _downPaymentFocusNode.dispose();
    _nikController.dispose();
    _whatsAppController.dispose();
    _priceController.dispose();
    _downPaymentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final calculation = _currentCalculation;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengajuan Cicilan')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: TapRegion(
                onTapOutside: (_) =>
                    FocusManager.instance.primaryFocus?.unfocus(),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Formulir Pengajuan Cicilan',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Isi data pemohon dan barang yang ingin dicicil.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        key: const ValueKey('nik-field'),
                        focusNode: _nikFocusNode,
                        controller: _nikController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(16),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'NIK',
                          hintText: 'Masukkan 16 digit NIK',
                          border: OutlineInputBorder(),
                        ),
                        validator: validateNik,
                        onFieldSubmitted: (_) =>
                            _whatsAppFocusNode.requestFocus(),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        key: const ValueKey('whatsapp-field'),
                        focusNode: _whatsAppFocusNode,
                        controller: _whatsAppController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Nomor WhatsApp',
                          hintText: 'Contoh: 081234567890',
                          border: OutlineInputBorder(),
                        ),
                        validator: validateWhatsApp,
                        onFieldSubmitted: (_) => _priceFocusNode.requestFocus(),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        key: const ValueKey('price-field'),
                        focusNode: _priceFocusNode,
                        controller: _priceController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [RupiahInputFormatter()],
                        decoration: const InputDecoration(
                          labelText: 'Harga Barang',
                          prefixText: 'Rp ',
                          hintText: 'Minimal 1.000.000',
                          border: OutlineInputBorder(),
                        ),
                        validator: validatePrice,
                        onFieldSubmitted: (_) =>
                            _downPaymentFocusNode.requestFocus(),
                        onChanged: (_) {
                          if (_downPaymentController.text.isNotEmpty) {
                            _downPaymentFieldKey.currentState?.validate();
                          }
                          setState(() {});
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        key: _downPaymentFieldKey,
                        focusNode: _downPaymentFocusNode,
                        controller: _downPaymentController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [RupiahInputFormatter()],
                        decoration: const InputDecoration(
                          labelText: 'Uang Muka (DP)',
                          prefixText: 'Rp ',
                          hintText: 'Minimal 20% dari harga barang',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => validateDownPayment(
                          value,
                          productPrice: _priceController.text,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 24),
                      TenorSelector(
                        selectedTenor: _selectedTenor,
                        onSelected: (tenor) {
                          setState(() {
                            _selectedTenor = tenor;
                          });
                        },
                      ),
                      if (calculation != null) ...[
                        const SizedBox(height: 16),
                        InstallmentSummary(
                          calculation: calculation,
                          tenorMonths: _selectedTenor,
                        ),
                      ],
                      const SizedBox(height: 24),
                      FilledButton(
                        key: const ValueKey('submit-application'),
                        onPressed: _submitApplication,
                        child: const Text('Ajukan Cicilan'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InstallmentCalculation? get _currentCalculation {
    final priceText = _priceController.text;
    final downPaymentText = _downPaymentController.text;
    if (validatePrice(priceText) != null ||
        validateDownPayment(downPaymentText, productPrice: priceText) != null) {
      return null;
    }

    final productPrice = BigInt.tryParse(priceText.replaceAll('.', ''));
    final downPayment = BigInt.tryParse(downPaymentText.replaceAll('.', ''));
    if (productPrice == null || downPayment == null) {
      return null;
    }

    return calculateInstallment(
      productPrice: productPrice,
      downPayment: downPayment,
      tenorMonths: _selectedTenor,
    );
  }

  void _submitApplication() {
    if (_formKey.currentState?.validate() != true) {
      return;
    }

    final calculation = _currentCalculation;
    if (calculation == null) {
      throw StateError('Valid application fields must produce a calculation.');
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Pengajuan Cicilan'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('NIK: ${_nikController.text}'),
                const SizedBox(height: 8),
                Text('WhatsApp: ${_whatsAppController.text}'),
                const SizedBox(height: 12),
                InstallmentSummary(
                  calculation: calculation,
                  tenorMonths: _selectedTenor,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }
}
