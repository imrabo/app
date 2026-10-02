import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:imrabo/features/chat/presentation/views/chat_view.dart';
import 'package:imrabo/features/conversation/presentation/bloc/conversation_bloc.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => locator<ChatBloc>()),
      BlocProvider(create: (_) => locator<ConversationBloc>()),
    ],
    child: const ChatView(),
  );
}
