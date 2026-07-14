import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/type.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/type.dart';
import 'package:gerkaraoke/views/empty/empty_state.dart';
import 'package:gerkaraoke/views/loading.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:heroicons/heroicons.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';

class _Model extends ChangeNotifier {
  bool loading = true;
  late TypeListResponse items;
  var controller = ScrollController();

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (_disposed) return;
    super.notifyListeners();
  }

  _Model() {
    final api = service<ApiService>();
    api.types().then((value) {
      items = value;
    }).whenComplete(() {
      loading = false;
      notifyListeners();
    });
  }
}

class TypesPage extends StatelessWidget {
  const TypesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: Container(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 26,
            left: 26,
          ),
          child: Row(
            children: [
              renderLeading(context),
            ],
          ),
        ),
      ),
      body: BackgroundImage(
        child: ChangeNotifierProvider(
          create: (_) => _Model(),
          builder: (context, _) => _renderBody(context),
        ),
      ),
    );
  }

  Widget _renderBody(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Loading(key: ValueKey(0));

    final total = context.select((_Model v) => v.items.data.length);
    if (total <= 5) return const EmptyState('Мэдээлэл олдсонгүй');

    final items = context.select((_Model v) => v.items);

    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    if (horizontal) {
      return Container(
        padding: const EdgeInsets.all(pagePaddingVal),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Clear the transparent app-bar / back button, no more.
            SizedBox(height: MediaQuery.of(context).padding.top + 64),
            Text(
              'Дуртай дуугаа сонсоод, дуул',
              style: GoogleFonts.mulish(
                color: const Color(0xfff2f4f7),
              ),
            ),
            Text(
              'Ангилал',
              style: GoogleFonts.mulish(
                color: Colors.white,
                fontSize: 26,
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

    return Padding(
      padding: const EdgeInsets.all(24).copyWith(
        top: 24 + MediaQuery.of(context).padding.top,
        bottom: 24 + MediaQuery.of(context).padding.bottom,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Column(
            children: [
              const MongolText(
                'ᠠᠩᠭᠢᠯᠠᠯ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontFamily: 'ClassicalMongolianDashitseden',
                ),
              ),
              h20(),
              const MongolText(
                'ᠳᠤᠷᠠᠲᠠᠢ ᠳ᠋ᠠᠭᠤ ᠪᠠᠨ ᠰᠣᠨᠤᠰᠤᠭᠠᠳ᠂ ᠳᠤᠤᠯᠠ',
                style: TextStyle(
                  color: Color(0xb2ffffff),
                  fontSize: 16,
                  fontFamily: 'ClassicalMongolianDashitseden',
                ),
              ),
            ],
          ),
          w24(),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  children: items.data
                      .asMap()
                      .entries
                      .map((e) => SizedBox(
                            width: constraints.constrainWidth() / 2 - 10,
                            height: constraints.constrainHeight() / 3 - 10,
                            child: _renderItemNew(context, e.value, e.key),
                          ))
                      .toList(),
                );
              },
            ),
          ),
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

    final horizontal = context.select((AppModel v) => v.directionHorizontal);

    return GestureDetector(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = max(
            constraints.constrainWidth(),
            constraints.constrainHeight(),
          );

          final h = min(
            constraints.constrainWidth(),
            constraints.constrainHeight(),
          );

          final top = -(w - h) / 2;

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
                    left: constraints.constrainWidth() / 2,
                    top: top,
                    child: Container(
                      width: w,
                      height: w,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(w),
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
                    child: horizontal
                        ? Text(
                            data.nameNew,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.mulish(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          )
                        : MongolText(
                            data.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontFamily: 'ClassicalMongolianDashitseden',
                            ),
                          ),
                  ),
                  Positioned(
                    left: horizontal ? 21 : null,
                    bottom: horizontal ? 19 : 15,
                    right: horizontal ? null : 15,
                    child: Row(
                      children: [
                        const HeroIcon(HeroIcons.musicalNote, size: 12),
                        w6(),
                        Text(
                          data.songsCount.toString(),
                          style: GoogleFonts.mulish(
                            color: const Color(0xfff2f4f7),
                            fontSize: 12,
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
            aspectRatio: 1,
            child: _renderItemNew(context, items.data[i + 0], i + 0),
          ),
        ),
        w20(),
        Expanded(
          child: AspectRatio(
            aspectRatio: 1,
            child: _renderItemNew(context, items.data[i + 1], i + 1),
          ),
        ),
      ],
    );
  }
}
