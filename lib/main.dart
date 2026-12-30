import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'controller.dart';
import 'data/notifier.dart';
import 'data/store.dart';
import 'logic/actions.dart';
import 'logic/voice.dart';
import 'model/app_data.dart';
import 'ui/lists.dart';
import 'ui/more_screen.dart';
import 'ui/now_screen.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(PipApp(start: _start));
}

Future<PipController> _start() async {
  final lines = jsonDecode(
    await rootBundle.loadString('assets/pip_lines.json'),
  );
  final store = await Store.open();
  final data = await store.load() ?? AppData();
  seedFilmedVideos(data);
  return PipController(
    data: data,
    voice: PipVoice(lines as Map<String, dynamic>, Random()),
    store: store,
    notifier: PhoneNotifier(),
  )..open();
}

class PipApp extends StatefulWidget {
  const PipApp({super.key, required this.start});
  final Future<PipController> Function() start;

  @override
  State<PipApp> createState() => _PipAppState();
}

class _PipAppState extends State<PipApp> {
  late final _controller = widget.start();

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Pip',
    debugShowCheckedModeBanner: false,
    theme: pipTheme(),
    home: FutureBuilder(
      future: _controller,
      builder: (context, snap) {
        if (snap.hasError) {
          // Never start fresh over the top of data that wouldn't load.
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  "Pip couldn't open your saved data. It hasn't been changed.\n\n${snap.error}",
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        return snap.hasData ? Shell(snap.data!) : const Scaffold();
      },
    ),
  );
}

class Shell extends StatefulWidget {
  const Shell(this.c, {super.key});
  final PipController c;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0;
  Timer? _timer;
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(
      onResume: () {
        widget.c.open();
        _run();
      },
      onHide: () => _timer?.cancel(),
    );
    _run();
  }

  void _run() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => widget.c.tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.c,
    builder: (context, _) => PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) setState(() => _tab = 0);
      },
      child: Scaffold(
        body: switch (_tab) {
          0 => NowScreen(
            widget.c,
            openShopping: () => setState(() => _tab = 2),
          ),
          1 => VideosScreen(widget.c),
          2 => ShoppingScreen(widget.c),
          _ => MoreScreen(widget.c),
        },
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.soup_kitchen), label: 'Now'),
            NavigationDestination(
              icon: Icon(Icons.videocam),
              label: 'TikTokmas',
            ),
            NavigationDestination(
              icon: Icon(Icons.shopping_basket),
              label: 'Shopping',
            ),
            NavigationDestination(icon: Icon(Icons.tune), label: 'More'),
          ],
        ),
      ),
    ),
  );
}
