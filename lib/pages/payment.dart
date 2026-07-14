import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/pages/payment_qr.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/views/loading.dart';
import 'package:heroicons/heroicons.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' as intl;

class _Model extends ChangeNotifier {
  bool loading = true;
  bool creatingOrder = false;

  int _currentIdx = 1;

  Map<String, dynamic>? order;

  int get currentIdx => _currentIdx;

  set currentIdx(int e) {
    _currentIdx = e;
    notifyListeners();
  }

  late List<Map<String, dynamic>> plans;

  _Model() {
    final api = service<ApiService>();
    api.plans().then((response) {
      plans = response;
    }).whenComplete(() {
      loading = false;
      notifyListeners();
    });
  }

  Future<void> createOrder() {
    if (creatingOrder) return Future.value();

    creatingOrder = true;
    notifyListeners();

    final planId = plans[currentIdx]['id'] as int;
    final api = service<ApiService>();
    return api.createOrder(planId).then((value) {
      order = value;
      creatingOrder = false;
      notifyListeners();
    });
  }
}

class PaymentPage extends StatelessWidget {
  const PaymentPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => _Model(),
      builder: (context, _) => Scaffold(
        appBar: AppBar(),
        body: _renderBody(context),
      ),
    );
  }

  static Route<Object?> _dialogBuilder(BuildContext context, Object? arguments) {
    if (arguments == null) {
      return DialogRoute<void>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          content: Column(
            children: const [],
          ),
        ),
      );
    }

    final order = arguments as Map<String, dynamic>?;
    if (order == null) {
      return DialogRoute<void>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          content: Column(
            children: const [],
          ),
        ),
      );
    }

    final bytes = base64Decode(order['data']['qr_image']);
    return DialogRoute<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        content: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.memory(bytes),
            h36(),
            MongolElevatedButton(
              onPressed: () {},
              child: const MongolText(
                'ᠰᠢᠯᠭᠠᠬᠤ',
                style: TextStyle(fontFamily: 'MongolianScript'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _renderBody(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Loading();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(pagePaddingVal),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            MongolText(
              'ᠬᠤᠭᠤᠴᠠᠭ ᠠ\nᠳᠠᠭᠤᠰᠤᠭᠰᠠᠨ\nᠲᠤᠯᠠ\nᠳᠠᠬᠢᠨ\nᠰᠤᠩᠭᠠᠨ ᠠ\nᠤᠤ',
              textAlign: MongolTextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontFamily: 'MongolianScript'),
            ),
            h24(),
            _renderPlans(context),
            h24(),
            _renderPayButton(context),
          ],
        ),
      ),
    );
  }

  Widget _renderPlans(BuildContext context) {
    final plans = context.select((_Model v) => v.plans);
    return Row(
      children: plans.asMap().entries.map((e) => Expanded(child: _renderPlan(context, e.value, e.key))).toList(),
    );
  }

  Widget _renderPlan(BuildContext context, Map<String, dynamic> e, int idx) {
    final currentIdx = context.select((_Model v) => v.currentIdx);
    final amount = double.parse(e['amount']);
    return GestureDetector(
      onTap: () {
        final model = context.read<_Model>();
        model.currentIdx = idx;
      },
      child: Container(
        margin: const EdgeInsets.all(pagePaddingVal / 2),
        padding: const EdgeInsets.symmetric(vertical: pagePaddingVal),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withOpacity(idx == currentIdx ? 0.5 : 0.1),
          borderRadius: BorderRadius.circular(pagePaddingVal),
        ),
        alignment: Alignment.center,
        child: Column(
          children: [
            MongolText(
              e['name'],
              textAlign: MongolTextAlign.center,
              style: const TextStyle(fontFamily: 'MongolianScript'),
            ),
            h12(),
            Text(
              '${intl.NumberFormat.decimalPattern().format(amount)} ₮(MNT)',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            h12(),
            Opacity(
              opacity: currentIdx == idx ? 1.0 : 0.0,
              child: const HeroIcon(HeroIcons.check),
            ),
          ],
        ),
      ),
    );
  }

  Widget _renderPayButton(BuildContext context) {
    final loading = context.select((_Model v) => v.creatingOrder);
    if (loading) return const Loading();

    return MongolElevatedButton(
      onPressed: () {
        final model = context.read<_Model>();
        model.createOrder().then((_) {
          push(context, PaymentQrPage(order: model.order!));
        });
      },
      child: const MongolText(
        'ᠲᠥᠯᠥᠪᠦᠷᠢ ᠤᠯᠭᠤᠬᠤ',
        style: TextStyle(fontFamily: 'MongolianScript'),
      ),
    );
  }
}
