import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/payment_qr.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/views/loading.dart';
import 'package:heroicons/heroicons.dart';
import 'package:http/http.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:gerkaraoke/helpers/ext.dart';

class _Model extends ChangeNotifier {
  String promo = '';
  bool loading = false;
  int index = 0;

  int? selectedPlanId;
  bool creatingOrder = false;
  Map<String, dynamic>? order;

  setIndex(int e) {
    index = e;
    notifyListeners();
  }

  setPromo(String e) {
    promo = e;
    notifyListeners();
  }

  void setSelectedPlanId(int e) {
    selectedPlanId = e;
    notifyListeners();
  }

  Future<Map<String, dynamic>?> createOrder({String? promo}) {
    final planId = selectedPlanId;
    if (planId == null || creatingOrder) return Future.value(null);

    creatingOrder = true;
    notifyListeners();

    // Prefer the code passed in from PromoPage; fall back to the in-page field.
    final effectivePromo =
        (promo != null && promo.isNotEmpty) ? promo : this.promo;
    final api = service<ApiService>();
    return api.createOrder(planId, promo: effectivePromo).whenComplete(() {
      creatingOrder = false;
      notifyListeners();
    }).then((value) {
      order = value;
      return value;
    });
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
    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    if (!horizontal) return _renderBodyVertical(context);

    final idx = context.select((_Model v) => v.index);
    return Container(
      padding: pagePadding(context),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: MediaQuery.of(context).padding.top + 24,
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 16, left: 4),
            child: Text(
              idx == 0 ? 'Төрөл сонгох' : 'Түүх',
              style: const TextStyle(
                fontFamily: 'Mulish',
                color: Color(0xfff2f2f2),
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          _renderTab(context),
          Expanded(child: _renderTabBody(context)),
        ],
      ),
    );
  }

  // ─── Mongol-bichig (vertical) variant ─────────────────────────────────────
  //
  // Bichig subscriptions are paid through WeChat (Cyrillic → QPay), and the
  // whole page follows the vertical-script layout like the profile/login
  // bichig variants. Strings reuse vocabulary already approved elsewhere in
  // the app ('ᠲᠥᠯᠦᠪᠦᠷᠢ ᠶ᠋ᠢᠨ ᠮᠡᠳᠡᢉᠡᠯᠡᠯ' profile card, 'ᠲᠥᠯᠥᠪᠦᠷᠢ ᠤᠯᠭᠤᠬᠤ' old
  // payment page). Final-a is written with a regular space, never U+180E.

  static const _bichigFont = 'ClassicalMongolianDashitseden';

  Widget _renderBodyVertical(BuildContext context) {
    final idx = context.select((_Model v) => v.index);
    return Padding(
      padding: pagePadding(context).copyWith(
        top: MediaQuery.of(context).padding.top + 24,
        bottom: MediaQuery.of(context).padding.bottom + 24,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const MongolText(
            'ᠲᠥᠯᠦᠪᠦᠷᠢ ᠶ᠋ᠢᠨ ᠮᠡᠳᠡᢉᠡᠯᠡᠯ',
            style: TextStyle(
              fontFamily: _bichigFont,
              color: Color(0xfff2f2f2),
              fontSize: 22,
              fontWeight: FontWeight.w400,
            ),
          ),
          w20(),
          _renderTabVertical(context),
          w20(),
          Expanded(
            child: AnimatedSwitcher(
              duration: 300.milliseconds,
              child: idx == 0
                  ? _renderTabOneVertical(context)
                  : _renderTabTwoVertical(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _renderTabVertical(BuildContext context) {
    final idx = context.select((_Model v) => v.index);

    const style = TextStyle(
      fontFamily: _bichigFont,
      color: Color(0xfff2f2f2),
      fontSize: 15,
      fontWeight: FontWeight.w400,
    );

    final decoration = BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      color: const Color(0xffffffff).withOpacity(0.2),
    );

    return GestureDetector(
      onTap: () => context.read<_Model>().setIndex(idx == 0 ? 1 : 0),
      child: Container(
        height: 340,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: const Color(0xffffffff).withOpacity(0.2),
        ),
        child: Column(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                alignment: Alignment.center,
                decoration: idx == 0 ? decoration : null,
                // "Төлбөр төлөх"
                child: const MongolText(
                  'ᠲᠥᠯᠥᠪᠦᠷᠢ ᠤᠯᠭᠤᠬᠤ',
                  style: style,
                  textAlign: MongolTextAlign.center,
                ),
              ),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                alignment: Alignment.center,
                decoration: idx == 1 ? decoration : null,
                // "Түүх"
                child: const MongolText(
                  'ᠲᠡᠦᢈᠡ',
                  style: style,
                  textAlign: MongolTextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// "N ᠰᠠᠷ ᠠ ᠶ᠋ᠢᠨ ᠡᠷᢈᠡ" (N сарын эрх) with Mongolian digits U+1810–1819.
  /// Falls back to the plan name when duration is missing.
  String _planSubtitleBichig(Map plan) {
    final duration = plan['duration'];
    int? months;
    if (duration is int) months = duration;
    if (duration is num) months = duration.toInt();
    if (duration is String) months = int.tryParse(duration);

    if (months == null || months <= 0) return _planName(plan);
    final digits = months
        .toString()
        .split('')
        .map((c) => String.fromCharCode(0x1810 + (c.codeUnitAt(0) - 0x30)))
        .join();
    return '$digits ᠰᠠᠷ ᠠ ᠶ᠋ᠢᠨ ᠡᠷᢈᠡ';
  }

  Widget _renderTabOneVertical(BuildContext context) {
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
              padding: EdgeInsets.only(left: 32),
              child: Loading(),
            );
          }

          final items = (data.data as List<Map<String, dynamic>>);
          final selectedPlanId = context.select((_Model v) => v.selectedPlanId);

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final value in items) ...[
                  _renderPlanCardVertical(context, value, selectedPlanId),
                  w20(),
                ],
                _renderPayButtonVertical(context),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _renderPlanCardVertical(
    BuildContext context,
    Map<String, dynamic> value,
    int? selectedPlanId,
  ) {
    final planId = value['id'] as int?;
    final isSelected = planId != null && planId == selectedPlanId;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: planId == null
          ? null
          : () => context.read<_Model>().setSelectedPlanId(planId),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xff9543f6).withOpacity(0.18)
              : Colors.transparent,
          border: Border.all(
            color: const Color(0xff9543f6),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${value['amount'] ?? 0}₮',
              style: const TextStyle(
                fontFamily: 'Mulish',
                color: Color(0xfff2f2f2),
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            h12(),
            SizedBox(
              height: 170,
              child: MongolText(
                _planSubtitleBichig(value),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: _bichigFont,
                  color: Color(0xfff2f2f2),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            h12(),
            isSelected
                ? const HeroIcon(
                    HeroIcons.checkCircle,
                    style: HeroIconStyle.solid,
                    color: Color(0xff9543f6),
                    size: 28,
                  )
                : SvgPicture.asset('assets/icons/Group 48095927.svg'),
          ],
        ),
      ),
    );
  }

  Widget _renderPayButtonVertical(BuildContext context) {
    final selectedPlanId = context.select((_Model v) => v.selectedPlanId);
    final creating = context.select((_Model v) => v.creatingOrder);
    final disabled = selectedPlanId == null || creating;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Opacity(
          opacity: disabled ? 0.4 : 1.0,
          child: GestureDetector(
            onTap: disabled ? null : () => _onPay(context),
            child: Container(
              width: 64,
              height: 233,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xff9747ff), Color(0xff830276)],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: creating
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const MongolText(
                      'ᠲᠥᠯᠥᠪᠦᠷᠢ ᠤᠯᠭᠤᠬᠤ',
                      style: TextStyle(
                        fontFamily: _bichigFont,
                        color: Color(0xfff2f4f7),
                        fontSize: 18,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
            ),
          ),
        ),
        h12(),
        // Brand name stays Latin/horizontal — bichig orders go through the
        // WeChat QPay terminal (Cyrillic mode pays via plain QPay).
        const Text(
          'WeChat Pay',
          style: TextStyle(
            fontFamily: 'Mulish',
            color: Color(0xccf2f4f7),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _renderTabTwoVertical(BuildContext context) {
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
              padding: EdgeInsets.only(left: 32),
              child: Loading(),
            );
          }

          final items = (data.data as List<Map<String, dynamic>>);
          if (items.isEmpty) {
            return const Padding(
              padding: EdgeInsets.only(left: 32),
              child: Text(
                'Төлбөрийн түүх алга байна.',
                style: TextStyle(
                  fontFamily: 'Mulish',
                  color: Color(0x99f2f2f2),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final value in items) ...[
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${value['amount'] ?? 0}₮',
                        style: const TextStyle(
                          fontFamily: 'Mulish',
                          color: Color(0xfff2f2f2),
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      h12(),
                      SizedBox(
                        height: 170,
                        child: MongolText(
                          value['plan'] is Map
                              ? _planSubtitleBichig(value['plan'] as Map)
                              : '-',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: _bichigFont,
                            color: Color(0xfff2f2f2),
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      h12(),
                      if (value['created_at'] != null)
                        Text(
                          _formatRange(
                            value['created_at'] as String?,
                            value['valid_until'] as String?,
                          ),
                          style: const TextStyle(
                            fontFamily: 'Mulish',
                            color: Color(0xccf2f2f2),
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                  w16(),
                  Container(
                    width: 0.5,
                    height: 240,
                    color: const Color(0x4cffffff),
                  ),
                  w16(),
                ],
              ],
            ),
          );
        },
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
            "ᠣᠶᠢᠯᠠᠭᠠᠯᠤᠭ ᠠ",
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
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          alignment: Alignment.topLeft,
          children: <Widget>[
            ...previousChildren,
            if (currentChild != null) currentChild,
          ],
        );
      },
      child: idx == 0 ? _renderTabOne(context) : _renderTabTwo(context),
    );
  }

  String _planName(Map plan) {
    String? pick(dynamic v) {
      if (v == null) return null;
      final s = v.toString().trim();
      if (s.isEmpty || s == '-') return null;
      return s;
    }

    return pick(plan['name_new']) ??
        pick(plan['name']) ??
        pick(plan['title']) ??
        pick(plan['description']) ??
        '-';
  }

  /// Mockup-shape subtitle: "1 сарын хязгааргүй эрх". Derived from the
  /// `duration` field exposed by `/plans` (`Plan.durationMonths` on the API
  /// side) so it stays correct when an admin renames a plan. Falls back to the
  /// raw name if duration is missing or zero.
  String _planSubtitle(Map plan) {
    final duration = plan['duration'];
    int? months;
    if (duration is int) months = duration;
    if (duration is num) months = duration.toInt();
    if (duration is String) months = int.tryParse(duration);

    if (months != null && months > 0) {
      return '$months сарын хязгааргүй эрх';
    }
    return _planName(plan);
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
          final selectedPlanId = context.select((_Model v) => v.selectedPlanId);
          for (var value in items) {
            final planId = value['id'] as int?;
            final isSelected =
                planId != null && planId == selectedPlanId;
            children.addAll([
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: planId == null
                    ? null
                    : () => context.read<_Model>().setSelectedPlanId(planId),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 28,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xff9543f6).withOpacity(0.18)
                        : Colors.transparent,
                    border: Border.all(
                      color: const Color(0xff9543f6),
                      width: isSelected ? 2 : 1,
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
                              _planSubtitle(value),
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
                      isSelected
                          ? const HeroIcon(
                              HeroIcons.checkCircle,
                              style: HeroIconStyle.solid,
                              color: Color(0xff9543f6),
                              size: 28,
                            )
                          : SvgPicture.asset('assets/icons/Group 48095927.svg'),
                    ],
                  ),
                ),
              ),
              h24(),
            ]);
          }

          return SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: 24 + MediaQuery.of(context).padding.bottom,
            ),
            child: Column(
              children: [
                h24(),
                ...children,
                _renderPayButton(context),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _renderPayButton(BuildContext context) {
    final selectedPlanId = context.select((_Model v) => v.selectedPlanId);
    final creating = context.select((_Model v) => v.creatingOrder);
    final disabled = selectedPlanId == null || creating;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: disabled ? null : () => _onPay(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xff9543f6),
          disabledBackgroundColor: const Color(0xff9543f6).withOpacity(0.3),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        child: creating
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Text(
                'QPay-аар төлөх',
                style: TextStyle(
                  fontFamily: 'Mulish',
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
      ),
    );
  }

  void _onPay(BuildContext context) {
    final model = context.read<_Model>();
    model.createOrder(promo: promoCode).then((order) {
      if (!context.mounted) return;
      if (order == null || order['data'] == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Төлбөр үүсгэхэд алдаа гарлаа. Дахин оролдоно уу.',
              style: TextStyle(fontFamily: 'Mulish'),
            ),
            backgroundColor: Color(0xffb91c1c),
          ),
        );
        return;
      }
      push(context, PaymentQrPage(order: order));
    });
  }

  String _formatRange(String? start, String? end) {
    String fmt(String iso) {
      final dt = DateTime.tryParse(iso);
      if (dt == null) return iso.substring(0, 10);
      String pad(int n) => n.toString().padLeft(2, '0');
      return '${dt.year}/${pad(dt.month)}/${pad(dt.day)}';
    }

    if (start == null) return '';
    if (end == null) return fmt(start);
    return '${fmt(start)} - ${fmt(end)}';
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
          if (items.isEmpty) {
            return const Padding(
              padding: EdgeInsets.only(top: 48),
              child: Center(
                child: Text(
                  'Төлбөрийн түүх алга байна.',
                  style: TextStyle(
                    fontFamily: 'Mulish',
                    color: Color(0x99f2f2f2),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          }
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
                          value['plan'] is Map
                              ? _planSubtitle(value['plan'] as Map)
                              : '-',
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
                      _formatRange(
                        value['created_at'] as String?,
                        value['valid_until'] as String?,
                      ),
                      style: const TextStyle(
                        fontFamily: 'Mulish',
                        color: Color(0xccf2f2f2),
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
