import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import 'order_tracking_screen.dart';

// ── Set true during development to skip Razorpay UI entirely ──────
// Change to false before releasing to production.
const bool kUseDummyPayment = true;

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  Razorpay? _razorpay;
  bool _loading = false;

  @override
  void initState() {
    super.initState();

    // Only initialise Razorpay SDK when NOT in dummy mode
    if (!kUseDummyPayment) {
      _razorpay = Razorpay();
      _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onPaymentSuccess);
      _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, _onPaymentError);
      _razorpay!.on(Razorpay.EVENT_EXTERNAL_WALLET, _onExternalWallet);
    }
  }

  // ── Dummy payment — skips Razorpay UI, no OTP ─────────────────
  Future<void> _openDummyPayment() async {
    setState(() => _loading = true);

    // Simulate a small network delay so the UI feels realistic
    await Future.delayed(const Duration(seconds: 1));

    // Build a fake success response with timestamped IDs
    final fakeResponse = PaymentSuccessResponse(
      'pay_DUMMY_${DateTime.now().millisecondsSinceEpoch}',
      'order_DUMMY_123',
      'sig_DUMMY',
      null, // data field (optional extra payload)
    );

    _onPaymentSuccess(fakeResponse);
  }

  // ── Real Razorpay checkout ─────────────────────────────────────
  void _openRazorpay() {
    final cart = Provider.of<CartProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);

    // Amount must be in paise (multiply by 100)
    final amount = (cart.total * 100).toInt();

    final options = {
      'key': 'rzp_test_SgnUWJM5aAchCS', // ← Replace with your Razorpay key
      'amount': amount,
      'name': 'Flutter Shop',
      'description': 'Order Payment',
      'prefill': {
        'contact': '9999999999',
        'email': auth.user!['email'],
      },
      // Test card (no real OTP):
      //   Number : 4111 1111 1111 1111
      //   Expiry : any future date
      //   CVV    : any 3 digits
      //   OTP    : 1234  (if Razorpay still asks)
      'theme': {
        'color': '#673AB7',
      },
    };

    try {
      _razorpay!.open(options);
    } catch (e) {
      _showSnack('Could not open payment: $e', Colors.red);
    }
  }

  // ── Unified entry point ────────────────────────────────────────
  void _handlePay() {
    if (kUseDummyPayment) {
      _openDummyPayment();
    } else {
      _openRazorpay();
    }
  }

  // ── Payment Success callback ───────────────────────────────────
  void _onPaymentSuccess(PaymentSuccessResponse response) async {
    setState(() => _loading = true);

    final cart = Provider.of<CartProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);

    final (success, msg) = await cart.placeOrderAfterPayment(
      auth,
      response.paymentId ?? '',
      response.orderId ?? '',
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (success) {
      _showSnack('Payment Successful! 🎉', Colors.green);
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const OrderTrackingScreen()),
              (route) => route.isFirst,
        );
      }
    } else {
      _showSnack('Order failed: $msg', Colors.red);
    }
  }

  // ── Payment Error callback ─────────────────────────────────────
  void _onPaymentError(PaymentFailureResponse response) {
    _showSnack('Payment Failed: ${response.message}', Colors.red);
  }

  // ── External Wallet callback ───────────────────────────────────
  void _onExternalWallet(ExternalWalletResponse response) {
    _showSnack('Wallet: ${response.walletName}', Colors.orange);
  }

  // ── Helper: show SnackBar ──────────────────────────────────────
  void _showSnack(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

  @override
  void dispose() {
    _razorpay?.clear(); // cleanup listeners
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ── Order Summary card ─────────────────────────────
            Card(
              color: Colors.deepPurple.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Order Summary',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...cart.cartItems.map(
                          (item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('${item.emoji} ${item.name} x${item.qty}'),
                            Text(
                              '\$${(item.price * item.qty).toStringAsFixed(2)}',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '\$${cart.total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ── Test mode banner ───────────────────────────────
            if (kUseDummyPayment)
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  border: Border.all(color: Colors.amber.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.science_outlined,
                      color: Colors.amber,
                      size: 16,
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Test mode — Razorpay will be skipped',
                        style: TextStyle(
                          color: Colors.amber,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            // ── Pay button ─────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _handlePay,
                icon: _loading
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(Icons.payment),
                label: Text(
                  _loading
                      ? 'Processing...'
                      : kUseDummyPayment
                      ? 'Simulate Payment \$${cart.total.toStringAsFixed(2)}'
                      : 'Pay \$${cart.total.toStringAsFixed(2)} with Razorpay',
                  style: const TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                  kUseDummyPayment ? Colors.amber : Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Footer ────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  kUseDummyPayment
                      ? 'Test mode active'
                      : 'Secured by Razorpay',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}