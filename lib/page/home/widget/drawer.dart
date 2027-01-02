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
                        final (isAll, isOwned, isWishlist, isCustom) = ref
                            .watch(
                              queryProvider.select((q) {
                                final category = q.categoryAttributes.category;
                                return (
                                  category == .All,
                                  category == .Owned,
                                  category == .Wishlist,
                                  category == .AmiiboSeries,
                                );
                              }),
                            );
                        return SliverPadding(
                          padding: horizontalPadding8,
                          sliver: SliverList(
                            delegate: SliverChildListDelegate([
                              ListTile(
                                onTap: () => _onTapTile(.All),
                                leading: const ImageIcon(
                                  AssetImage(NetworkIcons.all),
                                ),
                                title: Text(
                                  translate.category(AmiiboCategory.All),
                                  style: isAll
                                      ? const TextStyle(fontWeight: .bold)
                                      : null,
                                ),
                                selected: isAll,
                              ),
                              gap4,
                              _CustomTile(
                                onTap: () => _onTapTile(.AmiiboSeries),
                                isCustom: isCustom,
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
                            ]),
                          ),
                        );
                      },
                    ),
                    sliverGap4,
                    SliverPadding(
                      padding: horizontalPadding8,
                      sliver: _GameSeriesTile(
                        expandedCards: _cardExpand,
                        expandedFigures: _figureExpand,
                        onCardExpansionChanged: cardExpand,
                        onFigureExpansionChanged: figureExpand,
                        onTap: _onTapTile,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(endIndent: 16, indent: 16),
            ListTile(
              shape: const ContinuousRectangleBorder(),
              contentPadding: horizontalPadding16,
              dense: true,
              onTap: () {
                final router = GoRouter.of(context);
                Navigator.pop(context);
                router.push(settingsRoute);
              },
              leading: const ImageIcon(AssetImage(NetworkIcons.settings)),
              title: Text(translate.settings),
              trailing: ThemeButton(openDialog: true),
            ),
            gap4,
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
      padding: const .symmetric(vertical: 2),
      child: ListTile(
        visualDensity: .comfortable,
        horizontalTitleGap: 12,
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.secondary,
          foregroundColor: theme.colorScheme.onSecondary,
          radius: 12,
          child: Padding(
            padding: const .all(4.0),
            child: FittedBox(
              fit: .scaleDown,
              child:
                  icon ??
                  Text(
                    name.characters.first.toUpperCase(),
                    style: const TextStyle(fontWeight: .bold),
                  ),
            ),
          ),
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
      padding: .zero,
      margin: .zero,
      child: Image.asset(NetworkIcons.iconApp, fit: .fitHeight, color: color),
    );
  }
}

class const _CustomTile({
  required final VoidCallback onTap,
  required final bool isCustom,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translate = S.of(context);
    return ListTile(
      onTap: onTap,
      leading: const ImageIcon(AssetImage(NetworkIcons.custom)),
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

class const _GameSeriesTile({
  required final bool expandedFigures,
  required final bool expandedCards,
  required final ValueChanged<bool> onFigureExpansionChanged,
  required final ValueChanged<bool> onCardExpansionChanged,
  required final void Function(AmiiboCategory category, [String? text]) onTap,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hidden = ref.watch(hiddenCategoryProvider);
    final sliver = <Widget>[
      if (hidden != .Figures)
        SliverToBoxAdapter(
          child: _FigureTile(
            expanded: expandedFigures,
            onExpansionChanged: onFigureExpansionChanged,
            onTap: onTap,
          ),
        ),
      if (hidden != .Cards)
        SliverToBoxAdapter(
          child: _CardTile(
            expanded: expandedCards,
            onExpansionChanged: onCardExpansionChanged,
            onTap: onTap,
          ),
        ),
    ];
    if (sliver.length != 1) sliver.insert(1, sliverGap4);
    return SliverMainAxisGroup(slivers: sliver);
  }
}

class const _FigureTile({
  required final bool expanded,
  required final ValueChanged<bool> onExpansionChanged,
  required final void Function(AmiiboCategory category, [String? text]) onTap,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(figuresProvider);
    final theme = Theme.of(context);
    final translate = S.of(context);

    final (selectedFigure, isFigure) = ref.watch(
      queryProvider.select((query) {
        final categoryAttributes = query.categoryAttributes;
        if (categoryAttributes.category != .Figures) return (null, false);
        final figures = categoryAttributes.figures;
        return (figures.isEmpty ? null : figures.first, true);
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
        collapsedBackgroundColor: theme.colorScheme.surfaceContainer
            .withAlpha(0),
        backgroundColor: theme.colorScheme.surfaceContainer,
        shape: RoundedRectangleBorder(borderRadius: .all(.circular(8))),
        childrenPadding: horizontalPadding16,
        children: <Widget>[
          _AmiiboTile(
            name: translate.category(AmiiboCategory.Figures),
            isSelected: selectedFigure == null && isFigure,
            icon: const ImageIcon(AssetImage(NetworkIcons.all)),
            onTap: () => onTap(.Figures),
          ),
          if (snapshot is AsyncData<List<String>>)
            for (final series in snapshot.value)
              _AmiiboTile(
                name: series,
                isSelected: isFigure && selectedFigure == series,
                onTap: () => onTap(.Figures, series),
              ),
        ],
      ),
    );
  }
}

class const _CardTile({
  required final bool expanded,
  required final ValueChanged<bool> onExpansionChanged,
  required final void Function(AmiiboCategory category, [String? text]) onTap,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(cardsProvider);
    final theme = Theme.of(context);
    final translate = S.of(context);

    final (selectedCard, isCard) = ref.watch(
      queryProvider.select((query) {
        final categoryAttributes = query.categoryAttributes;
        if (categoryAttributes.category != .Cards) return (null, false);
        final cards = categoryAttributes.cards;
        return (cards.isEmpty ? null : cards.first, true);
      }),
    );
    return Material(
      clipBehavior: .antiAlias,
      type: .transparency,
      child: ExpansionTile(
        leading: const ImageIcon(AssetImage(NetworkIcons.cards)),
        title: Text(translate.cards),
        initiallyExpanded: expanded,
        onExpansionChanged: onExpansionChanged,
        iconColor: theme.iconTheme.color,
        textColor: theme.iconTheme.color,
        collapsedBackgroundColor: theme.colorScheme.surfaceContainer
            .withAlpha(0),
        backgroundColor: theme.colorScheme.surfaceContainer,
        shape: RoundedRectangleBorder(borderRadius: .all(.circular(8))),
        childrenPadding: horizontalPadding16,
        children: <Widget>[
          _AmiiboTile(
            name: translate.category(AmiiboCategory.Cards),
            isSelected: selectedCard == null && isCard,
            icon: const ImageIcon(AssetImage(NetworkIcons.all)),
            onTap: () => onTap(.Cards),
          ),
          if (snapshot is AsyncData<List<String>>)
            for (final series in snapshot.value)
              _AmiiboTile(
                name: series,
                isSelected: isCard && selectedCard == series,
                onTap: () => onTap(.Cards, series),
              ),
        ],
      ),
    );
  }
}
