import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/sub_agent_definition.dart';
import '../../domain/usecases/sub_agent_use_cases.dart';

sealed class SubAgentsEvent {
  const SubAgentsEvent();
}

class LoadSubAgents extends SubAgentsEvent {
  const LoadSubAgents();
}

class SaveSubAgent extends SubAgentsEvent {
  final SubAgentDefinition agent;
  const SaveSubAgent(this.agent);
}

class DeleteSubAgent extends SubAgentsEvent {
  final String id;
  const DeleteSubAgent(this.id);
}

class ToggleSubAgent extends SubAgentsEvent {
  final String id;
  final bool enabled;
  const ToggleSubAgent(this.id, this.enabled);
}

class ImportSubAgent extends SubAgentsEvent {
  final String json;
  const ImportSubAgent(this.json);
}

class SubAgentsState {
  final bool loading;
  final List<SubAgentDefinition> agents;
  final String? error;
  const SubAgentsState({
    this.loading = false,
    this.agents = const [],
    this.error,
  });
}

class SubAgentsBloc extends Bloc<SubAgentsEvent, SubAgentsState> {
  final SubAgentUseCases useCases;
  SubAgentsBloc({required this.useCases}) : super(const SubAgentsState()) {
    on<LoadSubAgents>((e, emit) async {
      emit(SubAgentsState(loading: true, agents: state.agents));
      try {
        emit(SubAgentsState(agents: await useCases.list()));
      } catch (x) {
        emit(SubAgentsState(agents: state.agents, error: x.toString()));
      }
    });
    on<SaveSubAgent>((e, emit) async {
      try {
        await useCases.save(e.agent);
        add(const LoadSubAgents());
      } catch (x) {
        emit(SubAgentsState(agents: state.agents, error: x.toString()));
      }
    });
    on<DeleteSubAgent>((e, emit) async {
      try {
        await useCases.delete(e.id);
        add(const LoadSubAgents());
      } catch (x) {
        emit(SubAgentsState(agents: state.agents, error: x.toString()));
      }
    });
    on<ToggleSubAgent>((e, emit) async {
      try {
        await useCases.setEnabled(e.id, e.enabled);
        add(const LoadSubAgents());
      } catch (x) {
        emit(SubAgentsState(agents: state.agents, error: x.toString()));
      }
    });
    on<ImportSubAgent>((e, emit) async {
      try {
        await useCases.importJson(e.json);
        add(const LoadSubAgents());
      } catch (x) {
        emit(SubAgentsState(agents: state.agents, error: x.toString()));
      }
    });
  }
}
