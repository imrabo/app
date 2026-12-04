import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/mcp/presentation/bloc/mcp_bloc.dart';
import 'package:imrabo/features/mcp/presentation/views/mcp_servers_view.dart';

class McpServersScreen extends StatelessWidget {
  const McpServersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: locator<McpBloc>(),
      child: const McpServersView(),
    );
  }
}
