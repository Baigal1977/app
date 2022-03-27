import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:karaoke/helpers/navigation.dart';
import 'package:karaoke/helpers/ui.dart';
import 'package:karaoke/pages/register.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';

class _Model extends ChangeNotifier {
  String username = '', password = '';

  bool get isReady => username.isNotEmpty && password.isNotEmpty;

  void login() {}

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
  const LoginPage({Key? key}) : super(key: key);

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
          TextField(onChanged: (e) => _v(context).setUsername(e)),
          h24(),
          TextField(onChanged: (e) => _v(context).setPassword(e), obscureText: true),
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
    return TextButton(
      onPressed: context.select((_Model v) => v.isReady) ? () => _v(context).login() : null,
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
}
