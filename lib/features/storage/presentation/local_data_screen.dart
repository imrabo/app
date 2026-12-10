import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:imrabo/core/theme/app_icons.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

class LocalDataScreen extends StatefulWidget {
  const LocalDataScreen({super.key});

  @override
  State<LocalDataScreen> createState() => _LocalDataScreenState();
}

class _LocalDataScreenState extends State<LocalDataScreen> {
  static const _workspaceKey = 'local_data.workspace_path';
  String? _workspacePath;
  String? _databasePath;
  String? _supportPath;
  List<FileSystemEntity> _entries = const [];
  bool _loading = true;
  bool _changing = false;
  String _filter = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final support = await getApplicationSupportDirectory();
      final dbDirectory = await getDatabasesPath();
      final configured = prefs.getString(_workspaceKey);
      final root = Directory(configured ?? p.join(support.path, 'workspace'));
      await root.create(recursive: true);
      await _ensureStructure(root);
      final entries = await root.list(recursive: true, followLinks: false).toList();
      if (!mounted) return;
      setState(() {
        _workspacePath = root.path;
        _databasePath = p.join(dbDirectory, 'imrabo.db');
        _supportPath = support.path;
        _entries = entries;
      });
    } catch (error) {
      if (mounted) _message('Unable to load local storage: $error', isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _ensureStructure(Directory root) async {
    for (final name in [
      'Knowledge/Notes', 'Knowledge/Documents', 'Knowledge/Projects',
      'Conversations/Active', 'Conversations/Archived',
      'Attachments/Images', 'Attachments/Documents', 'Attachments/Audio',
      'Attachments/Video', 'Projects/Tasks', 'Projects/Resources',
      'AI/Memories', 'AI/Agents', 'AI/Prompts', 'AI/Workflows',
      'Developer/Snippets', 'Developer/APIs', 'Developer/Configurations',
      'Data/Datasets',
    ]) {
      await Directory(p.join(root.path, name)).create(recursive: true);
    }
  }

  Future<void> _changeWorkspace() async {
    final selected = await FilePicker.platform.getDirectoryPath(
      dialogTitle: 'Choose ImRabo workspace folder',
    );
    if (selected == null || selected.trim().isEmpty || selected == _workspacePath) return;
    setState(() => _changing = true);
    try {
      final source = Directory(_workspacePath!);
      final destination = Directory(selected);
      final sourcePath = p.normalize(source.absolute.path);
      final destinationPath = p.normalize(destination.absolute.path);
      if (sourcePath == destinationPath ||
          p.isWithin(sourcePath, destinationPath) ||
          p.isWithin(destinationPath, sourcePath)) {
        throw Exception('The new workspace cannot be inside or contain the current workspace.');
      }
      await destination.create(recursive: true);
      await _copyDirectory(source, destination);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_workspaceKey, destination.path);
      await _load();
      if (mounted) _message('Workspace copied and changed. The previous folder was retained.');
    } catch (error) {
      if (mounted) _message('Workspace change failed: $error', isError: true);
    } finally {
      if (mounted) setState(() => _changing = false);
    }
  }

  Future<void> _copyDirectory(Directory source, Directory destination) async {
    await for (final entity in source.list(followLinks: false)) {
      final target = p.join(destination.path, p.basename(entity.path));
      if (entity is Directory) {
        await _copyDirectory(entity, Directory(target));
      } else if (entity is File) {
        final targetFile = File(target);
        if (await targetFile.exists()) {
          if (await entity.length() != await targetFile.length()) {
            throw Exception('Destination already contains a different file: $target');
          }
          continue;
        }
        await entity.copy(target);
      }
    }
  }

  void _message(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
    ));
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  Future<int> _fileBytes() async {
    var total = 0;
    for (final entity in _entries) {
      if (entity is File) total += await entity.length();
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _entries.where((entry) =>
      entry.path.toLowerCase().contains(_filter.toLowerCase())).take(250).toList();
    final files = _entries.whereType<File>().length;
    final folders = _entries.whereType<Directory>().length;
    return Scaffold(
      appBar: AppBar(title: const Text('Local data'), actions: [
        IconButton(onPressed: _loading ? null : _load, icon: const Icon(AppIcons.refresh), tooltip: 'Refresh'),
      ]),
      body: _loading && _workspacePath == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(16), children: [
              Text('Workspace', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text('User-managed knowledge, project resources, attachments and AI files.', style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 12),
              Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Row(children: [Icon(AppIcons.folderOpenOutlined), SizedBox(width: 8), Text('Workspace location', style: TextStyle(fontWeight: FontWeight.w600))]),
                  const SizedBox(height: 12),
                  SelectableText(_workspacePath ?? 'Unavailable', style: const TextStyle(fontFamily: 'monospace')),
                  const SizedBox(height: 12),
                  FilledButton.icon(onPressed: _changing ? null : _changeWorkspace,
                    icon: const Icon(AppIcons.driveFileMoveOutline),
                    label: Text(_changing ? 'Copying workspace…' : 'Change folder')),
                  const SizedBox(height: 8),
                  Text('Files are copied before switching. The previous folder is retained as a recovery copy.', style: Theme.of(context).textTheme.bodySmall),
                ],
              ))),
              const SizedBox(height: 20),
              Text('Application storage', style: Theme.of(context).textTheme.titleLarge),
              Card(child: Column(children: [
                ListTile(leading: const Icon(AppIcons.storageOutlined), title: const Text('SQLite database'),
                  subtitle: SelectableText(_databasePath ?? 'Unavailable'), isThreeLine: true),
                const Divider(height: 1),
                ListTile(leading: const Icon(AppIcons.settingsOutlined), title: const Text('Application support'),
                  subtitle: SelectableText(_supportPath ?? 'Unavailable'), isThreeLine: true),
                const Divider(height: 1),
                const ListTile(leading: Icon(AppIcons.lockOutline), title: Text('Credentials'),
                  subtitle: Text('Managed separately by operating-system secure storage.')),
              ])),
              const SizedBox(height: 20),
              Text('Workspace overview', style: Theme.of(context).textTheme.titleLarge),
              Card(child: Padding(padding: const EdgeInsets.all(16), child: Wrap(
                spacing: 24, runSpacing: 12, children: [
                  _Metric(label: 'Files', value: '$files', icon: AppIcons.insertDriveFileOutlined),
                  _Metric(label: 'Folders', value: '$folders', icon: AppIcons.folderOutlined),
                  FutureBuilder<int>(future: _fileBytes(), builder: (context, snapshot) =>
                    _Metric(label: 'Total size', value: _formatBytes(snapshot.data ?? 0), icon: AppIcons.sdStorageOutlined)),
                ],
              ))),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(child: Text('Files and folders', style: Theme.of(context).textTheme.titleLarge)),
                Text('${_entries.length} items', style: Theme.of(context).textTheme.bodySmall),
              ]),
              const SizedBox(height: 8),
              TextField(decoration: const InputDecoration(prefixIcon: Icon(AppIcons.search),
                hintText: 'Filter by path or name', border: OutlineInputBorder()),
                onChanged: (value) => setState(() => _filter = value)),
              const SizedBox(height: 8),
              Card(child: filtered.isEmpty
                ? const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No files or folders found.')))
                : Column(children: [
                    for (var i = 0; i < filtered.length; i++) ...[
                      ListTile(dense: true,
                        leading: Icon(filtered[i] is Directory ? AppIcons.folderOutlined : AppIcons.insertDriveFileOutlined),
                        title: Text(p.basename(filtered[i].path), maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(p.relative(filtered[i].path, from: _workspacePath!), maxLines: 2, overflow: TextOverflow.ellipsis),
                        trailing: Text(filtered[i] is Directory ? 'Folder' : 'File', style: Theme.of(context).textTheme.labelSmall)),
                      if (i != filtered.length - 1) const Divider(height: 1),
                    ],
                  ])),
              if (_entries.length > 250) Padding(padding: const EdgeInsets.all(8),
                child: Text('Showing the first 250 entries. Use the filter to narrow results.', style: Theme.of(context).textTheme.bodySmall)),
            ]),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
    const SizedBox(width: 8),
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(value, style: Theme.of(context).textTheme.titleMedium),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ]),
  ]);
}
