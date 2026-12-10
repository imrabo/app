import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:imrabo/core/theme/app_components.dart';
import 'package:imrabo/core/theme/app_icons.dart';
import 'package:imrabo/core/theme/app_theme.dart';

void main() {
  group('Shared app components', () {
    for (final brightness in Brightness.values) {
      testWidgets('renders core primitives in $brightness mode', (tester) async {
        final theme = brightness == Brightness.light
            ? AppTheme.light
            : AppTheme.dark;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: brightness == Brightness.light
                ? ThemeMode.light
                : ThemeMode.dark,
            home: Scaffold(
              body: ListView(
                children: [
                  AppButton(
                    label: 'Continue',
                    icon: Icons.arrow_forward,
                    onPressed: () {},
                  ),
                  AppIconButton(
                    icon: Icons.close,
                    tooltip: 'Close',
                    onPressed: () {},
                  ),
                  const AppTextField(label: 'Name', hint: 'Enter a name'),
                  const AppSearchField(),
                  const AppSurface(child: Text('Surface')),
                  const AppCard(child: Text('Card')),
                  const AppSection(title: 'Section', child: Text('Content')),
                  const AppBadge(label: 'Active'),
                  const AppAvatar(initials: 'IR', label: 'ImRabo'),
                  const AppStatusIndicator(label: 'Connected'),
                  const AppEmptyState(
                    title: 'Nothing here',
                    description: 'Items will appear here.',
                  ),
                  const AppErrorState(
                    title: 'Unable to load',
                    description: 'Try again later.',
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Continue'), findsOneWidget);
        expect(find.text('Surface'), findsOneWidget);
        expect(find.text('Card'), findsOneWidget);
        expect(find.text('Connected'), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(theme.brightness, brightness);
      });
    }

    testWidgets('icon buttons expose a tooltip and padded hit target', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AppIconButton(
              icon: Icons.close,
              tooltip: 'Dismiss',
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.byTooltip('Dismiss'), findsOneWidget);
      expect(tester.getSize(find.byType(IconButton)).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(find.byType(IconButton)).width, greaterThanOrEqualTo(48));
    });


    testWidgets('search field delegates clear action and exposes search semantics', (
      tester,
    ) async {
      var cleared = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AppSearchField(
              hint: 'Search assistants',
              onClear: () => cleared = true,
            ),
          ),
        ),
      );

      expect(find.byIcon(AppIcons.search), findsOneWidget);
      expect(find.byTooltip('Clear search'), findsOneWidget);
      await tester.tap(find.byTooltip('Clear search'));
      expect(cleared, isTrue);
    });

    testWidgets('loading button prevents duplicate submission', (tester) async {
      var submitted = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AppButton(
              label: 'Saving',
              isLoading: true,
              onPressed: () => submitted = true,
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.text('Saving'));
      expect(submitted, isFalse);
    });

    test('central icon tokens expose Lucide IconData', () {
      expect(AppIcons.menu, isA<IconData>());
      expect(AppIcons.search, isA<IconData>());
      expect(AppIcons.send, isA<IconData>());
      expect(AppIcons.attach, isA<IconData>());
      expect(AppIcons.microphone, isA<IconData>());
    });

    testWidgets('confirmation dialog returns the selected result', (
      tester,
    ) async {
      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await AppConfirmationDialog.show(
                    context,
                    title: 'Delete item?',
                    message: 'This cannot be undone.',
                    confirmLabel: 'Delete',
                    destructive: true,
                  );
                },
                child: const Text('Open dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(result, isTrue);
    });
  });
}
