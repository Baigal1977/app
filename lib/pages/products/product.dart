import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:karaoke/helpers/services.dart';
import 'package:karaoke/helpers/ui.dart';
import 'package:karaoke/services/api.dart';
import 'package:karaoke/services/entities/home/product.dart';
import 'package:karaoke/views/loading.dart';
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
      child: Html(data: document),
    );
  }
}
