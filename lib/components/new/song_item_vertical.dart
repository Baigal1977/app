import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/pages/song.dart';
import 'package:gerkaraoke/services/entities/song/song.dart';
import 'package:mongol/mongol.dart';

class NewSongItemVertical extends StatelessWidget {
  const NewSongItemVertical(this.data, {super.key});

  final SongListResponseData data;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      return SizedBox(
        width: constraints.constrainWidth() / 4,
        child: GestureDetector(
          onTap: () => push(context, SongPage(data.id)),
          behavior: HitTestBehavior.translucent,
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 9),
                height: 58,
                width: 58,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  border: Border.all(
                    color: const Color(0x26ffffff),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(58),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(58),
                  child: data.singers.isEmpty
                      ? const Icon(Icons.person, color: Color(0x66ffffff))
                      : Image.network(
                          data.singers.first.smallImageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.person,
                            color: Color(0x66ffffff),
                          ),
                        ),
                ),
              ),
              h20(),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxHeight: 240,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MongolText(
                      data.nameScript,
                      style: const TextStyle(
                        color: Color(0xfff2f4f7),
                        fontSize: 20,
                        fontFamily: 'ClassicalMongolianDashitseden',
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    MongolText(
                      data.singers.isEmpty
                          ? '—'
                          : data.singers.map((singer) => singer.nameScript).join(", "),
                      style: const TextStyle(
                        color: Color(0xccf2f4f7),
                        fontFamily: 'ClassicalMongolianDashitseden',
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
