import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/views/loading.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';

class _Model extends ChangeNotifier {
  Map<String, dynamic> order;

  bool checking = false;

  _Model(this.order);

  Future<void> check() {
    checking = true;
    notifyListeners();

    final api = service<ApiService>();
    return api.checkOrder(order['id']).then((value) {
      order = value!;
      return api.me();
    }).whenComplete(() {
      checking = false;
      notifyListeners();
    });
  }
}

class PaymentQrPage extends StatelessWidget {
  const PaymentQrPage({
    Key? key,
    required this.order,
  }) : super(key: key);

  final Map<String, dynamic> order;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => _Model(order),
      builder: (context, _) => _renderBody(context),
    );
  }

  Widget _renderBody(BuildContext context) {
    final bytes = base64Decode(order['data']['qr_image']);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.memory(bytes),
            h36(),
            _renderCheckButton(context),
          ],
        ),
      ),
    );
  }

  Widget _renderCheckButton(BuildContext context) {
    final checking = context.select((_Model v) => v.checking);
    if (checking) return const Loading();
    return MongolElevatedButton(
      onPressed: () {
        final model = context.read<_Model>();
        model.check().then((_) {
          if (model.order['status'] != 'paid') return;

          _showSuccess(context);
        });
      },
      child: const MongolText(
        'ᠰᠢᠯᠭᠠᠬᠤ',
        style: TextStyle(fontFamily: 'MongolianScript'),
      ),
    );
  }

  Future<void> _showSuccess(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return MongolAlertDialog(
          title: const MongolText(
            'ᠠᠮᠵᠢᠯᠲᠠᠲᠠᠢ',
            style: TextStyle(fontFamily: 'MongolianScript'),
          ),
          content: const MongolText(
            'ᠲᠠᠨ ᠤ ᠲᠥᠯᠦᠪᠦᠷᠢ ᠶᠢ ᠬᠦᠯᠢᠶᠡᠨ ᠠᠪᠤᠯ᠎ᠠ᠂ ᠪᠠᠶᠠᠷᠯᠠᠯ᠎ᠠ᠃',
            style: TextStyle(fontFamily: 'MongolianScript'),
          ),
          actions: <Widget>[
            TextButton(
              child: const MongolText(
                'ᠬᠠᠭᠠᠬᠤ',
                style: TextStyle(fontFamily: 'MongolianScript'),
              ),
              onPressed: () {
                popToRoot(context);
              },
            ),
          ],
        );
      },
    );
  }
}
