import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:myapp/main.dart';
import 'package:flutterfire_ui/auth.dart';

// Mock for Firebase Initialization
// This is necessary to avoid errors in the test environment.
void setupFirebaseCoreMocks() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The following mock handler is needed to simulate the native platform calls for Firebase initialization.
  MethodChannelFirebase.channel.setMockMethodCallHandler((call) async {
    if (call.method == 'Firebase#initializeApp') {
      return {
        'name': call.arguments['appName'],
        'options': call.arguments['options'],
        'pluginConstants': {},
      };
    }
    if (call.method == 'Firebase#initializeCore') {
      return [
        {
          'name': '[DEFAULT]',
          'options': {
            'apiKey': 'MOCK_API_KEY',
            'appId': 'MOCK_APP_ID',
            'messagingSenderId': 'MOCK_SENDER_ID',
            'projectId': 'MOCK_PROJECT_ID',
            'storageBucket': 'MOCK_STORAGE_BUCKET',
          },
          'pluginConstants': {},
        }
      ];
    }
    return null;
  });
}

void main() {
  // Setup the mock for Firebase Core.
  setupFirebaseCoreMocks();

  // Initialize Firebase before any tests run.
  setUpAll(() async {
    await Firebase.initializeApp();
  });

  testWidgets('App shows sign-in screen when not authenticated', (WidgetTester tester) async {
    // Build the app.
    await tester.pumpWidget(const MyApp());

    // The first frame will be a loading state, let's pump again to settle.
    await tester.pump();

    // After the stream provides an initial value (null user), the SignInScreen should be visible.
    expect(find.byType(SignInScreen), findsOneWidget);

    // Specifically, we can check for the email form which is part of the default SignInScreen configuration.
    expect(find.byType(EmailSignInForm), findsOneWidget);

    // Also verify that the old counter widget is not present.
    expect(find.text('0'), findsNothing);
    expect(find.byIcon(Icons.add), findsNothing);
  });
}
