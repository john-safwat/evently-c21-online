import 'dart:async';

import 'package:evently_c21_online/core/l10n/app_localizations.dart';
import 'package:evently_c21_online/core/provider/app_config_provider.dart';
import 'package:evently_c21_online/core/theme/app_colors.dart';
import 'package:evently_c21_online/core/theme/app_theme.dart';
import 'package:evently_c21_online/data/firebase/events_firestore_service.dart';
import 'package:evently_c21_online/data/models/event.dart';
import 'package:evently_c21_online/ui/event_management/event_management_screen.dart';
import 'package:evently_c21_online/ui/widgets/categories_tab_bar.dart';
import 'package:evently_c21_online/ui/widgets/event_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Event example({String? owner = 'host', int days = 7}) => Event(
  id: 'event-1',
  uid: 'legacy-id',
  creatorId: owner,
  title: 'Book exchange',
  description: 'Bring a book to trade.',
  date: DateTime.now().add(Duration(days: days)),
  timeOfDay: const TimeOfDay(hour: 14, minute: 30),
  category: 'book_club',
  likes: ['reader'],
);

Widget app(Widget body, {String locale = 'en'}) {
  return ChangeNotifierProvider(
    create: (_) => AppConfigProvider()..changeLanguage(locale),
    child: MaterialApp(
      theme: AppTheme(DarkColors()).theme,
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: body),
    ),
  );
}

Future<void> openForm(
  WidgetTester tester, {
  Event? event,
  required Future<void> Function(Event) save,
  String locale = 'en',
}) async {
  await tester.pumpWidget(
    app(
      Builder(
        builder: (context) {
          return TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    EventManagementScreen(event: event, onSave: save),
              ),
            ),
            child: const Text('Open'),
          );
        },
      ),
      locale: locale,
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

Future<void> submit(WidgetTester tester) async {
  final saveButton = find.byKey(const Key('saveEvent'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(saveButton);
  await tester.pumpAndSettle();
  await tester.tap(saveButton);
  await tester.pump();
}

void main() {
  test('creator takes precedence over the legacy uid', () {
    expect(example().canEdit('host'), isTrue);
    expect(example().canEdit('legacy-id'), isFalse);
    expect(example(owner: null).canEdit('legacy-id'), isTrue);
    expect(example().canEdit(null), isFalse);
    expect(example().canEdit('reader'), isFalse);
  });

  test('only form fields can be sent to the Firestore update', () {
    final event = example();
    expect(
      event.editableFields.keys,
      unorderedEquals(['title', 'description', 'category', 'dateTime']),
    );
    expect(event.startsAt!.hour, 14);
    expect(event.startsAt!.minute, 30);
    expect(event.toFirestore()['creatorId'], 'host');
    expect(event.toFirestore()['likes'], ['reader']);
  });

  testWidgets('the edit button opens the original only for its owner', (
    tester,
  ) async {
    final event = example();
    await tester.pumpWidget(app(EventCard(event: event, currentUid: 'reader')));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    await tester.pumpWidget(app(EventCard(event: event, currentUid: 'host')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit event'));
    await tester.pumpAndSettle();
    expect(find.text('Edit event'), findsOneWidget);
    expect(find.text('Book exchange'), findsOneWidget);
    expect(find.text('Bring a book to trade.'), findsOneWidget);
    expect(
      tester
          .widget<CategoriesTabBar>(find.byType(CategoriesTabBar))
          .selectedCategory
          .id,
      'book_club',
    );
  });

  testWidgets('edits keep identity, likes and schedule and submit once', (
    tester,
  ) async {
    final original = example();
    final pending = Completer<void>();
    final writes = <Event>[];
    await openForm(
      tester,
      event: original,
      save: (event) {
        writes.add(event);
        return pending.future;
      },
    );
    await tester.tap(find.text('Sport'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('eventTitle')), '  Cycling  ');
    await tester.enterText(
      find.byKey(const Key('eventDescription')),
      ' City bike ride. ',
    );
    await submit(tester);
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('saveEvent'))).onPressed,
      isNull,
    );
    final update = writes.single;
    expect(update.id, original.id);
    expect(update.creatorId, original.creatorId);
    expect(update.uid, original.uid);
    expect(update.likes, original.likes);
    expect(update.startsAt, original.startsAt);
    expect(update.title, 'Cycling');
    expect(update.description, 'City bike ride.');
    expect(update.category, 'sport');
    expect(original.title, 'Book exchange');
    pending.complete();
    await tester.pumpAndSettle();
    expect(find.byType(EventManagementScreen), findsNothing);
    expect(find.text('Changes saved'), findsOneWidget);
  });

  testWidgets('an empty create form requires all fields', (tester) async {
    final writes = <Event>[];
    await openForm(tester, save: (event) async => writes.add(event));
    await submit(tester);
    await tester.pumpAndSettle();
    expect(find.text('Please enter an event title'), findsOneWidget);
    expect(find.text('Please enter an event description'), findsOneWidget);
    expect(find.text('Please choose an event date'), findsOneWidget);
    expect(find.text('Please choose an event time'), findsOneWidget);
    expect(writes, isEmpty);
  });

  testWidgets('past dates stay editable but cannot be submitted', (
    tester,
  ) async {
    final writes = <Event>[];
    await openForm(
      tester,
      event: example(days: -1),
      save: (e) async => writes.add(e),
    );
    await submit(tester);
    await tester.pumpAndSettle();
    expect(find.text('Choose a date and time in the future.'), findsOneWidget);
    expect(writes, isEmpty);
    final dateButton = find.byType(TextButton).first;
    await tester.ensureVisible(dateButton);
    await tester.tap(dateButton);
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('conflicts leave the draft intact on a small RTL screen', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await openForm(
      tester,
      event: example(),
      locale: 'ar',
      save: (_) async => throw EventSaveError.changed,
    );
    await tester.enterText(find.byKey(const Key('eventTitle')), 'نادي القراءة');
    await submit(tester);
    await tester.pumpAndSettle();
    expect(find.text('نادي القراءة'), findsOneWidget);
    expect(find.textContaining('تغيّرت بيانات الحدث'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('saveEvent'))).onPressed,
      isNotNull,
    );
    expect(tester.takeException(), isNull);
  });
}
