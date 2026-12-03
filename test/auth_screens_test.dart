import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:menupedia/screens/login_screen.dart';
import 'package:menupedia/screens/register_screen.dart';
import 'package:menupedia/screens/welcome_screen.dart';

void main() {
  testWidgets('WelcomeScreen menampilkan tombol Create Account dan Log In',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: WelcomeScreen()),
    );

    expect(find.text('MenuPedia'), findsOneWidget);
    expect(find.text('Soto Medan Kesawan • Nusantara'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('Bihun Bebek Asie • Nusantara'), findsOneWidget);

    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Continue with Google'), findsNothing);
    expect(find.text('Continue with Facebook'), findsNothing);
  });

  testWidgets('LoginScreen dan RegisterScreen tampil tanpa opsi Google/Facebook',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: LoginScreen()),
    );

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Lupa Password?'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Continue with Google'), findsNothing);
    expect(find.text('Continue with Facebook'), findsNothing);

    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(find.text('Hello,\nWelcome!'), findsOneWidget);
    expect(find.text('Nama Lengkap'), findsOneWidget);
    expect(find.text('Nomor HP (Opsional)'), findsOneWidget);
  });
}
