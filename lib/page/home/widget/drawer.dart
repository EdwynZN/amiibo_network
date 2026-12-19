import 'package:amiibo_network/app/state/search/query_provider.dart';
import 'package:amiibo_network/app/state/theme/service/theme_mode_scheme_repository.dart';
import 'package:amiibo_network/app/state/theme/theme_provider.dart';
import 'package:amiibo_network/app/state/user_preferences/preferences_provider.dart';
import 'package:amiibo_network/shared/domain/model/amiibo_category_enum.dart';
import 'package:amiibo_network/shared/domain/model/search_result.dart';
import 'package:amiibo_network/shared/generated/l10n.dart';
import 'package:amiibo_network/shared/resources/resources.dart';
import 'package:amiibo_network/shared/utils/format_color_on_theme.dart';
import 'package:amiibo_network/shared/utils/gap_helper.dart';
import 'package:amiibo_network/shared/utils/routes_constants.dart';
import 'package:amiibo_network/shared/utils/theme_extensions.dart';
import 'package:amiibo_network/template/selected_chip.dart';
import 'package:amiibo_network/template/theme_widget.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class CollectionDrawer extends ConsumerStatefulWidget {
  final VoidCallback? restart;

  CollectionDrawer({Key? key, this.restart}) : super(key: key);

  @override
  _CollectionDrawerState createState() => _CollectionDrawerState();
}

class _CollectionDrawerState extends ConsumerState<CollectionDrawer> {
  static bool _figureExpand = false;
  static bool _cardExpand = false;
  late ThemeData theme;
  late PreferencesExtension preferencesExtension;
  late SystemUiOverlayStyle? overlay;

  @override
  void didChangeDependencies() {
    theme = Theme.of(context);
    preferencesExtension = theme.extension<PreferencesExtension>()!;
    final style = theme.appBarTheme.systemOverlayStyle;
    overlay = style?.copyWith(statusBarColor: const Color(0x00000000));
    super.didChangeDependencies();
  }

  void figureExpand(bool x) => _figureExpand = x;
  void cardExpand(bool x) => _cardExpand = x;

  void _onTapTile(AmiiboCategory category, [String? tile]) {
    final query = ref.read(queryProvider);
    final attributes = CategoryAttributes(
      category: category,
      figures: category == .Figures && tile != null ? [tile] : const [],
      cards: category == .Cards && tile != null ? [tile] : const [],
    );
    if (query.categoryAttributes != attributes) {
      ref.read(queryProvider.notifier).updateTile(attributes);
      widget.restart?.call();
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final S translate = S.of(context);
    final Widget child = ListTileTheme.merge(
      iconColor: theme.iconTheme.color,
      textColor: theme.textTheme.bodyMedium!.color,
      style: .drawer,
      shape: const RoundedRectangleBorder(borderRadius: .all(.circular(8.0))),
      dense: true,
      child: Drawer(
        child: Column(
          mainAxisAlignment: .end,
          children: [
            Theme(
              data: theme.copyWith(dividerColor: Colors.transparent),
              child: Expanded(
                child: CustomScrollView(
                  slivers: <Widget>[
                    const SliverPadding(
                      padding: .only(bottom: 4),
                      sliver: SliverToBoxAdapter(child: _HeaderDrawer()),
                    ),
                    Consumer(
                      builder: (context, ref, child) {
                        final _category = ref.watch(
                          queryProvider.select(
                            (q) => q.categoryAttributes.category,
                          ),
                        );
                        final isAll = _category == .All;
                        final isOwned = _category == .Owned;
                        final isWishlist = _category == .Wishlist;
                        final hidden = ref.watch(hiddenCategoryProvider);
                        final isFiguresShown =
                            hidden == null || hidden != .Figures;
                        final isCardsShown = hidden == null || hidden != .Cards;
                        return SliverPadding(
                          padding: horizontalPadding8,
                          sliver: SliverList(
                            delegate: SliverChildListDelegate([
                              _CustomTile(
                                onTap: () => _onTapTile(.AmiiboSeries),
                                category: _category,
                              ),
                              gap4,
                              ListTile(
                                onTap: () => _onTapTile(.Owned),
                                leading: const Icon(iconOwned),
                                title: Text(
                                  translate.category(AmiiboCategory.Owned),
                                  style: isOwned
                                      ? const TextStyle(fontWeight: .bold)
                                      : null,
                                ),
                                selectedTileColor: preferencesExtension
                                    .ownPrimary
                                    .withValues(alpha: 0.54),
                                selectedColor:
                                    preferencesExtension.onOwnPrimary,
                                selected: isOwned,
                              ),
                              gap4,
                              ListTile(
                                onTap: () => _onTapTile(.Wishlist),
                                leading: const Icon(iconWished),
                                title: Text(
                                  translate.category(AmiiboCategory.Wishlist),
                                  style: isWishlist
                                      ? const TextStyle(fontWeight: .bold)
                                      : null,
                                ),
                                selectedTileColor: preferencesExtension
                                    .wishPrimary
                                    .withValues(alpha: 0.54),
                                selectedColor:
                                    preferencesExtension.onWishPrimary,
                                selected: isWishlist,
                              ),
                              gap4,
                              ListTile(
                                onTap: () => _onTapTile(.All),
                                leading: const Icon(Icons.all_inclusive),
                                title: Text(
                                  translate.category(AmiiboCategory.All),
                                  style: isAll
                                      ? const TextStyle(fontWeight: .bold)
                                      : null,
                                ),
                                selected: isAll,
                              ),
                              if (isFiguresShown) ...[
                                gap4,
                                _FigureTile(
                                  category: _category,
                                  expanded: _figureExpand,
                                  onExpansionChanged: figureExpand,
                                  onTap: _onTapTile,
                                ),
                              ],
                              if (isCardsShown) ...[
                                gap4,
                                CardTile(
                                  category: _category,
                                  expanded: _cardExpand,
                                  onExpansionChanged: cardExpand,
                                  onTap: _onTapTile,
                                ),
                              ],
                            ]),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              shape: const ContinuousRectangleBorder(),
              dense: true,
              onTap: () {
                final router = GoRouter.of(context);
                Navigator.pop(context);
                router.push(settingsRoute);
              },
              leading: const Icon(Icons.settings),
              title: Text(translate.settings),
              trailing: ThemeButton(openDialog: true),
            ),
          ],
        ),
      ),
    );
    if (overlay == null) return child;
    return AnnotatedRegion<SystemUiOverlayStyle>(value: overlay!, child: child);
  }
}

class _AmiiboTile extends StatelessWidget {
  final String name;
  final VoidCallback? onTap;
  final bool isSelected;
  final Widget? icon;

  const _AmiiboTile({
    required this.name,
    required this.isSelected,
    this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.secondary,
          foregroundColor: theme.colorScheme.onSecondary,
          radius: 12.0,
          child: icon ?? Text(name[0]),
        ),
        title: Text(
          name,
          style: isSelected ? const TextStyle(fontWeight: .bold) : null,
        ),
        onTap: onTap,
        selected: isSelected,
      ),
    );
  }
}

class const _HeaderDrawer() extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mediaBrightness = MediaQuery.of(context).platformBrightness;
    final themeMode = ref.watch(themeModeProvider);
    final color = colorOnThemeMode(themeMode, mediaBrightness);
    return DrawerHeader(
      padding: EdgeInsets.zero,
      margin: EdgeInsets.zero,
      child: Image.asset(NetworkIcons.iconApp, fit: .fitHeight, color: color),
    );
  }
}

class const _CustomTile({
  required final VoidCallback onTap,
  required final AmiiboCategory category,
}) extends ConsumerWidget {
  final bool isCustom;

  this : isCustom = category == .AmiiboSeries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translate = S.of(context);
    return ListTile(
      onTap: onTap,
      leading: const Icon(Icons.dashboard_customize_rounded),
      title: Text(
        translate.category(AmiiboCategory.AmiiboSeries),
        style: isCustom ? const TextStyle(fontWeight: .bold) : null,
      ),
      trailing: IconButton.filledTonal(
        icon: const Icon(Icons.create_outlined),
        iconSize: 20,
        onPressed: () async {
          final filter = ref.read(queryProvider.notifier);
          final figures = filter.customFigures.toList();
          final cards = filter.customCards.toList();
          bool save =
              await showDialog<bool>(
                context: context,
                builder: (BuildContext context) => CustomQueryWidget(
                  translate.category(AmiiboCategory.AmiiboSeries),
                  figures: figures,
                  cards: cards,
                ),
              ) ??
              false;
          if (save)
            await ref.read(queryProvider.notifier).updateCustom(figures, cards);
        },
      ),
      contentPadding: const .only(left: 16, right: 8),
      selected: isCustom,
    );
  }
}

class const _FigureTile({
  required final AmiiboCategory category,
  required final bool expanded,
  required final ValueChanged<bool> onExpansionChanged,
  required final void Function(AmiiboCategory category, [String? text]) onTap,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(figuresProvider);
    final theme = Theme.of(context);
    final translate = S.of(context);

    final _selectedFigure = ref.watch(
      queryProvider.select((query) {
        final categoryAttributes = query.categoryAttributes;
        return categoryAttributes.figures.isEmpty
            ? null
            : categoryAttributes.figures.first;
      }),
    );
    return Material(
      clipBehavior: .antiAlias,
      type: .transparency,
      child: ExpansionTile(
        leading: const ImageIcon(
          AssetImage(NetworkIcons.amiiboImageUnavailable),
        ),
        title: Text(translate.figures),
        initiallyExpanded: expanded,
        onExpansionChanged: onExpansionChanged,
        iconColor: theme.iconTheme.color,
        textColor: theme.iconTheme.color,
        collapsedBackgroundColor: Colors.transparent,
        backgroundColor: Colors.transparent,
        children: <Widget>[
          _AmiiboTile(
            name: translate.category(AmiiboCategory.Figures),
            isSelected: _selectedFigure == null && category == .Figures,
            icon: const Icon(Icons.all_inclusive, size: 16),
            onTap: () => onTap(.Figures),
          ),
          if (snapshot is AsyncData<List<String>>)
            for (final series in snapshot.value)
              _AmiiboTile(
                name: series,
                isSelected: category == .Figures && _selectedFigure == series,
                onTap: () => onTap(.Figures, series),
              ),
        ],
      ),
    );
  }
}

class const CardTile({
  required final AmiiboCategory category,
  required final bool expanded,
  required final ValueChanged<bool> onExpansionChanged,
  required final void Function(AmiiboCategory category, [String? text]) onTap,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(figuresProvider);
    final theme = Theme.of(context);
    final translate = S.of(context);

    final _selectedCard = ref.watch(
      queryProvider.select((query) {
        final categoryAttributes = query.categoryAttributes;
        return categoryAttributes.cards.isEmpty
            ? null
            : categoryAttributes.cards.first;
      }),
    );
    return Material(
      clipBehavior: .antiAlias,
      type: .transparency,
      child: ExpansionTile(
        leading: const Icon(Icons.view_carousel),
        title: Text(translate.cards),
        initiallyExpanded: expanded,
        onExpansionChanged: onExpansionChanged,
        iconColor: theme.iconTheme.color,
        textColor: theme.iconTheme.color,
        collapsedBackgroundColor: Colors.transparent,
        backgroundColor: Colors.transparent,
        children: <Widget>[
          _AmiiboTile(
            name: translate.category(AmiiboCategory.Cards),
            isSelected: _selectedCard == null && category == .Cards,
            icon: const Icon(Icons.all_inclusive, size: 16),
            onTap: () => onTap(.Cards),
          ),
          if (snapshot is AsyncData<List<String>>)
            for (final series in snapshot.value)
              _AmiiboTile(
                name: series,
                isSelected: category == .Cards && _selectedCard == series,
                onTap: () => onTap(.Cards, series),
              ),
        ],
      ),
    );
  }
}
