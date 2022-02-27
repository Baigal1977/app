import 'package:flutter/material.dart';
import 'package:mongol/mongol.dart';

class HomeTabCategoriesView extends StatelessWidget {
  const HomeTabCategoriesView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.shortestSide / 3;
    return SingleChildScrollView(
      child: Wrap(
        children: [
          for (var i = 0; i <= 10; i++)
            Container(
              width: w,
              height: w * 2,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: const NetworkImage(
                    'https://images.unsplash.com/photo-1645844235135-de673bcc4792?ixlib=rb-1.2.1&ixid=MnwxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8&auto=format&fit=crop&w=400&q=80',
                  ),
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.low,
                  colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.5), BlendMode.darken),
                ),
              ),
              child: MongolText(
                'Aaaaa',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
