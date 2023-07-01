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
