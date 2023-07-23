import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/payment.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/views/loading.dart';
import 'package:heroicons/heroicons.dart';
import 'package:http/http.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:supercharged/supercharged.dart';

class _Model extends ChangeNotifier {
  String promo = '';
  bool loading = false;
  int index = 0;

  setIndex(int e) {
    index = e;
    notifyListeners();
  }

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

class PlanPage extends StatelessWidget {
  const PlanPage({
    this.promoCode,
    this.promoDiscount,
    super.key,
  });

  final String? promoCode;
  final int? promoDiscount;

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
            height: MediaQuery.of(context).padding.top,
          ),
          _renderTab(context),
          Expanded(child: _renderTabBody(context)),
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

  _Model _v(BuildContext context) {
    return context.read<_Model>();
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

  Widget _renderTab(BuildContext context) {
    final idx = context.select((_Model v) => v.index);
    if (idx == 0) {}

    return LayoutBuilder(builder: (context, constraints) {
      const style = TextStyle(
        fontFamily: 'Mulish',
        color: Color(0xfff2f2f2),
        fontSize: 14,
        fontWeight: FontWeight.w800,
        fontStyle: FontStyle.normal,
      );

      final decoration = BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xffffffff).withOpacity(0.2),
      );

      return GestureDetector(
        onTap: () => context.read<_Model>().setIndex(idx == 0 ? 1 : 0),
        child: Container(
          width: constraints.constrainWidth(),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: const Color(0xffffffff).withOpacity(0.2),
          ),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: idx == 0 ? decoration : null,
                  child: const Text(
                    "Төлбөр төлөх",
                    style: style,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: idx == 1 ? decoration : null,
                  child: const Text(
                    "Түүх",
                    style: style,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _renderTabBody(BuildContext context) {
    final idx = context.select((_Model v) => v.index);
    return AnimatedSwitcher(
      duration: 300.milliseconds,
      child: idx == 0 ? _renderTabOne(context) : _renderTabTwo(context),
    );
  }

  Widget _renderTabOne(BuildContext context) {
    return Container(
      key: const ValueKey(0),
      child: FutureBuilder(
        future: service<ApiService>().plans(),
        builder: (context, data) {
          final loading = data.connectionState != ConnectionState.done ||
              !data.hasData ||
              data.hasError;

          if (loading) {
            return const Padding(
              padding: EdgeInsets.only(top: 32),
              child: Loading(),
            );
          }

          final children = <Widget>[];
          final items = (data.data as List<Map<String, dynamic>>);
          for (var value in items) {
            children.addAll([
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 28,
                ),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xff9543f6),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if ((promoDiscount ?? 0) > 0)
                            Row(
                              children: [
                                Text(
                                  '${value['amount'] * 40 / 100}₮',
                                  style: const TextStyle(
                                    fontFamily: 'Mulish',
                                    color: Color(0x8ef2f2f2),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    fontStyle: FontStyle.normal,
                                  ),
                                ),
                                w12(),
                                Text(
                                  '${value['amount'] ?? 0}₮',
                                  style: const TextStyle(
                                    fontFamily: 'Mulish',
                                    color: Color(0xfff2f2f2),
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    fontStyle: FontStyle.normal,
                                  ),
                                ),
                              ],
                            ),
                          if ((promoDiscount ?? 0) == 0)
                            Text(
                              '${value['amount'] ?? 0}₮',
                              style: const TextStyle(
                                fontFamily: 'Mulish',
                                color: Color(0xfff2f2f2),
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                fontStyle: FontStyle.normal,
                              ),
                            ),
                          Text(
                            '${value['name_new'] ?? '-'}',
                            style: const TextStyle(
                              fontFamily: 'Mulish',
                              color: Color(0xfff2f2f2),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              fontStyle: FontStyle.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SvgPicture.asset('assets/icons/Group 48095927.svg'),
                  ],
                ),
              ),
              h24(),
            ]);
          }

          return Column(
            children: [
              h24(),
              ...children,
            ],
          );
        },
      ),
    );
  }

  Widget _renderTabTwo(BuildContext context) {
    return Container(
      key: const ValueKey(1),
      child: FutureBuilder(
        future: service<ApiService>().orders(),
        builder: (context, data) {
          final loading = data.connectionState != ConnectionState.done ||
              !data.hasData ||
              data.hasError;

          if (loading) {
            return const Padding(
              padding: EdgeInsets.only(top: 32),
              child: Loading(),
            );
          }

          final children = <Widget>[];
          final items = (data.data as List<Map<String, dynamic>>);
          for (var value in items) {
            children.addAll([
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${value['amount'] ?? 0}₮',
                          style: const TextStyle(
                            fontFamily: 'Mulish',
                            color: Color(0xfff2f2f2),
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.normal,
                          ),
                        ),
                        Text(
                          '${value['plan']['name_new'] ?? '-'}',
                          style: const TextStyle(
                            fontFamily: 'Mulish',
                            color: Color(0xfff2f2f2),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            fontStyle: FontStyle.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (value['created_at'] != null)
                    Text(
                      (value['created_at'])
                          .substring(0, 19)
                          .toString()
                          .replaceAll('T', ' '),
                      style: const TextStyle(
                        fontFamily: 'Mulish',
                        color: Color(0xfff2f2f2),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        fontStyle: FontStyle.normal,
                      ),
                    ),
                ],
              ),
              h20(),
              Container(
                height: 0.5,
                decoration: const BoxDecoration(color: Color(0x4cffffff)),
              ),
              h20(),
            ]);
          }

          return SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: 24 + MediaQuery.of(context).padding.bottom,
            ),
            scrollDirection: Axis.vertical,
            child: Scrollbar(
              child: Column(
                children: [
                  h24(),
                  ...children,
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
