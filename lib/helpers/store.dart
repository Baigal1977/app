import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class Version {
  Version(this.url, this.version);

  final String url;
  final String version;
}

Future<Version?> getVersion(String from) {
  if (Platform.isAndroid) return getPlayStoreVersion(from: from);
  return getAppStoreVersion(from: from);
}

Future<Version?> getPlayStoreVersion({required String from}) async {
  final url = 'https://play.google.com/store/apps/details?id=$from&hl=en';
  final response = await http.get(Uri.parse(url)).then((value) => value.body).catchError((err) => '');

  const reg = r'Current Version.+>([\d.]{1,20})(?=<\/span><\/div><\/span>)';
  final match = RegExp(reg).firstMatch(response);

  if (match == null) return null;

  final version = match[1]?.trim();
  if (version == null) return null;

  return Version(url, version);
}

Future<Version?> getAppStoreVersion({required String from}) async {
  final url = Uri.parse('https://itunes.apple.com/lookup?bundleId=$from');
  Map<String, dynamic>? decodedBody = await http
      .get(url, headers: {
        'Cache-Control': 'no-cache',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      })
      .then((value) => jsonDecode(value.body))
      .catchError((err) => null);

  if (decodedBody == null) return null;
  if (decodedBody['resultCount'] == 0) return null;

  final version = decodedBody['results'][0]['version'].toString();
  final trackerId = decodedBody['results'][0]['trackId'].toString();
  final trackerUrl = 'https://apps.apple.com/app/id$trackerId?mt=8';

  return Version(trackerUrl, version);
}
