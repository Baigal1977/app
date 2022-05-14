import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class _Model extends ChangeNotifier {}

class SavedPage extends StatelessWidget {
  const SavedPage({Key? key}) : super(key: key);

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
    return Container();
  }
}
