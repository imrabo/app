import 'package:flutter/material.dart';

class McpServerFormDialog extends StatelessWidget {
  final String name;
  final String url;
  final String token;

  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onUrlChanged;
  final ValueChanged<String> onTokenChanged;

  final VoidCallback onSave;
  final VoidCallback onCancel;

  final bool obscureToken;
  final VoidCallback onToggleTokenVisibility;

  final String? Function(String?)? nameValidator;
  final String? Function(String?)? urlValidator;

  final GlobalKey<FormState>? formKey;

  const McpServerFormDialog({
    super.key,
    this.name = '',
    this.url = '',
    this.token = '',
    required this.onNameChanged,
    required this.onUrlChanged,
    required this.onTokenChanged,
    required this.onSave,
    required this.onCancel,
    required this.obscureToken,
    required this.onToggleTokenVisibility,
    this.nameValidator,
    this.urlValidator,
    this.formKey,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add MCP server'),
      content: Form(
        key: formKey,
        child: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: name,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    hintText: 'My MCP server',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: onNameChanged,
                  validator: nameValidator,
                ),

                const SizedBox(height: 12),

                TextFormField(
                  initialValue: url,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Streamable HTTP endpoint',
                    hintText: 'https://server.example.com/mcp',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: onUrlChanged,
                  validator: urlValidator,
                ),

                const SizedBox(height: 12),

                TextFormField(
                  initialValue: token,
                  obscureText: obscureToken,
                  textInputAction: TextInputAction.done,
                  onChanged: onTokenChanged,
                  onFieldSubmitted: (_) => onSave(),
                  decoration: InputDecoration(
                    labelText: 'Bearer token',
                    hintText: 'Optional',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: obscureToken ? 'Show token' : 'Hide token',
                      onPressed: onToggleTokenVisibility,
                      icon: Icon(
                        obscureToken
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: onCancel, child: const Text('Cancel')),
        FilledButton(onPressed: onSave, child: const Text('Save')),
      ],
    );
  }
}
