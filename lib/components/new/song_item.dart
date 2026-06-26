import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/pages/song.dart';
import 'package:gerkaraoke/services/entities/song/song.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:heroicons/heroicons.dart';

class NewSongItem extends StatelessWidget {
  const NewSongItem(this.item, {super.key});

  final SongListResponseData item;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
        push(context, SongPage(item.id));
      },
      behavior: HitTestBehavior.translucent,
      child: Container(
        margin: const EdgeInsets.only(bottom: 24),
        child: Row(
          children: [
            Container(
              height: 60,
              width: 60,
              decoration: BoxDecoration(
                border: Border.all(
                  color: const Color(0x26ffffff),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(30),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: item.singers.isEmpty
                    ? const Icon(Icons.person, color: Color(0x66ffffff))
                    : CachedNetworkImage(
                        imageUrl: item.singers.first.smallImageUrl,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => const Icon(
                          Icons.person,
                          color: Color(0x66ffffff),
                        ),
                      ),
              ),
            ),
            w12(),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.singers.isEmpty
                        ? '—'
                        : item.singers.map((e) => e.name).join(", "),
                    style: GoogleFonts.mulish(
                      color: const Color(0xfff2f4f7),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    item.name,
                    style: GoogleFonts.mulish(
                      color: const Color(0xccf2f4f7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const HeroIcon(HeroIcons.play),
          ],
        ),
      ),
    );
  }
}
