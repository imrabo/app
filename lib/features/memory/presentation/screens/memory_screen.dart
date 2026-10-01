import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/memory/presentation/bloc/memory_bloc.dart';
import 'package:imrabo/features/memory/presentation/views/memory_view.dart';

class MemoryScreen extends StatefulWidget {
  const MemoryScreen({super.key});

  @override
  State<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends State<MemoryScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: locator<MemoryBloc>(),
      child: const MemoryView(),
    );
  }
}
