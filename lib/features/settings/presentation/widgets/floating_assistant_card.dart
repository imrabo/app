import 'package:flutter/material.dart';
import 'package:imrabo/core/services/overlay/floating_assistant_service.dart';

class FloatingAssistantCard extends StatefulWidget {
  const FloatingAssistantCard({super.key});
  @override
  State<FloatingAssistantCard> createState() => _FloatingAssistantCardState();
}

class _FloatingAssistantCardState extends State<FloatingAssistantCard>
    with WidgetsBindingObserver {
  final _service = FloatingAssistantService();
  bool _permission = false, _requestPending = false, _working = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _onResume();
  }

  Future<void> _refresh() async {
    if (!_service.isSupported) return;
    try {
      final value = await _service.canDrawOverlays();
      if (mounted) setState(() => _permission = value);
    } catch (_) {
      if (mounted) setState(() => _permission = false);
    }
  }

  Future<void> _onResume() async {
    await _refresh();
    if (_requestPending && _permission) {
      _requestPending = false;
      await _show();
    }
  }

  Future<void> _show() async {
    if (!_service.isSupported) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'System-wide floating assistant is currently available on Android only.',
          ),
        ),
      );
      return;
    }
    setState(() => _working = true);
    try {
      final allowed = await _service.canDrawOverlays();
      if (!allowed) {
        _requestPending = true;
        await _service.requestPermission();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Allow ImRabo to display over other apps, then return here.',
              ),
            ),
          );
        }
      } else {
        await _service.show();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Floating assistant is visible.')),
          );
        }
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not show floating assistant: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _hide() async {
    setState(() => _working = true);
    try {
      await _service.hide();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Floating assistant hidden.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not hide floating assistant: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_service.isSupported) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.bubble_chart_outlined),
          title: Text('Floating assistant'),
          subtitle: Text(
            'System-wide overlay support is currently Android-only.',
          ),
        ),
      );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.bubble_chart_outlined),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Floating assistant',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (_working)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _permission
                  ? 'Overlay permission granted. The draggable assistant bubble can open ImRabo from other apps.'
                  : 'Grant display-over-other-apps permission to show a draggable assistant bubble.',
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _working ? null : _show,
                  icon: const Icon(Icons.visibility_outlined),
                  label: const Text('Show'),
                ),
                OutlinedButton.icon(
                  onPressed: _working ? null : _hide,
                  icon: const Icon(Icons.visibility_off_outlined),
                  label: const Text('Hide'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Typing, voice recording and tool actions open in the main ImRabo chat. Microphone access is not started from the background overlay.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
