import 'package:flutter/material.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:gerkaraoke/components/blur_image.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/pages/type.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/type.dart';
import 'package:gerkaraoke/views/empty/empty_state.dart';
import 'package:gerkaraoke/views/loading.dart';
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
          Center(
            child: MongolText(
              'ᠳᠠᠭᠤᠨ ᠤ ᠲᠥᠷᠥᠯ',
              style: TextStyle(
                color: Color(0xff5c6bef),
                fontSize: MediaQuery.of(context).viewPadding == EdgeInsets.zero ? 40 : 56,
                fontFamily: 'Baiti',
                shadows: [
                  BoxShadow(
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
    final maxHeight = MediaQuery.of(context).size.height - (h * 3 + pagePaddingVal * 3) - 80;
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
        children: items.data.asMap().entries.map((e) => _renderItem(context, e.key, e.value)).toList(),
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

  Widget _renderItem(BuildContext context, int index, TypeListResponseData data) {
    var w = MediaQuery.of(context).size.width / 2 - pagePaddingVal;
    final diff = MediaQuery.of(context).size.height - (w + pagePaddingVal / 2) * 3;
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

  Widget _renderItemNew(BuildContext context, TypeListResponseData data) {
    return GestureDetector(
      child: Container(
        color: Colors.black,
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.network(
                data.imageUrl,
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.8),
                ),
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: MongolText(
                  data.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 44,
                    fontFamily: 'Baiti',
                    shadows: [
                      BoxShadow(
                        color: Color(0x29000000),
                        offset: Offset(0, 3),
                        blurRadius: 6,
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  textAlign: MongolTextAlign.center,
                ),
              ),
            )
          ],
        ),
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
            aspectRatio: 1.5,
            child: _renderItemNew(context, items.data[i + 0]),
          ),
        ),
        w12(),
        Expanded(
          child: AspectRatio(
            aspectRatio: 1.5,
            child: _renderItemNew(context, items.data[i + 1]),
          ),
        ),
      ],
    );
  }
}
