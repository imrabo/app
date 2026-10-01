import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/connections/domain/entities/connection.dart';
import 'package:imrabo/features/connections/presentation/bloc/connections_bloc.dart';
import 'package:imrabo/features/connections/presentation/views/connection_detail_view.dart';

class ConnectionDetailScreen extends StatefulWidget {
  final Connection connection;
  const ConnectionDetailScreen({super.key, required this.connection});

  @override
  State<ConnectionDetailScreen> createState() => _ConnectionDetailScreenState();
}

class _ConnectionDetailScreenState extends State<ConnectionDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: locator<ConnectionsBloc>(),
      child: ConnectionDetailView(connection: widget.connection),
    );
  }
}
