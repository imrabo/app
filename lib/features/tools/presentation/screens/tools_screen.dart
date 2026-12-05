import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/tools/presentation/bloc/tools_bloc.dart';
import 'package:imrabo/features/tools/presentation/bloc/tools_event.dart';
import 'package:imrabo/features/tools/presentation/views/tools_view.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: GetIt.instance<ToolsBloc>()..add(const ToolsStarted()),
      child: const ToolsView(),
    );
  }
}
