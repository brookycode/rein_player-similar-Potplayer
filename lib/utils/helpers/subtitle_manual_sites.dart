import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';
import 'package:url_launcher/url_launcher.dart';

class SubtitleManualSite {
  const SubtitleManualSite({required this.name, required this.url});

  final String name;
  final String url;
}

const subtitleTranslationManualSites = [
  SubtitleManualSite(
    name: 'Bing Translator',
    url: 'https://www.bing.com/translator',
  ),
  SubtitleManualSite(name: 'DeepL', url: 'https://www.deepl.com/translator'),
  SubtitleManualSite(
    name: 'Google Translate',
    url: 'https://translate.google.com/',
  ),
  SubtitleManualSite(
    name: 'LibreTranslate',
    url: 'https://libretranslate.com/',
  ),
  SubtitleManualSite(
    name: 'LM Studio (local app)',
    url: 'https://lmstudio.ai/',
  ),
  SubtitleManualSite(name: 'Naver Papago', url: 'https://papago.naver.com/'),
  SubtitleManualSite(
    name: 'Yandex Translate',
    url: 'https://translate.yandex.com/',
  ),
];

const subtitleSearchManualSites = [
  SubtitleManualSite(name: 'Napisy24', url: 'https://napisy24.pl/'),
  SubtitleManualSite(name: 'Podnapisi', url: 'https://www.podnapisi.net/'),
  SubtitleManualSite(name: 'SubDL', url: 'https://subdl.com/'),
  SubtitleManualSite(name: 'Titlovi', url: 'https://titlovi.com/'),
  SubtitleManualSite(
    name: 'YSUB / YIFY Subtitles (possible match)',
    url: 'https://yifysubtitles.ch/',
  ),
];

Future<void> showSubtitleManualSitesDialog({
  required BuildContext context,
  required String title,
  required List<SubtitleManualSite> sites,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) =>
        _SubtitleManualSitesDialog(title: title, sites: sites),
  );
}

class _SubtitleManualSitesDialog extends StatelessWidget {
  const _SubtitleManualSitesDialog({required this.title, required this.sites});

  final String title;
  final List<SubtitleManualSite> sites;

  Future<void> _openSite(BuildContext context, SubtitleManualSite site) async {
    try {
      final opened = await launchUrl(
        Uri.parse(site.url),
        mode: LaunchMode.externalApplication,
      );
      if (!opened) {
        throw StateError('The system could not open ${site.url}.');
      }
    } catch (error) {
      if (context.mounted) {
        RpSnackbar.error(
          message: LocaleKeys.subtitleManualOpenFailed.trParams({
            'error': error.toString(),
          }),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return AlertDialog(
      backgroundColor: RpColors.gray_900,
      title: Text(title, style: const TextStyle(color: RpColors.white)),
      content: SizedBox(
        width: math.min(size.width * 0.8, 500),
        height: math.min(size.height * 0.6, 420),
        child: Column(
          children: [
            Text(
              LocaleKeys.subtitleManualSitesNotice.tr,
              style: const TextStyle(color: RpColors.white_300),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.separated(
                itemCount: sites.length,
                separatorBuilder: (_, _) =>
                    const Divider(color: RpColors.gray_800),
                itemBuilder: (context, index) {
                  final site = sites[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      site.name,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    subtitle: Text(
                      Uri.parse(site.url).host,
                      style: const TextStyle(color: RpColors.white_300),
                    ),
                    trailing: IconButton(
                      tooltip: LocaleKeys.subtitleManualOpenWebsite.tr,
                      onPressed: () => _openSite(context, site),
                      icon: const Icon(Icons.open_in_browser),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(LocaleKeys.close.tr),
        ),
      ],
    );
  }
}
