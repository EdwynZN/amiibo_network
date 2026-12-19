import 'package:amiibo_network/app/state/user_preferences/preferences_provider.dart';
import 'package:amiibo_network/entity/affiliation_product/presentation/controller/amazon_afilliation_provider.dart';
import 'package:amiibo_network/entity/affiliation_product/presentation/widget/amazon_affiliation_link_selection_bottomsheet.dart';
import 'package:amiibo_network/page/settings/widget/tile_settings.dart';
import 'package:amiibo_network/shared/domain/model/hidden_types.dart';
import 'package:amiibo_network/shared/generated/l10n.dart';
import 'package:amiibo_network/shared/resources/resources.dart';
import 'package:amiibo_network/shared/utils/gap_helper.dart';
import 'package:amiibo_network/shared/widget/feature_disable_message_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

class const FeatureListWidget({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translate = S.of(context);
    return SliverPadding(
      padding: const .symmetric(horizontal: 16.0),
      sliver: SliverList.list(
        children: [
          TitleSetting(title: S.of(context).features),
          gap4,
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 400, maxWidth: 450),
            child: const FeatureDisableMessageCard(),
          ),
          SwitchListSettings(
            title: translate.showOwnerCategories,
            icon: const ImageIcon(AssetImage(NetworkIcons.openBox)),
            subtitle: translate.showOwnerCategoriesDetails,
            value: ref.watch(ownTypesCategoryProvider),
            onChanged: (value) async =>
                await ref.read(personalProvider.notifier).toggleOwnType(value),
          ),
          SwitchListSettings(
            title: translate.use_in_app_browser,
            icon: const Icon(Icons.open_in_new),
            subtitle: translate.use_in_app_browser_subtitle,
            value: ref.watch(
              personalProvider.select((userPref) => userPref.inAppBrowser),
            ),
            onChanged: ref.read(personalProvider.notifier).toogleInAppBrowser,
          ),
          Consumer(
            builder: (context, ref, _) {
              final selected = ref.watch(selectedAmazonAffiliationProvider);
              return ListSettings(
                title: translate.amazon_link_setting,
                subtitle: selected == null
                    ? translate.amazon_link_setting_subtitle
                    : selected.link.toString(),
                icon: const ImageIcon(AssetImage(NetworkIcons.amazon)),
                onTap: () async {
                  final result = await amazonLinkBottomSheet(
                    context,
                    showSelected: true,
                  );
                  if (result != null) {
                    ref
                        .read(personalProvider.notifier)
                        .changeAmazonCountryCode(result.result?.countryCode);
                  }
                },
              );
            },
          ),
          gap4,
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 400, maxWidth: 450),
              child: Card(
                elevation: 1.0,
                margin: .zero,
                child: Padding(
                  padding: const .all(16.0),
                  child: Column(
                    mainAxisSize: .min,
                    crossAxisAlignment: .stretch,
                    children: [
                      Center(
                        child: TitleSetting(
                          title: translate.amiibo_type.toUpperCase(),
                        ),
                      ),
                      const Gap(8.0),
                      Consumer(
                        builder: (context, ref, _) {
                          final category = ref.watch(hiddenCategoryProvider);
                          return SegmentedButton<HiddenType>(
                            emptySelectionAllowed: false,
                            multiSelectionEnabled: true,
                            segments: [
                              ButtonSegment(
                                value: .Figures,
                                label: Text(translate.figures),
                                icon: const ImageIcon(
                                  AssetImage(
                                    NetworkIcons.amiiboImageUnavailable,
                                  ),
                                ),
                              ),
                              ButtonSegment<HiddenType>(
                                value: .Cards,
                                label: Text(translate.cards),
                                icon: const Icon(Icons.view_carousel),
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
