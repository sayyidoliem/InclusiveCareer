import 'package:flutter/material.dart';

Future<Set<T>?> showMultiSelectDialog<T extends Enum>({
  required BuildContext context,
  required String title,
  required List<T> options,
  required Set<T> selected,
  required String Function(T option) labelFor,
  IconData Function(T option)? iconFor,
}) {
  var currentSelection = Set<T>.of(selected);

  return showDialog<Set<T>>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: double.maxFinite,
          height: MediaQuery.sizeOf(context).height * 0.55,
          child: ListView(
            children: [
              for (final option in options)
                CheckboxListTile(
                  value: currentSelection.contains(option),
                  title: Text(labelFor(option)),
                  secondary: iconFor == null ? null : Icon(iconFor(option)),
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (selected) {
                    setDialogState(() {
                      if (selected == true) {
                        currentSelection.add(option);
                      } else {
                        currentSelection.remove(option);
                      }
                    });
                  },
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, currentSelection),
            child: const Text('Simpan pilihan'),
          ),
        ],
      ),
    ),
  );
}
