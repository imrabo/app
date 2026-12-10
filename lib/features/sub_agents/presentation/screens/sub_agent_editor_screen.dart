import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/sub_agent_definition.dart';
import '../bloc/sub_agents_bloc.dart';
import '../widgets/sub_agent_editor_sheet.dart';

class SubAgentEditorScreen extends StatelessWidget {
  final SubAgentsBloc bloc;
  final SubAgentDefinition? existing;
  const SubAgentEditorScreen({super.key, required this.bloc, this.existing});
  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: bloc,
    child: Scaffold(
      appBar: AppBar(
        title: Text(existing == null ? 'Create sub-agent' : 'Edit sub-agent'),
      ),
      body: SafeArea(child: SubAgentEditorSheet(existing: existing)),
    ),
  );
}
