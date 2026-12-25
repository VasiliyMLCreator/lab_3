import 'package:consonance/main.dart';
import 'package:consonance/models.dart';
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
    expect(find.text('Созвучие'), findsOneWidget);
    expect(find.text('Ближе друг к другу'), findsOneWidget);
    expect(find.text('Посмотреть демо'), findsOneWidget);
    await tester.tap(find.text('Посмотреть демо'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(store.hasData, isTrue);
    expect(find.text('Привет, Аня'), findsOneWidget);
    expect(find.text('Сейчас'), findsOneWidget);
  });

  test('personal account creation and device sync roundtrip', () async {
    SharedPreferences.setMockInitialValues({});
    final storeA = await AppStore.load();
    await storeA.createAccount('Аня', partnerName: 'Максим');
    expect(storeA.active, Partner.a);
    expect(storeA.d.coupleCode, isNotEmpty);

    SharedPreferences.setMockInitialValues({});
    final storeB = await AppStore.load();
    await storeB.joinCouple('Максим', storeA.d.coupleCode);
    expect(storeB.active, Partner.b);
    await storeB.completeInterview(
      Partner.b,
      values: const ['Честность'],
      feelings: const ['Тепло'],
      needs: const ['Ясность'],
    );
    final code = storeB.exportSyncCode();
    expect(storeA.importSyncCode(code), isTrue);
    expect(storeA.partner.ready, isTrue);
    expect(storeA.d.partnerJoined, isTrue);
  });
}
