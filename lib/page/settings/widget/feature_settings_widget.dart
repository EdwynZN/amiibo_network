import 'package:amiibo_network/app/state/user_preferences/preferences_provider.dart';
import 'package:amiibo_network/entity/affiliation_product/presentation/controller/amazon_afilliation_provider.dart';
import 'package:amiibo_network/entity/affiliation_product/presentation/widget/amazon_affiliation_link_selection_bottomsheet.dart';
import 'package:amiibo_network/page/settings/widget/setting_card.dart';
import 'package:amiibo_network/page/settings/widget/tile_settings.dart';
import 'package:amiibo_network/shared/domain/model/hidden_types.dart';
import 'package:amiibo_network/shared/generated/l10n.dart';
import 'package:amiibo_network/shared/resources/resources.dart';
import 'package:amiibo_network/shared/utils/gap_helper.dart';
import 'package:amiibo_network/shared/widget/feature_disable_message_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class const FeatureListWidget({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final translate = S.of(context);
    return SliverPadding(
      padding: horizontalPadding16,
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: TitleSetting(title: S.of(context).features),
          ),
          sliverGap8,
          SliverToBoxAdapter(
            child: ConstrainedBox(
              constraints: const .new(minWidth: 400, maxWidth: 450),
              child: const FeatureDisableMessageCard(),
            ),
          ),
          sliverGap4,
          SettingCard(
            sliver: SliverList.list(
              children: [
                Material(
                  type: .transparency,
                  child: SwitchListSettings(
                    title: translate.showOwnerCategories,
                    icon: const ImageIcon(AssetImage(NetworkIcons.openBox)),
                    subtitle: translate.showOwnerCategoriesDetails,
                    value: ref.watch(ownTypesCategoryProvider),
                    onChanged: (value) async => await ref
                        .read(personalProvider.notifier)
                        .toggleOwnType(value),
                  ),
                ),
                const SettingDivider(),
                Material(
                  type: .transparency,
                  child: SwitchListSettings(
                    title: translate.use_in_app_browser,
                    icon: const Icon(Icons.open_in_new),
                    subtitle: translate.use_in_app_browser_subtitle,
                    value: ref.watch(
                      personalProvider.select(
                        (userPref) => userPref.inAppBrowser,
                      ),
                    ),
                    onChanged: ref
                        .read(personalProvider.notifier)
                        .toogleInAppBrowser,
                  ),
                ),
                const SettingDivider(),
                Material(
                  type: .transparency,
                  child: Consumer(
                    builder: (context, ref, _) {
                      final selected = ref.watch(
                        selectedAmazonAffiliationProvider,
                      );
                      return ListSettings(
                        title: translate.amazon_link_setting,
                        subtitle: selected == null
                            ? translate.amazon_link_setting_subtitle
                            : selected.link.toString(),
                        icon: const ImageIcon(AssetImage(NetworkIcons.amazon)),
                        trailing: const Icon(Icons.chevron_right_outlined),
                        onTap: () async {
                          final result = await amazonLinkBottomSheet(
                            context,
                            showSelected: true,
                          );
                          if (result != null) {
                            ref
                                .read(personalProvider.notifier)
                                .changeAmazonCountryCode(
                                  result.result?.countryCode,
                                );
                          }
                        },
                      );
                    },
                  ),
                ),
                const SettingDivider(),
                Material(
                  type: .transparency,
                  child: ListSettings(
                    title: translate.amiibo_type,
                    icon: const ImageIcon(
                      AssetImage(NetworkIcons.amiiboImageUnavailable),
                    ),
                    trailing: Material(
                      shape: const StadiumBorder(),
                      color: theme.colorScheme.primaryContainer,
                      child: Padding(
                        padding: allPadding4,
                        child: Consumer(
                          builder: (context, ref, _) {
                            final category = ref.watch(hiddenCategoryProvider);
                            return SegmentedButton<HiddenType>(
                              style: .new(
                                alignment: .center,
                                visualDensity: .new(
                                  horizontal: 2,
                                  vertical: -2,
                                ),
                                backgroundColor: .fromMap({
                                  WidgetState.pressed: theme.colorScheme.primary
                                      .withAlpha(32),
                                  WidgetState.selected:
                                      theme.colorScheme.primary,
                                  WidgetState.any: Colors.transparent,
                                }),
                                side: .all(.none),
                                textStyle: .all(
                                  theme.textTheme.labelMedium?.copyWith(
                                    fontWeight: .bold,
                                    letterSpacing: -.5,
                                  ),
                                ),
                              ),
                              emptySelectionAllowed: false,
                              multiSelectionEnabled: true,
                              showSelectedIcon: false,
                              segments: [
                                .new(
                                  value: .Figures,
                                  label: Text(translate.figures),
                                ),
                                .new(
                                  value: .Cards,
                                  label: Text(translate.cards),
                                ),
                              ],
                              selected: {
                                if (category != .Figures) .Figures,
                                if (category != .Cards) .Cards,
                              },
                              onSelectionChanged: (newSelection) {
                                HiddenType? newCategory;
                                if (newSelection.length == 1) {
                                  newCategory = newSelection.first == .Cards
                                      ? .Figures
                                      : .Cards;
                                }
                                ref
                                    .read(personalProvider.notifier)
                                    .updateIgnoredList(newCategory);
                              },
                            );
                          },
                        ),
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
