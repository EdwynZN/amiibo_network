import 'package:amiibo_network/app/configuration/properties/configuration.dart';
import 'package:amiibo_network/app/state/theme/theme_provider.dart';
import 'package:amiibo_network/page/settings/widget/setting_card.dart';
import 'package:amiibo_network/page/settings/widget/tile_settings.dart';
import 'package:amiibo_network/shared/generated/l10n.dart';
import 'package:amiibo_network/shared/resources/resources.dart';
import 'package:amiibo_network/shared/utils/format_color_on_theme.dart';
import 'package:amiibo_network/shared/utils/gap_helper.dart';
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
    final supportConfig = ref.watch(supportConfigPropertiesProvider);
    return SliverPadding(
      padding: horizontalPadding16,
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(child: TitleSetting(title: translate.support)),
          sliverGap8,
          SettingCard(
            sliver: SliverList.list(
              children: [
                Material(
                  type: .transparency,
                  child: ListSettings(
                    title: 'Github',
                    icon: const ImageIcon(AssetImage(NetworkIcons.github)),
                    trailing: const Icon(Icons.chevron_right_outlined),
                    onTap: () => _launchURL(supportConfig.github, context),
                  ),
                ),
                const SettingDivider(),
                Material(
                  type: .transparency,
                  child: ListSettings(
                    title: translate.reportBug,
                    icon: const Icon(Icons.bug_report_outlined),
                    trailing: const Icon(Icons.chevron_right_outlined),
                    onTap: () =>
                        _launchURL(supportConfig.reportIssueWebsite, context),
                  ),
                ),
                const SettingDivider(),
                Material(
                  type: .transparency,
                  child: ListSettings(
                    title: translate.rate,
                    icon: Image.asset(
                      NetworkIcons.iconApp,
                      height: 16,
                      width: 16,
                      fit: .fill,
                      colorBlendMode: .srcATop,
                      color: color,
                    ),
                    trailing: const Icon(Icons.chevron_right_outlined),
                    onTap: LaunchAppStore.launch,
                  ),
                ),
                const SettingDivider(),
                Material(
                  type: .transparency,
                  child: ListSettings(
                    title: translate.donate,
                    icon: Image.asset(
                      NetworkIcons.koFiIcon,
                      height: 16,
                      width: 16,
                      fit: .fill,
                      colorBlendMode: .srcATop,
                      color: color,
                    ),
                    trailing: const Icon(Icons.chevron_right_outlined),
                    onTap: () => _launchURL(supportConfig.kofi, context),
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
