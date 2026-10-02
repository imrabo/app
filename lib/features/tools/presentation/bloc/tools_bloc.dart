import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/mcp/data/datasources/mcp_client.dart';
import 'package:imrabo/features/mcp/data/datasources/mcp_local_data_source.dart';
import 'package:imrabo/features/tools/config/tool_registry.dart';

import 'tools_event.dart';
import 'tools_state.dart';

class ToolsBloc extends Bloc<ToolsEvent, ToolsState> {
  final ToolRegistry toolRegistry;
  final McpLocalDataSource mcpLocalDataSource;

  ToolsBloc({
    required this.toolRegistry,
    required this.mcpLocalDataSource,
  }) : super(const ToolsState()) {
    on<ToolsStarted>(_onStarted);
    on<ToolsRefreshed>(_onRefreshed);
    on<McpToolsRefreshed>(_onMcpToolsRefreshed);
  }

  Future<void> _onStarted(
    ToolsStarted event,
    Emitter<ToolsState> emit,
  ) async {
    await _load(
      emit,
      initialLoad: true,
    );
  }

  Future<void> _onRefreshed(
    ToolsRefreshed event,
    Emitter<ToolsState> emit,
  ) async {
    await _load(
      emit,
      initialLoad: false,
    );
  }

  Future<void> _onMcpToolsRefreshed(
    McpToolsRefreshed event,
    Emitter<ToolsState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          status: ToolsStatus.refreshing,
          clearError: true,
        ),
      );

      final mcpServers = await _discoverMcpTools();

      emit(
        state.copyWith(
          status: ToolsStatus.loaded,
          mcpServers: mcpServers,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: ToolsStatus.failure,
          error: error.toString(),
        ),
      );
    }
  }

  Future<void> _load(
    Emitter<ToolsState> emit, {
    required bool initialLoad,
  }) async {
    try {
      emit(
        state.copyWith(
          status: initialLoad
              ? ToolsStatus.loading
              : ToolsStatus.refreshing,
          clearError: true,
        ),
      );

      final builtinTools = toolRegistry.all;

      final mcpServers = await _discoverMcpTools();

      emit(
        state.copyWith(
          status: ToolsStatus.loaded,
          builtinTools: builtinTools,
          mcpServers: mcpServers,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: ToolsStatus.failure,
          error: error.toString(),
        ),
      );
    }
  }

  Future<List<McpServerToolsState>> _discoverMcpTools() async {
    final servers = mcpLocalDataSource
        .getServers()
        .where((server) => server.enabled)
        .toList();

    final results = <McpServerToolsState>[];

    for (final server in servers) {
      McpStreamableHttpClient? client;

      try {
        client = McpStreamableHttpClient(
          dio: locator(),
          endpoint: server.url,
          token: await mcpLocalDataSource.getToken(server.id),
        );

        await client.connect();

        final tools = await client.listTools();

        results.add(
          McpServerToolsState(
            server: server,
            tools: tools,
          ),
        );
      } catch (error) {
        results.add(
          McpServerToolsState(
            server: server,
            error: error.toString(),
          ),
        );
      } finally {
        await client?.disconnect();
      }
    }

    return results;
  }
}