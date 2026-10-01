import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/connections/presentation/bloc/connections_bloc.dart';
import 'package:imrabo/features/connections/presentation/views/connections_view.dart';

class ConnectionsScreen extends StatefulWidget {
  const ConnectionsScreen({super.key});

  @override
  State<ConnectionsScreen> createState() => _ConnectionsScreenState();
}

class _ConnectionsScreenState extends State<ConnectionsScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: locator<ConnectionsBloc>(),
      child: const ConnectionsView(),
    );
  }
}
