import 'package:amiibo_network/app/state/amiibo/amiibo_information.dart';
import 'package:amiibo_network/app/state/user_preferences/preferences_provider.dart';
import 'package:amiibo_network/entity/affiliation_product/presentation/widget/amazon_affiliation_button.dart';
import 'package:amiibo_network/page/detail/widget/amiibo_info_card.dart';
import 'package:amiibo_network/page/detail/widget/game_list.dart';
import 'package:amiibo_network/page/detail/widget/user_preferences_card.dart';
import 'package:amiibo_network/shared/utils/gap_helper.dart';
import 'package:amiibo_network/shared/utils/tablet_utils.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DetailScreen extends ConsumerWidget {
  const DetailScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(keyAmiiboProvider);
    final showOwnerCategories = ref.watch(ownTypesCategoryProvider);
    final isTablet = isHorizontalTablet(MediaQuery.sizeOf(context));
    final Widget body;
    if (isTablet) {
      final theme = Theme.of(context);
      final cardColor = theme.colorScheme.surface;
      body = Row(
        mainAxisAlignment: .start,
        crossAxisAlignment: .stretch,
        children: [
          SizedBox(
            width: 400.0,
            child: Material(
              elevation: 2.0,
              color: cardColor,
              surfaceTintColor: theme.colorScheme.primary,
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  child: Column(
                      children: showOwnerCategories
                          ? const [AmiiboInfoCard(), gap12, UserPreferenceCard()]
                          : const [AmiiboInfoCard()],
                    ),
                ),
              ),
            ),
          ),
          const Expanded(child: CustomScrollView(slivers: [GameListWidget()])),
        ],
      );
    } else {
      body = CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: AmiiboInfoCard()),
          if (showOwnerCategories)
            const SliverPadding(
              padding: verticalPadding12,
              sliver: PreferencesSliver(),
            ),
          SliverSafeArea(
            top: false,
            sliver: const SliverPadding(
              padding: const .only(top: 8),
              sliver: GameListWidget(),
            ),
          ),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(
        shadowColor: Colors.transparent,
        centerTitle: false,
        titleSpacing: 0.0,
        titleTextStyle: AppBarTheme.of(context).titleTextStyle?.copyWith(
          fontSize: 22.0,
          fontWeight: .normal,
          letterSpacing: -0.25,
          wordSpacing: -0.15,
        ),
        title: Consumer(
          builder: (context, ref, _) => ref
              .watch(
                detailAmiiboProvider(id)
                    .select((s) => s.whenData((cb) => cb?.details.name)),
              )
              .maybeWhen(
                data: (name) => name != null ? Text(name) : const SizedBox(),
                orElse: () => const SizedBox(),
              ),
        ),
        actions: const [AmazonAffiliationIconButton(), gap8],
      ),
      body: body,
    );
  }
}
