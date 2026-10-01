import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:imrabo/features/settings/presentation/views/ai_provider_view.dart';

class AiProviderScreen extends StatefulWidget {
  const AiProviderScreen({super.key});

  @override
  State<AiProviderScreen> createState() => _AiProviderScreenState();
}

class _AiProviderScreenState extends State<AiProviderScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: locator<SettingsBloc>(),
      child: const AiProviderView(),
    );
  }
}
