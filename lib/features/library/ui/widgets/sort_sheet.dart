import 'package:material_ui/material_ui.dart';

import 'package:melodix/core/l10n/generated/app_localizations.dart';
import 'package:melodix/domain/entities/library_sort.dart';

/// Ouvre la feuille de tri. Chaque choix est appliqué immédiatement via
/// [onChanged] ; la feuille reste ouverte pour ajuster critère et sens.
Future<void> showSortSheet<F extends Enum>(
  BuildContext context, {
  required LibrarySort<F> current,
  required List<F> fields,
  required String Function(F field) label,
  required ValueChanged<LibrarySort<F>> onChanged,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  builder: (context) => SortSheet<F>(
    initial: current,
    fields: fields,
    label: label,
    onChanged: onChanged,
  ),
);

class SortSheet<F extends Enum> extends StatefulWidget {
  const SortSheet({
    required this.initial,
    required this.fields,
    required this.label,
    required this.onChanged,
    super.key,
  });

  final LibrarySort<F> initial;
  final List<F> fields;
  final String Function(F field) label;
  final ValueChanged<LibrarySort<F>> onChanged;

  @override
  State<SortSheet<F>> createState() => _SortSheetState<F>();
}

class _SortSheetState<F extends Enum> extends State<SortSheet<F>> {
  late LibrarySort<F> _sort = widget.initial;

  void _apply(LibrarySort<F> sort) {
    setState(() => _sort = sort);
    widget.onChanged(sort);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Text(l10n.sortTitle, style: theme.textTheme.titleLarge),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.arrow_upward),
                    label: Text(l10n.sortAscending),
                  ),
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.arrow_downward),
                    label: Text(l10n.sortDescending),
                  ),
                ],
                selected: {_sort.ascending},
                onSelectionChanged: (selection) =>
                    _apply(_sort.copyWith(ascending: selection.single)),
              ),
            ),
            const SizedBox(height: 8),
            for (final field in widget.fields)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                title: Text(widget.label(field)),
                selected: field == _sort.field,
                trailing: field == _sort.field ? const Icon(Icons.check) : null,
                onTap: () => _apply(_sort.copyWith(field: field)),
              ),
          ],
        ),
      ),
    );
  }
}
