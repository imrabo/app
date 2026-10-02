// import 'package:flutter/material.dart';
// import 'package:imrabo/core/di/locator.dart';
// import 'package:imrabo/core/services/permissions/permission_service.dart';
// import 'package:imrabo/features/splash/entities/app_premissions.dart';
// import 'package:permission_handler/permission_handler.dart';

// class PermissionScreen extends StatefulWidget {
//   final VoidCallback onCompleted;

//   const PermissionScreen({super.key, required this.onCompleted});

//   @override
//   State<PermissionScreen> createState() => _PermissionScreenState();
// }

// class _PermissionScreenState extends State<PermissionScreen> {
//   final PermissionService _permissionService = locator<PermissionService>();

//   late final List<AppPermission> _permissions;

//   final Map<AppPermissionType, PermissionStatus> _statuses = {};

//   bool _loading = true;
//   bool _requesting = false;

//   @override
//   void initState() {
//     super.initState();

//     _permissions = _permissionService.permissions;

//     _loadStatuses();
//   }

//   Future<void> _loadStatuses() async {
//     final statuses = await _permissionService.getAllStatuses();

//     if (!mounted) {
//       return;
//     }

//     setState(() {
//       _statuses
//         ..clear()
//         ..addAll(statuses);

//       _loading = false;
//     });
//   }

//   Future<void> _requestPermission(AppPermission permission) async {
//     if (_requesting) {
//       return;
//     }

//     setState(() {
//       _requesting = true;
//     });

//     try {
//       final status = await _permissionService.request(permission);

//       if (!mounted) {
//         return;
//       }

//       setState(() {
//         _statuses[permission.type] = status;
//       });
//     } finally {
//       if (mounted) {
//         setState(() {
//           _requesting = false;
//         });
//       }
//     }
//   }

//   Future<void> _requestAll() async {
//     if (_requesting) {
//       return;
//     }

//     setState(() {
//       _requesting = true;
//     });

//     try {
//       for (final permission in _permissions) {
//         final current = _statuses[permission.type];

//         if (current?.isGranted == true) {
//           continue;
//         }

//         final status = await _permissionService.request(permission);

//         if (!mounted) {
//           return;
//         }

//         setState(() {
//           _statuses[permission.type] = status;
//         });
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           _requesting = false;
//         });
//       }
//     }
//   }

//   Future<void> _openSettings() async {
//     await _permissionService.openSettings();

//     await _loadStatuses();
//   }

//   bool get _allGranted {
//     if (_statuses.isEmpty) {
//       return false;
//     }

//     return _permissions.every(
//       (permission) => _statuses[permission.type]?.isGranted == true,
//     );
//   }

//   int get _grantedCount {
//     return _statuses.values.where((status) => status.isGranted).length;
//   }

//   bool _isPermanentlyDenied(AppPermission permission) {
//     final status = _statuses[permission.type];

//     return status?.isPermanentlyDenied == true;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final scheme = theme.colorScheme;

//     return Scaffold(
//       appBar: AppBar(title: const Text('Permissions')),
//       body: SafeArea(
//         child: _loading
//             ? const Center(child: CircularProgressIndicator())
//             : Column(
//                 children: [
//                   Expanded(
//                     child: ListView(
//                       padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
//                       children: [
//                         _buildHeader(context),

//                         const SizedBox(height: 24),

//                         ..._permissions.map(
//                           (permission) => Padding(
//                             padding: const EdgeInsets.only(bottom: 8),
//                             child: _PermissionTile(
//                               permission: permission,
//                               status: _statuses[permission.type],
//                               permanentlyDenied: _isPermanentlyDenied(
//                                 permission,
//                               ),
//                               onRequest: () => _requestPermission(permission),
//                               disabled: _requesting,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),

//                   _buildBottomBar(context),
//                 ],
//               ),
//       ),
//     );
//   }

//   Widget _buildHeader(BuildContext context) {
//     final theme = Theme.of(context);
//     final scheme = theme.colorScheme;

//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: scheme.surfaceContainer,
//         border: Border.all(color: scheme.outlineVariant),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 width: 48,
//                 height: 48,
//                 decoration: BoxDecoration(
//                   color: scheme.primary,
//                   border: Border.all(color: scheme.outline),
//                 ),
//                 child: Icon(Icons.security_outlined, color: scheme.onPrimary),
//               ),

//               const SizedBox(width: 16),

//               Expanded(
//                 child: Text(
//                   'Set up ImRabo',
//                   style: theme.textTheme.headlineSmall?.copyWith(
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//               ),
//             ],
//           ),

//           const SizedBox(height: 16),

//           Text(
//             'Choose which device capabilities ImRabo '
//             'can access. Permissions are only used when '
//             'a feature requires them.',
//             style: theme.textTheme.bodyMedium?.copyWith(
//               color: scheme.onSurfaceVariant,
//             ),
//           ),

//           const SizedBox(height: 16),

//           Row(
//             children: [
//               Expanded(
//                 child: LinearProgressIndicator(
//                   value: _permissions.isEmpty
//                       ? 0
//                       : _grantedCount / _permissions.length,
//                   minHeight: 4,
//                 ),
//               ),

//               const SizedBox(width: 12),

//               Text(
//                 '$_grantedCount/${_permissions.length}',
//                 style: theme.textTheme.labelMedium,
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildBottomBar(BuildContext context) {
//     final scheme = Theme.of(context).colorScheme;

//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: scheme.surface,
//         border: Border(top: BorderSide(color: scheme.outlineVariant)),
//       ),
//       child: SafeArea(
//         top: false,
//         child: Row(
//           children: [
//             Expanded(
//               child: OutlinedButton(
//                 onPressed: _requesting ? null : _requestAll,
//                 child: Text(
//                   _requesting ? 'Requesting...' : 'Grant permissions',
//                 ),
//               ),
//             ),

//             const SizedBox(width: 12),

//             Expanded(
//               child: FilledButton(
//                 onPressed: _requesting ? null : widget.onCompleted,
//                 child: const Text('Continue'),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _PermissionTile extends StatelessWidget {
//   final AppPermission permission;
//   final PermissionStatus? status;
//   final bool permanentlyDenied;
//   final VoidCallback onRequest;
//   final bool disabled;

//   const _PermissionTile({
//     required this.permission,
//     required this.status,
//     required this.permanentlyDenied,
//     required this.onRequest,
//     required this.disabled,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final scheme = theme.colorScheme;

//     final granted = status?.isGranted == true;

//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: scheme.surface,
//         border: Border.all(
//           color: granted ? scheme.primary : scheme.outlineVariant,
//         ),
//       ),
//       child: Row(
//         children: [
//           Container(
//             width: 44,
//             height: 44,
//             decoration: BoxDecoration(
//               color: scheme.surfaceContainerHighest,
//               border: Border.all(color: scheme.outlineVariant),
//             ),
//             child: Icon(permission.icon, color: scheme.onSurfaceVariant),
//           ),

//           const SizedBox(width: 12),

//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Flexible(
//                       child: Text(
//                         permission.title,
//                         style: theme.textTheme.titleSmall?.copyWith(
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),

//                     if (permission.required)
//                       Padding(
//                         padding: const EdgeInsets.only(left: 8),
//                         child: Text(
//                           'Required',
//                           style: theme.textTheme.labelSmall?.copyWith(
//                             color: scheme.error,
//                           ),
//                         ),
//                       ),
//                   ],
//                 ),

//                 const SizedBox(height: 4),

//                 Text(permission.description, style: theme.textTheme.bodySmall),

//                 const SizedBox(height: 8),

//                 Text(
//                   _statusLabel(),
//                   style: theme.textTheme.labelSmall?.copyWith(
//                     color: _statusColor(scheme),
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           const SizedBox(width: 8),

//           if (granted)
//             Icon(Icons.check_circle_outline, color: scheme.primary)
//           else
//             IconButton(
//               tooltip: permanentlyDenied ? 'Open settings' : 'Grant permission',
//               onPressed: disabled ? null : onRequest,
//               icon: Icon(
//                 permanentlyDenied
//                     ? Icons.settings_outlined
//                     : Icons.chevron_right,
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   String _statusLabel() {
//     if (status?.isGranted == true) {
//       return 'Granted';
//     }

//     if (status?.isPermanentlyDenied == true) {
//       return 'Blocked — open settings';
//     }

//     if (status?.isDenied == true) {
//       return 'Not granted';
//     }

//     if (status?.isRestricted == true) {
//       return 'Restricted';
//     }

//     return 'Not requested';
//   }

//   Color _statusColor(ColorScheme scheme) {
//     if (status?.isGranted == true) {
//       return scheme.primary;
//     }

//     if (status?.isPermanentlyDenied == true) {
//       return scheme.error;
//     }

//     return scheme.onSurfaceVariant;
//   }
// }
