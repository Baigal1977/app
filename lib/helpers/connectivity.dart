import 'package:http/http.dart' as http;

/// Lightweight reachability check for the API host.
///
/// We deliberately do NOT use `connectivity_plus` (it reports the radio state,
/// not real reachability) and we no longer rely on a bare DNS lookup either: a
/// name still resolves on a Wi-Fi network that has no working internet, so
/// `InternetAddress.lookup` reported "online" when the API was actually
/// unreachable — that dropped a logged-in user onto the empty, network-backed
/// home (all tabs blank, a stray "please log in") instead of the offline
/// downloads screen.
///
/// Instead we make one real, short HTTP request. ANY response (even 4xx/5xx)
/// proves the server was reached, so we're online; a SocketException, a
/// timeout, or any other failure means offline.
class Connectivity {
  static const _host = 'karaokemn-production.up.railway.app';

  /// The API root — guaranteed to answer when the backend is reachable.
  static final Uri _probe = Uri.parse('https://$_host/api/v1');

  static Future<bool> isOnline() async {
    try {
      await http.get(_probe).timeout(const Duration(seconds: 4));
      return true;
    } catch (_) {
      return false;
    }
  }
}
