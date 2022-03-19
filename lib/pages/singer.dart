import 'package:flutter/material.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:karaoke/helpers/services.dart';
import 'package:karaoke/helpers/ui.dart';
import 'package:karaoke/services/api.dart';
import 'package:karaoke/services/entities/singer/singer.dart';
import 'package:karaoke/services/entities/singer/singer_detail.dart';
import 'package:karaoke/views/loading.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';

class _Model extends ChangeNotifier {
  final int id;
  bool loading = true;

  late SingerDetailResponse singerData;

  _Model(this.id) {
    final api = service<ApiService>();
    api.singerDetail(id).then((value) {
      singerData = value;
    }).whenComplete(() {
      loading = false;
      notifyListeners();
    });
  }
}

class SingerPage extends StatelessWidget {
  const SingerPage(this.data, {Key? key}) : super(key: key);

  final SingerListResponseData data;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ChangeNotifierProvider(
        create: (_) => _Model(data.id),
        builder: (context, _) => Column(
          children: [
            _renderHeader(context),
            _renderBody(context),
          ],
        ),
      ),
    );
  }

  _Model _v(BuildContext context) => context.read<_Model>();

  Widget _renderHeader(BuildContext context) {
    return AspectRatio(
      aspectRatio: 2 / 1,
      child: Stack(
        children: [
          const Positioned.fill(child: BlurHash(hash: 'L5H2EC=PM+yV0g-mq.wG9c010J}I')),
          Align(
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(pagePaddingVal / 4),
                image: DecorationImage(
                  image: NetworkImage(data.smallImgUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            alignment: Alignment.center,
          ),
        ],
      ),
    );
  }

  Widget _renderScrollView(BuildContext context) {
    final data = context.select((_Model v) => v.singerData.data.songs);
    return Expanded(
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) => _renderItem(context, data[index], index),
        itemCount: data.length,
      ),
    );
  }

  Widget _renderItem(BuildContext context, SingerDetailResponseDataSongs data, int index) {
    return Padding(
      padding: pagePadding(context),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            '${index + 1}',
            style: Theme.of(context).textTheme.caption?.copyWith(fontFamily: 'MongolianScript'),
          ),
          h12(),
          MongolText(
            data.nameScript,
            overflow: TextOverflow.fade,
            style: Theme.of(context).textTheme.bodyText2?.copyWith(fontFamily: 'MongolianScript'),
          ),
        ],
      ),
    );
  }

  Widget _renderBody(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Loading();

    return _renderScrollView(context);
  }
}
