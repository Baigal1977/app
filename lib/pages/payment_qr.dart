import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/payment_guard.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class _Model extends ChangeNotifier {
  Map<String, dynamic> order;
  final AppModel appModel;

  bool checking = false;

  _Model(this.order, this.appModel);

  bool get isPaid {
    final status = order['status']?.toString().toLowerCase();
    if (status == 'paid') return true;
    if (order['paid_at'] != null) return true;

    // Read the window for the ACTIVE script mode — a WeChat (bichig) payment
    // extends valid_until_script, not valid_until.
    final validUntil = appModel.me?[validUntilKey(appModel)];
    if (validUntil != null) {
      final dt = DateTime.tryParse(validUntil.toString());
      if (dt != null && dt.isAfter(DateTime.now())) return true;
    }
    return false;
  }

  Future<void> check() {
    checking = true;
    notifyListeners();

    final api = service<ApiService>();
    return api.checkOrder(order['id']).then((value) {
      if (value != null) order = value;
      return api.me();
    }).then((me) {
      if (me != null) appModel.me = me;
    }).whenComplete(() {
      checking = false;
      notifyListeners();
    });
  }
}

class PaymentQrPage extends StatefulWidget {
  const PaymentQrPage({
    Key? key,
    required this.order,
  }) : super(key: key);

  final Map<String, dynamic> order;

  @override
  State<PaymentQrPage> createState() => _PaymentQrPageState();
}

class _PaymentQrPageState extends State<PaymentQrPage> {
  Timer? _poll;
  bool _successShown = false;

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => _Model(widget.order, ctx.read<AppModel>()),
      builder: (context, _) {
        // Wire auto-poll once the provider exists. The 3s cadence is fast
        // enough that the user almost never has to tap "Шалгах" themselves
        // after paying in the bank app, but slow enough to not hammer QPay.
        _poll ??= Timer.periodic(const Duration(seconds: 3), (_) {
          if (!mounted) return;
          final model = context.read<_Model>();
          if (model.checking) return;
          if (model.isPaid) return;
          model.check().then((_) {
            if (!mounted) return;
            if (model.isPaid && !_successShown) {
              _successShown = true;
              _poll?.cancel();
              _showSuccess(context);
            }
          });
        });
        return _renderBody(context);
      },
    );
  }

  String? _planSubtitleFromMap(Map plan) {
    final duration = plan['duration'];
    int? months;
    if (duration is int) months = duration;
    if (duration is num) months = duration.toInt();
    if (duration is String) months = int.tryParse(duration);
    if (months != null && months > 0) return '$months сарын хязгааргүй эрх';

    final candidates = [
      plan['name_new'],
      plan['name'],
      plan['title'],
      plan['description'],
    ];
    for (final c in candidates) {
      if (c == null) continue;
      final s = c.toString().trim();
      if (s.isEmpty || s == '-') continue;
      return s;
    }
    return null;
  }

  Widget _renderBody(BuildContext context) {
    final orderState = context.select((_Model v) => v.order);
    final data = orderState['data'];
    final qrImage = data is Map ? data['qr_image'] : null;
    final bytes = qrImage is String && qrImage.isNotEmpty
        ? base64Decode(qrImage)
        : null;
    final urls = data is Map && data['urls'] is List
        ? (data['urls'] as List).cast<dynamic>()
        : const <dynamic>[];

    final amount = orderState['amount'];
    final plan = orderState['plan'];
    final planName = plan is Map ? _planSubtitleFromMap(plan) : null;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: Container(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 26,
            left: 26,
            right: 26,
          ),
          child: Row(
            children: [
              renderLeading(context),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 92,
          left: 26,
          right: 26,
          bottom: MediaQuery.of(context).padding.bottom + 32,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (amount != null)
              Text(
                '$amount₮',
                style: const TextStyle(
                  fontFamily: 'Mulish',
                  color: Color(0xfff2f2f2),
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
            if (planName != null) ...[
              const SizedBox(height: 4),
              Text(
                planName.toString(),
                style: const TextStyle(
                  fontFamily: 'Mulish',
                  color: Color(0xccf2f2f2),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(height: 24),
            Center(
              child: bytes != null
                  ? Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Image.memory(
                            bytes,
                            width: 240,
                            height: 240,
                            fit: BoxFit.contain,
                          ),
                        ),
                        Positioned(
                          top: -12,
                          right: -12,
                          child: _renderCheckButton(context),
                        ),
                      ],
                    )
                  : const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'QR код бэлэн болоогүй байна.',
                        style: TextStyle(
                          fontFamily: 'Mulish',
                          color: Color(0xccf2f2f2),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
            ),
            const SizedBox(height: 24),
            ..._renderBankList(context, urls),
          ],
        ),
      ),
    );
  }

  List<Widget> _renderBankList(BuildContext context, List<dynamic> urls) {
    if (urls.isEmpty) return const [];

    final children = <Widget>[];
    for (var i = 0; i < urls.length; i++) {
      final item = urls[i];
      if (item is! Map) continue;
      final name = item['name']?.toString() ?? item['description']?.toString() ?? '';
      if (name.isEmpty) continue;
      final logo = item['logo']?.toString();
      final link = item['link']?.toString();

      children.add(
        GestureDetector(
          onTap: link == null || link.isEmpty
              ? null
              : () async {
                  final uri = Uri.tryParse(link);
                  if (uri == null) return;
                  // Do NOT gate on canLaunchUrl: on iOS it returns false for any
                  // bank scheme not listed in LSApplicationQueriesSchemes, which
                  // silently swallowed the redirect (the reported bug). launchUrl
                  // opens the installed bank app regardless; catch when none is.
                  try {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  } catch (_) {
                    // Bank app not installed / scheme unhandled — no-op.
                  }
                },
          behavior: HitTestBehavior.opaque,
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  clipBehavior: Clip.hardEdge,
                  child: logo == null || logo.isEmpty
                      ? const Icon(Icons.account_balance,
                          size: 18, color: Color(0xccf2f2f2))
                      : Image.network(
                          logo,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.account_balance,
                            size: 18,
                            color: Color(0xccf2f2f2),
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontFamily: 'Mulish',
                      color: Color(0xfff2f2f2),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: Color(0x88f2f2f2),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      );
    }
    return children;
  }

  Widget _renderCheckButton(BuildContext context) {
    final checking = context.select((_Model v) => v.checking);
    final horizontal = context.select((AppModel v) => v.directionHorizontal);

    void onPressed() {
      final model = context.read<_Model>();
      model.check().then((_) {
        if (!model.isPaid) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Төлбөр хүлээгдэж байна. Дахин шалгана уу.',
                style: TextStyle(fontFamily: 'Mulish'),
              ),
              duration: Duration(seconds: 2),
            ),
          );
          return;
        }
        if (_successShown) return;
        _successShown = true;
        _poll?.cancel();
        _showSuccess(context);
      });
    }

    final style = ElevatedButton.styleFrom(
      backgroundColor: const Color(0xff9543f6),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      elevation: 6,
    );

    if (checking) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xff9543f6),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        ),
      );
    }

    if (horizontal) {
      return ElevatedButton(
        onPressed: onPressed,
        style: style,
        child: const Text(
          'Шалгах',
          style: TextStyle(
            fontFamily: 'Mulish',
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
    }
    return MongolElevatedButton(
      onPressed: onPressed,
      style: style,
      child: const MongolText(
        'ᠰᠢᠯᠭᠠᠬᠤ',
        style: TextStyle(
          fontFamily: 'MongolianScript',
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Future<void> _showSuccess(BuildContext context) {
    final horizontal = context.read<AppModel>().directionHorizontal;
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        if (horizontal) {
          return AlertDialog(
            backgroundColor: const Color(0xff1a1530),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(21)),
            ),
            title: const Text(
              'Амжилттай',
              style: TextStyle(
                fontFamily: 'Mulish',
                color: Color(0xfff2f4f7),
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
              textAlign: TextAlign.center,
            ),
            content: const Text(
              'Төлбөр төлөлт амжилттай',
              style: TextStyle(
                fontFamily: 'Mulish',
                color: Color(0xccf2f4f7),
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
              textAlign: TextAlign.center,
            ),
            actionsAlignment: MainAxisAlignment.center,
            actionsPadding: const EdgeInsets.only(bottom: 16),
            actions: [
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff9543f6),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: () => popToRoot(dialogContext),
                  child: const Text(
                    'Ойлголоо',
                    style: TextStyle(
                      fontFamily: 'Mulish',
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          );
        }
        return MongolAlertDialog(
          backgroundColor: const Color(0xff1a1530),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(21)),
          ),
          content: const MongolText(
            'ᠠᠮᠵᠢᠯᠲᠠᠲᠠᠢ',
            style: TextStyle(
              fontFamily: 'MongolianScript',
              color: Color(0xfff2f4f7),
              fontSize: 22,
              fontWeight: FontWeight.w400,
            ),
          ),
          actions: [
            MongolTextButton(
              child: const MongolText(
                'ᠣᠶᠢᠯᠠᠭᠠᠯᠤᠭ ᠠ',
                style: TextStyle(
                  fontFamily: 'MongolianScript',
                  color: Color(0xfff2f4f7),
                  fontSize: 18,
                ),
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
