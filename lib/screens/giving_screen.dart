import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/church_info.dart';
import '../theme/app_theme.dart';

class GivingScreen extends StatelessWidget {
  const GivingScreen({
    super.key,
    required this.churchInfo,
  });

  final ChurchInfo churchInfo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dîmes & Offrandes'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293D) : AppTheme.navyPrimary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Soutenir l\'œuvre de Dieu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '« Que chacun donne comme il l\'a résolu en son cœur, sans tristesse ni contrainte; car Dieu aime celui qui donne avec joie. »',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    height: 1.48,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  '2 Corinthiens 9:7',
                  style: TextStyle(
                    color: AppTheme.goldSoft,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...churchInfo.givingMethods.map(
            (method) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            method.isPlaceholder
                                ? Icons.info_outline_rounded
                                : Icons.verified_rounded,
                            color: method.isPlaceholder
                                ? const Color(0xFFB36A1E)
                                : const Color(0xFF2D7A4D),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              method.provider,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (!method.isPlaceholder &&
                              method.number.trim().isNotEmpty)
                            IconButton(
                              tooltip: 'Copier',
                              icon: const Icon(Icons.copy_rounded, size: 19),
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(text: method.number),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Copié : ${method.number}'),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        method.accountName,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        method.number,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        method.note,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.72),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          OutlinedButton.icon(
            onPressed: () async {
              final uri = Uri.parse('tel:${churchInfo.phoneDial}');
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            },
            icon: const Icon(Icons.call_outlined, size: 18),
            label: Text('Appeler ${churchInfo.pastorName}'),
          ),
        ],
      ),
    );
  }
}
