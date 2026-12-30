import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = AppStateScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          Text(
            'Apparence',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text('Système'),
                    icon: Icon(Icons.brightness_auto_rounded, size: 18),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text('Clair'),
                    icon: Icon(Icons.light_mode_outlined, size: 18),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text('Sombre'),
                    icon: Icon(Icons.dark_mode_outlined, size: 18),
                  ),
                ],
                selected: {appState.themeMode},
                onSelectionChanged: (values) {
                  appState.setThemeMode(values.first);
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Confort de lecture',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Taille du texte',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const Spacer(),
                      Text(
                        '${(appState.readingScale * 100).round()}%',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: appState.readingScale,
                    min: 0.85,
                    max: 1.45,
                    divisions: 6,
                    onChanged: (value) => appState.setReadingScale(value),
                  ),
                  const Divider(),
                  const SizedBox(height: 10),
                  Text(
                    '« Jésus-Christ est le même hier, aujourd\'hui, et éternellement. » — Hébreux 13:8',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 15 * appState.readingScale,
                      height: 1.5,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Lecture audio des versets (TTS)',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Vitesse de la voix française',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const Spacer(),
                      Text(
                        '${(appState.ttsRate * 2).toStringAsFixed(2)}x',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: appState.ttsRate,
                    min: 0.30,
                    max: 0.70,
                    divisions: 8,
                    onChanged: (value) => appState.setTtsRate(value),
                  ),
                  const SizedBox(height: 4),
                  ListenableBuilder(
                    listenable: appState.tts,
                    builder: (context, _) {
                      final speaking = appState.tts.isSpeaking;
                      return OutlinedButton.icon(
                        onPressed: () {
                          if (speaking) {
                            appState.tts.stop();
                          } else {
                            appState.tts.speakPassage(
                              label: 'Test audio',
                              text:
                                  'Hébreux chapitre 13, verset 8. Jésus-Christ est le même hier, aujourd\'hui, et éternellement.',
                            );
                          }
                        },
                        icon: Icon(
                          speaking
                              ? Icons.stop_rounded
                              : Icons.volume_up_rounded,
                          size: 18,
                        ),
                        label: Text(
                          speaking
                              ? 'Arrêter le test audio'
                              : 'Tester la voix TTS',
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'À propos',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.church_outlined),
                  title: Text(
                    'Amour Divin Tabernacle',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'Application mobile hors-ligne — Version 1.0.0',
                  ),
                ),
                Divider(indent: 56),
                ListTile(
                  leading: Icon(Icons.menu_book_outlined),
                  title: Text(
                    'Bible Louis Segond 1910 complète',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '66 livres, 1 189 chapitres, 31 102 versets (Domaine public) avec synthèse vocale TTS intégrée.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
