# CLAUDE.md — gerkaraoke Flutter app

Legacy Flutter client (Dart SDK <3.0, Flutter **3.10.6 via fvm** — plain `flutter` is not on PATH, always use `fvm flutter ...`). Talks to the NestJS rebuild API at `karaokemn-production.up.railway.app/api/v1` (see `lib/services/api.dart`). That is **production** — be careful with writes (register, play counts, favorites).

```bash
fvm flutter pub get
fvm flutter analyze --no-pub    # must stay at 0 errors; ~114 pre-existing warnings are known noise
fvm flutter run -d <device-id> --no-pub
```

## Verifying changes on the iOS simulator (autonomous test loop)

There is no UI-tap driver available, so verification works by making the app **drive itself** with temporary code, then watching the run log and taking screenshots. This loop has caught real bugs (layout overflows, GlobalKey reparenting crashes, tofu glyphs) that `analyze` cannot see — use it for any UI-affecting change.

1. **Find a booted simulator** (boot one in Simulator.app if none):
   ```bash
   xcrun simctl list devices booted   # grab the UDID
   ```

2. **Inject TEMP-DEBUG auto-drive code** (all pieces marked with a `// TEMP-DEBUG` comment so they are easy to strip):
   - Skip onboarding: in `lib/pages/lifecycle.dart` swap `home: const OnboardingGate()` → `home: const HomePage()` (+ temp import).
   - In `_HomePageState.initState` (`lib/pages/home.dart`) add staggered `Future.delayed` steps that reproduce the scenario, each printing a marker:
     ```dart
     Future.delayed(const Duration(seconds: 4), () {
       if (!mounted) return;
       debugPrint('TEMP-DEBUG: vertical mode');
       context.read<AppModel>().direction = Axis.vertical;
     });
     ```
     Useful drives: `changeTab(AppModel.tabTypes)` (profile), `direction = Axis.vertical/horizontal` (script mode), `push(context, KaraokePage(id))` + `MyApp.navigatorKey.currentState?.maybePop()`, `appModel.logout()`, fake login `appModel.me = {'name': 'Test'}`, queue a song via `api.songs()` → `api.songDetail(id)` → `appModel.add(detail.data)`.

3. **Run in the background, wait for markers, screenshot:**
   ```bash
   fvm flutter run -d <UDID> --no-pub > /tmp/run.log 2>&1 &
   # poll /tmp/run.log for the TEMP-DEBUG marker, then:
   xcrun simctl io <UDID> screenshot /tmp/shot.png
   ```
   First build takes 1–3 min; subsequent runs ~30 s. Poll every 1 s for tight timing — a marker printed at t+5 s can otherwise be screenshotted after a later step already changed the screen.

4. **Inspect:** read the screenshots (crop/zoom with a small PIL script for glyph-level checks) and grep the log:
   ```bash
   grep -n 'EXCEPTION CAUGHT\|Another exception\|Unhandled Exception' /tmp/run.log
   ```
   Known non-fatal noise: "Bad state: Cannot clone a disposed image" on player pop, 403s on stale signed image URLs from the persisted queue.

5. **Clean up before committing:** remove every `TEMP-DEBUG` block/import, restore `OnboardingGate`, re-run `fvm flutter analyze --no-pub` (0 errors), `pkill -f 'flutter run'`.

### Test fixtures / gotchas

- Song **2000270** ("Дурлал гэдэг", live import) has a real Traditional-script XML → vertical bichig lyrics. Song **100001821** (same title, admin upload) has no script XML → must render horizontal Cyrillic lyrics even in bichig mode (`_Model.hasScriptLyrics` in `karaoke.dart`).
- SharedPreferences persist across runs on the same simulator: `direction`, `queue`, auth token, `onboarded`. Reset them in TEMP-DEBUG code (e.g. `logout()`, set `direction` explicitly) or expect state from previous runs.
- Playback longer than 30 s triggers the payment gate (`checkPayment` → PlanPage) for unpaid users; keep player scenarios shorter or pop earlier.
- `IndexedStack` keeps all five home tabs alive and laid out — an overflow in a hidden tab still throws.

## Rendering rules that are easy to break

- **Never put U+180E (Mongolian vowel separator) or U+202F (NNBSP) in UI strings.** Both fonts map them to blank glyphs but Flutter/MongolText renders a tofu box. Use a regular space. The one legitimate U+180E reference is the XML sanitizer in `karaoke.dart` (`raw.replaceAll('᠎', '')` — keep it as an escape).
- Legacy serializer inversion (matches the Laravel API): `name`/`xml_url` = Traditional (falls back to Cyrillic), `name_new`/`xml_url_new` = Cyrillic. Do not swap.
- Lyric orientation follows the **song** (`hasScriptLyrics`), not the app-wide script mode.
- The MaterialApp `builder` in `lifecycle.dart` must always return the same tree shape around `child` (the Navigator has a GlobalKey) — conditionally wrapping it reparents the whole element tree and corrupts LayoutBuilders ("'slot == null'" assertion spam, broken navigation).
- Cyrillic UI uses `GoogleFonts.mulish`; bichig uses `MongolText` with `ClassicalMongolianDashitseden` (grid names use `MongolianScript`). `cmdashitseden.ttf` has all Mongolian digits U+1810–1819.
- In bichig mode a Cyrillic fallback string inside `MongolText` is one unbreakable rotated run — with `maxLines: 1` it collapses to a bare ellipsis; give such texts `maxLines: 2`.
- `MongolTextField` defaults to `TextAlignHorizontal.left` for collapsed decorations, parking the caret at the field edge. Set `textAlignHorizontal: TextAlignHorizontal.center` and an explicit `style` (caret metrics follow the text style, not the hint style).
