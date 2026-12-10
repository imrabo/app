import 'package:flutter/material.dart';
import 'package:imrabo/core/theme/app_icons.dart';

class ConnectorConfigurationScreen extends StatefulWidget {
  final String connectorName;
  final List<Map<String, dynamic>> fields;
  const ConnectorConfigurationScreen({
    super.key,
    required this.connectorName,
    required this.fields,
  });
  @override
  State<ConnectorConfigurationScreen> createState() =>
      _ConnectorConfigurationScreenState();
}

class _ConnectorConfigurationScreenState
    extends State<ConnectorConfigurationScreen> {
  final _form = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  final Set<String> _visible = {};
  @override
  void initState() {
    super.initState();
    for (final f in widget.fields) {
      _controllers[f['key'].toString()] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Configure connector')),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            widget.connectorName,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'Credentials are stored securely on this device. They are never written to the downloaded manifest.',
          ),
          const SizedBox(height: 20),
          ...widget.fields.map((field) {
            final key = field['key'].toString();
            final secret =
                field['type'] == 'secret' ||
                field['type'] == 'password' ||
                field['type'] == null;
            final visible = _visible.contains(key);
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: TextFormField(
                controller: _controllers[key],
                obscureText: secret && !visible,
                decoration: InputDecoration(
                  labelText: field['label']?.toString() ?? key,
                  helperText: field['help']?.toString(),
                  border: const OutlineInputBorder(),
                  suffixIcon: secret
                      ? IconButton(
                          onPressed: () => setState(
                            () => visible
                                ? _visible.remove(key)
                                : _visible.add(key),
                          ),
                          icon: Icon(
                            visible ? AppIcons.visibilityOff : AppIcons.visibility,
                          ),
                        )
                      : null,
                ),
                validator: (value) =>
                    field['required'] == true &&
                        (value == null || value.trim().isEmpty)
                    ? '${field['label'] ?? key} is required.'
                    : null,
              ),
            );
          }),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () {
              if (!_form.currentState!.validate()) return;
              Navigator.pop(context, {
                for (final e in _controllers.entries)
                  e.key: e.value.text.trim(),
              });
            },
            child: const Text('Save credentials'),
          ),
        ],
      ),
    ),
  );
}
