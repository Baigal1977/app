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
import 'package:supercharged/supercharged.dart';

class _Model extends ChangeNotifier {
  String name = '', email = '', password = '';
  bool loading = false;
  bool agreed = false;
  Map<String, dynamic> errors = {};

  bool get isReady =>
      name.isNotEmpty && email.isNotEmpty && password.isNotEmpty;

  Future<Response> register() {
    loading = true;
    notifyListeners();

    final api = service<ApiService>();
    return api.register(name, email, password).then((result) {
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

  void setName(String e) {
    name = e;
    notifyListeners();
  }

  void setEmail(String e) {
    email = e;
    notifyListeners();
  }

  void setPassword(String e) {
    password = e;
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
            top: MediaQuery.of(context).padding.top,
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
            padding: pagePadding(context),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraint.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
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
                      onChanged: (e) => _v(context).setEmail(e),
                      decoration: getInputDecoration(
                        '+86 139 1099 8888, user@mail, ...',
                        HeroIcons.phone,
                      ),
                    ),
                    h12(),
                    Row(
                      children: [
                        const Text(
                          "Үйлчилгээний нөхцөл",
                          style: TextStyle(
                            fontFamily: 'Mulish',
                            color: Color(0xfff2f4f7),
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            fontStyle: FontStyle.normal,
                          ),
                        ),
                        Checkbox(
                          value: context.select((_Model v) => v.agreed),
                          onChanged: (e) => _v(context).setAgreed(e ?? false),
                          activeColor: const Color(0xffa63de5),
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
                      height: MediaQuery.of(context).padding.bottom + 24,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    return SingleChildScrollView(
      padding: pagePadding(context),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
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
            "Бүртгүүлэх",
            style: TextStyle(
              fontFamily: 'Mulish',
              color: Color(0xffffffff),
              fontSize: 26,
              fontWeight: FontWeight.w800,
              fontStyle: FontStyle.normal,
            ),
          ),
          TextField(
            onChanged: (e) => _v(context).setEmail(e),
            decoration: getInputDecoration(
              '+86 139 1099 8888',
              HeroIcons.phone,
            ),
          ),
          h24(),
          // TextField(
          //   onChanged: (e) => _v(context).setEmail(e),
          //   decoration: InputDecoration(
          //     hintText: 'Email',
          //     hintStyle: const TextStyle(
          //       fontFamily: 'MongolianScript',
          //       color: Colors.grey,
          //     ),
          //     errorText: context.select((_Model v) =>
          //         v.errors['errors']?['email'] != null ? '' : null),
          //     border: const UnderlineInputBorder(
          //         borderSide: BorderSide(color: Color(0xff5664e2), width: 1)),
          //     enabledBorder: const UnderlineInputBorder(
          //         borderSide: BorderSide(color: Color(0xff5664e2), width: 1)),
          //   ),
          //   style: TextStyle(color: isLight ? Colors.black : Colors.white),
          // ),
          // h24(),
          // TextField(
          //   onChanged: (e) => _v(context).setPassword(e),
          //   obscureText: true,
          //   decoration: InputDecoration(
          //     hintText: 'ᠨᠢᠭᠤᠴᠠ ᠦᠭᠡ',
          //     hintStyle: const TextStyle(
          //       fontFamily: 'MongolianScript',
          //       color: Colors.grey,
          //     ),
          //     errorText: context.select((_Model v) =>
          //         v.errors['errors']?['password'] != null ? '' : null),
          //     border: const UnderlineInputBorder(
          //         borderSide: BorderSide(color: Color(0xff5664e2), width: 1)),
          //     enabledBorder: const UnderlineInputBorder(
          //         borderSide: BorderSide(color: Color(0xff5664e2), width: 1)),
          //   ),
          //   style: TextStyle(color: isLight ? Colors.black : Colors.white),
          // ),
          // h24(),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.end,
          //   crossAxisAlignment: CrossAxisAlignment.start,
          //   children: [
          //     // _renderButtonLogin(context),
          //     // Container(),
          //     _renderButtonRegister(context),
          //   ],
          // )
        ],
      ),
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
            solid: true,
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
    return LoopAnimation<double>(
      tween: 0.1.tweenTo(0.5),
      duration: 1.seconds,
      builder: (context, child, value) => Opacity(opacity: value, child: child),
      child: button,
    );
  }

  void _register(BuildContext context) {
    _v(context).register().then((value) {
      if (value.statusCode == 200) {
        onSuccess?.call();
        Navigator.of(context).pop();
        return;
      }

      _v(context).setErrors(jsonDecode(value.body));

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
            "ᠲᠠᠨ ᠤ᠋ ᠣᠷᠤᠭᠤᠯᠤᠭᠰᠠᠨ ᠮᠡᠳᠡᢉᠡᠯᠡᠯ\nᠪᠤᠷᠤᠭᠤ ᠪᠠᠶᠢᠨ᠎ᠠ᠃",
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
                "ᠣᠶᠢᠯᠠᠭᠠᠯᠤᠭ᠎ᠠ",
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

  InputDecoration getInputDecoration(String hint, HeroIcons iconData) {
    return InputDecoration(
      isCollapsed: true,
      contentPadding: const EdgeInsets.symmetric(
        vertical: 8,
        horizontal: 20,
      ).copyWith(bottom: 14),
      hintText: hint,
      suffix: Transform.translate(
        offset: const Offset(0, 4),
        child: HeroIcon(iconData, size: 20),
      ),
      suffixIconConstraints: const BoxConstraints(minHeight: 0, minWidth: 0),
      fillColor: Colors.white.withOpacity(0.1),
      filled: true,
      border: OutlineInputBorder(
        borderSide: BorderSide(
          color: Colors.white.withOpacity(0.15),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: Colors.white.withOpacity(0.15),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: Colors.white.withOpacity(0.3),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
    );
  }

  Widget _renderNext(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    final agreed = context.select((_Model v) => v.agreed);
    return GestureDetector(
      onTap: (loading | !agreed) ? null : () => _register(context),
      child: AnimatedOpacity(
        opacity: (loading | !agreed) ? 0.3 : 1.0,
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
