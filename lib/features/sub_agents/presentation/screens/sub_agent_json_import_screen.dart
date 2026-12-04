import 'package:flutter/material.dart';

class SubAgentJsonImportScreen extends StatefulWidget {
  const SubAgentJsonImportScreen({super.key});
  @override
  State<SubAgentJsonImportScreen> createState() =>
      _SubAgentJsonImportScreenState();
}

class _SubAgentJsonImportScreenState extends State<SubAgentJsonImportScreen> {
  final _controller = TextEditingController();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Import sub-agent JSON')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Paste a sub-agent JSON manifest. ImRabo validates the schema before saving it locally.',
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _controller,
          minLines: 12,
          maxLines: 24,
          decoration: const InputDecoration(
            labelText: 'JSON manifest',
            hintText: '{ ... }',
            border: OutlineInputBorder(),
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () {
            final value = _controller.text.trim();
            if (value.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Paste a JSON manifest first.')),
              );
              return;
            }
            Navigator.pop(context, value);
          },
          icon: const Icon(Icons.file_download_outlined),
          label: const Text('Validate and import'),
        ),
      ],
    ),
  );
}
