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
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      sliver: SliverList.list(
        children: [
          TitleSetting(title: translate.about),
          gap4,
          ListSettings(
            title: translate.changelog,
            subtitle: translate.changelogSubtitle,
            icon: const Icon(Icons.build_outlined),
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
          ListSettings(
            title: translate.credits,
            subtitle: translate.creditsSubtitle,
            icon: const Icon(Icons.theaters_outlined),
            onTap: () => showDialog(
              context: context,
              builder: (context) => MarkdownReader(
                file: 'Credits',
                title: translate.creditsSubtitle,
              ),
            ),
          ),
          ListSettings(
            title: translate.privacyPolicy,
            subtitle: translate.privacySubtitle,
            icon: const Icon(Icons.policy_outlined),
            onTap: () => showDialog(
              context: context,
              builder: (context) => MarkdownReader(
                file: translate.privacyPolicy.replaceAll(' ', '_'),
                title: translate.privacySubtitle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
