import 'package:emugider/app/app_state.dart';
import 'package:emugider/core/services/review_prompter.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

class FakeReviews implements ReviewPrompter {
  int requests = 0;
  int listings = 0;

  @override
  Future<void> requestReview() async => requests++;

  @override
  Future<void> openStoreListing() async => listings++;
}

void main() {
  late FakeClock clock;
  late FakeReviews reviews;
  late AppState state;

  setUp(() async {
    clock = FakeClock(DateTime(2026, 12, 4, 10));
    reviews = FakeReviews();
    state = AppState(
      database: await openTestDatabase(),
      clock: clock.call,
      reviews: reviews,
    );
    await state.load();
  });

  test('9 harcamada istenmez, 10.da bir kez istenir', () async {
    for (var i = 0; i < 9; i++) {
      await state.addFromText('kahve 85');
    }
    expect(reviews.requests, 0);
    await state.add(name: 'Taksi', amountKurus: 25000);
    expect(reviews.requests, 1);
    for (var i = 0; i < 10; i++) {
      await state.addFromText('simit 30');
    }
    expect(reviews.requests, 1);
  });

  test('silip yeniden eklemek ve yeniden açmak tekrar istemez', () async {
    for (var i = 0; i < 10; i++) {
      await state.addFromText('kahve 85');
    }
    expect(reviews.requests, 1);
    final last = state.todayExpenses.first;
    await state.delete(last);
    await state.addFromText('kahve 85');

    final reopened = AppState(
      database: state.database,
      clock: clock.call,
      reviews: reviews,
    );
    await reopened.load();
    await reopened.addFromText('çay 20');
    expect(reviews.requests, 1);
  });

  test('tutarsız satır sayılmaz', () async {
    for (var i = 0; i < 10; i++) {
      await state.addFromText('sadece yazı');
    }
    expect(reviews.requests, 0);
  });
}
