import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:imrabo/features/auth/domain/entities/auth_user.dart';
import 'package:imrabo/features/auth/domain/usecases/auth_usecases.dart';
import 'package:imrabo/features/auth/presentation/auth_screen.dart';
import 'package:imrabo/features/auth/presentation/bloc/auth_bloc.dart';

class MockAuthUseCases extends Mock implements AuthUseCases {}

Widget buildSubject(MockAuthUseCases useCases) => MaterialApp(
  routes: {
    '/permissions': (_) => const Scaffold(body: Text('Permissions destination')),
  },
  home: BlocProvider(
    create: (_) => AuthBloc(useCases: useCases),
    child: const AuthScreen(),
  ),
);

void main() {
  testWidgets('empty sign-in form shows validation and does not call login', (tester) async {
    final useCases = MockAuthUseCases();
    await tester.pumpWidget(buildSubject(useCases));
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    verifyNever(() => useCases.login(email: any(named: 'email'), password: any(named: 'password')));
  });

  testWidgets('successful sign-in navigates to permissions', (tester) async {
    final useCases = MockAuthUseCases();
    when(() => useCases.login(email: 'person@example.com', password: 'password123'))
        .thenAnswer((_) async => const AuthUser(id: 1, name: 'Person', email: 'person@example.com'));
    await tester.pumpWidget(buildSubject(useCases));
    await tester.enterText(find.byType(TextFormField).at(0), 'person@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Permissions destination'), findsOneWidget);
    verify(() => useCases.login(email: 'person@example.com', password: 'password123')).called(1);
  });

  testWidgets('registration success advances to email verification', (tester) async {
    final useCases = MockAuthUseCases();
    when(() => useCases.register(name: 'Person', email: 'person@example.com', password: 'password123', phoneNumber: ''))
        .thenAnswer((_) async {});
    await tester.pumpWidget(buildSubject(useCases));
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Person');
    await tester.enterText(find.byType(TextFormField).at(2), 'person@example.com');
    await tester.enterText(find.byType(TextFormField).at(3), 'password123');
    await tester.tap(find.text('Create account'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Verify your email'), findsOneWidget);
    expect(find.text('A verification code was sent to your email.'), findsOneWidget);
  });
}
