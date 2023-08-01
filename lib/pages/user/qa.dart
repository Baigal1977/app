import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/views/loading.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';

class QAPage extends StatelessWidget {
  const QAPage({super.key});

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
      body: Consumer<AppModel>(
        builder: (context, model, _) => BackgroundImage(
          child: _renderBody(context),
        ),
      ),
    );
  }

  Widget _renderBody(BuildContext context) {
    return FutureBuilder(
      future: service<ApiService>().faqs(),
      builder: (context, data) {
        if (data.connectionState != ConnectionState.done) {
          return const Loading();
        }

        if (!data.hasData) return const Loading();
        if (data.hasError) return const Loading();

        final children = <Widget>[];
        final map = (data.data as Map);

        final horizontal = context.select(
          (AppModel v) => v.directionHorizontal,
        );

        if (horizontal) {
          for (var value in map['items']) {
            children.addAll([
              Text(
                value['q'],
                style: const TextStyle(
                  fontFamily: 'Mulish',
                  color: Color(0xfff2f4f7),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  fontStyle: FontStyle.normal,
                ),
              ),
              h12(),
              Text(
                value['a'],
                style: const TextStyle(
                  fontFamily: 'Mulish',
                  color: Color(0xc9f2f4f7),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  fontStyle: FontStyle.normal,
                ),
              ),
              h48(),
            ]);
          }
        } else {
          for (var value in map['items_new']) {
            children.addAll([
              MongolText(
                value['q'],
                style: const TextStyle(
                  fontFamily: 'ClassicalMongolianDashitseden',
                  color: Color(0xffffffff),
                  fontSize: 20,
                  fontWeight: FontWeight.w400,
                  fontStyle: FontStyle.normal,
                ),
              ),
              h12(),
              MongolText(
                value['a'],
                style: const TextStyle(
                  fontFamily: 'ClassicalMongolianDashitseden',
                  color: Color(0xccffffff),
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                  fontStyle: FontStyle.normal,
                ),
              ),
              h48(),
            ]);
          }
        }

        return SingleChildScrollView(
          padding: pagePadding(context).copyWith(
            top: horizontal ? 0 : MediaQuery.of(context).padding.top + 24,
          ),
          scrollDirection: horizontal ? Axis.vertical : Axis.horizontal,
          child: horizontal
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: MediaQuery.of(context).padding.top),
                    h24(),
                    const Text(
                      "Дуртай дуугаа сонсоод, дуул",
                      style: TextStyle(
                        fontFamily: 'Mulish',
                        color: Color(0xfff2f4f7),
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        fontStyle: FontStyle.normal,
                      ),
                    ),
                    const Text(
                      "Түгээмэл асуулт, хариулт",
                      style: TextStyle(
                        fontFamily: 'Mulish',
                        color: Color(0xfff2f2f2),
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        fontStyle: FontStyle.normal,
                      ),
                    ),
                    h48(),
                    ...children,
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const MongolText(
                      "ᠲᠦᢉᠡᠮᠡᠯ ᠠᠰᠠᠭᠤᠯᠲᠠ᠂ ᠬᠠᠷᠢᠭᠤᠯᠲᠠ",
                      style: TextStyle(
                        fontFamily: 'ClassicalMongolianDashitseden',
                        color: Color(0xffffffff),
                        fontSize: 26,
                        fontWeight: FontWeight.w400,
                        fontStyle: FontStyle.normal,
                      ),
                    ),
                    w36(),
                    ...children,
                  ],
                ),
        );
      },
    );
  }
}
