import 'package:flutter/material.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gerkaraoke/components/blur_image.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/pages/type.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/type.dart';
import 'package:gerkaraoke/views/empty/empty_state.dart';
import 'package:gerkaraoke/views/loading.dart';
import 'package:heroicons/heroicons.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:supercharged/supercharged.dart';

class _Model extends ChangeNotifier {
  bool loading = true;
  late TypeListResponse items;
  var controller = ScrollController();

  _Model() {
    loading = true;
    notifyListeners();

    final api = service<ApiService>();
    api.types().then((value) {
      items = value;
    }).whenComplete(() {
      loading = false;
      notifyListeners();
    });
  }
}

class HomeTabTypesView extends StatelessWidget {
  const HomeTabTypesView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => _Model(),
      builder: (context, _) => AnimatedSwitcher(
        duration: 300.milliseconds,
        child: _renderBody(context),
      ),
    );
  }

  Widget _renderBody(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Loading(key: ValueKey(0));

    final total = context.select((_Model v) => v.items.data.length);
    if (total <= 5) return const EmptyState('Мэдээлэл олдсонгүй');

    final items = context.select((_Model v) => v.items);

    return Container(
      padding: const EdgeInsets.all(pagePaddingVal),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (MediaQuery.of(context).padding.top > 0) h24(),
          const Spacer(),
          const Text(
            'Дуртай дуугаа сонсоод, дуул',
            style: TextStyle(
              color: Color(0xfff2f4f7),
              fontFamily: 'Mulish',
            ),
          ),
          const Text(
            'Ангилал',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontFamily: 'Mulish',
              fontWeight: FontWeight.w800,
            ),
          ),
          h24(),
          _renderRowNew(context, items, 0),
          h20(),
          _renderRowNew(context, items, 2),
          h20(),
          _renderRowNew(context, items, 4),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.all(pagePaddingVal),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (MediaQuery.of(context).padding.top > 0) h24(),
          const Spacer(),
          Center(
            child: MongolText(
              'ᠳᠠᠭᠤᠨ ᠤ ᠲᠥᠷᠥᠯ',
              style: TextStyle(
                color: const Color(0xff5c6bef),
                fontSize: MediaQuery.of(context).viewPadding == EdgeInsets.zero
                    ? 40
                    : 56,
                fontFamily: 'Baiti',
                shadows: [
                  const BoxShadow(
                    color: Color(0x29000000),
                    offset: Offset(0, 3),
                    blurRadius: 6,
                    spreadRadius: 0,
                  ),
                ],
              ),
              overflow: TextOverflow.fade,
            ),
          ),
          h24(),
          _renderRowNew(context, items, 0),
          h12(),
          _renderRowNew(context, items, 2),
          h12(),
          _renderRowNew(context, items, 4),
        ],
      ),
    );

    // final total = context.select((_Model v) => v.items.data.length);
    // if (total <= 5) return const EmptyState('Мэдээлэл олдсонгүй');
    //
    final h = MediaQuery.of(context).size.width / 2 - pagePaddingVal;
    final maxHeight =
        MediaQuery.of(context).size.height - (h * 3 + pagePaddingVal * 3) - 80;
    print(maxHeight);
    //
    // final items = context.select((_Model v) => v.items);
    return Align(
      alignment: Alignment.center,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.center,
        runAlignment: WrapAlignment.center,
        spacing: pagePaddingVal / 2,
        runSpacing: pagePaddingVal / 2,
        children: items.data
            .asMap()
            .entries
            .map((e) => _renderItem(context, e.key, e.value))
            .toList(),
      ),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _renderItem(context, 0, items.data[0]),
            const SizedBox(height: pagePaddingVal),
            _renderItem(context, 1, items.data[1]),
            const SizedBox(height: pagePaddingVal),
            _renderItem(context, 2, items.data[2]),
            const SizedBox(height: pagePaddingVal),
          ],
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            //SizedBox(height: maxHeight),
            _renderItem(context, 3, items.data[3]),
            const SizedBox(height: pagePaddingVal),
            _renderItem(context, 4, items.data[4]),
            const SizedBox(height: pagePaddingVal),
            _renderItem(context, 5, items.data[5]),
            const SizedBox(height: pagePaddingVal),
          ],
        ),
      ],
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _renderItem(context, 0, items.data[0]),
            const SizedBox(height: pagePaddingVal),
            _renderItem(context, 1, items.data[1]),
            const SizedBox(height: pagePaddingVal * 2),
          ],
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _renderItem(context, 2, items.data[2]),
            const SizedBox(height: pagePaddingVal),
            _renderItem(context, 3, items.data[3]),
          ],
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: pagePaddingVal * 2),
            _renderItem(context, 4, items.data[4]),
            const SizedBox(height: pagePaddingVal),
            _renderItem(context, 5, items.data[5]),
          ],
        ),
      ],
    );
  }

  Widget _renderItem(
      BuildContext context, int index, TypeListResponseData data) {
    var w = MediaQuery.of(context).size.width / 2 - pagePaddingVal;
    final diff =
        MediaQuery.of(context).size.height - (w + pagePaddingVal / 2) * 3;
    if (diff < 0) {
      w = (MediaQuery.of(context).size.height - pagePaddingVal * 4) / 4;
    }

    return GestureDetector(
      child: BlurImage(
        data.imageUrl,
        w,
        w,
        borderRadius: pagePaddingVal / 4,
      ),
      onTap: () => push(context, TypePage(data)),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(pagePaddingVal / 4),
      child: SizedBox(
        // width: w,
        // height: w * 2,
        width: w,
        height: w,
        child: Stack(
          children: [
            BlurHash(hash: data.imageBlurHash),
            Align(
              alignment: Alignment.center,
              child: Image.network(data.imageUrl),
            ),
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => push(context, TypePage(data)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _renderItemNew(
    BuildContext context,
    TypeListResponseData data,
    int index,
  ) {
    late Color color;
    switch (index) {
      case 0:
        color = const Color(0xff2d3aab);
        break;
      case 1:
        color = const Color(0xff2dab94);
        break;
      case 2:
        color = const Color(0xff5c2dab);
        break;
      case 3:
        color = const Color(0xff92ab2d);
        break;
      case 4:
        color = const Color(0xffa51f1f);
        break;
      case 5:
        color = const Color(0xffab2d9e);
        break;
      default:
        color = const Color(0xff2d3aab);
    }

    return GestureDetector(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Container(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                children: [
                  Positioned(
                    left: constraints.maxWidth / 2,
                    top: -(constraints.maxWidth - constraints.maxHeight) / 2,
                    child: Container(
                      width: constraints.maxWidth,
                      height: constraints.maxWidth,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius:
                            BorderRadius.circular(constraints.maxWidth),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 15,
                    right: 15,
                    child: SvgPicture.asset('assets/svg/$index.svg'),
                  ),
                  Positioned(
                    left: 21,
                    right: 21,
                    bottom: 40,
                    child: Text(
                      data.nameNew,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontFamily: 'Mulish',
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 21,
                    bottom: 19,
                    child: Row(
                      children: [
                        const HeroIcon(HeroIcons.musicNote, size: 12),
                        w6(),
                        Text(
                          data.songsCount.toString(),
                          style: const TextStyle(
                            color: Color(0xfff2f4f7),
                            fontSize: 12,
                            fontFamily: 'Mulish',
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Positioned.fill(
                  //   child: Image.network(
                  //     data.imageUrl,
                  //     fit: BoxFit.cover,
                  //   ),
                  // ),
                  //     Positioned.fill(
                  //       child: Container(
                  //         decoration: BoxDecoration(
                  //           color: Colors.black.withOpacity(0.8),
                  //         ),
                  //       ),
                  //     ),
                  //     Align(
                  //       alignment: Alignment.center,
                  //       child: Padding(
                  //         padding: const EdgeInsets.all(8),
                  //         child: MongolText(
                  //           data.name,
                  //           style: const TextStyle(
                  //             color: Colors.white,
                  //             fontSize: 44,
                  //             fontFamily: 'Baiti',
                  //             shadows: [
                  //               BoxShadow(
                  //                 color: Color(0x29000000),
                  //                 offset: Offset(0, 3),
                  //                 blurRadius: 6,
                  //                 spreadRadius: 0,
                  //               ),
                  //             ],
                  //           ),
                  //           textAlign: MongolTextAlign.center,
                  //         ),
                  //       ),
                  //     )
                ],
              ),
            ),
          );
        },
      ),
      onTap: () => push(context, TypePage(data)),
    );
  }

  Widget _renderRowNew(BuildContext context, TypeListResponse items, int i) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: AspectRatio(
            aspectRatio: 1.2,
            child: _renderItemNew(context, items.data[i + 0], i + 0),
          ),
        ),
        w20(),
        Expanded(
          child: AspectRatio(
            aspectRatio: 1.2,
            child: _renderItemNew(context, items.data[i + 1], i + 1),
          ),
        ),
      ],
    );
  }
}
