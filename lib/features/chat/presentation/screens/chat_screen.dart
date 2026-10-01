import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:imrabo/features/chat/presentation/views/chat_view.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: locator<ChatBloc>(),
      child: const ChatView(),
    );
  }
}
