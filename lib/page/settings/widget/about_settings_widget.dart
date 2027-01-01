import 'package:amiibo_network/page/settings/widget/setting_card.dart';
import 'package:amiibo_network/page/settings/widget/tile_settings.dart';
import 'package:amiibo_network/shared/generated/l10n.dart';
import 'package:amiibo_network/shared/utils/gap_helper.dart';
import 'package:amiibo_network/shared/widget/markdown_widget.dart';
import 'package:material_ui/material_ui.dart';

class const AboutListWidget({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final translate = S.of(context);
    return SliverPadding(
      padding: horizontalPadding16,
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(child: TitleSetting(title: translate.about)),
          sliverGap8,
          SettingCard(
            sliver: SliverList.list(
              children: [
                Material(
                  type: .transparency,
                  child: ListSettings(
                    title: translate.changelog,
                    subtitle: translate.changelogSubtitle,
                    icon: const Icon(Icons.build_outlined),
                    trailing: const Icon(Icons.chevron_right_outlined),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => MarkdownReader(
                          file: translate.changelog.replaceAll(' ', '_'),
                          title: translate.changelogSubtitle,
                        ),
                      );
                    },
                  ),
                ),
                const SettingDivider(),
                Material(
                  type: .transparency,
                  child: ListSettings(
                    title: translate.credits,
                    subtitle: translate.creditsSubtitle,
                    icon: const Icon(Icons.theaters_outlined),
                    trailing: const Icon(Icons.chevron_right_outlined),
                    onTap: () => showDialog(
                      context: context,
                      builder: (context) => MarkdownReader(
                        file: 'Credits',
                        title: translate.creditsSubtitle,
                      ),
                    ),
                  ),
                ),
                const SettingDivider(),
                Material(
                  type: .transparency,
                  child: ListSettings(
                    title: translate.privacyPolicy,
                    subtitle: translate.privacySubtitle,
                    icon: const Icon(Icons.policy_outlined),
                    trailing: const Icon(Icons.chevron_right_outlined),
                    onTap: () => showDialog(
                      context: context,
                      builder: (context) => MarkdownReader(
                        file: translate.privacyPolicy.replaceAll(' ', '_'),
                        title: translate.privacySubtitle,
                      ),
                    ),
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
