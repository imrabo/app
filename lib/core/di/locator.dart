import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:imrabo/core/capabilities/calculator/calculator_tools.dart';
import 'package:imrabo/core/llm/llm_client_resolver.dart';
import 'package:imrabo/core/network/api_service.dart';
import 'package:imrabo/core/storage/shared_pref.dart';
import 'package:imrabo/features/tools/config/tool_executor.dart';
import 'package:imrabo/features/tools/config/tool_registry.dart';
import 'package:imrabo/features/chat/data/datasources/conversation_data_source.dart';
import 'package:imrabo/features/connections/data/datasources/connections_remote_data_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../agent/agent_loop.dart';
import '../agent/agent_runtime.dart';
import '../llm/llm_client.dart';
import '../llm/providers/openai_compatible_client.dart';
import '../storage/database.dart';

import '../../features/chat/data/datasources/chat_local_data_source.dart';
import '../../features/chat/data/repositories/chat_repository_impl.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/presentation/bloc/chat_bloc.dart';

import '../../features/connections/data/datasources/connections_local_data_source.dart';
import '../../features/connections/data/repositories/connections_repository_impl.dart';
import '../../features/connections/domain/repositories/connections_repository.dart';
import '../../features/connections/presentation/bloc/connections_bloc.dart';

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

  locator.registerLazySingleton<Dio>(() => Dio());
  // ===========================================================================
  // DATABASE
  // ===========================================================================

  locator.registerLazySingleton<AppDatabase>(() => AppDatabase());

  // ===========================================================================
  // HTTP
  // ===========================================================================

  locator.registerLazySingleton<Dio>(Dio.new);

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

  // Capabilities
  // locator.registerLazySingleton<CalculatorCapability>(CalculatorCapability.new);

  // locator.registerLazySingleton<ClipboardCapability>(ClipboardCapability.new);

  // locator.registerLazySingleton<FilesCapability>(FilesCapability.new);

  // Tools
  locator.registerLazySingleton<ToolRegistry>(ToolRegistry.new);

  locator.registerLazySingleton<ToolExecutor>(
    () => ToolExecutor(registry: locator<ToolRegistry>()),
  );

  // Register native tools
  final tools = locator<ToolRegistry>();

  tools.register(CalculatorTool(capability: locator<CalculatorCapability>()));

  // Agent
  locator.registerLazySingleton<AgentRuntime>(
    () => AgentRuntime(
      llmClient: locator<LlmClient>(),
      toolRegistry: locator<ToolRegistry>(),
      toolExecutor: locator<ToolExecutor>(),
    ),
  );

  // ===========================================================================
  // AGENT
  // ===========================================================================

  locator.registerLazySingleton<AgentRuntime>(
    () => AgentRuntime(llmClient: locator<LlmClient>()),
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

  locator.registerLazySingleton<ConversationDataSource>(
    () => ConversationDataSource(database: locator<AppDatabase>()),
  );

  locator.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(
      localDataSource: locator<ChatLocalDataSource>(),
      conversationDataSource: locator<ConversationDataSource>(),
      agentLoop: locator<AgentLoop>(),
    ),
  );

  // ===========================================================================
  // CONNECTIONS DATA
  // ===========================================================================

  locator.registerLazySingleton<ConnectionsLocalDataSource>(
    () => ConnectionsLocalDataSource(database: locator<AppDatabase>()),
  );
  locator.registerLazySingleton<ConnectionsRemoteDataSource>(
    () => ConnectionsRemoteDataSource(),
  );

  locator.registerLazySingleton<ConnectionsRepository>(
    () => ConnectionsRepositoryImpl(
      localDataSource: locator<ConnectionsLocalDataSource>(),
    ),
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
  // BLOCS
  // ===========================================================================

  locator.registerFactory<ChatBloc>(
    () => ChatBloc(repository: locator<ChatRepository>()),
  );

  locator.registerFactory<ConnectionsBloc>(
    () => ConnectionsBloc(repository: locator<ConnectionsRepository>()),
  );

  locator.registerFactory<MemoryBloc>(
    () => MemoryBloc(repository: locator<MemoryRepository>()),
  );

  locator.registerFactory<SettingsBloc>(
    () => SettingsBloc(repository: locator<SettingsRepository>()),
  );
}
