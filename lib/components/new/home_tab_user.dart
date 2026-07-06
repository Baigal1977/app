import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gerkaraoke/components/script_mode_toggle.dart';
import 'package:gerkaraoke/helpers/navigation.dart';
import 'package:gerkaraoke/helpers/ui.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/auth/login.dart';
import 'package:gerkaraoke/pages/auth/register.dart';
import 'package:gerkaraoke/pages/contact.dart';
import 'package:gerkaraoke/pages/user/downloads.dart';
import 'package:gerkaraoke/pages/user/plan.dart';
import 'package:gerkaraoke/pages/user/promo.dart';
import 'package:gerkaraoke/pages/user/qa.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:heroicons/heroicons.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';

class HomeTabUserView extends StatelessWidget {
  const HomeTabUserView({super.key});

  @override
  Widget build(BuildContext context) {
    final me = context.select((AppModel v) => v.me);
    if (me == null) {
      return _renderAuth(context);
    }

    return _renderProfile(context);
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
            h24(),
            Text(
              "ДУРТАЙ ДУУТАЙГАА ХАМТДАА",
              style: GoogleFonts.mulish(
                color: const Color(0xffffffff),
                fontSize: 24,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.normal,
              ),
              textAlign: TextAlign.center,
            ),
            h12(),
            Text(
              "Дуртай дуугаа сонсоод, дуул",
              style: GoogleFonts.mulish(
                color: const Color(0xfff2f4f7),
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
                padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xff9747ff),
                      Color(0xff830276),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  'Нэвтрэх',
                  style: GoogleFonts.mulish(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            h20(),
            GestureDetector(
              onTap: () => push(context, const RegisterPage()),
              child: Text(
                'Бүртгүүлэх',
                style: GoogleFonts.mulish(
                  color: Colors.white,
                  fontSize: 15,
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
                  padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 16),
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

  String? _s(a) {
    if (a == null) {
      return null;
    }

    if (a.toString().isEmpty) {
      return null;
    }

    return a.toString();
  }

  Widget _renderProfile(BuildContext context) {
    final me = context.select((AppModel v) => v.me) as Map;
    final name = _s(me['name']) ?? _s(me['email']) ?? _s(me['phone']) ?? '-';

    final horizontal = context.select((AppModel v) => v.directionHorizontal);
    if (horizontal) {
      return SingleChildScrollView(
        padding: pagePadding(context).copyWith(
          top: MediaQuery.of(context).padding.top,
          bottom: MediaQuery.of(context).padding.bottom,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            h24(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _renderLogoutButton(context),
              ],
            ),
            Text(
              "Сайн уу!",
              style: GoogleFonts.mulish(
                color: const Color(0xfff2f4f7),
                fontSize: 16,
                fontWeight: FontWeight.w400,
                fontStyle: FontStyle.normal,
              ),
            ),
            h6(),
            Text(
              name,
              style: GoogleFonts.mulish(
                color: const Color(0xffffffff),
                fontSize: 24,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.normal,
              ),
            ),
            h48(),
            Text(
              'Хэл / бичиг',
              style: GoogleFonts.mulish(
                color: const Color(0xccf2f4f7),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            h12(),
            const Align(
              alignment: Alignment.centerLeft,
              child: ScriptModeToggle(),
            ),
            h24(),
            _renderCard(
              context,
              'sort 1.svg',
              'Төлбөрийн мэдээлэл',
              () => push(context, const PlanPage()),
            ),
            h24(),
            _renderCard(
              context,
              'coupon 1.svg',
              'Промо код оруулах',
              () => push(context, const PromoPage()),
            ),
            h24(),
            _renderCard(
              context,
              'qa 1.svg',
              'Түгээмэл асуулт',
              () => push(context, const QAPage()),
            ),
            h24(),
            _renderCard(
              context,
              'sort 1.svg',
              'Татсан дуу',
              () => push(context, const DownloadsPage()),
            ),
            h24(),
            _renderCard(
              context,
              'Vector.svg',
              'Холбоо барих',
              () => push(context, const ContactPage()),
            ),
          ],
        ),
      );
    }

    // Scrollable: the 5 vertical cards (2 per row, ~1.4 aspect) don't fit on
    // most screens — without this the profile overflows in bichig mode.
    return SingleChildScrollView(
      padding: pagePadding(context).copyWith(
        top: MediaQuery.of(context).padding.top + 24,
        bottom: MediaQuery.of(context).padding.bottom + 24,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              const MongolText(
                "ᠰᠠᠶᠢᠨ ᠤᠤ",
                style: TextStyle(
                  fontFamily: 'ClassicalMongolianDashitseden',
                  color: Color(0xffffffff),
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                  fontStyle: FontStyle.normal,
                ),
              ),
              h20(),
              MongolText(
                name,
                style: const TextStyle(
                  fontFamily: 'ClassicalMongolianDashitseden',
                  color: Color(0xffffffff),
                  fontSize: 20,
                  fontWeight: FontWeight.w400,
                  fontStyle: FontStyle.normal,
                ),
              ),
            ],
          ),
          w24(),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _renderLogoutButton(context),
                  ],
                ),
                h48(),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: ScriptModeToggle(),
                ),
                h24(),
                Wrap(
                  runSpacing: 24,
                  spacing: 24,
                  children: [
                    _renderCardNew(
                      context,
                      'sort 1.svg',
                      'ᠲᠥᠯᠦᠪᠦᠷᠢ ᠶ᠋ᠢᠨ ᠮᠡᠳᠡᢉᠡᠯᠡᠯ',
                      () => push(context, const PlanPage()),
                    ),
                    _renderCardNew(
                      context,
                      'coupon 1.svg',
                      'ᢈᠥᠩᢉᠡᠯᠡᠯᠲᠡ ᠶ᠋ᠢᠨ ᠻᠣᠳ ᠣᠷᠤᠭᠤᠯᠬᠤ',
                      () => push(context, const PromoPage()),
                    ),
                    _renderCardNew(
                      context,
                      'qa 1.svg',
                      'ᠲᠦᢉᠡᠮᠡᠯ ᠠᠰᠠᠭᠤᠯᠲᠠ ᠬᠠᠷᠢᠭᠤᠯᠲᠠ',
                      () => push(context, const QAPage()),
                    ),
                    _renderCardNew(
                      context,
                      'sort 1.svg',
                      'ᠲᠠᠲᠠᢉᠰᠠᠨ ᠳᠠᠭᠤᠤ',
                      () => push(context, const DownloadsPage()),
                    ),
                    _renderCardNew(
                      context,
                      'Vector.svg',
                      'ᠬᠣᠯᠪᠤᠭ᠎ᠠ ᠪᠠᠷᠢᠬᠤ',
                      () => push(context, const ContactPage()),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _renderCard(
    BuildContext context,
    String icon,
    String label,
    Function onTap,
  ) {
    return GestureDetector(
      onTap: () => onTap(),
      behavior: HitTestBehavior.translucent,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: const Color(0xff9644f9).withOpacity(0.4),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            _renderIcon(context, icon),
            w20(),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.mulish(
                  color: const Color(0xfff2f2f2),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  fontStyle: FontStyle.normal,
                ),
              ),
            ),
            const HeroIcon(HeroIcons.chevronRight, color: Color(0xff573353)),
          ],
        ),
      ),
    );
  }

  Widget _renderIcon(BuildContext context, String icon) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xff371A40),
            Color(0xff10091B),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SvgPicture.asset('assets/icons/$icon'),
        ],
      ),
    );
  }

  Widget _renderLogoutButton(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: Material(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white.withOpacity(0.5),
        child: InkWell(
          onTap: () => context.read<AppModel>().logout(),
          borderRadius: BorderRadius.circular(16),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              HeroIcon(HeroIcons.logout, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _renderCardNew(
    BuildContext context,
    String icon,
    String label,
    Function() onTap,
  ) {
    return LayoutBuilder(builder: (context, constraints) {
      return GestureDetector(
        onTap: () => onTap(),
        behavior: HitTestBehavior.translucent,
        child: Container(
          width: constraints.constrainWidth() / 2 - 24 / 2,
          height: (constraints.constrainWidth() / 2) * 1.4,
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color(0xff9644f9).withOpacity(0.4),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Stack(
            children: [
              const Positioned(
                top: 11,
                right: 9,
                child: HeroIcon(
                  HeroIcons.chevronRight,
                  color: Color(0xffa63de5),
                ),
              ),
              Positioned(
                bottom: 16,
                right: 16,
                child: _renderIcon(context, icon),
              ),
              Positioned(
                left: 9,
                top: 11,
                bottom: 11,
                child: MongolText(
                  label,
                  style: const TextStyle(
                    fontFamily: 'ClassicalMongolianDashitseden',
                    color: Color(0xffffffff),
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                    fontStyle: FontStyle.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
