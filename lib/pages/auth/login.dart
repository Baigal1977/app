import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/components/nav_bar.dart';
import 'package:gerkaraoke/helpers/biometric.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/auth/forgot.dart';
import 'package:gerkaraoke/pages/contact.dart';
import 'package:heroicons/heroicons.dart';
import 'package:http/http.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/pages/auth/register.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:simple_animations/simple_animations.dart';
import 'package:gerkaraoke/helpers/ext.dart';
import 'package:provider/provider.dart';

final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
const int _minPasswordLength = 8;

class _Model extends ChangeNotifier {
  String email = '', password = '';

  bool loading = false;
  bool emailTouched = false;
  bool passwordTouched = false;

  bool get emailValid => _emailRegex.hasMatch(email.trim());
  bool get passwordValid => password.length >= _minPasswordLength;

  String? get emailError {
    if (!emailTouched) return null;
    if (email.trim().isEmpty) return 'Имэйл хаягаа оруулна уу';
    if (!emailValid) return 'Имэйл хаяг буруу байна';
    return null;
  }

  String? get passwordError {
    if (!passwordTouched) return null;
    if (password.isEmpty) return 'Нууц үгээ оруулна уу';
    if (!passwordValid) {
      return 'Нууц үг хамгийн багадаа $_minPasswordLength тэмдэгт';
    }
    return null;
  }

  bool get isReady => emailValid && passwordValid;

  /// Re-login with credentials pulled from the secure store after a biometric
  /// check (see [BiometricAuth]). Feeds them through the normal [login] path.
  Future<Response> loginWithCredentials(String identifier, String pw) {
    email = identifier;
    password = pw;
    return login();
  }

  Future<Response> login() {
    loading = true;
    notifyListeners();

    final api = service<ApiService>();
    return api.login(email.trim(), password).whenComplete(() {
      loading = false;
      notifyListeners();

      return api.me().then((meData) async {
        final model = MyApp.navigatorKey.currentContext?.read<AppModel>();
        if (model == null) return;
        if (meData == null) return;

        model.token = await ApiService.token;
        model.me = meData;
        info(model.token);
        info(model.me);
        info('user set');
      });
    });
  }

  void setEmail(String e) {
    email = e;
    notifyListeners();
  }

  void setPassword(String e) {
    password = e;
    notifyListeners();
  }

  void markEmailTouched() {
    if (emailTouched) return;
    emailTouched = true;
    notifyListeners();
  }

  void markPasswordTouched() {
    if (passwordTouched) return;
    passwordTouched = true;
    notifyListeners();
  }

  void markAllTouched() {
    if (emailTouched && passwordTouched) return;
    emailTouched = true;
    passwordTouched = true;
    notifyListeners();
  }
}

class LoginPage extends StatelessWidget {
  const LoginPage({
    Key? key,
    this.onSuccess,
  }) : super(key: key);

  final Function()? onSuccess;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: Container(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 26,
            left: 26,
          ),
          child: Row(
            children: [
              renderLeading(context),
            ],
          ),
        ),
      ),
      body: ChangeNotifierProvider(
        create: (_) => _Model(),
        builder: (context, _) => BackgroundImage(
          child: _renderBody(context),
        ),
      ),
    );
  }

  _Model _v(BuildContext context) => context.read<_Model>();

  Widget _renderBody(BuildContext context) {
    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    if (horizontal) {
      return Padding(
        padding: pagePadding(context),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(),
            const Text(
              "Дуртай дуугаа сонсоод, дуул",
              style: TextStyle(
                fontFamily: 'Mulish',
                color: Color(0xfff2f4f7),
                fontSize: 14,
                fontWeight: FontWeight.w400,
                fontStyle: FontStyle.normal,
              ),
            ),
            h6(),
            const Text(
              "Нэвтрэх",
              style: TextStyle(
                fontFamily: 'Mulish',
                color: Color(0xffffffff),
                fontSize: 26,
                fontWeight: FontWeight.w800,
                fontStyle: FontStyle.normal,
              ),
            ),
            h36(),
            TextField(
              onChanged: (e) => _v(context).setEmail(e),
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => _v(context).markEmailTouched(),
              decoration: getInputDecoration(
                'user@example.com',
                HeroIcons.envelope,
                errorText: context.select((_Model v) => v.emailError),
              ),
              style: const TextStyle(
                fontFamily: 'Mulish',
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            h24(),
            TextField(
              onChanged: (e) => _v(context).setPassword(e),
              obscureText: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _v(context).markPasswordTouched(),
              decoration: getInputDecoration(
                '******',
                HeroIcons.eye,
                errorText: context.select((_Model v) => v.passwordError),
              ),
              style: const TextStyle(
                fontFamily: 'Mulish',
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            h24(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _renderButtonRegister(context),
                _renderChat(context),
                _renderButtonLogin(context),
              ],
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _renderNext(context),
              ],
            ),
            _BiometricLoginButton(onSuccess: onSuccess),
          ],
        ),
      );
    }

    return Padding(
      padding: pagePadding(context),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Spacer(),
          const MongolText(
            "ᠨᠡᠪᠲᠡᠷᠡᢈᠦ",
            style: TextStyle(
              fontFamily: 'ClassicalMongolianDashitseden',
              color: Color(0xffffffff),
              fontSize: 26,
              fontWeight: FontWeight.w400,
              fontStyle: FontStyle.normal,
            ),
          ),
          h36(),
          TextField(
            onChanged: (e) => _v(context).setEmail(e),
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => _v(context).markEmailTouched(),
            decoration: getInputDecoration(
              'user@example.com',
              HeroIcons.envelope,
              errorText: context.select((_Model v) => v.emailError),
            ),
            style: const TextStyle(
              fontFamily: 'Mulish',
              color: Colors.white,
              fontSize: 16,
            ),
          ),
          h24(),
          TextField(
            onChanged: (e) => _v(context).setPassword(e),
            obscureText: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _v(context).markPasswordTouched(),
            decoration: getInputDecoration(
              '******',
              HeroIcons.eye,
              errorText: context.select((_Model v) => v.passwordError),
            ),
            style: const TextStyle(
              fontFamily: 'Mulish',
              color: Colors.white,
              fontSize: 16,
            ),
          ),
          h24(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _renderButtonRegister(context),
              _renderChat(context),
              _renderButtonLogin(context),
            ],
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _renderNext(context),
            ],
          ),
          _BiometricLoginButton(onSuccess: onSuccess),
        ],
      ),
    );
  }

  Widget _renderButtonLogin(BuildContext context) {
    final horizontal = context.select((AppModel v) => v.directionHorizontal);

    return TextButton(
      onPressed: () => push(context, const ForgotPasswordPage()),
      child: horizontal
          ? const Text(
              "Нууц үг мартсан?",
              style: TextStyle(
                fontFamily: 'Mulish',
                color: Color(0xfff2f4f7),
                fontSize: 14,
                fontWeight: FontWeight.w400,
                fontStyle: FontStyle.normal,
              ),
            )
          : const MongolText(
              "ᠨᠢᠭᠤᠴᠠ ᠦᢉᠡ ᠰᠠᠨᠠᠬᠤ",
              style: TextStyle(
                fontFamily: 'ClassicalMongolianDashitseden',
                color: Color(0xfff2f4f7),
                fontSize: 20,
                fontWeight: FontWeight.w400,
                fontStyle: FontStyle.normal,
              ),
            ),
    );
  }

  Widget _renderButtonRegister(BuildContext context) {
    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    if (horizontal) {
      return TextButton(
        onPressed: () => push(context, const RegisterPage()),
        child: const Text(
          "Бүртгүүлэх",
          style: TextStyle(
            fontFamily: 'Mulish',
            color: Color(0xfff2f4f7),
            fontSize: 14,
            fontWeight: FontWeight.w400,
            fontStyle: FontStyle.normal,
          ),
        ),
      );
    }

    return TextButton(
      onPressed: () => push(context, const RegisterPage()),
      child: const MongolText(
        "ᠪᠥᠷᠢᠳᠬᠡᠭᠦᠯᠬᠦ",
        style: TextStyle(
          fontFamily: 'ClassicalMongolianDashitseden',
          color: Color(0xfff2f4f7),
          fontSize: 20,
          fontWeight: FontWeight.w400,
          fontStyle: FontStyle.normal,
        ),
      ),
    );
  }

  Future<void> _login(BuildContext context) async {
    final model = _v(context);
    model.markAllTouched();
    if (!model.isReady) return;
    final value = await model.login();
    if (!context.mounted) return;
    if (value.statusCode == 200) {
      // Offer to enable biometric quick-login and save the account (only when
      // the device supports it and it isn't already on).
      await _maybeEnrollBiometric(context, model.email.trim(), model.password);
      onSuccess?.call();
      if (context.mounted) Navigator.of(context).pop();
      return;
    }

    {
      final horizontal = context.read<AppModel>().directionHorizontal;
      late Widget dialog;
      if (horizontal) {
        dialog = AlertDialog(
          backgroundColor: const Color(0x231830b8),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(21)),
          ),
          title: const Text(
            "Анхаар",
            style: TextStyle(
              fontFamily: 'Mulish',
              color: Color(0xfff2f4f7),
              fontSize: 22,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.normal,
            ),
            textAlign: TextAlign.center,
          ),
          content: const Text(
            "Таны оруулсан мэдээлэл буруу байна. Дахин шалгаад оруулна уу.",
            style: TextStyle(
              fontFamily: 'Mulish',
              color: Color(0xffffffff),
              fontSize: 15,
              fontWeight: FontWeight.w300,
              fontStyle: FontStyle.normal,
            ),
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              child: const Text(
                "Ойлголоо",
                style: TextStyle(
                  fontFamily: 'Mulish',
                  color: Color(0xffffffff),
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  fontStyle: FontStyle.normal,
                ),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      } else {
        dialog = MongolAlertDialog(
          backgroundColor: const Color(0x231830b8),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(21)),
          ),
          content: const MongolText(
            "ᠲᠠᠨ ᠤ᠋ ᠣᠷᠤᠭᠤᠯᠤᠭᠰᠠᠨ ᠮᠡᠳᠡᢉᠡᠯᠡᠯ\nᠪᠤᠷᠤᠭᠤ ᠪᠠᠶᠢᠨ ᠠ᠃",
            style: TextStyle(
              fontFamily: 'ClassicalMongolianDashitseden',
              color: Color(0xfff2f4f7),
              fontSize: 22,
              fontWeight: FontWeight.w400,
              fontStyle: FontStyle.normal,
            ),
            textAlign: MongolTextAlign.center,
          ),
          actions: [
            MongolTextButton(
              child: const MongolText(
                "ᠣᠶᠢᠯᠠᠭᠠᠯᠤᠭ ᠠ",
                style: TextStyle(
                  fontFamily: 'ClassicalMongolianDashitseden',
                  color: Color(0xfff2f4f7),
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                  fontStyle: FontStyle.normal,
                ),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      }

      showDialog(
        context: context,
        builder: (context) => BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: dialog,
        ),
      );
    }
  }

  /// After a successful password login, ask whether to enable biometric
  /// quick-login. Only when the device supports biometrics and it isn't already
  /// enabled. On "yes" the credentials are saved to the secure store.
  Future<void> _maybeEnrollBiometric(
    BuildContext context,
    String identifier,
    String password,
  ) async {
    if (await BiometricAuth.isEnabled()) return;
    if (!await BiometricAuth.isDeviceSupported()) return;
    if (!context.mounted) return;

    final horizontal = context.read<AppModel>().directionHorizontal;
    final enable = await showDialog<bool>(
      context: context,
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: horizontal
            ? AlertDialog(
                backgroundColor: const Color(0x231830b8),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(21)),
                ),
                title: const Text(
                  'Хурдан нэвтрэлт',
                  style: TextStyle(
                    fontFamily: 'Mulish',
                    color: Color(0xfff2f4f7),
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                  textAlign: TextAlign.center,
                ),
                content: const Text(
                  'Дараа нь Face ID / хурууны хээгээр хурдан нэвтрэх үү? Бүртгэл энэ төхөөрөмжид найдвартай хадгалагдана.',
                  style: TextStyle(
                    fontFamily: 'Mulish',
                    color: Color(0xffffffff),
                    fontSize: 15,
                    fontWeight: FontWeight.w300,
                  ),
                  textAlign: TextAlign.center,
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    child: const Text('Одоо биш',
                        style: TextStyle(
                            fontFamily: 'Mulish', color: Color(0xffbfc4d1))),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: const Text('Тийм',
                        style: TextStyle(
                            fontFamily: 'Mulish',
                            color: Color(0xffffffff),
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              )
            : MongolAlertDialog(
                backgroundColor: const Color(0x231830b8),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(21)),
                ),
                content: const MongolText(
                  'ᠳᠠᠷᠠᠭ ᠠ ᠨᠢ ᠲᠦᠷᢉᠡᠨ\nᠨᠡᠪᠲᠡᠷᠡᢈᠦ ᠦᠦ？',
                  style: TextStyle(
                    fontFamily: 'ClassicalMongolianDashitseden',
                    color: Color(0xfff2f4f7),
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                  ),
                  textAlign: MongolTextAlign.center,
                ),
                actions: [
                  MongolTextButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    child: const MongolText('ᠦᢉᠡᠢ',
                        style: TextStyle(
                            fontFamily: 'ClassicalMongolianDashitseden',
                            color: Color(0xffbfc4d1),
                            fontSize: 18)),
                  ),
                  MongolTextButton(
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: const MongolText('ᠲᠡᠶᠢᠮᠦ',
                        style: TextStyle(
                            fontFamily: 'ClassicalMongolianDashitseden',
                            color: Color(0xffffffff),
                            fontSize: 18)),
                  ),
                ],
              ),
      ),
    );

    if (enable == true) {
      await BiometricAuth.enable(identifier, password);
    }
  }

  InputDecoration getInputDecoration(
    String hint,
    HeroIcons iconData, {
    String? errorText,
  }) {
    final hasError = errorText != null && errorText.isNotEmpty;
    const errorColor = Color(0xffff6b6b);
    return InputDecoration(
      isCollapsed: true,
      contentPadding: const EdgeInsets.symmetric(
        vertical: 8,
        horizontal: 20,
      ).copyWith(bottom: 14),
      hintText: hint,
      hintStyle: TextStyle(
        fontFamily: 'Mulish',
        color: Colors.white.withOpacity(0.4),
        fontSize: 16,
      ),
      errorText: errorText,
      errorStyle: const TextStyle(
        fontFamily: 'Mulish',
        color: errorColor,
        fontSize: 12,
      ),
      suffix: Transform.translate(
        offset: const Offset(0, 4),
        child: HeroIcon(iconData, size: 20),
      ),
      suffixIconConstraints: const BoxConstraints(minHeight: 0, minWidth: 0),
      fillColor: Colors.white.withOpacity(0.1),
      filled: true,
      border: OutlineInputBorder(
        borderSide: BorderSide(
          color: hasError ? errorColor : Colors.white.withOpacity(0.15),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: hasError ? errorColor : Colors.white.withOpacity(0.15),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: hasError ? errorColor : Colors.white.withOpacity(0.3),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: errorColor, width: 1),
        borderRadius: BorderRadius.circular(24),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: errorColor, width: 1),
        borderRadius: BorderRadius.circular(24),
      ),
    );
  }

  Widget _renderNext(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    final ready = context.select((_Model v) => v.isReady);
    final disabled = loading || !ready;
    return GestureDetector(
      onTap: disabled ? null : () => _login(context),
      child: AnimatedOpacity(
        opacity: disabled ? 0.3 : 1.0,
        duration: 100.milliseconds,
        child: Container(
          width: 80,
          height: 80,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(80),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(35),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                HeroIcon(
                  HeroIcons.chevronRight,
                  size: 32,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _renderChat(BuildContext context) {
    return Container();

    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    if (horizontal) return Container();

    return GestureDetector(
      onTap: () => push(context, const ContactPage()),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          border: Border.all(color: Colors.white.withOpacity(0.15), width: 1),
          borderRadius: BorderRadius.circular(22),
        ),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 42),
        child: Row(
          children: [
            Image.asset('assets/icons/wechat 1.png', height: 24, width: 24),
            w6(),
            const Text(
              "Wechat",
              style: TextStyle(
                fontFamily: 'Mulish',
                color: Color(0xffffffff),
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontStyle: FontStyle.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Log in with Face ID / fingerprint" affordance shown on the login screen only
/// when the user has enabled biometric quick-login. Auto-prompts once when the
/// screen opens, and can be re-tapped. On success it re-logs in with the stored
/// credentials and pops back. Renders nothing when biometric login is off.
class _BiometricLoginButton extends StatefulWidget {
  const _BiometricLoginButton({this.onSuccess});

  final VoidCallback? onSuccess;

  @override
  State<_BiometricLoginButton> createState() => _BiometricLoginButtonState();
}

class _BiometricLoginButtonState extends State<_BiometricLoginButton> {
  bool _enabled = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final on = await BiometricAuth.isEnabled();
    if (!mounted) return;
    setState(() => _enabled = on);
    if (on) {
      // Prompt automatically once the screen is up (e.g. after a session
      // expired) so a returning user can unlock with a single tap.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _authenticate();
      });
    }
  }

  Future<void> _authenticate() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final ok = await BiometricAuth.authenticate();
      if (!ok || !mounted) return;
      final creds = await BiometricAuth.credentials();
      if (creds == null || !mounted) return;

      final res =
          await context.read<_Model>().loginWithCredentials(creds.id, creds.pw);
      if (!mounted) return;

      if (res.statusCode == 200) {
        widget.onSuccess?.call();
        Navigator.of(context).pop();
      } else {
        // Stored credentials no longer work (password changed server-side) —
        // turn biometric off and fall back to manual entry.
        await BiometricAuth.disable();
        if (!mounted) return;
        setState(() => _enabled = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Хадгалсан нэвтрэлт хүчингүй болжээ. Нууц үгээ дахин оруулна уу.',
              style: TextStyle(fontFamily: 'Mulish'),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_enabled) return const SizedBox.shrink();
    final horizontal = context.select((AppModel v) => v.directionHorizontal);

    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: GestureDetector(
        onTap: _busy ? null : _authenticate,
        behavior: HitTestBehavior.opaque,
        child: _busy
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xffb98bff),
                ),
              )
            : (horizontal ? _horizontalLabel() : _verticalLabel()),
      ),
    );
  }

  Widget _horizontalLabel() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        const HeroIcon(
          HeroIcons.fingerPrint,
          color: Color(0xffb98bff),
          size: 22,
        ),
        const SizedBox(width: 8),
        const Text(
          'Хадгалсан бүртгэлээр нэвтрэх',
          style: TextStyle(
            fontFamily: 'Mulish',
            color: Color(0xffe9defb),
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _verticalLabel() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const HeroIcon(
          HeroIcons.fingerPrint,
          color: Color(0xffb98bff),
          size: 22,
        ),
        const SizedBox(width: 8),
        const MongolText(
          'ᠨᠡᠪᠲᠡᠷᠡᢈᠦ',
          style: TextStyle(
            fontFamily: 'ClassicalMongolianDashitseden',
            color: Color(0xffe9defb),
            fontSize: 18,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
