import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/components/nav_bar.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:heroicons/heroicons.dart';
import 'package:http/http.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:simple_animations/simple_animations.dart';
import 'package:gerkaraoke/helpers/ext.dart';

final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
const int _minNameLength = 2;
const int _minPasswordLength = 8;

class _Model extends ChangeNotifier {
  String name = '', email = '', password = '', passwordConfirm = '';
  bool loading = false;
  bool agreed = false;
  bool nameTouched = false;
  bool emailTouched = false;
  bool passwordTouched = false;
  bool passwordConfirmTouched = false;
  Map<String, dynamic> errors = {};

  bool get nameValid => name.trim().length >= _minNameLength;
  bool get emailValid => _emailRegex.hasMatch(email.trim());
  bool get passwordValid => password.length >= _minPasswordLength;
  bool get passwordsMatch =>
      passwordConfirm.isNotEmpty && password == passwordConfirm;

  String? _serverError(String key) {
    final value = errors[key];
    if (value is List && value.isNotEmpty) return value.first.toString();
    if (value is String) return value;
    return null;
  }

  String? get nameError {
    if (!nameTouched) return null;
    if (name.trim().isEmpty) return 'Нэрээ оруулна уу';
    if (!nameValid) return 'Нэр хамгийн багадаа $_minNameLength тэмдэгт';
    return _serverError('name');
  }

  String? get emailError {
    if (!emailTouched) return null;
    if (email.trim().isEmpty) return 'Имэйл хаягаа оруулна уу';
    if (!emailValid) return 'Имэйл хаяг буруу байна';
    return _serverError('identifier');
  }

  String? get passwordError {
    if (!passwordTouched) return null;
    if (password.isEmpty) return 'Нууц үгээ оруулна уу';
    if (!passwordValid) {
      return 'Нууц үг хамгийн багадаа $_minPasswordLength тэмдэгт';
    }
    return _serverError('password');
  }

  String? get passwordConfirmError {
    if (!passwordConfirmTouched) return null;
    if (passwordConfirm.isEmpty) return 'Нууц үгээ давтан оруулна уу';
    if (!passwordsMatch) return 'Нууц үг таарахгүй байна';
    return null;
  }

  bool get isReady =>
      nameValid && emailValid && passwordValid && passwordsMatch && agreed;

  Future<Response> register() {
    loading = true;
    notifyListeners();

    final api = service<ApiService>();
    return api.register(name.trim(), email.trim(), password).then((result) {
      info(result.statusCode);
      info(result.body);
      return result;
    }).then((result) {
      loading = false;
      notifyListeners();

      if (result.statusCode != 200) {
        return result;
      }

      final token = jsonDecode(result.body)['token'];
      return ApiService.saveToken(token).then((value) {
        final model = MyApp.navigatorKey.currentContext?.read<AppModel>();
        if (model == null) return result;

        return api.me().then((meData) {
          return ApiService.token.then((token) {
            model.token = token;
            model.me = meData;

            info(model.token);
            info(model.me);
            info('user set');

            info(result.statusCode);
            info(result);

            return result;
          });
        });
      });

      return api.login(email, password).then((loginResult) {
        final model = MyApp.navigatorKey.currentContext?.read<AppModel>();
        if (model == null) return result;

        return api.me().then((meData) {
          return ApiService.token.then((token) {
            model.token = token;
            model.me = meData;

            info(model.token);
            info(model.me);
            info('user set');

            info(loginResult);

            return result;
          });
        });
      });
    });
  }

  void _clearServerError(String key) {
    if (errors.containsKey(key)) {
      errors = Map.of(errors)..remove(key);
    }
  }

  void setName(String e) {
    name = e;
    _clearServerError('name');
    notifyListeners();
  }

  void setEmail(String e) {
    email = e;
    _clearServerError('identifier');
    notifyListeners();
  }

  void setPassword(String e) {
    password = e;
    _clearServerError('password');
    notifyListeners();
  }

  void setPasswordConfirm(String e) {
    passwordConfirm = e;
    notifyListeners();
  }

  void markNameTouched() {
    if (nameTouched) return;
    nameTouched = true;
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

  void markPasswordConfirmTouched() {
    if (passwordConfirmTouched) return;
    passwordConfirmTouched = true;
    notifyListeners();
  }

  void markAllTouched() {
    if (nameTouched &&
        emailTouched &&
        passwordTouched &&
        passwordConfirmTouched) {
      return;
    }
    nameTouched = true;
    emailTouched = true;
    passwordTouched = true;
    passwordConfirmTouched = true;
    notifyListeners();
  }

  void setErrors(Map<String, dynamic> e) {
    errors = e;
    notifyListeners();
  }

  void setAgreed(bool e) {
    agreed = e;
    notifyListeners();
  }
}

class RegisterPage extends StatelessWidget {
  const RegisterPage({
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
      return LayoutBuilder(
        builder: (context, constraint) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraint.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: pagePadding(context),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).padding.top + 80,
                      ),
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
                        "Бүртгүүлэх",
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
                        onChanged: (e) => _v(context).setName(e),
                        textInputAction: TextInputAction.next,
                        onSubmitted: (_) => _v(context).markNameTouched(),
                        decoration: getInputDecoration(
                          'Нэр',
                          HeroIcons.user,
                          errorText: context.select((_Model v) => v.nameError),
                        ),
                        style: const TextStyle(
                          fontFamily: 'Mulish',
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                      h12(),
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
                      h12(),
                      TextField(
                        onChanged: (e) => _v(context).setPassword(e),
                        obscureText: true,
                        textInputAction: TextInputAction.next,
                        onSubmitted: (_) => _v(context).markPasswordTouched(),
                        decoration: getInputDecoration(
                          'Нууц үг',
                          HeroIcons.lockClosed,
                          errorText:
                              context.select((_Model v) => v.passwordError),
                        ),
                        style: const TextStyle(
                          fontFamily: 'Mulish',
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                      h12(),
                      TextField(
                        onChanged: (e) => _v(context).setPasswordConfirm(e),
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) =>
                            _v(context).markPasswordConfirmTouched(),
                        decoration: getInputDecoration(
                          'Нууц үг давтах',
                          HeroIcons.lockClosed,
                          errorText: context
                              .select((_Model v) => v.passwordConfirmError),
                        ),
                        style: const TextStyle(
                          fontFamily: 'Mulish',
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                      h12(),
                      InkWell(
                        onTap: () {
                          final m = _v(context);
                          m.setAgreed(!m.agreed);
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Checkbox(
                                value: context.select((_Model v) => v.agreed),
                                onChanged: (e) => _v(context).setAgreed(e ?? false),
                                activeColor: const Color(0xffa63de5),
                              ),
                              const Expanded(
                                child: Text(
                                  "Үйлчилгээний нөхцөлийг зөвшөөрч байна",
                                  style: TextStyle(
                                    fontFamily: 'Mulish',
                                    color: Color(0xfff2f4f7),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _renderNext(context),
                        ],
                      ),
                      SizedBox(
                        height: MediaQuery.of(context).padding.bottom,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    return LayoutBuilder(
      builder: (context, constraint) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraint.maxHeight),
            child: IntrinsicHeight(
              child: Padding(
                padding: pagePadding(context),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: MediaQuery.of(context).padding.top + 80,
                    ),
                    const MongolText(
                      "ᠪᠥᠷᠢᠳᠬᠡᠭᠦᠯᠬᠦ",
                      style: TextStyle(
                        fontFamily: 'ClassicalMongolianDashitseden',
                        color: Color(0xffffffff),
                        fontSize: 26,
                        fontWeight: FontWeight.w400,
                        fontStyle: FontStyle.normal,
                      ),
                      textAlign: MongolTextAlign.center,
                    ),
                    h36(),
                    TextField(
                      onChanged: (e) => _v(context).setName(e),
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) => _v(context).markNameTouched(),
                      decoration: getInputDecoration(
                        'Нэр',
                        HeroIcons.user,
                        errorText: context.select((_Model v) => v.nameError),
                      ),
                      style: const TextStyle(
                        fontFamily: 'Mulish',
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                    h12(),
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
                    h12(),
                    TextField(
                      onChanged: (e) => _v(context).setPassword(e),
                      obscureText: true,
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) => _v(context).markPasswordTouched(),
                      decoration: getInputDecoration(
                        'Нууц үг',
                        HeroIcons.lockClosed,
                        errorText:
                            context.select((_Model v) => v.passwordError),
                      ),
                      style: const TextStyle(
                        fontFamily: 'Mulish',
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                    h12(),
                    TextField(
                      onChanged: (e) => _v(context).setPasswordConfirm(e),
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) =>
                          _v(context).markPasswordConfirmTouched(),
                      decoration: getInputDecoration(
                        'Нууц үг давтах',
                        HeroIcons.lockClosed,
                        errorText:
                            context.select((_Model v) => v.passwordConfirmError),
                      ),
                      style: const TextStyle(
                        fontFamily: 'Mulish',
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                    h12(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Checkbox(
                          value: context.select((_Model v) => v.agreed),
                          onChanged: (e) => _v(context).setAgreed(e ?? false),
                          activeColor: const Color(0xffa63de5),
                        ),
                        const Text(
                          "Agreement of terms",
                          style: TextStyle(
                            fontFamily: 'Mulish',
                            color: Color(0xfff2f4f7),
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            fontStyle: FontStyle.normal,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _renderNext(context),
                      ],
                    ),
                    SizedBox(
                      height: MediaQuery.of(context).padding.bottom,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _renderButtonRegister(BuildContext context) {
    final ready = context.select((_Model v) => v.isReady);
    final loading = context.select((_Model v) => v.loading);
    final button = TextButton(
      onPressed: (ready && !loading) ? () => _register(context) : null,
      child: Column(
        children: [
          HeroIcon(
            HeroIcons.chevronRight,
            style: HeroIconStyle.solid,
            color: Theme.of(context).textTheme.titleSmall?.color,
          ),
          h12(),
          MongolText(
            'ᠪᠥᠷᠢᠳᠬᠡᠭᠦᠯᠬᠦ',
            overflow: TextOverflow.fade,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontFamily: 'MongolianScript'),
          ),
        ],
      ),
    );

    if (!ready) return Opacity(opacity: 0.6, child: button);
    if (!loading) return button;
    return LoopAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.1, end: 0.5),
      duration: 1.seconds,
      builder: (context, value, child) => Opacity(opacity: value, child: child),
      child: button,
    );
  }

  void _register(BuildContext context) {
    final model = _v(context);
    model.markAllTouched();
    if (!model.isReady) return;
    model.register().then((value) {
      if (value.statusCode == 200) {
        onSuccess?.call();
        Navigator.of(context).pop();
        return;
      }

      try {
        final decoded = jsonDecode(value.body);
        if (decoded is Map<String, dynamic>) {
          _v(context).setErrors(decoded);
        }
      } catch (_) {}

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
    });
  }

  InputDecoration getInputDecoration(
    String hint,
    HeroIcons iconData, {
    String? errorText,
  }) {
    final hasError = errorText != null && errorText.isNotEmpty;
    final errorColor = const Color(0xffff6b6b);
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
      errorStyle: TextStyle(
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
        borderSide: BorderSide(color: errorColor, width: 1),
        borderRadius: BorderRadius.circular(24),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: errorColor, width: 1),
        borderRadius: BorderRadius.circular(24),
      ),
    );
  }

  Widget _renderNext(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    final ready = context.select((_Model v) => v.isReady);
    final disabled = loading || !ready;
    return GestureDetector(
      onTap: disabled ? null : () => _register(context),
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
                HeroIcon(HeroIcons.chevronRight, size: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
