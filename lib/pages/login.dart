import 'package:flutter/material.dart';
import 'package:karaoke/helpers/ui.dart';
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
          ElevatedButton(
            onPressed: context.select((_Model v) => v.isReady) ? () => _v(context).login() : null,
            child: const Text('Нэвтрэх'),
          ),
        ],
      ),
    );
  }
}
