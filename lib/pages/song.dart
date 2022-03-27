import 'package:flutter/material.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:heroicons/heroicons.dart';
import 'package:karaoke/helpers/services.dart';
import 'package:karaoke/helpers/ui.dart';
import 'package:karaoke/models/app.dart';
import 'package:karaoke/services/api.dart';
import 'package:karaoke/services/entities/song/song_detail.dart';
import 'package:karaoke/views/loading.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';

class _Model extends ChangeNotifier {
  bool loading = true;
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
    final w = MediaQuery.of(context).size.width / 2;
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
              Align(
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
              ),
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
                _renderButton(context, 'ᠲᠣᠭᠯᠠᠭᠤᠯᠬᠤ', HeroIcons.play, () => {}),
                _renderButton(context, 'ᠬᠠᠳᠠᠭᠠᠯᠠᠬᠤ', HeroIcons.heart, () => {}),
                _renderButton(
                  context,
                  'ᠵᠢᠭᠰᠠᠭᠠᠯ ᠳᠤ ᠨᠡᠮᠡᠬᠦ',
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

  Widget _renderButton(BuildContext context, String label, HeroIcons iconData, Function() onPressed) {
    return TextButton(
      onPressed: onPressed,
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
  }
}
