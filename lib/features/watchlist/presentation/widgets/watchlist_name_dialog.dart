import 'package:flutter/material.dart';

Future<String?> showWatchlistNameDialog(
  BuildContext context, {
  required String title,
  required List<String> existingNames,
  String initialName = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _WatchlistNameDialog(
      title: title,
      existingNames: existingNames,
      initialName: initialName,
    ),
  );
}

class _WatchlistNameDialog extends StatefulWidget {
  const _WatchlistNameDialog({
    required this.title,
    required this.existingNames,
    required this.initialName,
  });

  final String title;
  final List<String> existingNames;
  final String initialName;

  @override
  State<_WatchlistNameDialog> createState() => _WatchlistNameDialogState();
}

class _WatchlistNameDialogState extends State<_WatchlistNameDialog> {
  static const _maxLength = 24;

  late final _controller = TextEditingController(text: widget.initialName);
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _validate(String raw) {
    final name = raw.trim();
    if (name.isEmpty) return 'Name cannot be empty';

    final isDuplicate = widget.existingNames.any(
      (existing) =>
          existing.toLowerCase() == name.toLowerCase() &&
          existing.toLowerCase() != widget.initialName.toLowerCase(),
    );
    if (isDuplicate) return 'A watchlist with this name already exists';

    return null;
  }

  void _submit() {
    final error = _validate(_controller.text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: _maxLength,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          hintText: 'e.g. Banking',
          errorText: _error,
        ),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}
