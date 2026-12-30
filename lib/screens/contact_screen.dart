import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/church_info.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({
    super.key,
    required this.churchInfo,
  });

  final ChurchInfo churchInfo;

  Future<void> _launch(BuildContext context, String rawUrl) async {
    final uri = Uri.parse(rawUrl);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d\'ouvrir ce lien sur cet appareil.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _copy(BuildContext context, String text, String message) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact & Localisation'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    churchInfo.churchName,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    churchInfo.subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    churchInfo.mission,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline_rounded),
                  title: const Text(
                    'Responsable / Berger',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(churchInfo.pastorName),
                ),
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: const Text(
                    'Téléphone & Paiement mobile',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${churchInfo.phoneDisplay} (${churchInfo.phoneDial})',
                  ),
                  trailing: IconButton(
                    tooltip: 'Copier le numéro',
                    icon: const Icon(Icons.copy_rounded, size: 19),
                    onPressed: () => _copy(
                      context,
                      churchInfo.phoneDisplay,
                      'Numéro copié.',
                    ),
                  ),
                  onTap: () => _launch(context, 'tel:${churchInfo.phoneDial}'),
                ),
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text(
                    'Adresse e-mail officielle',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(churchInfo.email),
                  trailing: IconButton(
                    tooltip: 'Copier l\'e-mail',
                    icon: const Icon(Icons.copy_rounded, size: 19),
                    onPressed: () => _copy(
                      context,
                      churchInfo.email,
                      'Adresse e-mail copiée.',
                    ),
                  ),
                  onTap: () => _launch(context, 'mailto:${churchInfo.email}'),
                ),
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: const Text(
                    'Localisation (Google Maps)',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(churchInfo.addressLabel),
                  trailing: IconButton(
                    tooltip: 'Copier le lien Google Maps',
                    icon: const Icon(Icons.copy_rounded, size: 19),
                    onPressed: () => _copy(
                      context,
                      churchInfo.mapsUrl,
                      'Lien Google Maps copié.',
                    ),
                  ),
                  onTap: () => _launch(context, churchInfo.mapsUrl),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _launch(context, churchInfo.mapsUrl),
                  icon: const Icon(Icons.map_rounded, size: 18),
                  label: const Text('Ouvrir la carte'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _launch(context, 'tel:${churchInfo.phoneDial}'),
                  icon: const Icon(Icons.call_rounded, size: 18),
                  label: const Text('Appeler'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
