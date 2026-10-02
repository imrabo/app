import 'package:get_it/get_it.dart';
import 'package:imrabo/core/logging/logger.dart';
import 'package:imrabo/core/services/audio/audio_service.dart';
import 'package:imrabo/core/services/audio/tts_service.dart';
import 'package:imrabo/core/services/clipboard/clipboard_service.dart';
import 'package:imrabo/core/services/connectivity/connectivity_service.dart';
import 'package:imrabo/core/services/device/device_service.dart';
import 'package:imrabo/core/services/files/file_service.dart';
import 'package:imrabo/core/services/haptics/haptic_service.dart';
import 'package:imrabo/core/services/lifecycle/app_lifecycle_service.dart';
import 'package:imrabo/core/services/notifications/notification_service.dart';
import 'package:imrabo/core/services/permissions/permission_service.dart';
import 'package:imrabo/core/services/navigation/url_launcher_service.dart';
import 'package:imrabo/core/services/share/share_service.dart';
import 'package:imrabo/core/services/voice/speech_to_text_service.dart';
import 'package:imrabo/features/memory/domain/repositories/memory_repository.dart';
import 'package:imrabo/features/tools/builtin/audio/audio_capability.dart';
import 'package:imrabo/features/tools/builtin/audio/audio_tools.dart';
import 'package:imrabo/features/tools/builtin/clipboard/clipboard_capability.dart';
import 'package:imrabo/features/tools/builtin/clipboard/clipboard_tools.dart';
import 'package:imrabo/features/tools/builtin/connectivity/connectivity_capability.dart';
import 'package:imrabo/features/tools/builtin/connectivity/connectivity_tools.dart';
import 'package:imrabo/features/tools/builtin/core/core_capability.dart';
import 'package:imrabo/features/tools/builtin/core/core_tools.dart';
import 'package:imrabo/features/tools/builtin/device/device_capability.dart';
import 'package:imrabo/features/tools/builtin/device/device_tools.dart';
import 'package:imrabo/features/tools/builtin/files/file_capability.dart';
import 'package:imrabo/features/tools/builtin/files/file_tools.dart';
import 'package:imrabo/features/tools/builtin/haptics/haptics_capability.dart';
import 'package:imrabo/features/tools/builtin/haptics/haptics_tools.dart';
import 'package:imrabo/features/tools/builtin/memory/memory_capability.dart';
import 'package:imrabo/features/tools/builtin/memory/memory_tools.dart';
import 'package:imrabo/features/tools/builtin/navigation/navigation_capability.dart';
import 'package:imrabo/features/tools/builtin/navigation/navigation_tools.dart';
import 'package:imrabo/features/tools/builtin/notifications/notification_capability.dart';
import 'package:imrabo/features/tools/builtin/notifications/notification_tools.dart';
import 'package:imrabo/features/tools/builtin/permissions/permission_capability.dart';
import 'package:imrabo/features/tools/builtin/permissions/permission_tools.dart';
import 'package:imrabo/features/tools/builtin/sharing/sharing_capability.dart';
import 'package:imrabo/features/tools/builtin/sharing/sharing_tools.dart';
import 'package:imrabo/features/tools/builtin/system/system_capability.dart';
import 'package:imrabo/features/tools/builtin/system/system_tools.dart';
import 'package:imrabo/features/tools/builtin/voice/voice_capability.dart';
import 'package:imrabo/features/tools/builtin/voice/voice_tools.dart';
import 'package:imrabo/features/tools/builtin/calculator/calculator_capability.dart';
import 'package:imrabo/features/tools/builtin/calculator/calculator_tools.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_registry.dart';

void registerBuiltinTools(GetIt locator) {
  final registry = locator<ToolRegistry>();

  final calculator = CalculatorCapability();
  final clipboard = ClipboardCapability(service: locator<ClipboardService>());
  final files = FilesCapability(service: locator<FileService>());
  final connectivity = ConnectivityCapability(
    service: locator<ConnectivityService>(),
  );
  final core = CoreCapability(
    deviceService: locator<DeviceService>(),
    lifecycleService: locator<AppLifecycleService>(),
  );
  final device = DeviceCapability(service: locator<DeviceService>());
  final audio = AudioCapability(
    audioService: locator<AudioService>(),
    ttsService: locator<TtsService>(),
  );
  final haptics = HapticsCapability(service: locator<HapticService>());
  final memory = MemoryCapability(repository: locator<MemoryRepository>());
  final navigation = NavigationCapability(
    urlLauncher: locator<UrlLauncherService>(),
  );
  final notifications = NotificationCapability(
    service: locator<NotificationService>(),
  );
  final permissions = PermissionCapability(
    service: locator<PermissionService>(),
  );
  final sharing = SharingCapability(service: locator<ShareService>());
  final system = SystemCapability(
    deviceService: locator<DeviceService>(),
    connectivityService: locator<ConnectivityService>(),
  );
  final voice = VoiceCapability(service: locator<SpeechToTextService>());

  final tools = <ToolRegistration>[
    ToolRegistration(CalculatorTool(capability: calculator)),
    ...AudioToolSet(capability: audio).tools.map(ToolRegistration.new),
    ...ClipboardToolSet(capability: clipboard).tools.map(ToolRegistration.new),
    ...ConnectivityToolSet(
      capability: connectivity,
    ).tools.map(ToolRegistration.new),
    ...CoreToolSet(capability: core).tools.map(ToolRegistration.new),
    ...DeviceToolSet(capability: device).tools.map(ToolRegistration.new),
    ...FileToolSet(capability: files).tools.map(ToolRegistration.new),
    ...HapticsToolSet(capability: haptics).tools.map(ToolRegistration.new),
    ...MemoryToolSet(capability: memory).tools.map(ToolRegistration.new),
    ...NavigationToolSet(
      capability: navigation,
    ).tools.map(ToolRegistration.new),
    ...NotificationToolSet(
      capability: notifications,
    ).tools.map(ToolRegistration.new),
    ...PermissionToolSet(
      capability: permissions,
    ).tools.map(ToolRegistration.new),
    ...SharingToolSet(capability: sharing).tools.map(ToolRegistration.new),
    ...SystemToolSet(capability: system).tools.map(ToolRegistration.new),
    ...VoiceToolSet(capability: voice).tools.map(ToolRegistration.new),
  ];

  for (final registration in tools) {
    registry.register(registration.tool);
  }

  logger.info('[TOOLS] Registered ${registry.length} built-in tools');
}

class ToolRegistration {
  final Tool tool;
  const ToolRegistration(this.tool);
}
