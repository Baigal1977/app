import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/components/actions.dart';
import 'package:gerkaraoke/components/back_button.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/components/new/song_header.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/pages/user.dart';
import 'package:heroicons/heroicons.dart';
import 'package:http/http.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/auth/login.dart';
import 'package:gerkaraoke/pages/karaoke.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/song/song_detail.dart';
import 'package:gerkaraoke/views/loading.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:simple_animations/simple_animations.dart';
import 'package:supercharged/supercharged.dart';

class _Model extends ChangeNotifier {
  bool loading = true;
  bool saving = false;
  bool isSaved = false;
  final int id;

  late SongDetailResponse data;

  bool get inQueue =>
      service<AppModel>().songs.filter((e) => e.id == id).isNotEmpty;

  _Model(this.id) {
    final api = service<ApiService>();
    api
        .songDetail(id)
        .then((value) {
          if (value.data.id <= 0) {
            api.removeSong(id);

            final model = MyApp.navigatorKey.currentContext?.read<AppModel>();
            if (model != null) {
              model.removeById(id);
            }
          }

          data = value;
        })
        .then((value) => api.saved())
        .then((value) {
          isSaved = value.data.filter((e) => e.id == id).isNotEmpty;
        })
        .whenComplete(() {
          info(isSaved);
          loading = false;
          notifyListeners();
        });
  }

  Future<Response> save() {
    saving = true;
    notifyListeners();

    final api = service<ApiService>();
    return api.saveSong(id).then((value) {
      final api = service<ApiService>();
      api.saved().then((value) {
        final model = MyApp.navigatorKey.currentContext?.read<AppModel>();
        if (model == null) return;
        model.setSavedItems(value);
      });

      return value;
    }).whenComplete(() {
      saving = false;
      isSaved = true;
      notifyListeners();
    });
  }

  Future<Response> removeSong() {
    saving = true;
    notifyListeners();

    final api = service<ApiService>();
    return api.removeSong(id).then((value) {
      final api = service<ApiService>();
      api.saved().then((value) {
        final model = MyApp.navigatorKey.currentContext?.read<AppModel>();
        if (model == null) return;
        model.setSavedItems(value);
      });

      return value;
    }).whenComplete(() {
      saving = false;
      isSaved = false;
      notifyListeners();
    });
  }
}

class SongPage extends StatelessWidget {
  const SongPage(
    this.id, {
    this.ref = 0,
    Key? key,
  }) : super(key: key);

  final int id;
  final int ref;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      // appBar: AppBar(
      //   backgroundColor: Colors.transparent,
      //   elevation: 0,
      //   centerTitle: true,
      //   actions: navActions(context),
      // ),
      body: ChangeNotifierProvider(
        create: (_) => _Model(id),
        builder: (context, _) => Consumer<AppModel>(
          builder: (context, _, child) => BackgroundImage(
            child: _renderBody(context),
          ),
        ),
      ),
    );
  }

  Widget _renderBody(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Loading();

    final data = context.select((_Model v) => v.data);
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NewSongHeader(
          data.data.singers.first.bigImgUrl,
          data.data.singers.first.name,
          data.data.nameNew,
          data.data.viewCount,
        ),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _renderAddToPlaylist(context),
              h26(),
              _renderPlay(context),
              h26(),
              _renderSave(context),
            ],
          ),
        ),
      ],
    );

    final isLight = context.select((AppModel v) => v.isLight);

    return Column(
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.width + 90,
          child: Stack(
            children: [
              data.data.singers.isNotEmpty
                  ? Positioned.fill(
                      child: ColorFiltered(
                        colorFilter: ColorFilter.mode(
                          isLight
                              ? Colors.white.withOpacity(0.6)
                              : Colors.black.withOpacity(0.6),
                          isLight ? BlendMode.lighten : BlendMode.darken,
                        ),
                        child: Image.network(
                          ref == 0
                              ? data.data.singers.first.bigImgUrl
                              : data.data.singers
                                  .filter((e) => e.id == ref)
                                  .first
                                  .bigImgUrl,
                          fit: BoxFit.cover,
                        ),
                        // child: BlurHash(
                        //   hash: ref == 0
                        //       ? data.data.singers.first.bigImgBlurHash
                        //       : data.data.singers.filter((e) => e.id == ref).first.bigImgBlurHash,
                        // ),
                      ),
                    )
                  : Container(),
              _renderHeader(context, data),
              // Positioned(
              //   top: MediaQuery.of(context).padding.top / 2 + (Platform.isAndroid ? pagePaddingVal : 0),
              //   left: pagePaddingVal / 2,
              //   child: IconButton(
              //     onPressed: () => pop(context),
              //     icon: const HeroIcon(
              //       HeroIcons.arrowLeft,
              //       size: 24,
              //       solid: true,
              //       color: Color(0xff5c6bef),
              //     ),
              //   ),
              // ),
              // Positioned(
              //   top: MediaQuery.of(context).padding.top / 2 + (Platform.isAndroid ? pagePaddingVal : 0),
              //   right: pagePaddingVal / 2,
              //   child: const RightActions(),
              // ),
            ],
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.center,
            child: Wrap(
              runSpacing: pagePaddingVal,
              spacing: pagePaddingVal,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _renderButton(
                  context,
                  context.select((_Model v) => v.inQueue)
                      ? 'ᠵᠢᠭᠰᠠᠭᠠᠯᠲᠠ ᠠᠴᠠ ᠬᠠᠰᠤᠬᠤ'
                      : 'ᠰᠠᠨᠠᠭᠤᠯᠬᠤ',
                  false,
                  context.select((_Model v) => v.inQueue)
                      ? HeroIcons.minus
                      : HeroIcons.plus,
                  () {
                    if (context.read<_Model>().inQueue) {
                      _deQueueSong(context, data);
                    } else {
                      _queueSong(context, data);
                    }
                  },
                ),
                _renderButton(
                  context,
                  'ᠲᠣᠭᠯᠠᠭᠤᠯᠬᠤ',
                  false,
                  HeroIcons.play,
                  () => _playSong(context, data),
                  isLarge: true,
                ),
                _renderButton(
                  context,
                  context.select((_Model v) => v.isSaved)
                      ? 'ᠬᠠᠰᠤᠬᠤ'
                      : 'ᠬᠠᠳᠠᠭᠠᠯᠠᠬᠤ',
                  context.select((_Model v) => v.saving),
                  context.select((_Model v) => v.isSaved)
                      ? HeroIcons.minusCircle
                      : HeroIcons.heart,
                  () {
                    context.read<_Model>().isSaved
                        ? _removeSong(context)
                        : _saveSong(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
    return const Loading();
  }

  Widget _renderButton(
    BuildContext context,
    String label,
    bool loading,
    HeroIcons iconData,
    Function() onPressed, {
    bool isLarge = false,
  }) {
    final button = TextButton(
      onPressed: loading ? null : onPressed,
      child: Column(
        children: [
          h12(),
          HeroIcon(
            iconData,
            solid: true,
            //color: Theme.of(context).textTheme.titleSmall?.color,
            color: const Color(0xff5c6bef),
            size: isLarge ? 30 : 20,
          ),
          h12(),
          MongolText(
            label,
            overflow: TextOverflow.fade,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontFamily: 'MongolianScript',
                  fontSize: isLarge ? 22 : 16,
                ),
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

    _showSuccess(context);
  }

  void _removeSong(BuildContext context) async {
    final model = context.read<_Model>();
    final response = await model.removeSong();

    if (response.statusCode == HttpStatus.unauthorized) {
      push(context, const LoginPage());
      return;
    }

    _showSuccess(context);
  }

  Widget _renderHeader(BuildContext context, SongDetailResponse data) {
    final isLight = context.select((AppModel v) => v.isLight);
    final w = MediaQuery.of(context).size.width / 2;
    String singerName = '-';
    if (data.data.singers.isNotEmpty && ref == 0) {
      singerName = data.data.singers.first.nameScript;
    } else if (data.data.singers.isNotEmpty && ref > 0) {
      singerName =
          data.data.singers.filter((e) => e.id == ref).first.nameScript;
    }

    return Align(
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 90),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              MongolText(
                data.data.name,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontFamily: 'MongolianScript',
                      color: isLight ? Colors.black : Colors.white,
                    ),
              ),
              w24(),
              Container(
                width: w,
                height: w,
                //height: w * 960 / 680,
                decoration: BoxDecoration(
                  //borderRadius: BorderRadius.circular(pagePaddingVal / 4),
                  borderRadius: BorderRadius.circular(w / 2),
                  image: data.data.singers.isNotEmpty
                      ? DecorationImage(
                          image: CachedNetworkImageProvider(
                            ref == 0
                                ? data.data.singers.first.bigImgUrl
                                : data.data.singers
                                    .filter((e) => e.id == ref)
                                    .first
                                    .bigImgUrl,
                          ),
                          fit: BoxFit.cover,
                        )
                      : null,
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
                singerName,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontFamily: 'MongolianScript',
                      color: isLight ? Colors.black : Colors.white,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _queueSong(BuildContext context, SongDetailResponse data) {
    context.read<AppModel>().add(data.data);
    _showSuccess(context);
  }

  void _deQueueSong(BuildContext context, SongDetailResponse data) {
    context.read<AppModel>().remove(data.data);
    _showSuccess(context);
  }

  void _showSuccess(BuildContext context) {
    final snackBar = SnackBar(
      content: HeroIcon(
        HeroIcons.check,
        color: Theme.of(context).primaryColor,
      ),
      duration: 1.seconds,
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  void _playSong(BuildContext context, SongDetailResponse data) {
    push(context, KaraokePage(data.data.id));
  }

  Widget _renderPlayIcon() {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
        gradient: const LinearGradient(
          colors: [
            Color(0xff9643f6),
            Color(0xff850b87),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(Icons.play_arrow, size: 32),
        ],
      ),
    );
  }

  Widget _renderPlay(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _renderPlayIcon(),
        w20(),
        const Text(
          'Тоглуулах',
          style: TextStyle(
            color: Color(0xfff2f4f7),
            fontSize: 20,
            fontFamily: 'Mulish',
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _renderAddToPlaylist(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      behavior: HitTestBehavior.translucent,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const HeroIcon(HeroIcons.plusCircle, size: 24),
          w20(),
          const Text(
            'Сануулах',
            style: TextStyle(
              color: Color(0xfff2f4f7),
              fontSize: 16,
              fontFamily: 'Mulish',
            ),
          ),
        ],
      ),
    );
  }

  Widget _renderSave(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const HeroIcon(HeroIcons.heart, size: 24),
        w20(),
        const Text(
          'Хадгалах',
          style: TextStyle(
            color: Color(0xfff2f4f7),
            fontSize: 16,
            fontFamily: 'Mulish',
          ),
        ),
      ],
    );
  }
}
