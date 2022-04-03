import 'package:flutter/material.dart';
import 'package:karaoke/components/blurhash_image.dart';
import 'package:karaoke/helpers/navigation.dart';
import 'package:karaoke/helpers/services.dart';
import 'package:karaoke/helpers/ui.dart';
import 'package:karaoke/pages/products/product.dart';
import 'package:karaoke/services/api.dart';
import 'package:karaoke/services/entities/home/product.dart';
import 'package:karaoke/views/divider.dart';
import 'package:karaoke/views/loading.dart';
import 'package:provider/provider.dart';

class _Model extends ChangeNotifier {
  bool loading = true;
  late ProductListResponse data;

  _Model() {
    final api = service<ApiService>();
    api.products().then((value) {
      data = value;
    }).whenComplete(() {
      loading = false;
      notifyListeners();
    });
  }
}

class ProductsPage extends StatelessWidget {
  const ProductsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ChangeNotifierProvider(
        create: (_) => _Model(),
        builder: (context, _) => _renderBody(context),
      ),
    );
  }

  Widget _renderBody(BuildContext context) {
    final loading = context.select((_Model v) => v.loading);
    if (loading) return const Loading();

    final data = context.select((_Model v) => v.data);

    return Column(
      children: data.data
          .map(
            (e) => Expanded(child: _renderItem(context, e)),
          )
          .toList(),
    );
  }

  Widget _renderItem(BuildContext context, ProductListResponseData data) {
    return BlurHashImageView(
      hash: data.hash,
      url: data.url,
      borderRadius: 0,
      onPressed: () => push(context, ProductPage(data.id)),
    );
  }
}
