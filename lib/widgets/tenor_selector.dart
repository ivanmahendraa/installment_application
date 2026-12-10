import 'package:material_ui/material_ui.dart';

class TenorSelector extends StatelessWidget {
  const TenorSelector({
    required this.selectedTenor,
    required this.onSelected,
    super.key,
  });

  static const tenors = [3, 6, 12];

  final int selectedTenor;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tenor Cicilan', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final tenor in tenors)
              ChoiceChip(
                label: Text('$tenor bulan'),
                selected: selectedTenor == tenor,
                onSelected: (selected) {
                  if (selected) {
                    onSelected(tenor);
                  }
                },
              ),
          ],
        ),
      ],
    );
  }
}
