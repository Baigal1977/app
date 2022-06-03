import 'package:flutter/material.dart';
import 'package:gerkaraoke/components/blur_image.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/services.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/pages/products/product.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/services/entities/home/product.dart';
import 'package:gerkaraoke/views/loading.dart';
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

    return ListView.separated(
      separatorBuilder: (BuildContext context, int index) => h36(),
      padding: const EdgeInsets.all(pagePaddingVal),
      itemCount: data.data.length,
      itemBuilder: (BuildContext context, int index) => _renderItem(context, data.data[index]),
    );
  }

  Widget _renderItem(BuildContext context, ProductListResponseData data) {
    return GestureDetector(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            data.name,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          h12(),
          BlueImage(
            data.url,
            MediaQuery.of(context).size.width,
            MediaQuery.of(context).size.width / 4 * 3,
            borderRadius: pagePaddingVal / 2,
          ),
        ],
      ),
      onTap: () => push(context, ProductPage(data.id)),
    );
  }
}
