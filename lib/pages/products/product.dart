import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:gerkaraoke/helpers/log.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/home/product.dart';
import 'package:gerkaraoke/views/loading.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';

class _Model extends ChangeNotifier {
  bool loading = true;
  final int id;

  late ProductListResponseData data;

  _Model(this.id) {
    final api = service<ApiService>();
    api.productDetail(id).then((value) {
      data = value;
    }).whenComplete(() {
      loading = false;
      notifyListeners();
    });
  }
}

class ProductPage extends StatelessWidget {
  const ProductPage(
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

    final document = context.select((_Model v) => v.data.content);
    return SingleChildScrollView(
      padding: pagePadding(context).copyWith(
        bottom: pagePaddingVal + MediaQuery.of(context).padding.bottom,
      ),
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _renderChildren(context, document),
      ),
    );
  }

  List<Widget> _renderChildren(BuildContext context, List<Map> document) {
    final children = <Widget>[];
    for (final item in document) {
      final Map data = item['data'];
      if (item['type'] == 'heading') {
        children.add(MongolText(
          data['content'],
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontFamily: 'MongolianScript',
              ),
        ));
      } else if (item['type'] == 'paragraph') {
        children.add(Padding(
          padding: const EdgeInsets.symmetric(horizontal: pagePaddingVal / 2),
          child: MongolText(
            data['content'],
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontFamily: 'MongolianScript',
                ),
          ),
        ));
      } else if (item['type'] == 'image') {
        children.add(Padding(
          padding: const EdgeInsets.symmetric(horizontal: pagePaddingVal / 2),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(pagePaddingVal / 4),
            child: Image.network(
              data['url'],
              width: MediaQuery.of(context).size.shortestSide / 1.2,
            ),
          ),
        ));
      }
    }
    return children;
  }
}
