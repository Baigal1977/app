import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gerkaraoke/app.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/components/new/song_header.dart';
import 'package:gerkaraoke/helpers/downloads.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:heroicons/heroicons.dart';
import 'package:http/http.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/payment_guard.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/toast.dart';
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
  bool downloaded = false;
  bool downloading = false;
  final int id;

  late SongDetailResponse data;

  bool get inQueue => service<AppModel>().songs.filter((e) => e.id == id).isNotEmpty;

  Future<void> _resolveDownloaded() async {
    downloaded = await service<DownloadsService>().isDownloaded(id);
    notifyListeners();
  }

  /// Download the karaoke track for offline, or remove it if already saved.
  Future<void> toggleDownload() async {
    if (downloading) return;
    final downloads = service<DownloadsService>();
    if (downloaded) {
      await downloads.remove(id);
      downloaded = false;
      notifyListeners();
      return;
    }
    downloading = true;
    notifyListeners();
    try {
      await downloads.download(data.data);
      downloaded = true;
    } finally {
      downloading = false;
      notifyListeners();
    }
  }

  _Model(this.id) {
    _resolveDownloaded();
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
          // Fire-and-forget view ping. Backend dedupes per (songId, identity)
          // within a 5-minute window so quick back-and-forth navigation
          // doesn't inflate viewCount.
          if (value.data.id > 0) {
            api.viewSong(id);
          }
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
      // Only reflect a real success. A 401/404/5xx must NOT flip the heart on —
      // that unconditional flip was the "favorite not added / desynced" bug.
      if (value.statusCode >= 200 && value.statusCode < 300) {
        isSaved = true;

        final api = service<ApiService>();
        api.saved().then((value) {
          final model = MyApp.navigatorKey.currentContext?.read<AppModel>();
          if (model == null) return;
          model.setSavedItems(value);
        });
      }

      return value;
    }).whenComplete(() {
      saving = false;
      notifyListeners();
    });
  }

  Future<Response> removeSong() {
    saving = true;
    notifyListeners();

    final api = service<ApiService>();
    return api.removeSong(id).then((value) {
      // Only clear the heart when the server actually removed it.
      if (value.statusCode >= 200 && value.statusCode < 300) {
        isSaved = false;

        final api = service<ApiService>();
        api.saved().then((value) {
          final model = MyApp.navigatorKey.currentContext?.read<AppModel>();
          if (model == null) return;
          model.setSavedItems(value);
        });
      }

      return value;
    }).whenComplete(() {
      saving = false;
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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _renderAddToPlaylist(context),
                    const SizedBox(height: 20),
                    _renderPlay(context),
                    const SizedBox(height: 20),
                    _renderSave(context),
                    const SizedBox(height: 20),
                    _renderDownload(context),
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
                    w26(),
                    _renderDownload(context),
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

    if (response.statusCode >= 200 && response.statusCode < 300) {
      _showSuccess(context);
    }
  }

  void _removeSong(BuildContext context) async {
    final model = context.read<_Model>();
    final response = await model.removeSong();

    if (response.statusCode == HttpStatus.unauthorized) {
      push(context, const LoginPage());
      return;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      _showSuccess(context);
    }
  }

  void _queueSong(BuildContext context, SongDetailResponse data) {
    context.read<AppModel>().add(data.data);
    _showSuccess(context);
  }

  void _deQueueSong(BuildContext context, SongDetailResponse data) {
    context.read<AppModel>().remove(data.data);
    _showSuccess(context);
  }

  void _showSuccess(BuildContext context, [String message = 'Амжилттай']) {
    showTopToast(
      context,
      message,
      type: ToastType.success,
      duration: const Duration(milliseconds: 1500),
    );
  }

  void _playSong(BuildContext context, SongDetailResponse data) {
    ensureCanPlay(context, () => push(context, KaraokePage(data.data.id)));
  }

  /// Outlined circle for secondary actions (Сануулах / Хадгалах).
  /// Matches the "ghost" style in the mockup — thin border + transparent fill.
  Widget _renderActionCircle({
    required IconData icon,
    required bool active,
    double size = 48,
  }) {
    final color = active ? const Color(0xff9540ef) : const Color(0xfff2f4f7);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active
            ? const Color(0xff9540ef).withOpacity(0.12)
            : Colors.white.withOpacity(0.06),
        border: Border.all(color: color.withOpacity(0.6), width: 1.5),
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: color, size: size * 0.5),
    );
  }

  /// Filled purple gradient circle for the primary CTA (Тоглуулах).
  Widget _renderPlayIcon() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(64),
        gradient: const LinearGradient(
          colors: [
            Color(0xff9643f6),
            Color(0xff850b87),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff9643f6).withOpacity(0.45),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const Padding(
        padding: EdgeInsets.only(left: 4),
        child: Icon(Icons.play_arrow_rounded, size: 36, color: Colors.white),
      ),
    );
  }

  /// Shared row shell used by all three actions in horizontal (Cyrillic) mode
  /// so the icons stack at the same X-coordinate and labels line up to the
  /// right of them. `iconSlotWidth` is the column reserved for the leading
  /// circle — wide enough to fit the bigger play button without shifting the
  /// other rows over.
  Widget _renderActionRow({
    required Widget icon,
    required String label,
    required VoidCallback onTap,
    bool primary = false,
    bool active = false,
    bool disabled = false,
  }) {
    final color = active
        ? const Color(0xff9540ef)
        : const Color(0xfff2f4f7);
    return Opacity(
      opacity: disabled ? 0.5 : 1.0,
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(width: 80, child: Center(child: icon)),
              const SizedBox(width: 16),
              SizedBox(
                width: 140,
                child: Text(
                  label,
                  textAlign: TextAlign.left,
                  style: GoogleFonts.mulish(
                    color: color,
                    fontSize: primary ? 22 : 18,
                    fontWeight:
                        primary ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _renderPlay(BuildContext context) {
    final data = context.select((_Model v) => v.data);

    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    if (horizontal) {
      return _renderActionRow(
        icon: _renderPlayIcon(),
        label: 'Тоглуулах',
        primary: true,
        onTap: () => _playSong(context, data),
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
      return _renderActionRow(
        icon: _renderActionCircle(
          icon: inQueue ? Icons.remove_rounded : Icons.add_rounded,
          active: inQueue,
        ),
        label: 'Сануулах',
        active: inQueue,
        onTap: () {
          if (context.read<_Model>().inQueue) {
            _deQueueSong(context, data);
          } else {
            _queueSong(context, data);
          }
        },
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
      return _renderActionRow(
        icon: _renderActionCircle(
          icon: saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          active: saved,
        ),
        label: 'Хадгалах',
        active: saved,
        disabled: isSaving,
        onTap: () {
          if (isSaving) return;
          context.read<_Model>().isSaved
              ? _removeSong(context)
              : _saveSong(context);
        },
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

  Widget _renderDownload(BuildContext context) {
    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    final downloaded = context.select((_Model v) => v.downloaded);
    final downloading = context.select((_Model v) => v.downloading);
    final icon = downloaded
        ? Icons.download_done_rounded
        : (downloading ? Icons.downloading_rounded : Icons.download_rounded);

    Future<void> run() async {
      if (downloading) return;
      final wasDownloaded = downloaded;
      try {
        await context.read<_Model>().toggleDownload();
        if (context.mounted) {
          _showSuccess(context, wasDownloaded ? 'Устгалаа' : 'Татаж авлаа');
        }
      } catch (_) {
        if (context.mounted) {
          showTopToast(context, 'Татаж чадсангүй', type: ToastType.error);
        }
      }
    }

    if (horizontal) {
      return _renderActionRow(
        icon: _renderActionCircle(icon: icon, active: downloaded),
        label: downloaded
            ? 'Татсан'
            : (downloading ? 'Татаж байна...' : 'Татах'),
        active: downloaded,
        disabled: downloading,
        onTap: run,
      );
    }

    return GestureDetector(
      onTap: run,
      behavior: HitTestBehavior.translucent,
      child: Opacity(
        opacity: downloading ? 0.5 : 1.0,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 24,
              color: downloaded ? const Color(0xff9540ef) : Colors.white,
            ),
            h20(),
            MongolText(
              'ᠲᠠᠲᠠᠬᠤ',
              style: TextStyle(
                color: downloaded ? const Color(0xff9540ef) : Colors.white,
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
