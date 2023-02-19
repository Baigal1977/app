import 'dart:convert';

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
  Map<String, dynamic> errors = {};

  bool get isReady => name.isNotEmpty && email.isNotEmpty && password.isNotEmpty;

  Future<Response> register() {
    loading = true;
    notifyListeners();

    final api = service<ApiService>();
    return api.register(name, email, password).then((result) {
      info(result.statusCode);
      return result;
    }).then((result) {
      if (result.statusCode != 204) {
        loading = false;
        notifyListeners();
      }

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
      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(80.0),
        child: BackNavBar(),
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
    final isLight = context.select((AppModel v) => v.isLight);
    return SingleChildScrollView(
      padding: pagePadding(context),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 120),
          TextField(
            onChanged: (e) => _v(context).setName(e),
            decoration: InputDecoration(
              hintText: 'ᠨᠡᠷᠡ',
              hintStyle: const TextStyle(
                fontFamily: 'MongolianScript',
                color: Colors.grey,
              ),
              errorText: context.select((_Model v) => v.errors['errors']?['name'] != null ? '' : null),
              border: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xff5664e2), width: 1)),
              enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xff5664e2), width: 1)),
            ),
            style: TextStyle(color: isLight ? Colors.black : Colors.white),
          ),
          h24(),
          TextField(
            onChanged: (e) => _v(context).setEmail(e),
            decoration: InputDecoration(
              hintText: 'Email',
              hintStyle: const TextStyle(
                fontFamily: 'MongolianScript',
                color: Colors.grey,
              ),
              errorText: context.select((_Model v) => v.errors['errors']?['email'] != null ? '' : null),
              border: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xff5664e2), width: 1)),
              enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xff5664e2), width: 1)),
            ),
            style: TextStyle(color: isLight ? Colors.black : Colors.white),
          ),
          h24(),
          TextField(
            onChanged: (e) => _v(context).setPassword(e),
            obscureText: true,
            decoration: InputDecoration(
              hintText: 'ᠨᠢᠭᠤᠴᠠ ᠦᠭᠡ',
              hintStyle: const TextStyle(
                fontFamily: 'MongolianScript',
                color: Colors.grey,
              ),
              errorText: context.select((_Model v) => v.errors['errors']?['password'] != null ? '' : null),
              border: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xff5664e2), width: 1)),
              enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xff5664e2), width: 1)),
            ),
            style: TextStyle(color: isLight ? Colors.black : Colors.white),
          ),
          h24(),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // _renderButtonLogin(context),
              // Container(),
              _renderButtonRegister(context),
            ],
          )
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
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontFamily: 'MongolianScript'),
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
      if (value.statusCode == 204) {
        onSuccess?.call();
        Navigator.of(context).pop();
        return;
      }

      _v(context).setErrors(jsonDecode(value.body));

      showDialog(
        context: context,
        builder: (context) => MongolAlertDialog(
          title: const MongolText(
            'ᠠᠯᠳᠠᠭ᠎ᠠ',
            style: TextStyle(fontFamily: 'MongolianScript'),
          ),
          content: const MongolText(
            'ᠣᠷᠣᠭᠤᠯᠤᠭᠰᠠᠨ ᠮᠡᠳᠡᠭᠡᠯᠡᠯ ᠠᠯᠳᠠᠭ᠎ᠠ ᠲᠠᠢ ᠪᠠᠶᠢᠨ᠎ᠠ',
            style: TextStyle(fontFamily: 'MongolianScript'),
          ),
          actions: [
            MongolTextButton(
              child: MongolText(
                'ᠬᠠᠭᠠᠬᠤ',
                style: Theme.of(context).textTheme.bodyText1?.copyWith(fontFamily: 'MongolianScript'),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      );
    });
  }
}
