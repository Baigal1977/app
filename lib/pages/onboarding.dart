import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mongol/mongol.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:gerkaraoke/components/background.dart';
import 'package:gerkaraoke/helpers/connectivity.dart';
import 'package:gerkaraoke/models/app.dart';
import 'package:gerkaraoke/pages/home.dart';
import 'package:gerkaraoke/pages/offline_home.dart';
import 'package:gerkaraoke/services/api.dart';
import 'package:gerkaraoke/views/loading.dart';

const _onboardedKey = 'onboarded';

/// First-launch gate: shows the language/script picker once, then remembers the
/// choice. On every later launch it goes straight to [HomePage]. The chosen
/// script also drives `AppModel.direction` (persisted under `direction`).
class OnboardingGate extends StatefulWidget {
  const OnboardingGate({super.key});

  @override
  State<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<OnboardingGate> {
  bool? _onboarded;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _onboarded = prefs.getBool(_onboardedKey) ?? false);
  }

  Future<void> _select(Axis direction) async {
    context.read<AppModel>().direction = direction;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardedKey, true);
    if (mounted) setState(() => _onboarded = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_onboarded == null) return const Loading();
    if (_onboarded!) return const _RootRouter();
    return _OnboardingView(onSelect: _select);
  }
}

/// Decides the boot destination once onboarding is done. Offline + a saved
/// session → straight to the downloads-only [OfflineHomePage] (the normal home
/// tabs would just show empty, network-backed lists). Otherwise the usual
/// [HomePage].
class _RootRouter extends StatefulWidget {
  const _RootRouter();

  @override
  State<_RootRouter> createState() => _RootRouterState();
}

class _RootRouterState extends State<_RootRouter> {
  bool _deciding = true;
  bool _offline = false;
  bool _hasSession = false;

  @override
  void initState() {
    super.initState();
    _decide();
  }

  Future<void> _decide() async {
    final online = await Connectivity.isOnline();
    final token = await ApiService.token;
    if (!mounted) return;
    context.read<AppModel>().offline = !online;
    setState(() {
      _deciding = false;
      _offline = !online;
      _hasSession = token != null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_deciding) return const Loading();
    if (_offline && _hasSession) return const OfflineHomePage();
    return const HomePage();
  }
}

class _OnboardingView extends StatelessWidget {
  const _OnboardingView({required this.onSelect});

  final void Function(Axis direction) onSelect;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BackgroundImage(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Хэл сонгоно уу',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.mulish(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Дараа нь Профайл хэсгээс өөрчилж болно',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.mulish(
                    color: const Color(0xccf2f4f7),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 40),
                _choice(
                  onTap: () => onSelect(Axis.horizontal),
                  child: Text(
                    'Монгол',
                    style: GoogleFonts.mulish(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _choice(
                  onTap: () => onSelect(Axis.vertical),
                  child: const SizedBox(
                    height: 96,
                    child: MongolText(
                      'ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ',
                      style: TextStyle(
                        fontFamily: 'ClassicalMongolianDashitseden',
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _choice({required VoidCallback onTap, required Widget child}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0x339543f6)),
        ),
        child: child,
      ),
    );
  }
}
