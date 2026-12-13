import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:haze_bot_app/models/day_plan.dart';
import 'package:haze_bot_app/services/family_access.dart';
import 'package:haze_bot_app/services/haze_plus_store.dart';

class _Shop implements FamilyShop {
  Object? error;
  FamilyGrant? grant;
  int calls = 0;
  Completer<FamilyGrant?>? response;
  @override
  Future<Map<FamilyPeriod, String>> prices() async => {
    FamilyPeriod.monthly: r'$3.99',
    FamilyPeriod.annual: r'$29.99',
  };
  @override
  Future<FamilyGrant?> restore() async => grant;
  @override
  Future<FamilyGrant?> buy(FamilyPeriod period) async {
    calls++;
    if (error != null) throw error!;
    if (response != null) return response!.future;
    return grant;
  }
}

void main() {
  final future = DateTime.now().toUtc().add(const Duration(days: 60));
  const month = FamilyPeriod.monthly;
  const year = FamilyPeriod.annual;
  late _Shop shop;
  late FamilyAccess family;
  setUp(() {
    shop = _Shop();
    family = FamilyAccess(shop: shop);
  });
  tearDown(() => family.dispose());
  CustomerInfo customer(
    String product, {
    String? plan,
    bool failed = false,
    bool active = true,
    String? expiration,
  }) {
    final e = EntitlementInfo(
      'haze_family',
      active,
      false,
      '2026-10-31',
      '2026-10-31',
      product,
      false,
      productPlanIdentifier: plan,
      expirationDate: expiration ?? future.toIso8601String(),
    );
    final info = {'haze_family': e};
    return CustomerInfo(
      EntitlementInfos(
        info,
        active ? info : {},
        verification: failed
            ? VerificationResult.failed
            : VerificationResult.verified,
      ),
      {},
      [],
      [],
      [],
      '2026-10-31',
      'test',
      {},
      '2026-10-31',
    );
  }

  test('Both stores identify periods, Family and Plus stay independent', () {
    for (final period in FamilyPeriod.values) {
      for (final c in [
        customer(period.appleId),
        customer(period.playId),
        customer('haze_family', plan: period.name),
      ]) {
        expect(FamilyGrant.fromInfo(c)?.period, period);
        expect(RevenueCatPlusStore.hasPlus(c), isFalse);
      }
    }
    for (final c in [
      customer(month.appleId, active: false),
      customer(year.appleId, failed: true),
      customer('haze_family', plan: 'unknown'),
      customer('haze_plus_lifetime'),
      customer(year.appleId, expiration: ''),
    ]) {
      expect(FamilyGrant.fromInfo(c), isNull);
    }
    family.update(
      FamilyGrant.fromInfo(customer(year.appleId, expiration: '2020-01-01')),
    );
    expect(family.active, isNull);
  });
  test('Unconfigured billing never starts a purchase', () async {
    await family.load();
    expect(family.status, FamilyStatus.unavailable);
    await family.purchase(month);
    expect(shop.calls, 0);
  });
  test('Concurrent taps, approval, renewal and revocation', () async {
    family.ready = true;
    await family.load();
    shop.response = Completer<FamilyGrant?>();
    final purchase = family.purchase(year);
    await family.purchase(month);
    expect(shop.calls, 1);
    shop.response!.complete(null);
    await purchase;
    expect(family.status, FamilyStatus.pending);
    await family.purchase(month);
    expect(shop.calls, 1);
    family.update(FamilyGrant(year, future));
    expect(family.active, year);
    expect(family.status, FamilyStatus.subscribed);
    family.update(null);
    expect(family.active, isNull);
    expect(family.status, isNull);
  });
  test(
    'Cancellation, pending payment and unexpected platform failures',
    () async {
      family.ready = true;
      await family.load();
      for (final (code, status) in [
        ('unknown', FamilyStatus.failed),
        (PurchasesErrorCode.purchaseCancelledError.index.toString(), null),
        (
          PurchasesErrorCode.paymentPendingError.index.toString(),
          FamilyStatus.pending,
        ),
      ]) {
        shop.error = PlatformException(code: code);
        await family.purchase(month);
        expect(family.status, status);
        expect(family.active, isNull);
      }
    },
  );
  test('Purchase, restore and lapsed restore', () async {
    family.ready = true;
    await family.load();
    shop.grant = FamilyGrant(month, future);
    await family.purchase(month);
    expect(family.active, month);
    shop.grant = FamilyGrant(year, future);
    await family.restore();
    expect(family.status, FamilyStatus.restored);
    expect(family.active, year);
    shop.grant = null;
    await family.restore();
    expect(family.status, FamilyStatus.absent);
    expect(family.subscribed, isFalse);
  });
  final monday = DateTime(2026, 12, 14);
  test('Expiry preserves both progress and the free daily plan', () {
    final plan = DayPlan.initial(
      monday,
    ).scheduleDays([1, 2], ['teeth', 'tidy']);
    final today = DayPlan.fromJson(plan.toJson()).selectDay(true);
    expect(today.steps, ['teeth', 'tidy']);
    expect(today.selectDay(false).steps, plan.usual);
    final started = today.start('teeth').finishStep();
    expect(identical(started.selectDay(false), started), isTrue);
    expect(started.done, ['teeth']);
    final tomorrow = started.forDay(DateTime(2026, 12, 15));
    expect(tomorrow.selectDay(false).steps, plan.usual);
    expect(tomorrow.selectDay(true).steps, today.steps);
    expect(
      tomorrow.forDay(DateTime(2026, 12, 16)).selectDay(true).steps,
      plan.usual,
    );
  });
  test(
    'Older plans migrate and deleted photos disappear throughout the week',
    () {
      final old = DayPlan.initial(monday).toJson()
        ..remove('usual')
        ..remove('schedule');
      final migrated = DayPlan.fromJson(old);
      expect(migrated.usual, migrated.steps);
      final saved = migrated
          .scheduleDays([1], ['photo'])
          .scheduleDays([2], ['teeth', 'photo']);
      final cleaned = saved.keepCards({'teeth', 'shoes', 'bag'});
      expect(cleaned.schedule, {
        2: ['teeth'],
      });
      expect(cleaned.scheduleDays([2], []).schedule, isEmpty);
      expect(() => saved.scheduleDays([8], ['teeth']), throwsFormatException);
    },
  );
}
