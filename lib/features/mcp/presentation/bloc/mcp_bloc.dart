import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/mcp_usecases.dart';
import 'mcp_event.dart';
import 'mcp_state.dart';

class McpBloc extends Bloc<McpEvent, McpState> {
  final McpUseCases useCases;

  McpBloc({required this.useCases}) : super(const McpState()) {
    on<McpServersLoadRequested>(_onServersLoadRequested);
    on<McpServerCreateRequested>(_onServerCreateRequested);
    on<McpServerSaveRequested>(_onServerSaveRequested);
    on<McpServerDeleteRequested>(_onServerDeleteRequested);
    on<McpServerEnabledChanged>(_onServerEnabledChanged);
    on<McpServerTokenSetRequested>(_onServerTokenSetRequested);
    on<McpServerConnectRequested>(_onServerConnectRequested);
    on<McpServerDisconnectRequested>(_onServerDisconnectRequested);
    on<McpToolsLoadRequested>(_onToolsLoadRequested);
    on<McpToolCallRequested>(_onToolCallRequested);
    on<McpErrorCleared>(_onErrorCleared);
    on<McpToolResultCleared>(_onToolResultCleared);
  }

  Future<void> _onServersLoadRequested(
    McpServersLoadRequested event,
    Emitter<McpState> emit,
  ) async {
    emit(state.copyWith(status: McpStatus.loading, clearError: true));

    try {
      final servers = useCases.getServers();

      emit(
        state.copyWith(
          status: McpStatus.loaded,
          servers: servers,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: McpStatus.failure,
          errorMessage: _errorMessage(error),
        ),
      );
    }
  }

  Future<void> _onServerCreateRequested(
    McpServerCreateRequested event,
    Emitter<McpState> emit,
  ) async {
    emit(state.copyWith(status: McpStatus.saving, clearError: true));

    try {
      final server = await useCases.createServer(
        name: event.name,
        url: event.url,
      );

      final servers = useCases.getServers();

      emit(
        state.copyWith(
          status: McpStatus.success,
          servers: servers,
          selectedServerId: server.id,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: McpStatus.failure,
          errorMessage: _errorMessage(error),
        ),
      );
    }
  }

  Future<void> _onServerSaveRequested(
    McpServerSaveRequested event,
    Emitter<McpState> emit,
  ) async {
    emit(state.copyWith(status: McpStatus.saving, clearError: true));

    try {
      final server = await useCases.saveServer(event.server);

      final servers = useCases.getServers();

      emit(
        state.copyWith(
          status: McpStatus.success,
          servers: servers,
          selectedServerId: server.id,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: McpStatus.failure,
          errorMessage: _errorMessage(error),
        ),
      );
    }
  }

  Future<void> _onServerDeleteRequested(
    McpServerDeleteRequested event,
    Emitter<McpState> emit,
  ) async {
    emit(state.copyWith(status: McpStatus.saving, clearError: true));

    try {
      await useCases.deleteServer(event.serverId);

      final servers = useCases.getServers();

      final selectedId = state.selectedServerId == event.serverId
          ? null
          : state.selectedServerId;

      emit(
        state.copyWith(
          status: McpStatus.success,
          servers: servers,
          selectedServerId: selectedId,
          clearSelectedServerId: state.selectedServerId == event.serverId,
          clearTools: state.selectedServerId == event.serverId,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: McpStatus.failure,
          errorMessage: _errorMessage(error),
        ),
      );
    }
  }

  Future<void> _onServerEnabledChanged(
    McpServerEnabledChanged event,
    Emitter<McpState> emit,
  ) async {
    emit(state.copyWith(status: McpStatus.saving, clearError: true));

    try {
      final server = await useCases.setServerEnabled(
        id: event.serverId,
        enabled: event.enabled,
      );

      final servers = useCases.getServers();

      emit(
        state.copyWith(
          status: McpStatus.success,
          servers: servers,
          selectedServerId: server.id,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: McpStatus.failure,
          errorMessage: _errorMessage(error),
        ),
      );
    }
  }

  Future<void> _onServerTokenSetRequested(
    McpServerTokenSetRequested event,
    Emitter<McpState> emit,
  ) async {
    emit(state.copyWith(status: McpStatus.saving, clearError: true));

    try {
      await useCases.setServerToken(id: event.serverId, token: event.token);

      emit(
        state.copyWith(
          status: McpStatus.success,
          selectedServerId: event.serverId,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: McpStatus.failure,
          errorMessage: _errorMessage(error),
        ),
      );
    }
  }

  Future<void> _onServerConnectRequested(
    McpServerConnectRequested event,
    Emitter<McpState> emit,
  ) async {
    emit(
      state.copyWith(
        status: McpStatus.connecting,
        selectedServerId: event.serverId,
        clearError: true,
      ),
    );

    try {
      await useCases.connectServer(event.serverId);

      emit(
        state.copyWith(
          status: McpStatus.connected,
          selectedServerId: event.serverId,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: McpStatus.failure,
          selectedServerId: event.serverId,
          errorMessage: _errorMessage(error),
        ),
      );
    }
  }

  Future<void> _onServerDisconnectRequested(
    McpServerDisconnectRequested event,
    Emitter<McpState> emit,
  ) async {
    emit(
      state.copyWith(
        status: McpStatus.disconnecting,
        selectedServerId: event.serverId,
        clearError: true,
      ),
    );

    try {
      await useCases.disconnectServer(event.serverId);

      emit(
        state.copyWith(
          status: McpStatus.success,
          selectedServerId: event.serverId,
          clearTools: true,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: McpStatus.failure,
          selectedServerId: event.serverId,
          errorMessage: _errorMessage(error),
        ),
      );
    }
  }

  Future<void> _onToolsLoadRequested(
    McpToolsLoadRequested event,
    Emitter<McpState> emit,
  ) async {
    emit(
      state.copyWith(
        status: McpStatus.loadingTools,
        selectedServerId: event.serverId,
        clearError: true,
      ),
    );

    try {
      final tools = await useCases.listTools(event.serverId);

      emit(
        state.copyWith(
          status: McpStatus.loaded,
          selectedServerId: event.serverId,
          tools: tools,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: McpStatus.failure,
          selectedServerId: event.serverId,
          errorMessage: _errorMessage(error),
        ),
      );
    }
  }

  Future<void> _onToolCallRequested(
    McpToolCallRequested event,
    Emitter<McpState> emit,
  ) async {
    emit(
      state.copyWith(
        status: McpStatus.callingTool,
        selectedServerId: event.serverId,
        clearToolResult: true,
        clearError: true,
      ),
    );

    try {
      final result = await useCases.callTool(
        serverId: event.serverId,
        toolName: event.toolName,
        arguments: event.arguments,
      );

      if (result.success) {
        emit(
          state.copyWith(
            status: McpStatus.success,
            selectedServerId: event.serverId,
            toolResult: result,
            clearError: true,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: McpStatus.failure,
            selectedServerId: event.serverId,
            toolResult: result,
            errorMessage: result.error ?? 'MCP tool execution failed.',
          ),
        );
      }
    } catch (error) {
      emit(
        state.copyWith(
          status: McpStatus.failure,
          selectedServerId: event.serverId,
          errorMessage: _errorMessage(error),
        ),
      );
    }
  }

  void _onErrorCleared(McpErrorCleared event, Emitter<McpState> emit) {
    emit(state.copyWith(clearError: true));
  }

  void _onToolResultCleared(
    McpToolResultCleared event,
    Emitter<McpState> emit,
  ) {
    emit(state.copyWith(clearToolResult: true));
  }

  String _errorMessage(Object error) {
    if (error is StateError) {
      return error.message.toString();
    }

    if (error is FormatException) {
      return error.message;
    }

    return error.toString();
  }
}
