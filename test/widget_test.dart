import 'package:app1/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('registration displays validation for required form groups', (
    tester,
  ) async {
    await tester.pumpWidget(const HassansLearningApp());
    expect(find.text("Hassan's"), findsOneWidget);
    expect(find.text('LEARNING'), findsOneWidget);
    expect(find.text('OpenPath'), findsNothing);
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
    await tester.pumpWidget(const HassansLearningApp());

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
    await tester.pumpWidget(const HassansLearningApp());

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
