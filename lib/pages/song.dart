import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/components/new/song_header.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:google_fonts/google_fonts.dart';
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
import 'package:supercharged/supercharged.dart';

class _Model extends ChangeNotifier {
  bool loading = true;
  bool saving = false;
  bool isSaved = false;
  final int id;

  late SongDetailResponse data;

  bool get inQueue => service<AppModel>().songs.filter((e) => e.id == id).isNotEmpty;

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

class SongPage extends StatelessWidget with RouteAware {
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

    final horizontal = context.select((AppModel v) => v.directionHorizontal);

    final data = context.select((_Model v) => v.data);
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NewSongHeader(
          data.data.singers.map((e) => e.bigImgUrl).toList(),
          data.data.singers.map((e) => horizontal ? e.name : e.nameScript).join(', '),
          horizontal ? data.data.nameNew : data.data.name,
          data.data.viewCount,
        ),
        Expanded(
          child: horizontal
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _renderAddToPlaylist(context),
                    h26(),
                    _renderPlay(context),
                    h26(),
                    _renderSave(context),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _renderAddToPlaylist(context),
                    w26(),
                    _renderPlay(context),
                    w26(),
                    _renderSave(context),
                  ],
                ),
        ),
      ],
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
    final data = context.select((_Model v) => v.data);

    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    if (horizontal) {
      return GestureDetector(
        onTap: () => _playSong(context, data),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _renderPlayIcon(),
            w20(),
            Text(
              'Тоглуулах',
              style: GoogleFonts.mulish(
                color: const Color(0xfff2f4f7),
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: () => _playSong(context, data),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _renderPlayIcon(),
          h20(),
          const MongolText(
            'ᠲᠣᠭᠯᠠᠭᠤᠯᠬᠤ',
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontFamily: 'ClassicalMongolianDashitseden',
            ),
          ),
        ],
      ),
    );
  }

  Widget _renderAddToPlaylist(BuildContext context) {
    final data = context.select((_Model v) => v.data);

    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    final inQueue = context.select((_Model v) => v.inQueue);
    if (horizontal) {
      return GestureDetector(
        onTap: () {
          if (context.read<_Model>().inQueue) {
            _deQueueSong(context, data);
          } else {
            _queueSong(context, data);
          }
        },
        behavior: HitTestBehavior.translucent,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            HeroIcon(
              inQueue ? HeroIcons.minusCircle : HeroIcons.plusCircle,
              size: 24,
              color: inQueue ? const Color(0xff9540ef) : const Color(0xfff2f4f7),
            ),
            w20(),
            // Text(
            //   inQueue ? 'Жагсаалтаас хасах' : 'Сануулах',
            //   style: GoogleFonts.mulish(
            //     color: const Color(0xfff2f4f7),
            //     fontSize: 16,
            //   ),
            // ),
            Text(
              'Сануулах',
              style: GoogleFonts.mulish(
                color: inQueue ? const Color(0xff9540ef) : const Color(0xfff2f4f7),
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        if (context.read<_Model>().inQueue) {
          _deQueueSong(context, data);
        } else {
          _queueSong(context, data);
        }
      },
      behavior: HitTestBehavior.translucent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          HeroIcon(
            inQueue ? HeroIcons.minusCircle : HeroIcons.plusCircle,
            size: 24,
            color: inQueue ? const Color(0xff9540ef) : Colors.white,
          ),
          h20(),
          // MongolText(
          //   context.select((_Model v) => v.inQueue) ? 'ᠬᠠᠰᠤᠬᠤ' : 'ᠰᠠᠨᠠᠭᠤᠯᠬᠤ',
          //   style: const TextStyle(
          //     color: Colors.white,
          //     fontSize: 24,
          //     fontFamily: 'ClassicalMongolianDashitseden',
          //   ),
          // ),
          MongolText(
            'ᠰᠠᠨᠠᠭᠤᠯᠬᠤ',
            style: TextStyle(
              color: inQueue ? const Color(0xff9540ef) : Colors.white,
              fontSize: 24,
              fontFamily: 'ClassicalMongolianDashitseden',
            ),
          ),
        ],
      ),
    );
  }

  Widget _renderSave(BuildContext context) {
    final isSaving = context.select((_Model v) => v.saving);

    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    final saved = context.select((_Model v) => v.isSaved);
    if (horizontal) {
      return GestureDetector(
        onTap: () {
          if (isSaving) return;

          context.read<_Model>().isSaved ? _removeSong(context) : _saveSong(context);
        },
        behavior: HitTestBehavior.translucent,
        child: Opacity(
          opacity: context.select((_Model v) => v.saving) ? 0.5 : 1.0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              HeroIcon(
                saved ? HeroIcons.minusCircle : HeroIcons.heart,
                size: 24,
                color: saved ? const Color(0xff9540ef) : const Color(0xfff2f4f7),
              ),
              w20(),
              // Text(
              //   saved ? 'Хасах' : 'Хадгалах',
              //   style: GoogleFonts.mulish(
              //     color: const Color(0xfff2f4f7),
              //     fontSize: 16,
              //   ),
              // ),
              Text(
                'Хадгалах',
                style: GoogleFonts.mulish(
                  color: saved ? const Color(0xff9540ef) : const Color(0xfff2f4f7),
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        if (isSaving) return;
        context.read<_Model>().isSaved ? _removeSong(context) : _saveSong(context);
      },
      behavior: HitTestBehavior.translucent,
      child: Opacity(
        opacity: context.select((_Model v) => v.saving) ? 0.5 : 1.0,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            HeroIcon(
              context.select((_Model v) => v.isSaved) ? HeroIcons.minusCircle : HeroIcons.heart,
              size: 24,
              color: saved ? const Color(0xff9540ef) : Colors.white,
            ),
            h20(),
            // MongolText(
            //   context.select((_Model v) => v.isSaved) ? 'ᠬᠠᠰᠤᠬᠤ' : 'ᠬᠠᠳᠠᠭᠠᠯᠠᠬᠤ',
            //   style: const TextStyle(
            //     color: Colors.white,
            //     fontSize: 24,
            //     fontFamily: 'ClassicalMongolianDashitseden',
            //   ),
            // ),
            MongolText(
              'ᠬᠠᠳᠠᠭᠠᠯᠠᠬᠤ',
              style: TextStyle(
                color: saved ? const Color(0xff9540ef) : Colors.white,
                fontSize: 24,
                fontFamily: 'ClassicalMongolianDashitseden',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
