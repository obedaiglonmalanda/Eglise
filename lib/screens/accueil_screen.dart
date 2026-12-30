import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/local_repository.dart';
import '../models/daily_quote.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';
import 'giving_screen.dart';
import 'prayers_screen.dart';
import 'sermon_detail_screen.dart';
import 'settings_screen.dart';

class AccueilScreen extends StatefulWidget {
  const AccueilScreen({
    super.key,
    required this.data,
    required this.onNavigateTab,
  });

  final AppBundleData data;
  final ValueChanged<int> onNavigateTab;

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  late int _quoteOffset;

  @override
  void initState() {
    super.initState();
    _quoteOffset = 0;
  }

  DailyQuote get _currentQuote {
    final base = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    final list = widget.data.dailyQuotes;
    final index = (base + _quoteOffset) % list.length;
    return list[index < 0 ? index + list.length : index];
  }

  void _copyText(BuildContext context, String text, String feedback) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(feedback),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final appState = AppStateScope.of(context);
    final quote = _currentQuote;
    final church = widget.data.churchInfo;
    final firstSermon = widget.data.sermons.first;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(church.churchName),
            Text(
              church.subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: isDark ? AppTheme.goldSoft : AppTheme.goldAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Paramètres',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          // Carte principale : Citation du jour (W. M. Branham)
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [const Color(0xFF212D44), const Color(0xFF141B29)]
                    : [AppTheme.navyPrimary, const Color(0xFF2D436B)],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: AppTheme.goldSoft.withValues(alpha: isDark ? 0.35 : 0.25),
              ),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppTheme.goldSoft.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'MÉDITATION DU JOUR',
                        style: TextStyle(
                          color: AppTheme.goldSoft,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.9,
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Autre méditation',
                      icon: const Icon(Icons.refresh_rounded, color: Colors.white70, size: 20),
                      onPressed: () => setState(() => _quoteOffset++),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Copier la citation',
                      icon: const Icon(Icons.copy_rounded, color: Colors.white70, size: 19),
                      onPressed: () => _copyText(
                        context,
                        '« ${quote.quote} » — ${quote.author} (${quote.reference})',
                        'Citation copiée.',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  '« ${quote.quote} »',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.5 * appState.readingScale,
                    height: 1.5,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  '— ${quote.author}',
                  style: const TextStyle(
                    color: AppTheme.goldSoft,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  quote.reference,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Verset du jour
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.auto_stories_rounded,
                        size: 18,
                        color: isDark ? AppTheme.goldSoft : AppTheme.goldAccent,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Verset du jour',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: isDark ? AppTheme.goldSoft : AppTheme.goldAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => widget.onNavigateTab(3),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('Ouvrir la Bible'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '« ${quote.verseText} »',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: 15.5 * appState.readingScale,
                      height: 1.48,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        quote.verseRef,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const Spacer(),
                      ListenableBuilder(
                        listenable: appState.tts,
                        builder: (context, _) {
                          final speakingThis = appState.tts.isSpeaking &&
                              appState.tts.activeLabel == quote.verseRef;
                          return IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: speakingThis
                                ? 'Arrêter la lecture'
                                : 'Écouter le verset (TTS)',
                            icon: Icon(
                              speakingThis
                                  ? Icons.stop_circle_outlined
                                  : Icons.volume_up_outlined,
                              size: 20,
                              color: speakingThis
                                  ? theme.colorScheme.primary
                                  : null,
                            ),
                            onPressed: () {
                              if (speakingThis) {
                                appState.tts.stop();
                              } else {
                                appState.tts.speakPassage(
                                  label: quote.verseRef,
                                  text:
                                      '${quote.verseRef}. ${quote.verseText}',
                                );
                              }
                            },
                          );
                        },
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Copier le verset',
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        onPressed: () => _copyText(
                          context,
                          '${quote.verseRef} : « ${quote.verseText} »',
                          'Verset copié.',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 22),

          const SectionHeader(title: 'Accès rapide'),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.35,
            children: [
              _QuickActionTile(
                icon: Icons.record_voice_over_rounded,
                label: 'Sermons',
                subtitle: '${widget.data.sermons.length} fiches',
                onTap: () => widget.onNavigateTab(1),
              ),
              _QuickActionTile(
                icon: Icons.music_note_rounded,
                label: 'Cantiques',
                subtitle: '${widget.data.hymns.length} chants',
                onTap: () => widget.onNavigateTab(2),
              ),
              _QuickActionTile(
                icon: Icons.volunteer_activism_rounded,
                label: 'Offrandes',
                subtitle: 'Dîmes & soutien',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => GivingScreen(churchInfo: church),
                    ),
                  );
                },
              ),
              _QuickActionTile(
                icon: Icons.favorite_outline_rounded,
                label: 'Prière',
                subtitle: 'Déposer un sujet',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PrayersScreen()),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 22),

          SectionHeader(
            title: 'Prédication mise en avant',
            actionLabel: 'Tout voir',
            onAction: () => widget.onNavigateTab(1),
          ),
          const SizedBox(height: 10),
          Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SermonDetailScreen(sermon: firstSermon),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.library_books_rounded,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            firstSermon.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${firstSermon.speaker} • ${firstSermon.date}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 22),

          SectionHeader(
            title: 'Programme des cultes',
            actionLabel: 'Détails',
            onAction: () => widget.onNavigateTab(4),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < church.schedule.length; i++) ...[
                  if (i > 0) const Divider(indent: 16, endIndent: 16),
                  ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: (isDark ? AppTheme.goldSoft : AppTheme.goldAccent)
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        church.schedule[i].day.substring(0, 3).toUpperCase(),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: isDark ? AppTheme.goldSoft : AppTheme.goldAccent,
                        ),
                      ),
                    ),
                    title: Text(
                      church.schedule[i].title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      '${church.schedule[i].day} • ${church.schedule[i].time}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 22),

          const SectionHeader(title: 'Annonces récentes'),
          const SizedBox(height: 10),
          ...church.announcements.take(2).map(
                (a) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  a.category,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  a.date,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.6),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            a.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            a.body,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.78),
                              height: 1.42,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
