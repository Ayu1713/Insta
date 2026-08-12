import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reel_insights/data/models/insight_data.dart';
import 'package:reel_insights/data/repositories/insight_repository.dart';
import 'package:reel_insights/features/admin/admin_panel_screen.dart';
import 'package:reel_insights/state/insight_controller.dart';

class _FakeRepo extends InsightRepository {
  InsightData? saved;

  @override
  Future<InsightData> load() async => InsightData.seed();

  @override
  Future<void> save(InsightData data) async {
    saved = data;
  }

  @override
  Future<void> resetToSeed() async {
    saved = InsightData.seed();
  }

  @override
  Future<String> persistMedia(String sourcePath, String preferredName) async {
    return '/tmp/$preferredName.jpg';
  }
}

void main() {
  testWidgets('Admin Save persists edited username and likes', (tester) async {
    final repo = _FakeRepo();
    final controller = InsightController(repo);
    await controller.init();

    await tester.pumpWidget(
      ChangeNotifierProvider<InsightController>.value(
        value: controller,
        child: const MaterialApp(home: AdminPanelScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Admin Panel'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Change profile pic'), findsOneWidget);

    expect(find.text('mememaschine3'), findsWidgets);
    await tester.enterText(
      find.widgetWithText(TextField, 'mememaschine3').first,
      'campus_demo',
    );

    expect(find.text('32'), findsWidgets);
    await tester.enterText(find.widgetWithText(TextField, '32').first, '99');

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repo.saved, isNotNull);
    expect(repo.saved!.username, 'campus_demo');
    expect(repo.saved!.likes, 99);
    expect(controller.data.username, 'campus_demo');
    expect(controller.data.likes, 99);
  });
}
