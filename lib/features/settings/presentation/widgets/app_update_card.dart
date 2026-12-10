import 'package:flutter/material.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/core/services/updates/app_update_service.dart';
import 'package:url_launcher/url_launcher.dart';

class AppUpdateCard extends StatefulWidget {
  const AppUpdateCard({super.key});
  @override
  State<AppUpdateCard> createState() => _AppUpdateCardState();
}

class _AppUpdateCardState extends State<AppUpdateCard> {
  late Future<AppUpdateInfo> _future;
  @override
  void initState() {
    super.initState();
    _future = locator<AppUpdateService>().check();
  }

  void _refresh() =>
      setState(() => _future = locator<AppUpdateService>().check());
  Future<void> _open(Uri uri) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open the release link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<AppUpdateInfo>(
    future: _future,
    builder: (context, snapshot) {
      final theme = Theme.of(context);
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Card(
          child: ListTile(
            leading: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            title: Text('Checking for app updates…'),
          ),
        );
      }
      if (snapshot.hasError) {
        return Card(
          child: ListTile(
            leading: const Icon(Icons.cloud_off_outlined),
            title: const Text('App updates unavailable'),
            subtitle: const Text('Could not check the public release feed.'),
            trailing: IconButton(
              tooltip: 'Retry',
              onPressed: _refresh,
              icon: const Icon(Icons.refresh),
            ),
          ),
        );
      }
      final info = snapshot.data!;
      if (!info.updateAvailable) {
        return Card(
          child: ListTile(
            leading: const Icon(Icons.check_circle_outline),
            title: const Text('App is up to date'),
            subtitle: Text('Current version ${info.currentVersion}'),
            trailing: IconButton(
              tooltip: 'Check again',
              onPressed: _refresh,
              icon: const Icon(Icons.refresh),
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
                  Icon(
                    info.updateRequired
                        ? Icons.warning_amber_rounded
                        : Icons.system_update_alt,
                    color: info.updateRequired
                        ? theme.colorScheme.error
                        : theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      info.updateRequired
                          ? 'Required update available'
                          : 'New app version available',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Installed: ${info.currentVersion}  •  Latest: ${info.latestVersion}',
              ),
              if (info.releaseNotes.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(info.releaseNotes),
              ],
              const SizedBox(height: 12),
              if (info.downloadUri != null)
                FilledButton.icon(
                  onPressed: () => _open(info.downloadUri!),
                  icon: const Icon(Icons.download_outlined),
                  label: const Text('Get update'),
                )
              else if (info.releaseNotesUri != null)
                OutlinedButton.icon(
                  onPressed: () => _open(info.releaseNotesUri!),
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Release notes'),
                )
              else
                const Text(
                  'The release is listed, but its download link has not been published yet.',
                  style: TextStyle(fontStyle: FontStyle.italic),
                ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _refresh,
                  child: const Text('Check again'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
