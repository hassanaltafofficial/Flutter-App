import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app1/main.dart';
import 'package:app1/storage_service.dart';
import 'package:app1/student_service.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';

final _hassanJson = <String, dynamic>{
  'id': 1,
  'name': 'Hassan',
  'username': 'hassan',
  'email': 'hassan@example.edu',
  'phone': '+92 300 000 0001',
  'address': {'city': 'Karachi'},
  'company': {'name': 'Hassan Learning'},
};

MockClient _successfulStudentClient() {
  return MockClient((_) async => http.Response(jsonEncode([_hassanJson]), 200));
}

Future<void> openRegistrationPage(WidgetTester tester) async {
  await tester.pumpWidget(const HassansLearningApp());
  await tester.tap(find.byKey(const ValueKey('open-registration')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('storage lab demonstrates RAM preferences SQLite and Hive', (
    tester,
  ) async {
    late final Directory hiveDirectory;
    await tester.runAsync(() async {
      hiveDirectory = await Directory.systemTemp.createTemp(
        'hassan-storage-test-',
      );
      Hive.init(hiveDirectory.path);
      await Hive.openBox<dynamic>(HiveNoteStore.boxName);
      await Hive.box<dynamic>(
        HiveNoteStore.boxName,
      ).add({'text': 'Practice Flutter storage', 'savedAt': 'test timestamp'});
    });
    SharedPreferences.setMockInitialValues({});
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    addTearDown(
      () async => tester.runAsync(() async {
        await Hive.close();
        await hiveDirectory.delete(recursive: true);
      }),
    );

    await tester.pumpWidget(const HassansLearningApp());
    await tester.tap(find.text('Storage').last);
    await tester.pumpAndSettle();

    expect(find.text('1. In-memory (RAM)'), findsOneWidget);
    expect(find.text('2. SharedPreferences'), findsOneWidget);
    expect(find.text('3. SQLite (sqflite)'), findsOneWidget);
    expect(
      find.text('This demo requires an Android or iOS device.'),
      findsOneWidget,
    );
    expect(find.text('4. Hive'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('increment-memory')));
    await tester.pump();
    expect(find.text('Counter: 1'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('preference-name-input')),
      'Hassan',
    );
    await tester.tap(find.byKey(const ValueKey('save-preference')));
    await tester.pumpAndSettle();
    expect(find.text('Saved value: Hassan'), findsOneWidget);
    expect(find.text('Practice Flutter storage'), findsOneWidget);
  });

  testWidgets('product grid displays every product from the collection', (
    tester,
  ) async {
    await tester.pumpWidget(const HassansLearningApp());

    expect(find.text('Explore courses'), findsOneWidget);
    expect(
      find.text('Find your next skill from 8 free courses.'),
      findsOneWidget,
    );
    final grid = tester.widget<GridView>(
      find.byKey(const ValueKey('product-grid')),
    );
    final childrenDelegate = grid.childrenDelegate;
    expect(childrenDelegate, isA<SliverChildListDelegate>());
    expect(
      (childrenDelegate as SliverChildListDelegate).children.length,
      products.length,
    );
    expect(find.text('Flutter Foundations'), findsOneWidget);
    expect(find.text('Web Design Basics'), findsOneWidget);
    expect(find.text('Python for Everyone'), findsOneWidget);
  });

  testWidgets(
    'bottom navigation opens student details and passes the student',
    (tester) async {
      await tester.pumpWidget(
        HassansLearningApp(
          studentService: StudentService(client: _successfulStudentClient()),
        ),
      );
      await tester.tap(find.text('Students').last);
      await tester.pumpAndSettle();

      expect(find.text('Hassan'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('student-tile-Hassan')));
      await tester.pumpAndSettle();

      expect(find.text('Student profile'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('hassan@example.edu'), findsOneWidget);
      expect(find.byType(SliverAppBar), findsOneWidget);
      expect(find.byType(BottomAppBar), findsOneWidget);
      expect(find.byKey(const ValueKey('student-contact-fab')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('student-detail-back')));
      await tester.pumpAndSettle();
      expect(find.text('Hassan'), findsOneWidget);
    },
  );

  testWidgets('students show loading state while the request is pending', (
    tester,
  ) async {
    final response = Completer<http.Response>();
    final client = MockClient((_) => response.future);
    await tester.pumpWidget(
      HassansLearningApp(studentService: StudentService(client: client)),
    );
    await tester.tap(find.text('Students').last);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Loading students...'), findsOneWidget);

    response.complete(http.Response(jsonEncode([_hassanJson]), 200));
    await tester.pumpAndSettle();
    expect(find.text('Hassan'), findsOneWidget);
  });

  testWidgets('students display errors and retry the failed request', (
    tester,
  ) async {
    var requestCount = 0;
    final client = MockClient((_) async {
      requestCount++;
      if (requestCount == 1) {
        return http.Response('Service unavailable', 503);
      }
      return http.Response(jsonEncode([_hassanJson]), 200);
    });
    await tester.pumpWidget(
      HassansLearningApp(studentService: StudentService(client: client)),
    );
    await tester.tap(find.text('Students').last);
    await tester.pumpAndSettle();

    expect(find.text('Could not load students'), findsOneWidget);
    expect(find.text('Could not load students (HTTP 503).'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('retry-students')));
    await tester.pumpAndSettle();

    expect(requestCount, 2);
    expect(find.text('Hassan'), findsOneWidget);
  });

  testWidgets('loaded students are reused when switching tabs', (tester) async {
    var requestCount = 0;
    final client = MockClient((_) async {
      requestCount++;
      return http.Response(jsonEncode([_hassanJson]), 200);
    });
    await tester.pumpWidget(
      HassansLearningApp(studentService: StudentService(client: client)),
    );
    await tester.tap(find.text('Students').last);
    await tester.pumpAndSettle();
    expect(requestCount, 1);

    await tester.tap(find.text('Courses').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Students').last);
    await tester.pumpAndSettle();

    expect(requestCount, 1);
    expect(find.text('Hassan'), findsOneWidget);
  });

  testWidgets('student grid adapts between portrait and landscape', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);

    await tester.pumpWidget(
      HassansLearningApp(
        studentService: StudentService(client: _successfulStudentClient()),
      ),
    );
    await tester.tap(find.text('Students').last);
    await tester.pumpAndSettle();

    var grid = tester.widget<GridView>(
      find.byKey(const ValueKey('student-grid')),
    );
    expect(
      (grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount)
          .crossAxisCount,
      1,
    );

    tester.view.physicalSize = const Size(844, 390);
    await tester.pumpAndSettle();

    grid = tester.widget<GridView>(find.byKey(const ValueKey('student-grid')));
    expect(
      (grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount)
          .crossAxisCount,
      2,
    );
  });

  testWidgets('contacts are built from the collection with call actions', (
    tester,
  ) async {
    await tester.pumpWidget(const HassansLearningApp());
    await tester.tap(find.byKey(const ValueKey('open-contacts')));
    await tester.pumpAndSettle();

    expect(find.text('Contacts'), findsNWidgets(2));
    expect(find.text('8 people in your community'), findsOneWidget);
    final list = tester.widget<ListView>(
      find.byKey(const ValueKey('contact-list')),
    );
    final childrenDelegate = list.childrenDelegate;
    expect(childrenDelegate, isA<SliverChildBuilderDelegate>());
    expect(
      (childrenDelegate as SliverChildBuilderDelegate).childCount,
      contacts.length,
    );
    for (final name in [
      'Hassan',
      'Hussain',
      'Ali',
      'Ahmad',
      'Usman',
      'Rubab',
      'Eshal',
      'Ayisha',
    ]) {
      expect(contacts.any((contact) => contact.name == name), isTrue);
    }
    expect(find.text('Hassan'), findsOneWidget);
    expect(find.text('+92 300 000 0001'), findsOneWidget);
    expect(find.text('H'), findsNWidgets(2));

    await tester.tap(find.byKey(const ValueKey('call-Hassan')));
    await tester.pumpAndSettle();
    expect(find.text('Calling Hassan at +92 300 000 0001'), findsOneWidget);
  });

  testWidgets('contacts screen links to learner registration', (tester) async {
    await tester.pumpWidget(const HassansLearningApp());
    await tester.tap(find.byKey(const ValueKey('open-contacts')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-registration')));
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);
    expect(find.byKey(const ValueKey('register-button')), findsOneWidget);
  });

  testWidgets('registration displays validation for required form groups', (
    tester,
  ) async {
    await openRegistrationPage(tester);
    expect(find.text('LEARNING'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('register-button')));
    await tester.tap(find.byKey(const ValueKey('register-button')));
    await tester.pumpAndSettle();

    expect(find.text('This field is required'), findsNWidgets(2));
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Phone number is required'), findsOneWidget);
    expect(find.text('Address is required'), findsOneWidget);
    expect(find.text('Select an institution'), findsOneWidget);
    expect(find.text('Choose one option'), findsNWidgets(3));
    expect(find.text('Password is required'), findsOneWidget);
    expect(find.text('Confirm your password'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('membership-career-community')),
    );
    await tester.tap(find.byKey(const ValueKey('membership-career-community')));
    await tester.ensureVisible(find.byKey(const ValueKey('register-button')));
    await tester.tap(find.byKey(const ValueKey('register-button')));
    await tester.pumpAndSettle();
    expect(find.text('Select none or all 3 memberships'), findsOneWidget);
  });

  testWidgets('valid learner registration accepts all memberships', (
    tester,
  ) async {
    await openRegistrationPage(tester);

    await tester.enterText(find.byKey(const ValueKey('first-name')), 'Taylor');
    await tester.enterText(find.byKey(const ValueKey('last-name')), 'Example');
    await tester.enterText(
      find.byKey(const ValueKey('email')),
      'taylor@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('phone')),
      '+1 (415) 555-0134',
    );
    await tester.enterText(
      find.byKey(const ValueKey('address')),
      '123 Market Street',
    );

    await tester.ensureVisible(find.byKey(const ValueKey('institution')));
    await tester.tap(find.byKey(const ValueKey('institution')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Northstar University').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('gender-woman')));
    await tester.tap(find.byKey(const ValueKey('gender-woman')));
    await tester.ensureVisible(find.byKey(const ValueKey('degree-bachelor-s')));
    await tester.tap(find.byKey(const ValueKey('degree-bachelor-s')));
    await tester.ensureVisible(
      find.byKey(const ValueKey('profession-student')),
    );
    await tester.tap(find.byKey(const ValueKey('profession-student')));
    await tester.pumpAndSettle();

    for (final membership in [
      'membership-learning-updates',
      'membership-career-community',
      'membership-mentor-circle',
    ]) {
      await tester.ensureVisible(find.byKey(ValueKey(membership)));
      await tester.tap(find.byKey(ValueKey(membership)));
      await tester.pump();
    }
    for (final membership in [
      'membership-learning-updates',
      'membership-career-community',
      'membership-mentor-circle',
    ]) {
      expect(
        tester.widget<Checkbox>(find.byKey(ValueKey(membership))).value,
        isTrue,
        reason: membership,
      );
    }

    await tester.enterText(
      find.byKey(const ValueKey('password')),
      'learning123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('confirm-password')),
      'learning123',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('register-button')));
    await tester.tap(find.byKey(const ValueKey('register-button')));
    await tester.pumpAndSettle();

    expect(find.text('Select an institution'), findsNothing);
    expect(find.text('Choose one option'), findsNothing);
    expect(find.text('Select none or all 3 memberships'), findsNothing);
    expect(find.text('Use between 7 and 15 digits'), findsNothing);
    expect(find.text('Enter a valid phone number'), findsNothing);
    expect(find.text('Enter a valid email address'), findsNothing);
    expect(find.text('Confirm your password'), findsNothing);
    expect(find.text('You’re on your way'), findsOneWidget);
    expect(find.textContaining('Taylor Example'), findsOneWidget);
    expect(
      find.textContaining('ready for Northstar University.'),
      findsOneWidget,
    );
    expect(
      find.textContaining('does not send them to a server'),
      findsOneWidget,
    );
  });

  testWidgets('phone email and password confirmation errors are specific', (
    tester,
  ) async {
    await openRegistrationPage(tester);

    await tester.enterText(find.byKey(const ValueKey('email')), 'not-an-email');
    await tester.enterText(find.byKey(const ValueKey('phone')), '123abc');
    await tester.enterText(find.byKey(const ValueKey('password')), 'short');
    await tester.enterText(
      find.byKey(const ValueKey('confirm-password')),
      'different',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('register-button')));
    await tester.tap(find.byKey(const ValueKey('register-button')));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Enter a valid phone number'), findsOneWidget);
    expect(find.text('Use at least 8 characters'), findsOneWidget);
    expect(find.text('Passwords do not match'), findsOneWidget);
  });
}
