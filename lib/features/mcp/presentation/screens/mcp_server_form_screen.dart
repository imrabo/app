import 'package:flutter/material.dart';

class McpServerFormScreen extends StatefulWidget {
  const McpServerFormScreen({super.key});
  @override
  State<McpServerFormScreen> createState() => _McpServerFormScreenState();
}

class _McpServerFormScreenState extends State<McpServerFormScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(),
      _url = TextEditingController(),
      _token = TextEditingController();
  bool _obscure = true;
  @override
  void dispose() {
    _name.dispose();
    _url.dispose();
    _token.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Add MCP connection')),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Connect to a remote MCP Streamable HTTP endpoint.'),
          const SizedBox(height: 20),
          TextFormField(
            controller: _name,
            decoration: const InputDecoration(
              labelText: 'Connection name',
              hintText: 'e.g. GitHub',
              border: OutlineInputBorder(),
            ),
            validator: (v) => v == null || v.trim().isEmpty
                ? 'Enter a connection name.'
                : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _url,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'Server endpoint',
              hintText: 'https://example.com/mcp',
              border: OutlineInputBorder(),
            ),
            validator: (v) {
              final u = Uri.tryParse(v?.trim() ?? '');
              if (u == null ||
                  !u.hasAuthority ||
                  u.host.isEmpty ||
                  !{'http', 'https'}.contains(u.scheme) ||
                  u.userInfo.isNotEmpty ||
                  u.hasQuery ||
                  u.hasFragment) {
                return 'Enter a valid HTTP(S) endpoint.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _token,
            obscureText: _obscure,
            decoration: InputDecoration(
              labelText: 'Bearer token (optional)',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              if (!_form.currentState!.validate()) return;
              Navigator.pop(context, {
                'name': _name.text.trim(),
                'url': _url.text.trim(),
                'token': _token.text.trim(),
              });
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    ),
  );
}
