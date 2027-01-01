import 'package:amiibo_network/app/state/theme/theme_provider.dart';
import 'package:amiibo_network/app/state/user_preferences/preferences_provider.dart';
import 'package:amiibo_network/page/settings/widget/locale_selection_dialog.dart';
import 'package:amiibo_network/page/settings/widget/setting_card.dart';
import 'package:amiibo_network/page/settings/widget/tile_settings.dart';
import 'package:amiibo_network/shared/generated/l10n.dart';
import 'package:amiibo_network/shared/utils/gap_helper.dart';
import 'package:amiibo_network/shared/utils/result_type.dart';
import 'package:amiibo_network/template/theme_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class const AppearanceListWidget({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pref = ref.watch(personalProvider);
    final S translate = S.of(context);
    return SliverPadding(
      padding: horizontalPadding16,
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(child: TitleSetting(title: translate.appearance)),
          sliverGap8,
          SettingCard(
            sliver: SliverList.list(
              children: [
                Material(
                  type: .transparency,
                  child: Consumer(
                    builder: (context, ref, _) {
                      final mode = ref.watch(themeModeProvider);
                      return ListSettings(
                        title: translate.appearance,
                        subtitle: translate.themeMode(mode),
                        icon: const Icon(Icons.color_lens_outlined),
                        trailing: const Icon(Icons.chevron_right_outlined),
                        onTap: () => ThemeButton.dialog(context),
                      );
                    },
                  ),
                ),
                const SettingDivider(),
                Material(
                  type: .transparency,
                  child: Consumer(
                    builder: (context, ref, _) {
                      final Locale? locale = ref.watch(localeProvider);
                      final String subtitle;
                      if (locale != null) {
                        subtitle = '(${locale.toLanguageTag().toUpperCase()})';
                      } else {
                        subtitle =
                            '${translate.system} (${Localizations.localeOf(context).toLanguageTag().toUpperCase()})';
                      }
                      return ListSettings(
                        title: translate.language,
                        subtitle: subtitle,
                        icon: const Icon(Icons.language),
                        trailing: const Icon(Icons.chevron_right_outlined),
                        onTap: () async {
                          final result = await showDialog<ResultType<String?>>(
                            context: context,
                            builder: (context) => const LocaleDialog(),
                          );
                          if (result == null) return;
                          ref
                              .read(personalProvider.notifier)
                              .forceLocale(result.data);
                        },
                      );
                    },
                  ),
                ),
                const SettingDivider(),
                Material(
                  type: .transparency,
                  child: SwitchListSettings(
                    title: translate.showGrid,
                    icon: const Icon(Icons.grid_view_outlined),
                    value: pref.useGrid,
                    onChanged: (value) async => await ref
                        .read(personalProvider.notifier)
                        .toggleVisualList(value),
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
