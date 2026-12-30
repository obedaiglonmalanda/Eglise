import 'package:material_ui/material_ui.dart';

import 'data/app_state.dart';
import 'data/local_repository.dart';
import 'screens/home_shell.dart';
import 'theme/app_theme.dart';

class AmourDivinApp extends StatefulWidget {
  const AmourDivinApp({
    super.key,
    required this.appState,
    this.repository = const LocalRepository(),
  });

  final AppState appState;
  final LocalRepository repository;

  @override
  State<AmourDivinApp> createState() => _AmourDivinAppState();
}

class _AmourDivinAppState extends State<AmourDivinApp> {
  late final Future<AppBundleData> _bundleFuture;

  @override
  void initState() {
    super.initState();
    _bundleFuture = widget.repository.loadAll();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      appState: widget.appState,
      child: ListenableBuilder(
        listenable: widget.appState,
        builder: (context, _) {
          return MaterialApp(
            title: 'Amour Divin Tabernacle',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: widget.appState.themeMode,
            home: FutureBuilder<AppBundleData>(
              future: _bundleFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const _SplashLoadingView();
                }
                if (snapshot.hasError || !snapshot.hasData) {
                  return Scaffold(
                    body: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Impossible de charger les données locales.\n${snapshot.error ?? ""}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  );
                }
                return HomeShell(data: snapshot.data!);
              },
            ),
          );
        },
      ),
    );
  }
}

class _SplashLoadingView extends StatelessWidget {
  const _SplashLoadingView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.navyPrimary,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.goldSoft, width: 2),
                  color: Colors.white.withValues(alpha: 0.08),
                ),
                child: const Icon(
                  Icons.auto_stories_rounded,
                  color: AppTheme.goldSoft,
                  size: 38,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Amour Divin Tabernacle',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Le Message du Temps de la Fin',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.goldSoft.withValues(alpha: 0.92),
                  fontSize: 13.5,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 28),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: AppTheme.goldSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
