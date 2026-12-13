import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

enum FamilyPeriod {
  monthly('P1M'),
  annual('P1Y');

  const FamilyPeriod(this.iso);
  final String iso;
  String get appleId => 'haze_family_$name';
  String get playId => 'haze_family:$name';
}

enum FamilyStatus { unavailable, pending, restored, absent, failed, subscribed }

/// An access grant comes only from the store. A local routine is never proof
/// of an active plan, and an expired receipt cannot unlock cosmetics.
class FamilyGrant {
  const FamilyGrant(this.period, this.expires);
  final FamilyPeriod period;
  final DateTime expires;

  static FamilyGrant? fromInfo(CustomerInfo info) {
    final e = info.entitlements.active['haze_family'];
    if (e == null ||
        !e.isActive ||
        e.verification == VerificationResult.failed ||
        info.entitlements.verification == VerificationResult.failed) {
      return null;
    }
    final until = DateTime.tryParse(e.expirationDate ?? '');
    if (until == null) return null;
    for (final period in FamilyPeriod.values) {
      if (e.productIdentifier == period.appleId ||
          e.productIdentifier == period.playId ||
          (e.productIdentifier == 'haze_family' &&
              e.productPlanIdentifier == period.name)) {
        return FamilyGrant(period, until);
      }
    }
    return null;
  }
}

abstract interface class FamilyShop {
  Future<Map<FamilyPeriod, String>> prices();
  Future<FamilyGrant?> buy(FamilyPeriod period);
  Future<FamilyGrant?> restore();
}

class RevenueCatFamilyShop implements FamilyShop {
  final _offers = <FamilyPeriod, PurchaseParams>{};

  @override
  Future<Map<FamilyPeriod, String>> prices() async {
    _offers.clear();
    final android = defaultTargetPlatform == TargetPlatform.android;
    final products = await Purchases.getProducts(
      android
          ? ['haze_family']
          : FamilyPeriod.values.map((p) => p.appleId).toList(),
      productCategory: ProductCategory.subscription,
    );
    final prices = <FamilyPeriod, String>{};
    for (final product in products) {
      if (product.productCategory != ProductCategory.subscription ||
          product.priceString.isEmpty ||
          product.price <= 0) {
        continue;
      }
      for (final period in FamilyPeriod.values) {
        if (product.subscriptionPeriod != period.iso) continue;
        if (android) {
          final base = product.subscriptionOptions
              ?.where(
                (o) =>
                    o.isBasePlan &&
                    !o.isPrepaid &&
                    o.productId == 'haze_family' &&
                    o.id == period.name,
              )
              .firstOrNull;
          if (base == null || product.identifier != period.playId) continue;
          _offers[period] = PurchaseParams.subscriptionOption(base);
        } else {
          if (product.identifier != period.appleId) continue;
          _offers[period] = PurchaseParams.storeProduct(product);
        }
        prices[period] = product.priceString;
      }
    }
    return prices;
  }

  @override
  Future<FamilyGrant?> buy(FamilyPeriod period) async {
    final params = _offers[period];
    if (params == null) throw StateError('Subscription unavailable');
    final result = await Purchases.purchase(params);
    return FamilyGrant.fromInfo(result.customerInfo);
  }

  @override
  Future<FamilyGrant?> restore() async =>
      FamilyGrant.fromInfo(await Purchases.restorePurchases());
}

/// Shares RevenueCat's configuration and update listener with Haze Plus.
/// Only the adult screen requests prices. Access changes also reach My Day.
class FamilyAccess extends ChangeNotifier {
  FamilyAccess({FamilyShop? shop}) : _shop = shop ?? RevenueCatFamilyShop();
  final FamilyShop _shop;
  bool _disposed = false;
  bool busy = false;
  bool ready = false;
  FamilyGrant? _grant;
  Timer? _expiry;
  FamilyStatus? status;
  Map<FamilyPeriod, String> prices = const {};
  FamilyPeriod? get active =>
      _grant?.expires.isAfter(DateTime.now()) == true ? _grant!.period : null;
  bool get subscribed => active != null;

  void _emit() {
    if (!_disposed) notifyListeners();
  }

  void update(FamilyGrant? grant) {
    if (_disposed) return;
    ready = true;
    final changed =
        _grant?.period != grant?.period || _grant?.expires != grant?.expires;
    _expiry?.cancel();
    _grant = grant;
    if (grant != null && subscribed) {
      _expiry = Timer(grant.expires.difference(DateTime.now()), () {
        if (subscribed) {
          update(grant);
          return;
        }
        _grant = null;
        status = null;
        _emit();
      });
      if (status == FamilyStatus.pending) status = FamilyStatus.subscribed;
    } else if (status == FamilyStatus.subscribed ||
        status == FamilyStatus.restored) {
      status = null;
    }
    if (changed) _emit();
  }

  Future<void> load() async {
    if (busy || _disposed) return;
    busy = true;
    final pending = status == FamilyStatus.pending;
    _emit();
    try {
      prices = ready ? await _shop.prices() : const {};
      if (!pending) {
        status = prices.isEmpty && !subscribed
            ? FamilyStatus.unavailable
            : null;
      }
    } catch (_) {
      prices = const {};
      if (!pending) status = FamilyStatus.unavailable;
    } finally {
      busy = false;
      _emit();
    }
  }

  Future<void> purchase(FamilyPeriod period) async {
    if (subscribed ||
        !prices.containsKey(period) ||
        status == FamilyStatus.pending) {
      return;
    }
    await _transact(period);
  }

  Future<void> restore() => _transact(null);

  Future<void> _transact(FamilyPeriod? period) async {
    if (!ready || busy || _disposed) return;
    busy = true;
    final wasPending = status == FamilyStatus.pending;
    status = null;
    _emit();
    try {
      final grant = period == null
          ? await _shop.restore()
          : await _shop.buy(period);
      if (grant != null || period == null) update(grant);
      status = subscribed
          ? (period == null ? FamilyStatus.restored : FamilyStatus.subscribed)
          : (period == null && !wasPending
                ? FamilyStatus.absent
                : FamilyStatus.pending);
    } on PlatformException catch (e) {
      final index = int.tryParse(e.code);
      final code =
          index != null &&
              index >= 0 &&
              index < PurchasesErrorCode.values.length
          ? PurchasesErrorCode.values[index]
          : PurchasesErrorCode.unknownError;
      status = switch (code) {
        PurchasesErrorCode.purchaseCancelledError => null,
        PurchasesErrorCode.paymentPendingError => FamilyStatus.pending,
        _ => FamilyStatus.failed,
      };
    } catch (_) {
      status = FamilyStatus.failed;
    } finally {
      busy = false;
      _emit();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _expiry?.cancel();
    super.dispose();
  }
}
