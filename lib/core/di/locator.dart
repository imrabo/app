import 'package:imrabo/core/agent/sub_agent_registry.dart';
import 'package:imrabo/features/connectors/runtime/connector_install_service.dart';
import 'package:imrabo/core/services/updates/app_update_service.dart';
import 'package:imrabo/features/sub_agents/data/datasources/sub_agent_catalog_data_source.dart';
import 'package:imrabo/features/sub_agents/domain/services/sub_agent_marketplace_service.dart';
import 'package:imrabo/features/mcp/data/datasources/connector_catalog_data_source.dart';
import 'package:imrabo/features/sub_agents/data/datasources/sub_agent_local_data_source.dart';
import 'package:imrabo/features/sub_agents/data/repositories/sub_agent_repository_impl.dart';
import 'package:imrabo/features/sub_agents/domain/repositories/sub_agent_repository.dart';
import 'package:imrabo/features/sub_agents/domain/usecases/sub_agent_use_cases.dart';
import 'package:imrabo/features/sub_agents/presentation/bloc/sub_agents_bloc.dart';
import 'package:dio/dio.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:imrabo/core/network/api_auth_interceptor.dart';
import 'package:imrabo/core/network/backend_api.dart';
import 'package:imrabo/features/auth/data/auth_service.dart';
import 'package:imrabo/features/devices/data/device_registration_service.dart';
import 'package:get_it/get_it.dart';
import 'package:imrabo/core/llm/llm_client_resolver.dart';
import 'package:imrabo/core/network/api_service.dart';
import 'package:imrabo/core/services/activity/activity_service.dart';
import 'package:imrabo/core/services/activity/activity_local_data_source.dart';
import 'package:imrabo/core/services/audio/audio_service.dart';
import 'package:imrabo/core/services/audio/tts_service.dart';
import 'package:imrabo/core/services/clipboard/clipboard_service.dart';
import 'package:imrabo/core/services/connectivity/connectivity_service.dart';
import 'package:imrabo/core/services/device/device_service.dart';
import 'package:imrabo/core/services/files/file_service.dart';
import 'package:imrabo/core/services/haptics/haptic_service.dart';
import 'package:imrabo/core/services/lifecycle/app_lifecycle_service.dart';
import 'package:imrabo/core/services/navigation/deep_link_service.dart';
import 'package:imrabo/core/services/navigation/url_launcher_service.dart';
import 'package:imrabo/core/services/notifications/notification_service.dart';
import 'package:imrabo/core/services/permissions/permission_service.dart';
import 'package:imrabo/core/services/share/share_service.dart';
import 'package:imrabo/core/services/voice/speech_to_text_service.dart';
import 'package:imrabo/core/storage/shared_pref.dart';
import 'package:imrabo/core/services/secure_storage/secure_storage_service.dart';
import 'package:imrabo/features/chat/domain/usecases/usecases.dart';
import 'package:imrabo/features/chat/domain/usecases/usecases_impl.dart';
import 'package:imrabo/features/conversation/data/datasources/conversation_local_data_source.dart';
import 'package:imrabo/features/conversation/data/repositories/conversation_repository_impl.dart';
import 'package:imrabo/features/conversation/domain/repositories/conversation_repository.dart';
import 'package:imrabo/features/conversation/domain/usecases/conversation_use_cases.dart';
import 'package:imrabo/features/conversation/domain/usecases/conversation_use_cases_impl.dart';
import 'package:imrabo/features/conversation/presentation/bloc/conversation_bloc.dart';
import 'package:imrabo/features/mcp/data/repositories/mcp_repository_impl.dart';
import 'package:imrabo/features/mcp/domain/repositories/mcp_repository.dart';
import 'package:imrabo/features/mcp/domain/usecases/mcp_usecases.dart';
import 'package:imrabo/features/mcp/domain/usecases/mcp_usecases_impl.dart';
import 'package:imrabo/features/mcp/presentation/bloc/mcp_bloc.dart';
import 'package:imrabo/features/tools/builtin/builtin_tools.dart';
import 'package:imrabo/features/tools/config/tool_executor.dart';
import 'package:imrabo/features/tools/config/tool_registry.dart';
import 'package:imrabo/features/mcp/data/datasources/mcp_local_data_source.dart';
import 'package:imrabo/features/tools/presentation/bloc/tools_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../agent/agent_loop.dart';
import '../agent/agent_runtime.dart';
import '../storage/database.dart';

import '../../features/chat/data/datasources/chat_local_data_source.dart';
import '../../features/chat/data/repositories/chat_repository_impl.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/presentation/bloc/chat_bloc.dart';

import '../../features/memory/data/datasources/memory_local_data_source.dart';
import '../../features/memory/data/repositories/memory_repository_impl.dart';
import '../../features/memory/domain/repositories/memory_repository.dart';
import '../../features/memory/presentation/bloc/memory_bloc.dart';

import '../../features/settings/data/datasources/settings_local_data_source.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/presentation/bloc/settings_bloc.dart';

final GetIt locator = GetIt.instance;

Future<void> setupLocator() async {
  final sharedPreferences = await SharedPreferences.getInstance();

  locator.registerLazySingleton<SharedPref>(
    () => SharedPref(sharedPreferences),
  );
  locator.registerLazySingleton<SecureStorageService>(
    AppSecureStorageService.new,
  );

  // Services
  locator.registerLazySingleton<ClipboardService>(() => AppClipboardService());

  locator.registerLazySingleton<FileService>(() => AppFileService());

  locator.registerLazySingleton<DeviceService>(() => AppDeviceService());

  locator.registerLazySingleton<AudioService>(() => AppAudioService());

  locator.registerLazySingleton<TtsService>(() => FlutterTtsService());

  locator.registerLazySingleton<ConnectivityService>(
    () => AppConnectivityService(),
  );

  locator.registerLazySingleton<HapticService>(() => AppHapticService());

  locator.registerLazySingleton<NotificationService>(
    () => LocalNotificationService(),
  );

  locator.registerLazySingleton<PermissionService>(
    () => AppPermissionService(),
  );

  // locator.registerLazySingleton<SchedulerService>(() => AppSchedulerService());

  locator.registerLazySingleton<ShareService>(() => AppShareService());

  locator.registerLazySingleton<SpeechToTextService>(
    () => AppSpeechToTextService(),
  );

  locator.registerLazySingleton<UrlLauncherService>(
    () => AppUrlLauncherService(),
  );

  locator.registerLazySingleton<DeepLinkService>(() => AppDeepLinkService());

  locator.registerLazySingleton<AppLifecycleService>(
    () => FlutterAppLifecycleService(),
  );

  locator.registerLazySingleton<ActivityService>(() => InMemoryActivityService());
  locator.registerLazySingleton<ActivityLocalDataSource>(() => ActivityLocalDataSource(database: locator<AppDatabase>()));

  // ===========================================================================
  // DATABASE
  // ===========================================================================

  locator.registerLazySingleton<AppDatabase>(() => AppDatabase());
  locator.registerLazySingleton<SubAgentLocalDataSource>(
    () => SubAgentLocalDataSource(database: locator<AppDatabase>()),
  );
  locator.registerLazySingleton<SubAgentRepository>(
    () => SubAgentRepositoryImpl(localDataSource: locator<SubAgentLocalDataSource>()),
  );
  locator.registerLazySingleton<SubAgentUseCases>(
    () => SubAgentUseCases(repository: locator<SubAgentRepository>()),
  );
  locator.registerLazySingleton<SubAgentRegistry>(
    () => SubAgentRegistry(useCases: locator<SubAgentUseCases>()),
  );

  locator.registerLazySingleton<McpLocalDataSource>(
    () => McpLocalDataSource(
      database: locator<AppDatabase>(),
      secureStorage: locator<SecureStorageService>(),
    ),
  );

  // ===========================================================================
  // HTTP

  final apiBaseUrl = const String.fromEnvironment('IMRABO_API_BASE_URL').trim();
  final configuredBaseUrl = apiBaseUrl.isEmpty
      ? 'https://api.invalid/api/v1'
      : apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
  final supportDirectory = await getApplicationSupportDirectory();
  final cookieJar = PersistCookieJar(
    storage: FileStorage('${supportDirectory.path}/imrabo_api_cookies'),
  );
  final apiDio = Dio(BaseOptions(
    baseUrl: configuredBaseUrl,
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 30),
    sendTimeout: const Duration(seconds: 30),
    headers: const {'Accept': 'application/json', 'Content-Type': 'application/json'},
  ));
  final refreshDio = Dio(BaseOptions(
    baseUrl: configuredBaseUrl,
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 30),
    headers: const {'Accept': 'application/json', 'Content-Type': 'application/json'},
  ));
  apiDio.interceptors.add(CookieManager(cookieJar));
  refreshDio.interceptors.add(CookieManager(cookieJar));
  apiDio.interceptors.add(ApiAuthInterceptor(
    apiDio: apiDio,
    refreshDio: refreshDio,
    secureStorage: locator<SecureStorageService>(),
    baseUrl: configuredBaseUrl,
  ));
  locator.registerSingleton<Dio>(apiDio);
  locator.registerSingleton<Dio>(refreshDio, instanceName: 'refreshDio');
  locator.registerLazySingleton<AuthService>(() => AuthService(
    dio: locator<Dio>(),
    secureStorage: locator<SecureStorageService>(),
  ));
  locator.registerLazySingleton<BackendApi>(() => BackendApi(locator<Dio>()));
  locator.registerLazySingleton<DeviceRegistrationService>(() => DeviceRegistrationService(
    api: locator<BackendApi>(),
    storage: locator<SecureStorageService>(),
  ));
  locator.registerLazySingleton<AppUpdateService>(
    () => AppUpdateService(dio: locator<Dio>()),
  );

  locator.registerLazySingleton<ApiService>(
    () => ApiService(dio: locator<Dio>()),
  );

  // LLM
  // ===========================================================================
  //
  // Replace these values with your actual provider configuration.
  //
  // Ideally these should eventually come from Settings rather than being
  // hard-coded here.
  //
  locator.registerLazySingleton<LlmClientResolver>(
    () => LlmClientResolver(dio: locator<Dio>()),
  );
  //   curl http://localhost:1234/api/v1/chat \
  //   -H "Content-Type: application/json" \
  //   -d '{
  //     "model": "qwen3.5-4b",
  //     "system_prompt": "You answer only in rhymes.",
  //     "input": "What is your favorite color?"
  // }'

  // Tools
  locator.registerLazySingleton<ToolRegistry>(ToolRegistry.new);

  locator.registerLazySingleton<ToolExecutor>(
    () => ToolExecutor(registry: locator<ToolRegistry>()),
  );

  // ===========================================================================
  // AGENT
  // ===========================================================================

  locator.registerLazySingleton<AgentRuntime>(
    () => AgentRuntime(
      llmClientResolver: locator<LlmClientResolver>(),
      settingsRepository: locator<SettingsRepository>(),
      secureStorage: locator<SecureStorageService>(),
      permissionService: locator<PermissionService>(),
      mcpLocalDataSource: locator<McpLocalDataSource>(),
      dio: locator<Dio>(),
      toolRegistry: locator<ToolRegistry>(),
      toolExecutor: locator<ToolExecutor>(),
      subAgentRegistry: locator<SubAgentRegistry>(),
      connectorInstallService: locator<ConnectorInstallService>(),
    ),
  );

  locator.registerLazySingleton<AgentLoop>(
    () => AgentLoop(runtime: locator<AgentRuntime>()),
  );

  // ===========================================================================
  // CHAT DATA
  // ===========================================================================

  locator.registerLazySingleton<ChatLocalDataSource>(
    () => ChatLocalDataSource(database: locator<AppDatabase>()),
  );

  locator.registerLazySingleton<ConversationLocalDataSource>(
    () => ConversationLocalDataSource(database: locator<AppDatabase>()),
  );

  locator.registerLazySingleton<ConversationRepository>(
    () => ConversationRepositoryImpl(
      localDataSource: locator<ConversationLocalDataSource>(),
    ),
  );
  locator.registerLazySingleton<ConversationUseCases>(
    () =>
        ConversationUseCasesImpl(repository: locator<ConversationRepository>()),
  );

  locator.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(
      localDataSource: locator<ChatLocalDataSource>(),
      agentLoop: locator<AgentLoop>(),
    ),
  );
  locator.registerLazySingleton<ChatUseCases>(
    () => ChatUseCasesImpl(locator<ChatRepository>()),
  );

  // ===========================================================================
  // MEMORY DATA
  // ===========================================================================

  locator.registerLazySingleton<MemoryLocalDataSource>(
    () => MemoryLocalDataSource(database: locator<AppDatabase>()),
  );

  locator.registerLazySingleton<MemoryRepository>(
    () =>
        MemoryRepositoryImpl(localDataSource: locator<MemoryLocalDataSource>()),
  );

  registerBuiltinTools(locator);

  // ===========================================================================
  // SETTINGS DATA
  // ===========================================================================

  locator.registerLazySingleton<SettingsLocalDataSource>(
    () => SettingsLocalDataSource(database: locator<AppDatabase>()),
  );

  locator.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(
      localDataSource: locator<SettingsLocalDataSource>(),
    ),
  );

  // ===========================================================================
  // Use Cases
  // ===========================================================================

  locator.registerLazySingleton<McpRepository>(
    () => McpRepositoryImpl(
      localDataSource: locator<McpLocalDataSource>(),
      dio: locator<Dio>(),
    ),
  );
  locator.registerLazySingleton<McpUseCases>(
    () => McpUseCasesImpl(repository: locator<McpRepository>()),
  );

  // ===========================================================================
  // BLOCS
  // ===========================================================================

  locator.registerFactory<SubAgentsBloc>(
    () => SubAgentsBloc(useCases: locator<SubAgentUseCases>()),
  );

  locator.registerFactory<ChatBloc>(
    () => ChatBloc(chatUseCases: locator<ChatUseCases>()),
  );
  locator.registerFactory<ConversationBloc>(
    () => ConversationBloc(useCases: locator<ConversationUseCases>()),
  );

  locator.registerFactory<MemoryBloc>(
    () => MemoryBloc(repository: locator<MemoryRepository>()),
  );

  locator.registerLazySingleton<SettingsBloc>(
    () => SettingsBloc(repository: locator<SettingsRepository>()),
  );
  locator.registerLazySingleton<McpBloc>(
    () => McpBloc(useCases: locator<McpUseCases>()),
  );
  locator.registerLazySingleton<ToolsBloc>(
    () => ToolsBloc(
      toolRegistry: locator<ToolRegistry>(),
      mcpLocalDataSource: locator<McpLocalDataSource>(),
    ),
  );

  locator.registerLazySingleton<ConnectorInstallService>(
    () => ConnectorInstallService(
      catalog: ConnectorCatalogDataSource(dio: locator<Dio>()),
      database: locator<AppDatabase>(),
      secureStorage: locator<SecureStorageService>(),
      mcp: locator<McpUseCases>(),
      toolRegistry: locator<ToolRegistry>(),
    ),
  );
  locator.registerLazySingleton<SubAgentMarketplaceService>(
    () => SubAgentMarketplaceService(
      catalog: SubAgentCatalogDataSource(dio: locator<Dio>()),
      useCases: locator<SubAgentUseCases>(),
      connectors: locator<ConnectorInstallService>(),
      tools: locator<ToolRegistry>(),
    ),
  );
}
), '');
  final supportDirectory = await getApplicationSupportDirectory();
  final cookieJar = PersistCookieJar(
    storage: FileStorage('${supportDirectory.path}/imrabo_api_cookies'),
  );
  final apiDio = Dio(BaseOptions(
    baseUrl: configuredBaseUrl,
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 30),
    sendTimeout: const Duration(seconds: 30),
    headers: const {'Accept': 'application/json', 'Content-Type': 'application/json'},
  ));
  final refreshDio = Dio(BaseOptions(
    baseUrl: configuredBaseUrl,
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 30),
    headers: const {'Accept': 'application/json', 'Content-Type': 'application/json'},
  ));
  apiDio.interceptors.add(CookieManager(cookieJar));
  refreshDio.interceptors.add(CookieManager(cookieJar));
  apiDio.interceptors.add(ApiAuthInterceptor(
    apiDio: apiDio,
    refreshDio: refreshDio,
    secureStorage: locator<SecureStorageService>(),
    baseUrl: configuredBaseUrl,
  ));
  locator.registerSingleton<Dio>(apiDio);
  locator.registerSingleton<Dio>(refreshDio, instanceName: 'refreshDio');
  locator.registerLazySingleton<AuthService>(() => AuthService(
    dio: locator<Dio>(),
    secureStorage: locator<SecureStorageService>(),
  ));
  locator.registerLazySingleton<BackendApi>(() => BackendApi(locator<Dio>()));
  locator.registerLazySingleton<AppUpdateService>(
    () => AppUpdateService(dio: locator<Dio>()),
  );

  locator.registerLazySingleton<ApiService>(
    () => ApiService(dio: locator<Dio>()),
  );

  // ===========================================================================
  // LLM
  // ===========================================================================
  //
  // Replace these values with your actual provider configuration.
  //
  // Ideally these should eventually come from Settings rather than being
  // hard-coded here.
  //
  locator.registerLazySingleton<LlmClientResolver>(
    () => LlmClientResolver(dio: locator<Dio>()),
  );
  //   curl http://localhost:1234/api/v1/chat \
  //   -H "Content-Type: application/json" \
  //   -d '{
  //     "model": "qwen3.5-4b",
  //     "system_prompt": "You answer only in rhymes.",
  //     "input": "What is your favorite color?"
  // }'

  // Tools
  locator.registerLazySingleton<ToolRegistry>(ToolRegistry.new);

  locator.registerLazySingleton<ToolExecutor>(
    () => ToolExecutor(registry: locator<ToolRegistry>()),
  );

  // ===========================================================================
  // AGENT
  // ===========================================================================

  locator.registerLazySingleton<AgentRuntime>(
    () => AgentRuntime(
      llmClientResolver: locator<LlmClientResolver>(),
      settingsRepository: locator<SettingsRepository>(),
      secureStorage: locator<SecureStorageService>(),
      permissionService: locator<PermissionService>(),
      mcpLocalDataSource: locator<McpLocalDataSource>(),
      dio: locator<Dio>(),
      toolRegistry: locator<ToolRegistry>(),
      toolExecutor: locator<ToolExecutor>(),
      subAgentRegistry: locator<SubAgentRegistry>(),
      connectorInstallService: locator<ConnectorInstallService>(),
    ),
  );

  locator.registerLazySingleton<AgentLoop>(
    () => AgentLoop(runtime: locator<AgentRuntime>()),
  );

  // ===========================================================================
  // CHAT DATA
  // ===========================================================================

  locator.registerLazySingleton<ChatLocalDataSource>(
    () => ChatLocalDataSource(database: locator<AppDatabase>()),
  );

  locator.registerLazySingleton<ConversationLocalDataSource>(
    () => ConversationLocalDataSource(database: locator<AppDatabase>()),
  );

  locator.registerLazySingleton<ConversationRepository>(
    () => ConversationRepositoryImpl(
      localDataSource: locator<ConversationLocalDataSource>(),
    ),
  );
  locator.registerLazySingleton<ConversationUseCases>(
    () =>
        ConversationUseCasesImpl(repository: locator<ConversationRepository>()),
  );

  locator.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(
      localDataSource: locator<ChatLocalDataSource>(),
      agentLoop: locator<AgentLoop>(),
    ),
  );
  locator.registerLazySingleton<ChatUseCases>(
    () => ChatUseCasesImpl(locator<ChatRepository>()),
  );

  // ===========================================================================
  // MEMORY DATA
  // ===========================================================================

  locator.registerLazySingleton<MemoryLocalDataSource>(
    () => MemoryLocalDataSource(database: locator<AppDatabase>()),
  );

  locator.registerLazySingleton<MemoryRepository>(
    () =>
        MemoryRepositoryImpl(localDataSource: locator<MemoryLocalDataSource>()),
  );

  registerBuiltinTools(locator);

  // ===========================================================================
  // SETTINGS DATA
  // ===========================================================================

  locator.registerLazySingleton<SettingsLocalDataSource>(
    () => SettingsLocalDataSource(database: locator<AppDatabase>()),
  );

  locator.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(
      localDataSource: locator<SettingsLocalDataSource>(),
    ),
  );

  // ===========================================================================
  // Use Cases
  // ===========================================================================

  locator.registerLazySingleton<McpRepository>(
    () => McpRepositoryImpl(
      localDataSource: locator<McpLocalDataSource>(),
      dio: locator<Dio>(),
    ),
  );
  locator.registerLazySingleton<McpUseCases>(
    () => McpUseCasesImpl(repository: locator<McpRepository>()),
  );

  // ===========================================================================
  // BLOCS
  // ===========================================================================

  locator.registerFactory<SubAgentsBloc>(
    () => SubAgentsBloc(useCases: locator<SubAgentUseCases>()),
  );

  locator.registerFactory<ChatBloc>(
    () => ChatBloc(chatUseCases: locator<ChatUseCases>()),
  );
  locator.registerFactory<ConversationBloc>(
    () => ConversationBloc(useCases: locator<ConversationUseCases>()),
  );

  locator.registerFactory<MemoryBloc>(
    () => MemoryBloc(repository: locator<MemoryRepository>()),
  );

  locator.registerLazySingleton<SettingsBloc>(
    () => SettingsBloc(repository: locator<SettingsRepository>()),
  );
  locator.registerLazySingleton<McpBloc>(
    () => McpBloc(useCases: locator<McpUseCases>()),
  );
  locator.registerLazySingleton<ToolsBloc>(
    () => ToolsBloc(
      toolRegistry: locator<ToolRegistry>(),
      mcpLocalDataSource: locator<McpLocalDataSource>(),
    ),
  );

  locator.registerLazySingleton<ConnectorInstallService>(
    () => ConnectorInstallService(
      catalog: ConnectorCatalogDataSource(dio: locator<Dio>()),
      database: locator<AppDatabase>(),
      secureStorage: locator<SecureStorageService>(),
      mcp: locator<McpUseCases>(),
      toolRegistry: locator<ToolRegistry>(),
    ),
  );
  locator.registerLazySingleton<SubAgentMarketplaceService>(
    () => SubAgentMarketplaceService(
      catalog: SubAgentCatalogDataSource(dio: locator<Dio>()),
      useCases: locator<SubAgentUseCases>(),
      connectors: locator<ConnectorInstallService>(),
      tools: locator<ToolRegistry>(),
    ),
  );
}
