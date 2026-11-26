import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpFeedbackView extends StatefulWidget {
  const HelpFeedbackView({super.key});

  @override
  State<HelpFeedbackView> createState() => _HelpFeedbackViewState();
}

class _HelpFeedbackViewState extends State<HelpFeedbackView> {
  static const String _supportEmail = 'iamprathameshmore07@gmail.com';
  final _messageController = TextEditingController();
  final _stepsController = TextEditingController();
  String _type = 'Bug report';

  @override
  void dispose() {
    _messageController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  Future<void> _composeEmail() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Describe the issue or feedback first.')),
      );
      return;
    }

    final uri = Uri(
      scheme: 'mailto',
      path: _supportEmail,
      queryParameters: {
        'subject': 'ImRabo $_type',
        'body': [
          'Type: $_type',
          '',
          'Description:',
          message,
          '',
          if (_stepsController.text.trim().isNotEmpty) ...[
            'Steps to reproduce / additional context:',
            _stepsController.text.trim(),
            '',
          ],
          '---',
          'App: ImRabo',
          'Please add screenshots or screen recordings if they help explain the issue.',
        ].join('\n'),
      },
    );

    try {
      final launched = await launchUrl(uri);
      if (!mounted) return;
      if (!launched) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No email app could open the feedback draft.')),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open an email app: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Help & feedback')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text('Send feedback', style: theme.textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            'Report a bug, describe a problem, or suggest an improvement. This opens your email app with a pre-filled message.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    value: _type,
                    decoration: const InputDecoration(
                      labelText: 'Feedback type',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Bug report', child: Text('Bug report')),
                      DropdownMenuItem(value: 'Feature request', child: Text('Feature request')),
                      DropdownMenuItem(value: 'General feedback', child: Text('General feedback')),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _type = value);
                    },
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _messageController,
                    minLines: 4,
                    maxLines: 8,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'What happened or what would you like to see?',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _stepsController,
                    minLines: 2,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: 'Steps to reproduce (optional)',
                      hintText: '1. Open… 2. Select… 3. The app…',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _composeEmail,
                    icon: const Icon(Icons.mail_outline),
                    label: const Text('Email feedback'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _supportEmail,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Frequently asked questions', style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          const _FaqTile(
            question: 'Why is chat not responding?',
            answer: 'Open Settings → AI Provider and verify the provider, base URL, model name, and API key. Use Test connection before retrying. Local model servers must be reachable from the device running ImRabo.',
          ),
          const _FaqTile(
            question: 'Why is an MCP server unavailable?',
            answer: 'Check that the server endpoint is reachable, the connection is enabled, and its authentication token is current. Open the MCP connection details and reconnect. A failed MCP connection should not prevent normal text chat.',
          ),
          const _FaqTile(
            question: 'Why did a tool fail or ask for permission?',
            answer: 'Some built-in tools depend on operating-system permissions or external services. Review the permission state in your device settings, grant only the access you intend to allow, then retry the action.',
          ),
          const _FaqTile(
            question: 'Can I attach any file, image, or video?',
            answer: 'File selection and local attachment storage are separate from model support. Image understanding, document extraction, and video input depend on the configured provider and model. ImRabo should tell you when a file is attached but its contents cannot be processed by the current model.',
          ),
          const _FaqTile(
            question: 'Where are my conversations and configurations stored?',
            answer: 'Conversation data and app configuration are stored in the app’s local database. Provider API keys and MCP authentication tokens are stored separately using secure storage on the device.',
          ),
          const _FaqTile(
            question: 'How do I report a bug?',
            answer: 'Use the form on this screen and select Bug report. Include the steps that caused the problem and, where possible, add screenshots or a screen recording to the email before sending it.',
          ),
        ],
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  final String question;
  final String answer;

  const _FaqTile({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        title: Text(question, style: Theme.of(context).textTheme.titleSmall),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(answer)],
      ),
    );
  }
}
