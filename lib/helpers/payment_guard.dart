import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/auth/login.dart';
import 'package:gerkaraoke/pages/user/plan.dart';
import 'package:provider/provider.dart';

/// Whether to show in-app purchase surfaces (plan page, promo code, QPay/WeChat
/// order flow). Google Play's Payments policy forbids selling digital
/// subscriptions through non-Play billing for apps distributed in Mongolia
/// (the 2026 external-billing allowance covers only US/EEA/UK). So on Android
/// every purchase entry point is hidden: users renew on the karaoke.mn website
/// and the app only READS the resulting `valid_until` entitlement. iOS keeps
/// the existing flow.
bool get showPurchaseUI => !Platform.isAndroid;

/// Subscription field for the active script mode. Cyrillic and Mongol-bichig
/// are SEPARATE paid products (QPay vs WeChat orders on the backend) — paying
/// for one script grants no rights in the other, so every entitlement check
/// must read the window that matches the mode the user is currently in.
String validUntilKey(AppModel app) =>
    app.directionHorizontal ? 'valid_until' : 'valid_until_script';

/// True when the current user has an unexpired subscription window for the
/// ACTIVE script mode. Used at the 30-second preview boundary inside the
/// karaoke player to decide whether to keep playing or pause + redirect to
/// the plan page.
bool canPlay(BuildContext context) {
  final app = context.read<AppModel>();
  final user = app.me;
  if (user == null) return false;

  final validUntil = user[validUntilKey(app)];
  if (validUntil == null) return false;

  final dt = DateTime.tryParse(validUntil.toString());
  if (dt == null) return false;

  return dt.isAfter(DateTime.now());
}

/// The subscription expiry for the ACTIVE script mode, parsed, or null when the
/// user has never subscribed in this mode (or isn't logged in). Read directly
/// off the cached `me`, so it also resolves offline.
DateTime? subscriptionValidUntil(AppModel app) {
  final user = app.me;
  if (user == null) return null;
  final raw = user[validUntilKey(app)];
  if (raw == null) return null;
  final s = raw.toString();
  if (s.isEmpty) return null;
  return DateTime.tryParse(s);
}

/// True when the current user's subscription for the ACTIVE script mode is
/// still in its window. The read-only counterpart of [canPlay] that takes the
/// model directly (no BuildContext), for status displays.
bool subscriptionActive(AppModel app) {
  final until = subscriptionValidUntil(app);
  return until != null && until.isAfter(DateTime.now());
}

/// Entry-time gate: any logged-in user can start a song and listen for ~30
/// seconds (handled mid-playback in karaoke.dart). Logged-out users get
/// redirected to login so we have a `me` to read `valid_until` from later.
void ensureCanPlay(BuildContext context, VoidCallback action) {
  final user = context.read<AppModel>().me;
  if (user != null) {
    action();
    return;
  }

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text(
        'Тоглуулахын тулд эхлээд нэвтэрнэ үү.',
        style: TextStyle(fontFamily: 'Mulish'),
      ),
      duration: Duration(seconds: 2),
    ),
  );
  push(context, const LoginPage());
}
