import 'package:flutter/material.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/auth/login.dart';
import 'package:gerkaraoke/pages/auth/register.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';

class HomeTabUserView extends StatelessWidget {
  const HomeTabUserView({super.key});

  @override
  Widget build(BuildContext context) {
    return _renderAuth(context);
  }

  Widget _renderAuth(BuildContext context) {
    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    if (horizontal) {
      return Padding(
        padding: const EdgeInsets.all(42),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              "ДУРТАЙ ДУУТАЙГАА ХАМТДАА",
              style: TextStyle(
                fontFamily: 'Mulish',
                color: Color(0xffffffff),
                fontSize: 24,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.normal,
              ),
              textAlign: TextAlign.center,
            ),
            h12(),
            const Text(
              "Дуртай дуугаа сонсоод, дуул",
              style: TextStyle(
                fontFamily: 'Mulish',
                color: Color(0xfff2f4f7),
                fontSize: 16,
                fontWeight: FontWeight.w400,
                fontStyle: FontStyle.normal,
              ),
              textAlign: TextAlign.center,
            ),
            h36(),
            GestureDetector(
              onTap: () => push(context, const LoginPage()),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 80, vertical: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xff9747ff),
                      Color(0xff830276),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Text(
                  'Нэвтрэх',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontFamily: 'Mulish',
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            h20(),
            GestureDetector(
              onTap: () => push(context, const RegisterPage()),
              child: const Text(
                'Бүртгүүлэх',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontFamily: 'Mulish',
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(42),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MongolText(
                'ᠳᠤᠷᠠᠲᠠᠢ ᠳᠠᠭᠤᠤ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontFamily: 'ClassicalMongolianDashitseden',
                ),
              ),
              MongolText(
                'ᠲᠠᠢ ᠪᠠᠨ ᠬᠠᠮᠲᠤ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontFamily: 'ClassicalMongolianDashitseden',
                ),
              ),
              MongolText(
                "ᠳᠤᠷᠠᠲᠠᠢ ᠳ᠋ᠠᠭᠤ᠎ᠪᠠᠨ ᠰᠣᠨᠤᠰᠤᠭᠠᠳ᠂ ᠳᠤᠤᠯᠠ",
                style: TextStyle(
                  fontFamily: 'ClassicalMongolianDashitseden',
                  color: Color(0xb2ffffff),
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  fontStyle: FontStyle.normal,
                ),
              ),
            ],
          ),
          w12(),
          Expanded(child: Container()),
          w12(),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () => push(context, const LoginPage()),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 80, horizontal: 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xff9747ff),
                        Color(0xff830276),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const MongolText(
                    "ᠨᠡᠪᠲᠡᠷᠡᠬᠦ",
                    style: TextStyle(
                      fontFamily: 'ClassicalMongolianDashitseden',
                      color: Color(0xfff2f4f7),
                      fontSize: 26,
                      fontWeight: FontWeight.w400,
                      fontStyle: FontStyle.normal,
                    ),
                  ),
                ),
              ),
              w20(),
              GestureDetector(
                onTap: () => push(context, const RegisterPage()),
                child: const MongolText(
                  "ᠪᠥᠷᠢᠳᠬᠡᠭᠦᠯᠬᠦ",
                  style: TextStyle(
                    fontFamily: 'ClassicalMongolianDashitseden',
                    color: Color(0xfff2f4f7),
                    fontSize: 26,
                    fontWeight: FontWeight.w400,
                    fontStyle: FontStyle.normal,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
