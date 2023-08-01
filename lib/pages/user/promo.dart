import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/user/plan.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:heroicons/heroicons.dart';
import 'package:http/http.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:supercharged/supercharged.dart';

class _Model extends ChangeNotifier {
  String promo = '';
  bool loading = false;

  setPromo(String e) {
    promo = e;
    notifyListeners();
  }

  Future<Response> send() {
    loading = true;
    notifyListeners();

    final api = service<ApiService>();
    return api.promo(promo).then((result) {
      loading = false;
      notifyListeners();

      info(result.statusCode);
      info(result.body);

      return result;
    });
  }
}

class PromoPage extends StatelessWidget {
  const PromoPage({super.key});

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
        builder: (context, _) => Consumer<AppModel>(
          builder: (context, model, _) => BackgroundImage(
            child: _renderBody(context),
          ),
        ),
      ),
    );
  }

  Widget _renderBody(BuildContext context) {
    return Container(
      padding: pagePadding(context),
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
            "Промо код",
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
            onChanged: (e) => _v(context).setPromo(e),
            decoration: getInputDecoration('', HeroIcons.currencyDollar),
          ),
          h12(),
          const Spacer(),
          h12(),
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
    );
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
      onTap: loading ? null : () => _next(context),
      child: AnimatedOpacity(
        opacity: loading ? 0.3 : 1.0,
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

  _Model _v(BuildContext context) {
    return context.read<_Model>();
  }

  void _next(BuildContext context) {
    _v(context).send().then((value) {
      final success = value.statusCode == 200;
      if (success) {
        final map = jsonDecode(value.body) as Map<String, dynamic>;
        push(
          context,
          PlanPage(promoCode: map['code'], promoDiscount: map['discount']),
        );
        return;
      }

      final horizontal = context.read<AppModel>().directionHorizontal;

      late Widget dialog;
      if (horizontal) {
        dialog = _dialogNew(
          context,
          success ? 'Амжилттай' : 'Анхаар',
          success
              ? 'Таны оруулсан промо код амжилттай.'
              : 'Таны оруулсан мэдээлэл буруу байна. Дахин шалгаад оруулна уу.',
        );
      } else {
        dialog = _dialog(
          context,
          success
              ? 'ᠲᠠᠨ ᠤ ᠣᠷᠣᠭᠤᠯᠤᠭᠰᠠᠨ ᠫᠷᠣᠮᠣ ᠺᠣᠳ᠋ ᠠᠮᠵᠢᠯᠲᠠ ᠲᠠᠢ᠃'
              : 'ᠲᠠᠨ ᠤ᠋ ᠣᠷᠤᠭᠤᠯᠤᠭᠰᠠᠨ ᠮᠡᠳᠡᢉᠡᠯᠡᠯ\nᠪᠤᠷᠤᠭᠤ ᠪᠠᠶᠢᠨ᠎ᠠ᠃',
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

  Widget _dialogNew(BuildContext context, String title, String content) {
    return AlertDialog(
      backgroundColor: const Color(0x231830b8),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(21)),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Mulish',
          color: Color(0xfff2f4f7),
          fontSize: 22,
          fontWeight: FontWeight.w900,
          fontStyle: FontStyle.normal,
        ),
        textAlign: TextAlign.center,
      ),
      content: Text(
        content,
        style: const TextStyle(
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
  }

  Widget _dialog(BuildContext context, String content) {
    return MongolAlertDialog(
      backgroundColor: const Color(0x231830b8),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(21)),
      ),
      content: MongolText(
        content,
        style: const TextStyle(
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
}
