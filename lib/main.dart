import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/sprites.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/store.dart';
import 'core/theme.dart';
import 'features/home.dart';
import 'features/onboarding.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(
    ShagunApp(
      art: Sprites.load(),
      store: Store(await SharedPreferences.getInstance()),
    ),
  );
}

class ShagunApp extends StatefulWidget {
  const ShagunApp({super.key, required this.art, required this.store});
  final Future<Sprites> art;
  final Store store;
  @override
  State<ShagunApp> createState() => _ShagunAppState();
}

class _ShagunAppState extends State<ShagunApp> {
  late bool _home = widget.store.picks != null;
  bool _fresh = false;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Shagun',
    debugShowCheckedModeBanner: false,
    theme: appTheme(),
    builder: (_, child) => AnnotatedRegion(
      value: SystemUiOverlayStyle.dark,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: child!,
      ),
    ),
    home: FutureBuilder(
      future: widget.art,
      builder: (_, art) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        // The old page stays put while the new one fades in over it.
        switchOutCurve: const Threshold(0),
        child: art.hasData
            ? _home
                  ? Home(
                      key: const ValueKey('home'),
                      art: art.data!,
                      picks: widget.store.picks ?? {},
                      booked: widget.store.booked,
                      wedding: widget.store.wedding,
                      intro: _fresh,
                      onChange: widget.store.save,
                      onRestart: () => setState(() {
                        widget.store.clear();
                        _home = false;
                      }),
                    )
                  : Onboarding(
                      key: const ValueKey('onboarding'),
                      art: art.data!,
                      onDone: (picks) => setState(() {
                        widget.store.save(picks);
                        _fresh = _home = true;
                      }),
                    )
            : const ColoredBox(color: C.page, child: SizedBox.expand()),
      ),
    ),
  );
}
