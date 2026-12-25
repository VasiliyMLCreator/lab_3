import 'package:consonance/main.dart';
import 'package:consonance/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('welcome screen opens demo couple', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = await AppStore.load();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ConsonanceApp(store: store));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Ближе друг к другу'), findsOneWidget);
    expect(find.text('Посмотреть демо'), findsOneWidget);
    await tester.tap(find.text('Посмотреть демо'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 700));
    expect(store.hasData, isTrue);
    expect(find.text('Привет, Аня'), findsOneWidget);
    expect(find.text('Сейчас'), findsOneWidget);
  });
}
