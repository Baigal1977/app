import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/components/nav_bar.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/models/app.dart';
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
import 'package:supercharged/supercharged.dart';
import 'package:provider/provider.dart';

class _Model extends ChangeNotifier {
  String username = '', password = '';

  bool loading = false;

  bool get isReady => username.isNotEmpty && password.isNotEmpty;

  Future<Response> login() {
    loading = true;
    notifyListeners();

    final api = service<ApiService>();
    return api.login(username, password).whenComplete(() {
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

  void setUsername(String e) {
    username = e;
    notifyListeners();
  }

  void setPassword(String e) {
    password = e;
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
              onChanged: (e) => _v(context).setUsername(e),
              decoration: getInputDecoration(
                '+86 139 1099 8888',
                HeroIcons.phone,
              ),
            ),
            h24(),
            TextField(
              onChanged: (e) => _v(context).setPassword(e),
              obscureText: true,
              decoration: getInputDecoration('******', HeroIcons.eye),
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
            onChanged: (e) => _v(context).setUsername(e),
            decoration: getInputDecoration(
              '+86 139 1099 8888',
              HeroIcons.phone,
            ),
          ),
          h24(),
          TextField(
            onChanged: (e) => _v(context).setPassword(e),
            obscureText: true,
            decoration: getInputDecoration('******', HeroIcons.eye),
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
        ],
      ),
    );
  }

  Widget _renderButtonLogin(BuildContext context) {
    final ready = context.select((_Model v) => v.isReady);
    final loading = context.select((_Model v) => v.loading);
    final horizontal = context.select((AppModel v) => v.directionHorizontal);

    final button = TextButton(
      onPressed: (ready && !loading) ? () => _login(context) : null,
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

    if (!loading) return button;
    return LoopAnimation<double>(
      tween: 0.1.tweenTo(0.5),
      duration: 1.seconds,
      builder: (context, child, value) => Opacity(opacity: value, child: child),
      child: button,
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

  void _login(BuildContext context) {
    _v(context).login().then((value) {
      if (value.statusCode == 200) {
        onSuccess?.call();
        Navigator.of(context).pop();
        return;
      }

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
    return GestureDetector(
      onTap: loading ? null : () => _login(context),
      child: AnimatedOpacity(
        opacity: loading ? 0.1 : 1.0,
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
