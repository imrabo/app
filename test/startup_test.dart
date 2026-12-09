import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:imrabo/features/conversation/data/datasources/conversation_local_data_source.dart';
import 'package:imrabo/features/conversation/domain/repositories/conversation_repository.dart';
import 'package:imrabo/features/conversation/domain/usecases/conversation_use_cases.dart';
import 'package:imrabo/features/conversation/presentation/bloc/conversation_bloc.dart';
import 'package:imrabo/features/memory/presentation/bloc/memory_bloc.dart';
import 'package:imrabo/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:imrabo/features/tools/config/tool_registry.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _pathProviderChannel =
    'plugins.flutter.io/path_provider';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await GetIt.instance.reset();

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel(_pathProviderChannel),
      (methodCall) async {
        switch (methodCall.method) {
          case 'getApplicationSupportDirectory':
          case 'getApplicationDocumentsDirectory':
          case 'getTemporaryDirectory':
            return '/tmp/imrabo-test';
          default:
            return null;
        }
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel(_pathProviderChannel),
      null,
    );
  });

  test('dependency injection setup registers app blocs', () async {
    await setupLocator();

    expect(locator.isRegistered<ChatBloc>(), isTrue);
    expect(locator.isRegistered<ConversationBloc>(), isTrue);
    expect(locator.isRegistered<ConversationLocalDataSource>(), isTrue);
    expect(locator.isRegistered<ConversationRepository>(), isTrue);
    expect(locator.isRegistered<ConversationUseCases>(), isTrue);
    expect(locator.isRegistered<MemoryBloc>(), isTrue);
    expect(locator.isRegistered<SettingsBloc>(), isTrue);
    expect(locator<ToolRegistry>().length, 51);
  });
}
