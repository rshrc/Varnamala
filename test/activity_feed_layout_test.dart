import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:words625/application/activity_provider.dart';
import 'package:words625/views/profile/activity_feed_page.dart';
import 'package:words625/views/theme.dart';

class _Feed extends ChangeNotifier implements ActivityProvider {
  _Feed(this.items);
  final List<ActivityItem> items;
  @override
  Stream<List<ActivityItem>> watchFeed({int limit = 60}) => Stream.value(items);
  @override
  String get currentUserId => 'self';
  @override
  bool hasHiFived(ActivityItem item) => item.givers.contains(currentUserId);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const item = ActivityItem(
    id: '1',
    userId: 'other',
    handle: 'A very long learner name',
    avatarSeed: 'abc',
    title: 'completed a week of lessons',
    hiFives: 2,
    givers: ['a', 'b'],
    createdAt: null,
  );
  for (final id in ['lagoon', 'orbit']) {
    testWidgets('$id friend updates fit on a narrow phone', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final items in [
        <ActivityItem>[],
        [item],
      ]) {
        await tester.pumpWidget(
          ChangeNotifierProvider<ActivityProvider>(
            key: ValueKey(items.length),
            create: (_) => _Feed(items),
            child: MaterialApp(
              theme: buildAppTheme(
                paletteById(id),
                id == 'orbit' ? Brightness.dark : Brightness.light,
              ),
              home: const ActivityFeedPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Friend updates'), findsOneWidget);
        expect(find.text(item.title), findsNWidgets(items.length));
        expect(tester.takeException(), isNull);
      }
    });
  }
}
