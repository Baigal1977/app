import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:heroicons/heroicons.dart';
import 'package:http/http.dart';
import 'package:karaoke/helpers/navigation.dart';
import 'package:karaoke/helpers/services.dart';
import 'package:karaoke/helpers/ui.dart';
import 'package:karaoke/models/app.dart';
import 'package:karaoke/pages/login.dart';
import 'package:karaoke/services/api.dart';
import 'package:karaoke/services/entities/song/song_detail.dart';
import 'package:karaoke/views/loading.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:simple_animations/simple_animations.dart';
import 'package:supercharged/supercharged.dart';

class _Model extends ChangeNotifier {
  bool loading = true;
  bool saving = false;
  final int id;

  late SongDetailResponse data;

  _Model(this.id) {
    final api = service<ApiService>();
    api.songDetail(id).then((value) {
      data = value;
    }).whenComplete(() {
      loading = false;
      notifyListeners();
    });
  }

  Future<Response> save() {
    saving = true;
    notifyListeners();

    final api = service<ApiService>();
    return api.saveSong(id).then((value) {
      return value;
    }).whenComplete(() {
      saving = false;
      notifyListeners();
    });
  }
}

class SongPage extends StatelessWidget {
  const SongPage(
    this.id, {
    Key? key,
  }) : super(key: key);

  final int id;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ChangeNotifierProvider(
        create: (_) => _Model(id),
        builder: (context, _) => _renderBody(context),
      ),
    );
  }

  Widget _renderBody(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Loading();

    final data = context.select((_Model v) => v.data);
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: Stack(
            children: [
              Positioned.fill(
                child: ColorFiltered(
                  colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.5), BlendMode.darken),
                  child: BlurHash(hash: data.data.singers.first.bigImgBlurHash),
                ),
              ),
              _renderHeader(context, data),
            ],
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.center,
            child: Wrap(
              runSpacing: pagePaddingVal,
              spacing: pagePaddingVal,
              children: [
                _renderButton(
                  context,
                  'ᠲᠣᠭᠯᠠᠭᠤᠯᠬᠤ',
                  false,
                  HeroIcons.play,
                  () => {},
                ),
                _renderButton(
                  context,
                  'ᠬᠠᠳᠠᠭᠠᠯᠠᠬᠤ',
                  context.select((_Model v) => v.saving),
                  HeroIcons.heart,
                  () => _saveSong(context),
                ),
                _renderButton(
                  context,
                  'ᠵᠢᠭᠰᠠᠭᠠᠯ ᠳᠤ ᠨᠡᠮᠡᠬᠦ',
                  false,
                  HeroIcons.plus,
                  () => context.read<AppModel>().add(data.data),
                ),
              ],
            ),
          ),
        ),
      ],
    );
    return const Loading();
  }

  Widget _renderButton(BuildContext context, String label, bool loading, HeroIcons iconData, Function() onPressed) {
    final button = TextButton(
      onPressed: loading ? null : onPressed,
      child: Column(
        children: [
          h12(),
          HeroIcon(
            iconData,
            solid: true,
            color: Theme.of(context).textTheme.titleSmall?.color,
          ),
          h12(),
          MongolText(
            label,
            overflow: TextOverflow.fade,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontFamily: 'MongolianScript'),
          ),
          h12(),
        ],
      ),
    );

    if (!loading) return button;
    return LoopAnimation<double>(
      tween: 0.1.tweenTo(0.5),
      duration: 1.seconds,
      builder: (context, child, value) => Opacity(
        opacity: value,
        child: child,
      ),
      child: button,
    );
  }

  void _saveSong(BuildContext context) async {
    final model = context.read<_Model>();
    final response = await model.save();
    if (response.statusCode == HttpStatus.unauthorized) {
      push(context, const LoginPage());
      return;
    }

    final result = jsonDecode(response.body) as Map;
    final snackBar = SnackBar(content: Text(result['message'], textAlign: TextAlign.center));

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  Widget _renderHeader(BuildContext context, SongDetailResponse data) {
    final w = MediaQuery.of(context).size.width / 2;
    return Align(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              MongolText(
                data.data.name,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontFamily: 'MongolianScript',
                    ),
              ),
              w24(),
              Container(
                width: w,
                height: w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(pagePaddingVal / 4),
                  image: DecorationImage(
                    image: NetworkImage(data.data.singers.first.bigImgUrl),
                    fit: BoxFit.cover,
                  ),
                  border: Border.all(color: Colors.grey, width: 0.1),
                  boxShadow: [
                    BoxShadow(
                      offset: const Offset(0, 2),
                      color: Colors.black.withOpacity(0.2),
                      spreadRadius: 2,
                      blurRadius: 2,
                    ),
                  ],
                ),
              ),
              w24(),
              MongolText(
                data.data.singers.first.nameScript,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontFamily: 'MongolianScript',
                    ),
              ),
            ],
          ),
        ],
      ),
      alignment: Alignment.center,
    );
  }
}
