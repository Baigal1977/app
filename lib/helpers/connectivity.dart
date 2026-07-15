import 'dart:io';

/// Lightweight offline check. We avoid adding `connectivity_plus` (which reports
/// the radio state, not real reachability) — a DNS lookup of the API host tells
/// us whether we can actually talk to the backend. A [SocketException] or a
/// timeout means we treat the device as offline.
class Connectivity {
  static const _host = 'karaokemn-production.up.railway.app';

  static Future<bool> isOnline() async {
    try {
      final result = await InternetAddress.lookup(_host)
          .timeout(const Duration(seconds: 4));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
