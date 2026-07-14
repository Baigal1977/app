import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/payment_guard.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/auth/login.dart';
import 'package:gerkaraoke/pages/auth/register.dart';
import 'package:gerkaraoke/pages/payment.dart';
import 'package:heroicons/heroicons.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:gerkaraoke/helpers/ext.dart';

class _Model extends ChangeNotifier {}

class UserPage extends StatelessWidget with RouteAware {
  const UserPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => _Model(),
      builder: (context, _) => Scaffold(
        extendBodyBehindAppBar: true,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(80.0),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top,
                ),
                child: IconButton(
                  onPressed: () => pop(context),
                  icon: const Icon(Icons.arrow_back),
                  color: const Color(0xff5c6bef),
                ),
              )
            ],
          ),
        ),
        body: Consumer<AppModel>(
          builder: (context, model, _) => BackgroundImage(
            child: AnimatedSwitcher(
              duration: 300.milliseconds,
              child: _renderBody(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _renderBody(BuildContext context) {
    final me = context.select((AppModel v) => v.me);
    if (me == null) return _renderAuth(context);

    return Container(
      padding: pagePadding(context),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          h24(),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const HeroIcon(HeroIcons.envelope,
                  style: HeroIconStyle.solid, color: Color(0xff5c6bef)),
              w12(),
              Text('${me['email']}'),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const HeroIcon(HeroIcons.userCircle,
                  style: HeroIconStyle.solid, color: Color(0xff5c6bef)),
              w12(),
              Text('${me['name']}'),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const HeroIcon(HeroIcons.calendar,
                  style: HeroIconStyle.solid, color: Color(0xff5c6bef)),
              w12(),
              // Expiry of the ACTIVE script mode's subscription — Cyrillic and
              // bichig windows are separate products.
              Text(me[validUntilKey(context.read<AppModel>())] == null
                  ? '-'
                  : '${DateTime.parse(me[validUntilKey(context.read<AppModel>())]).toLocal()}'),
            ],
          ),
          h36(),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _renderLogout(context),
              if (showPurchaseUI) _renderPurchase(context),
            ],
          )
        ],
      ),
    );
  }

  Widget _renderAuth(BuildContext context) {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const MongolText(
            'ᠲᠠ ᠨᠡᠪᠲᠡᠷᠡᠨ ᠣᠷᠣᠭᠰᠠᠨ ᠢᠶᠠᠷ ᠪᠦᠬᠦ\nᠳᠠᠭᠤᠤ ᠶᠢ ᠳᠠᠭᠤᠯᠠᠬᠤ ᠪᠣᠯᠤᠮᠵᠢ ᠲᠠᠢ ᠪᠣᠯᠤᠨ ᠠ',
            style: TextStyle(fontFamily: 'MongolianScript'),
            textAlign: MongolTextAlign.center,
          ),
          w24(),
          MongolElevatedButton(
            onPressed: () => push(context, const LoginPage()),
            child: const MongolText(
              'ᠨᠡᠪᠲᠡᠷᠡᠬᠦ',
              style: TextStyle(fontFamily: 'MongolianScript'),
            ),
          ),
          w24(),
          MongolElevatedButton(
            onPressed: () => push(context, const RegisterPage()),
            child: const MongolText(
              'ᠪᠥᠷᠢᠳᠬᠡᠭᠦᠯᠬᠦ',
              style: TextStyle(fontFamily: 'MongolianScript'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _renderLogout(BuildContext context) {
    return MongolElevatedButton(
      onPressed: () => context.read<AppModel>().logout(),
      child: const MongolText(
        'ᠭᠠᠷᠬᠤ',
        style: TextStyle(fontFamily: 'MongolianScript'),
      ),
    );
  }

  Widget _renderPurchase(BuildContext context) {
    return MongolElevatedButton(
      onPressed: () => push(context, const PaymentPage()),
      child: const MongolText(
        'ᠬᠤᠭᠤᠴᠠᠭ ᠠ ᠰᠤᠩᠭᠠᠬᠤ',
        style: TextStyle(fontFamily: 'MongolianScript'),
      ),
    );
  }
}
