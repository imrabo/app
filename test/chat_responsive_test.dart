import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:imrabo/core/theme/app_theme.dart';
import 'package:imrabo/features/chat/data/enums/chat_message_type_enum.dart';
import 'package:imrabo/features/chat/domain/entities/chat_message.dart';
import 'package:imrabo/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:imrabo/features/chat/presentation/bloc/chat_state.dart';
import 'package:imrabo/features/chat/presentation/widgets/message_view.dart';
import 'package:mocktail/mocktail.dart';

class _MockChatBloc extends Mock implements ChatBloc {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ChatMessage _message(int index) {
    final now = DateTime.utc(2026, 1, 1).add(Duration(minutes: index));
    return ChatMessage(
      id: 'message-$index',
      conversationId: 'conversation-1',
      content: 'Message $index — responsive chat layout validation.',
      type: ChatMessageType.user,
      createdAt: now,
      updatedAt: now,
    );
  }

  Widget _app({
    required ChatBloc bloc,
    required Brightness brightness,
    double textScale = 1,
  }) {
    final theme = brightness == Brightness.light
        ? AppTheme.light
        : AppTheme.dark;
    return MaterialApp(
      theme: theme,
      darkTheme: theme,
      themeMode: ThemeMode.system,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      ),
      home: BlocProvider<ChatBloc>.value(
        value: bloc,
        child: Scaffold(
          body: const SafeArea(child: MessageView()),
          bottomNavigationBar: const SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.all(12),
              child: TextField(
                key: ValueKey('keyboard-probe'),
                decoration: InputDecoration(hintText: 'Message'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void configureView(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  _MockChatBloc configuredBloc(List<ChatMessage> messages) {
    final bloc = _MockChatBloc();
    when(() => bloc.state).thenReturn(
      ChatLoaded(
        data: ChatData(
          conversationId: 'conversation-1',
          messages: messages,
        ),
      ),
    );
    when(() => bloc.stream).thenAnswer((_) => const Stream<ChatState>.empty());
    return bloc;
  }

  group('MessageView responsive behavior', () {
    const viewports = <Size>[
      Size(360, 800),
      Size(390, 844),
      Size(430, 932),
      Size(768, 1024),
    ];

    for (final viewport in viewports) {
      testWidgets(
        'renders and remains scrollable at ${viewport.width.toInt()}x${viewport.height.toInt()}',
        (tester) async {
          configureView(tester, viewport);
          final bloc = configuredBloc(
            List.generate(24, _message),
          );

          await tester.pumpWidget(
            _app(
              bloc: bloc,
              brightness: Brightness.light,
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(ListView), findsOneWidget);
          expect(find.textContaining('Message 0'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('supports enlarged text without layout overflow', (tester) async {
      configureView(tester, const Size(360, 800));
      final bloc = configuredBloc(List.generate(12, _message));

      await tester.pumpWidget(
        _app(
          bloc: bloc,
          brightness: Brightness.dark,
          textScale: 2,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ListView), findsOneWidget);
      expect(find.byKey(const ValueKey('keyboard-probe')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps chat usable when the keyboard reduces viewport height', (
      tester,
    ) async {
      configureView(tester, const Size(390, 844));
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(() => tester.view.resetViewInsets());

      final bloc = configuredBloc(List.generate(20, _message));
      await tester.pumpWidget(
        _app(
          bloc: bloc,
          brightness: Brightness.light,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ListView), findsOneWidget);
      expect(find.byKey(const ValueKey('keyboard-probe')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders and scrolls a long conversation to its final item', (
      tester,
    ) async {
      configureView(tester, const Size(390, 844));
      final bloc = configuredBloc(List.generate(120, _message));

      await tester.pumpWidget(
        _app(
          bloc: bloc,
          brightness: Brightness.dark,
        ),
      );
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, -30000));
      await tester.pumpAndSettle();

      expect(find.textContaining('Message 119'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
