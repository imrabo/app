import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/core/services/permissions/permission_service.dart';
import 'package:imrabo/routes.dart';

class PermissionScreen extends StatefulWidget {
  const PermissionScreen({super.key});

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen>
    with WidgetsBindingObserver {
  final PermissionService _permissionService = locator<PermissionService>();
  final Map<AppPermission, AppPermissionStatus> _statuses = {};
  bool _loading = true;
  bool _requesting = false;
  bool _navigating = false;

  List<AppPermission> _permissions = const [];

  bool get _allGranted => _permissions.every(
    (permission) => _statuses[permission] == AppPermissionStatus.granted,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadApplicablePermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkStatuses();
    }
  }

  Future<void> _checkStatuses() async {
    if (_permissions.isEmpty) return;
    try {
      final statuses = <AppPermission, AppPermissionStatus>{};
      for (final permission in _permissions) {
        statuses[permission] = await _permissionService.check(permission);
      }
      if (!mounted) return;
      setState(() {
        _statuses
          ..clear()
          ..addAll(statuses);
        _loading = false;
      });
      _continueIfGranted();
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not check permissions: $error')),
      );
    }
  }

  Future<void> _loadApplicablePermissions() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidInfo = await DeviceInfoPlugin().androidInfo;
        _permissions = AppPermission.values
            .where(
              (permission) => androidInfo.version.sdkInt >= 33
                  ? permission != AppPermission.storage
                  : permission != AppPermission.photos,
            )
            .toList();
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        _permissions = AppPermission.values
            .where((permission) => permission != AppPermission.storage)
            .toList();
      } else {
        _permissions = AppPermission.values;
      }
      await _checkStatuses();
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load device permissions: $error')),
      );
    }
  }

  Future<void> _requestAll() async {
    if (_requesting) return;
    setState(() => _requesting = true);
    try {
      for (final permission in _permissions) {
        if (_statuses[permission] == AppPermissionStatus.granted) continue;
        final result = await _permissionService.request(permission);
        if (!mounted) return;
        setState(() => _statuses[permission] = result);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not request permissions: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _requesting = false);
    }
    _continueIfGranted();
  }

  Future<void> _openSettings() async {
    try {
      await _permissionService.openSettings();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open app settings: $error')),
        );
      }
    }
  }

  void _continueIfGranted() {
    if (_permissions.isEmpty || !_allGranted || _navigating || !mounted) {
      return;
    }
    _continueToChat();
  }

  void _continueToChat() {
    if (_navigating || !mounted) return;
    _navigating = true;
    Navigator.of(context).pushReplacementNamed(AppRoutes.chat);
  }

  String _permissionTitle(AppPermission permission) => switch (permission) {
    AppPermission.notifications => 'Notifications',
    AppPermission.microphone => 'Microphone',
    AppPermission.camera => 'Camera',
    AppPermission.photos => 'Photos',
    AppPermission.storage => 'Storage',
  };

  String _permissionDescription(AppPermission permission) =>
      switch (permission) {
        AppPermission.notifications => 'Receive reminders and alerts.',
        AppPermission.microphone => 'Use voice input and speech features.',
        AppPermission.camera => 'Allow features that capture images.',
        AppPermission.photos => 'Choose and share images from your device.',
        AppPermission.storage => 'Read and save files on your device.',
      };

  String _statusLabel(AppPermission permission) =>
      switch (_statuses[permission]) {
        AppPermissionStatus.granted => 'Granted',
        AppPermissionStatus.permanentlyDenied => 'Blocked — enable in settings',
        AppPermissionStatus.restricted => 'Restricted by the device',
        AppPermissionStatus.limited => 'Limited access',
        AppPermissionStatus.denied => 'Not granted',
        AppPermissionStatus.unavailable => 'Unavailable',
        null => 'Checking',
      };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final blocked = _statuses.values.any(
      (status) => status == AppPermissionStatus.permanentlyDenied,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Permissions')),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text(
                          'Set up ImRabo',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Grant the permissions you want to use. '
                          'You can also skip this step and grant them later.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        ..._permissions.map((permission) {
                          final status = _statuses[permission];
                          final isGranted =
                              status == AppPermissionStatus.granted;
                          final isPermanentlyDenied =
                              status == AppPermissionStatus.permanentlyDenied;
                          return Card(
                            child: ListTile(
                              leading: Icon(
                                isGranted
                                    ? Icons.check_circle_outline
                                    : Icons.lock_outline,
                                color: isGranted
                                    ? scheme.primary
                                    : scheme.onSurfaceVariant,
                              ),
                              title: Text(_permissionTitle(permission)),
                              subtitle: Text(
                                '${_permissionDescription(permission)}\n'
                                '${_statusLabel(permission)}',
                              ),
                              isThreeLine: true,
                              trailing: isGranted
                                  ? null
                                  : IconButton(
                                      tooltip: isPermanentlyDenied
                                          ? 'Open settings'
                                          : 'Grant permission',
                                      onPressed: _requesting
                                          ? null
                                          : isPermanentlyDenied
                                          ? _openSettings
                                          : _requestAll,
                                      icon: Icon(
                                        isPermanentlyDenied
                                            ? Icons.settings_outlined
                                            : Icons.chevron_right,
                                      ),
                                    ),
                            ),
                          );
                        }),
                        if (blocked) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Some permissions are blocked. Enable them in '
                            'system settings, then return here.',
                            style: TextStyle(color: scheme.error),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _requesting
                                ? null
                                : blocked
                                ? _openSettings
                                : _requestAll,
                            child: Text(
                              _requesting
                                  ? 'Requesting permissions...'
                                  : blocked
                                  ? 'Open settings'
                                  : 'Grant permissions',
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _requesting ? null : _continueToChat,
                          child: const Text('Skip for now'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
