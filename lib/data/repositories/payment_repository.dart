import '../models/payment_method.dart';

class PaymentResult {
  final bool success;
  final String? transactionId;
  final String? error;

  const PaymentResult._({required this.success, this.transactionId, this.error});

  factory PaymentResult.success(String txnId) =>
      PaymentResult._(success: true, transactionId: txnId);
  factory PaymentResult.failure(String msg) =>
      PaymentResult._(success: false, error: msg);
}

abstract class PaymentRepository {
  Future<PaymentResult> processPayment({
    required double amount,
    required String currency,
    required PaymentMethod method,
    required String orderId,
  });
}

/// Works out of the box. Simulates a successful payment.
class MockPaymentRepository implements PaymentRepository {
  @override
  Future<PaymentResult> processPayment({
    required double amount,
    required String currency,
    required PaymentMethod method,
    required String orderId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    return PaymentResult.success('txn_mock_${orderId.hashCode.abs()}');
  }
}

// ── Stripe ───────────────────────────────────────────────────────────────────
// To enable: flutter pub add flutter_stripe
// iOS: min deployment target 13, add Stripe key to AppDelegate.swift
// Android: minSdkVersion 21 in android/app/build.gradle
// Requires a backend endpoint to create a PaymentIntent and return clientSecret.
//
// class StripePaymentRepository implements PaymentRepository {
//   static const _publishableKey = 'pk_test_YOUR_KEY_HERE';
//
//   @override
//   Future<PaymentResult> processPayment({...}) async {
//     Stripe.publishableKey = _publishableKey;
//     final clientSecret = await yourBackend.createPaymentIntent(amount, currency);
//     await Stripe.instance.initPaymentSheet(
//       paymentSheetParameters: SetupPaymentSheetParameters(
//         paymentIntentClientSecret: clientSecret,
//         merchantDisplayName: 'Foodie',
//       ),
//     );
//     await Stripe.instance.presentPaymentSheet();
//     return PaymentResult.success('stripe_txn');
//   }
// }

// ── Razorpay ─────────────────────────────────────────────────────────────────
// To enable: flutter pub add razorpay_flutter
// Android: minSdkVersion 19 in android/app/build.gradle
//
// class RazorpayPaymentRepository implements PaymentRepository {
//   static const _apiKey = 'rzp_test_YOUR_KEY_HERE';
//
//   @override
//   Future<PaymentResult> processPayment({...}) async {
//     final completer = Completer<PaymentResult>();
//     final rzp = Razorpay();
//     rzp.on(Razorpay.EVENT_PAYMENT_SUCCESS,
//         (res) => completer.complete(PaymentResult.success(res.paymentId)));
//     rzp.on(Razorpay.EVENT_PAYMENT_ERROR,
//         (res) => completer.complete(PaymentResult.failure(res.message ?? 'Payment failed')));
//     rzp.open({'key': _apiKey, 'amount': (amount * 100).toInt(), 'name': 'Foodie'});
//     return completer.future;
//   }
// }

// ── Apple Pay / Google Pay ────────────────────────────────────────────────────
// To enable: flutter pub add pay
// Android: configure a Google Pay payment profile JSON
// iOS: add Apple Pay capability + merchant ID in Xcode
//
// See: https://pub.dev/packages/pay for full setup guide.
