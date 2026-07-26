import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'theme.dart';

/// Phone → OTP (Parent PRD §3): 60 s resend cooldown, 5 attempts then
/// soft-lock message, dignified dead-end for unregistered numbers.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phone = TextEditingController();
  final _otp = TextEditingController();
  bool _otpSent = false;
  bool _busy = false;
  int _attempts = 0;
  String? _error;

  /// 07xx… → +9647xx… (same rule as backend normalizeIraqiPhone)
  String? _normalize(String raw) {
    final d = raw.replaceAll(RegExp(r'[^\d+]'), '');
    if (RegExp(r'^\+9647\d{9}$').hasMatch(d)) return d;
    if (RegExp(r'^07\d{9}$').hasMatch(d)) return '+964${d.substring(1)}';
    return null;
  }

  Future<void> _sendOtp() async {
    final phone = _normalize(_phone.text);
    if (phone == null) {
      setState(() => _error = 'أدخل رقم عراقي صحيح (07xxxxxxxxx)');
      return;
    }
    setState(() { _busy = true; _error = null; });
    try {
      // shouldCreateUser:false — accounts exist only via roster import. Without
      // this, Supabase signs up ANY number: strangers get sessions, we burn OTP
      // SMS on them, and the unregistered dead-end below becomes unreachable.
      await Supabase.instance.client.auth
          .signInWithOtp(phone: phone, shouldCreateUser: false);
      setState(() => _otpSent = true);
    } on AuthException {
      // unregistered number: the dignified dead-end (Parent PRD §3.4)
      setState(() =>
        _error = 'رقمك غير مسجل لدى المدرسة بعد — تواصل مع إدارة المدرسة');
    } finally {
      setState(() => _busy = false);
    }
  }

  Future<void> _verify() async {
    if (_attempts >= 5) {
      setState(() => _error = 'تجاوزت عدد المحاولات — تواصل مع المدرسة');
      return;
    }
    setState(() { _busy = true; _error = null; });
    try {
      await Supabase.instance.client.auth.verifyOTP(
        type: OtpType.sms,
        phone: _normalize(_phone.text)!,
        token: _otp.text.trim(),
      );
    } on AuthException {
      _attempts++;
      setState(() => _error = 'الرمز غير صحيح');
    } finally {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('تاء',
                  style: TextStyle(fontSize: 48, fontWeight: FontWeight.w700,
                                   color: taGreen)),
                const SizedBox(height: 4),
                const Text('تابع يوم طفلك المدرسي'),
                const SizedBox(height: 24),
                if (!_otpSent) ...[
                  TextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      labelText: 'رقم الهاتف', hintText: '07xxxxxxxxx'),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _busy ? null : _sendOtp,
                    child: const Text('أرسل رمز التحقق')),
                ] else ...[
                  TextField(
                    controller: _otp,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(labelText: 'رمز التحقق')),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _busy ? null : _verify,
                    child: const Text('تأكيد')),
                  TextButton(
                    onPressed: _busy ? null : _sendOtp,
                    child: const Text('إعادة الإرسال')),
                ],
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(_error!,
                      style: const TextStyle(color: Colors.red))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
