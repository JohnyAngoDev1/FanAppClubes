import 'package:firebase_analytics/firebase_analytics.dart';

class AppAnalytics {
  AppAnalytics._();
  static final AppAnalytics instance = AppAnalytics._();
  final FirebaseAnalytics _a = FirebaseAnalytics.instance;

  Future<void> setUserId(String? uid) => _a.setUserId(id: uid);

  Future<void> logLogin({required AuthMethod method}) =>
      _a.logLogin(loginMethod: method.value);

  Future<void> logSignUp({required AuthMethod method}) =>
      _a.logSignUp(signUpMethod: method.value);

  Future<void> beginCheckout({
    required String orderId,
    required PurchaseContext context,
    required String currency,
    required double value,
    String? coupon,
  }) {
    return _a.logEvent(
      name: _E.beginCheckout,
      parameters: {
        _P.orderId: orderId,
        _P.context: context.value, // tickets / abonados / crossSelling (merch)
        _P.currency: currency,
        _P.value: value,
        if (coupon != null && coupon.isNotEmpty) _P.coupon: coupon,
      },
    );
  }

  Future<void> addPaymentInfo({
    required String orderId,
    required PurchaseContext context,
    required PaymentType paymentType,
  }) {
    return _a.logEvent(
      name: _E.addPaymentInfo,
      parameters: {
        _P.orderId: orderId,
        _P.context: context.value,
        _P.paymentType: paymentType.value,
      },
    );
  }

  Future<void> purchaseVerified({
    required String orderId,
    required PurchaseContext context,
    required PaymentType paymentType,
    required String transactionId,
    required String currency,
    required double value,
    String? coupon,
  }) {
    return _a.logEvent(
      name: _E.purchase,
      parameters: {
        _P.orderId: orderId,
        _P.context: context.value,
        _P.paymentType: paymentType.value,
        _P.transactionId: transactionId,
        _P.currency: currency,
        _P.value: value,
        if (coupon != null && coupon.isNotEmpty) _P.coupon: coupon,
      },
    );
  }

  Future<void> paymentFailed({
    required String orderId,
    required PurchaseContext context,
    required PaymentType paymentType,
    String? reason,
  }) {
    return _a.logEvent(
      name: _E.paymentFailed,
      parameters: {
        _P.orderId: orderId,
        _P.context: context.value,
        _P.paymentType: paymentType.value,
        if (reason != null && reason.isNotEmpty) _P.reason: reason,
      },
    );
  }
}

enum AuthMethod {
  email,
  google,
  apple;

  String get value => switch (this) {
    AuthMethod.email => 'email',
    AuthMethod.google => 'google',
    AuthMethod.apple => 'apple',
  };
}

enum PaymentType {
  datafast,
  deuna;

  String get value => switch (this) {
    PaymentType.datafast => 'datafast',
    PaymentType.deuna => 'deuna',
  };
}

enum PurchaseContext {
  tickets,
  abonados,
  merch;

  String get value => switch (this) {
    PurchaseContext.tickets => 'tickets',
    PurchaseContext.abonados => 'abonados',
    PurchaseContext.merch => 'merch',
  };
}

abstract class _E {
  static const String beginCheckout = 'begin_checkout';
  static const String addPaymentInfo = 'add_payment_info';
  static const String purchase = 'purchase';
  static const String paymentFailed = 'payment_failed';
}

abstract class _P {
  static const String orderId = 'order_id';
  static const String context = 'purchase_context';
  static const String paymentType = 'payment_type';
  static const String transactionId = 'transaction_id';
  static const String currency = 'currency';
  static const String value = 'value';
  static const String coupon = 'coupon';
  static const String reason = 'reason';
}
