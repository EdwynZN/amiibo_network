import 'package:amiibo_network/app/state/theme/theme_provider.dart';
import 'package:amiibo_network/page/settings/widget/tile_settings.dart';
import 'package:amiibo_network/shared/generated/l10n.dart';
import 'package:amiibo_network/shared/resources/resources.dart';
import 'package:amiibo_network/shared/utils/format_color_on_theme.dart';
import 'package:amiibo_network/shared/utils/gap_helper.dart';
import 'package:amiibo_network/shared/utils/urls_constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:launch_app_store/launch_app_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class const SupportListWidget({super.key}) extends ConsumerWidget {

  Future<void> _launchURL(String url, BuildContext context) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: .externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.of(context).couldNotLaunchUrl(url))),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translate = S.of(context);
    final mediaBrightness = MediaQuery.of(context).platformBrightness;
    final themeMode = ref.watch(themeModeProvider);
    final color = colorOnThemeMode(themeMode, mediaBrightness);
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      sliver: SliverList.list(
        children: [
          TitleSetting(title: translate.support),
          gap4,
          ListSettings(
            title: 'Github',
            icon: const ImageIcon(AssetImage(NetworkIcons.github)),
            onTap: () => _launchURL(github, context),
          ),
          ListSettings(
            title: translate.reportBug,
            icon: const Icon(Icons.bug_report_outlined),
            onTap: () => _launchURL(reportIssue, context),
          ),
          ListSettings(
            title: translate.rate,
            icon: Image.asset(
              NetworkIcons.iconApp,
              height: 24,
              width: 24,
              fit: BoxFit.fill,
              colorBlendMode: BlendMode.srcATop,
              color: color,
            ),
            onTap: LaunchAppStore.launch,
          ),
          ListSettings(
            title: translate.donate,
            icon: Image.asset(
              NetworkIcons.koFiIcon,
              height: 24,
              width: 24,
              fit: BoxFit.fill,
              colorBlendMode: BlendMode.srcATop,
              color: color,
            ),
            onTap: () => _launchURL(reportIssue, context),
          ),
        ],
      ),
    );
  }
}
