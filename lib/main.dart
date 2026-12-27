import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/verve_i18n.dart';
import 'screens/chats_screen.dart';
import 'screens/discover_screen.dart';
import 'screens/feed_screen.dart';
import 'screens/pay_screen.dart';
import 'state/verve_store.dart';
import 'theme/verve_theme.dart';
import 'widgets/verve_widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const VerveApp());
}

class VerveApp extends StatefulWidget {
  const VerveApp({super.key});

  @override
  State<VerveApp> createState() => _VerveAppState();
}

class _VerveAppState extends State<VerveApp> {
  final VerveStore _store = VerveStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final langMeta = VerveI18n.metaFor(_store.langCode);
        final dir = langMeta.rtl ? TextDirection.rtl : TextDirection.ltr;

        return MaterialApp(
          title: 'Verve',
          debugShowCheckedModeBanner: false,
          theme: buildVerveTheme(VervePalette.light),
          darkTheme: buildVerveTheme(VervePalette.dark),
          themeMode: _store.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) {
            return Directionality(
              textDirection: dir,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: _VerveShell(store: _store),
        );
      },
    );
  }
}

class _VerveShell extends StatelessWidget {
  const _VerveShell({required this.store});

  final VerveStore store;

  @override
  Widget build(BuildContext context) {
    final p = context.verve;
    return Scaffold(
      backgroundColor: p.surface,
      body: IndexedStack(
        index: store.currentTabIndex,
        children: [
          ChatsScreen(store: store),
          PayScreen(store: store),
          FeedScreen(store: store),
          DiscoverScreen(store: store),
        ],
      ),
      bottomNavigationBar: VerveBottomNav(store: store),
    );
  }
}
