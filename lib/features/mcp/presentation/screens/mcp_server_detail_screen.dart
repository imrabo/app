import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/mcp/presentation/bloc/mcp_bloc.dart';
import 'package:imrabo/features/mcp/presentation/views/mcp_server_detail_view.dart';

class McpServerDetailScreen extends StatelessWidget {
  final String serverId;

  const McpServerDetailScreen({super.key, required this.serverId});
  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: locator<McpBloc>(),
      child: McpDetailView(serverId: serverId),
    );
  }
}
