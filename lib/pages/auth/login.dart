import 'package:flutter/material.dart';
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
      appBar: AppBar(),
      body: ChangeNotifierProvider(
        create: (_) => _Model(),
        builder: (context, _) => _renderBody(context),
      ),
    );
  }

  _Model _v(BuildContext context) => context.read<_Model>();

  Widget _renderBody(BuildContext context) {
    return Padding(
      padding: pagePadding(context),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          TextField(
            onChanged: (e) => _v(context).setUsername(e),
            decoration: InputDecoration(
              hintText: 'ᠨᠡᠪᠲᠡᠷᠡᠬᠦ ᠨᠡᠷ᠎ᠡ',
              hintStyle: TextStyle(
                fontFamily: 'MongolianScript',
                color: Theme.of(context).textTheme.bodyText1?.color,
              ),
            ),
          ),
          h24(),
          TextField(
            onChanged: (e) => _v(context).setPassword(e),
            obscureText: true,
            decoration: InputDecoration(
              hintText: 'ᠨᠢᠭᠤᠴᠠ ᠦᠭᠡ',
              hintStyle: TextStyle(
                fontFamily: 'MongolianScript',
                color: Theme.of(context).textTheme.bodyText1?.color,
              ),
            ),
          ),
          h24(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _renderButtonRegister(context),
              Container(),
              _renderButtonLogin(context),
            ],
          )
        ],
      ),
    );
  }

  Widget _renderButtonLogin(BuildContext context) {
    final ready = context.select((_Model v) => v.isReady);
    final loading = context.select((_Model v) => v.loading);
    final button = TextButton(
      onPressed: (ready && !loading) ? () => _login(context) : null,
      child: Column(
        children: [
          HeroIcon(
            HeroIcons.chevronRight,
            solid: true,
            color: Theme.of(context).textTheme.titleSmall?.color,
          ),
          h12(),
          MongolText(
            'ᠨᠡᠪᠲᠡᠷᠡᠬᠦ',
            overflow: TextOverflow.fade,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontFamily: 'MongolianScript'),
          ),
        ],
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
    return TextButton(
      onPressed: () => push(context, const RegisterPage()),
      child: Column(
        children: [
          HeroIcon(
            HeroIcons.plusSm,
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
  }

  void _login(BuildContext context) {
    _v(context).login().then((value) {
      if (value.statusCode == 200) {
        onSuccess?.call();
        Navigator.of(context).pop();
        return;
      }

      showDialog(
        context: context,
        builder: (context) => MongolAlertDialog(
          title: const MongolText(
            'ᠠᠯᠳᠠᠭ᠎ᠠ',
            style: TextStyle(fontFamily: 'MongolianScript'),
          ),
          content: const MongolText(
            'ᠲᠠᠨ ᠤ ᠨᠢᠭᠤᠴᠠ ᠦᠭᠡ ᠡᠰᠡᠪᠡᠯ ᠨᠡᠪᠲᠡᠷᠡᠬᠦ ᠨᠡᠷ᠎ᠡ ᠪᠤᠷᠤᠭᠤ ᠪᠠᠶᠢᠨ᠎ᠠ',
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
