enum AgentStateStatus {
  idle,
  running,
  completed,
  failed,
}

class AgentState {
  final AgentStateStatus status;
  final String? error;

  const AgentState({
    this.status = AgentStateStatus.idle,
    this.error,
  });

  const AgentState.running()
      : this(
          status: AgentStateStatus.running,
        );

  const AgentState.completed()
      : this(
          status: AgentStateStatus.completed,
        );

  AgentState failed(String error) {
    return AgentState(
      status: AgentStateStatus.failed,
      error: error,
    );
  }
}