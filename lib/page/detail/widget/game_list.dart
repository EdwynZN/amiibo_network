// ignore_for_file: unused_element

import 'dart:math' as math;

import 'package:amiibo_network/app/state/amiibo/amiibo_information.dart';
import 'package:amiibo_network/entity/game/infrastructure/game_provider.dart';
import 'package:amiibo_network/entity/game/model/game.dart';
import 'package:amiibo_network/page/detail/widget/empty_game.dart';
import 'package:amiibo_network/page/detail/widget/error_game_widget.dart';
import 'package:amiibo_network/shared/generated/l10n.dart';
import 'package:amiibo_network/shared/resources/resources.dart';
import 'package:amiibo_network/shared/utils/gap_helper.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sliver_tools/sliver_tools.dart';

class GameListWidget extends ConsumerWidget {
  const GameListWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(keyAmiiboProvider);
    final S translate = S.of(context);
    return ref
        .watch(gameProvider(id))
        .when(
          skipLoadingOnRefresh: false,
          data: (platforms) {
            final games = <Widget>[
              if (platforms.gamesSwitch != null &&
                  platforms.gamesSwitch!.isNotEmpty)
                _PlatformGameListV2(
                  games: platforms.gamesSwitch!,
                  title: translate.switch_platform,
                  asset: NetworkIcons.switchPlatform,
                ),
              if (platforms.games3DS != null && platforms.games3DS!.isNotEmpty)
                _PlatformGameListV2(
                  games: platforms.games3DS!,
                  title: translate.console_3DS_platform,
                  asset: NetworkIcons.dsPlatform,
                ),
              if (platforms.gamesWiiU != null &&
                  platforms.gamesWiiU!.isNotEmpty)
                _PlatformGameListV2(
                  games: platforms.gamesWiiU!,
                  title: translate.wiiu_platform,
                  asset: NetworkIcons.wiiUPlatform,
                ),
            ];
            if (games.isNotEmpty) return SliverMainAxisGroup(slivers: games);
            return const SliverToBoxAdapter(child: EmptyGames());
            
          },
          loading: () =>
              const SliverToBoxAdapter(child: LinearProgressIndicator()),
          error: (e, _) {
            return SliverPadding(
              padding: const .symmetric(horizontal: 24.0, vertical: 8.0),
              sliver: SliverToBoxAdapter(child: ErrorGameWidget(e)),
            );
          },
        );
  }
}

class _PlatformGameListV2 extends StatelessWidget {
  final List<Game> games;
  final String title;
  final String asset;

  const _PlatformGameListV2({
    Key? key,
    required this.games,
    required this.title,
    required this.asset,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showUsage = Localizations.localeOf(context).languageCode
        .contains('en');
    final outlined = theme.colorScheme.primary;
    final divider = Divider(height: 0, color: outlined);
    return MultiSliver(
      pushPinnedChildren: true,
      children: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _SliverAnimatedPersistentHeader(title: title, asset: asset),
        ),
        SliverPadding(
          padding: horizontalPadding12,
          sliver: DecoratedSliver(
            decoration: ShapeDecoration(
              color: ElevationOverlay.applySurfaceTint(
                theme.colorScheme.surface,
                theme.brightness == .dark ? Colors.black87 : Colors.white,
                4,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: .all(.circular(16)),
                side: .new(color: outlined),
              ),
            ),
            sliver: SliverList.separated(
              itemCount: games.length,
              itemBuilder: (context, itemIndex) {
                const titleStyle = TextStyle(fontSize: 14, fontWeight: .w700);
                final game = games[itemIndex];
                final usage = game.usage;
                if (!showUsage || usage == null || usage.isEmpty) {
                  return ListTile(
                    textColor: theme.colorScheme.onSurface,
                    visualDensity: const .new(vertical: -1),
                    titleTextStyle: titleStyle,
                    minVerticalPadding: kMaterialListPadding.vertical,
                    title: Text(game.name),
                  );
                }
                final unique = usage.length == 1;
                final text = usage.first.use;
                final Widget subtitle;
                if (unique) {
                  subtitle = _Subtitle(subtitle: text);
                  return ListTile(
                    textColor: theme.colorScheme.onSurface,
                    visualDensity: const .new(vertical: -1),
                    minVerticalPadding: kMaterialListPadding.vertical,
                    titleTextStyle: titleStyle,
                    title: Text(game.name),
                    subtitle: subtitle,
                    isThreeLine: true,
                  );
                }
                subtitle = _Subtitle(subtitle: text, count: usage.length - 1);
                return Theme(
                  data: theme.copyWith(
                    dividerColor: Colors.transparent,
                    listTileTheme: theme.listTileTheme.copyWith(
                      shape: const RoundedRectangleBorder(),
                    ),
                  ),
                  child: ExpansionTile(
                    backgroundColor: Colors.transparent,
                    childrenPadding: horizontalPadding4,
                    collapsedShape: const RoundedRectangleBorder(),
                    shape: const RoundedRectangleBorder(),
                    visualDensity: const .new(vertical: -1),
                    title: Text(game.name, style: titleStyle),
                    subtitle: subtitle,
                    children: [
                      for (final usage in usage.sublist(1))
                        ListTile(
                          visualDensity: const .new(vertical: -2),
                          dense: true,
                          title: Text(
                            usage.use,
                            style: theme.primaryTextTheme.labelLarge?.copyWith(
                              fontSize: 12,
                              fontWeight: .w500,
                              color: theme.colorScheme.onSurface,
                              letterSpacing: 0.15,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
              separatorBuilder: (_, _) => divider,
            ), //SliverList(delegate: delegate),
          ),
        ),
      ],
    );
  }
}

class _Subtitle extends StatelessWidget {
  const _Subtitle({Key? key, required this.subtitle, this.count})
    : super(key: key);

  final String subtitle;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final S translate = S.of(context);
    final theme = Theme.of(context);
    return Text.rich(
      TextSpan(
        text: subtitle,
        children: count == null
            ? null
            : [
                const TextSpan(text: ' '),
                TextSpan(
                  text: translate.amiibo_usage_count(count!),
                  style: .new(fontWeight: .w900),
                ),
              ],
      ),
      style: theme.primaryTextTheme.labelLarge?.copyWith(
        fontSize: 12,
        fontWeight: .normal,
        color: theme.colorScheme.onSurface,
        letterSpacing: 0.15,
      ),
      overflow: .ellipsis,
      maxLines: 2,
    );
  }
}

class _SliverAnimatedPersistentHeader extends SliverPersistentHeaderDelegate {
  final double _maxExtent;
  final double _minExtent;
  final String title;
  final String asset;

  const _SliverAnimatedPersistentHeader({
    // ignore: unused_element_parameter
    this.vsync,
    required this.title,
    required this.asset,
  }) : _maxExtent = kToolbarHeight,
       _minExtent = kToolbarHeight,
       super();

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final theme = Theme.of(context);
    final appBarTheme = AppBarTheme.of(context);
    final isPinned = shrinkOffset > maxExtent - minExtent;
    final Color color;
    final double elevation;
    var foregroundColor = isPinned
        ? appBarTheme.iconTheme?.color
        : theme.iconTheme.color;
    if (isPinned) {
      foregroundColor = isPinned
          ? appBarTheme.iconTheme?.color
          : theme.iconTheme.color;
      elevation = appBarTheme.scrolledUnderElevation ?? 4.0;
      color = ElevationOverlay.applySurfaceTint(
        appBarTheme.backgroundColor ?? theme.primaryColor,
        appBarTheme.surfaceTintColor,
        elevation,
      );
    } else {
      elevation = 2.0;
      color = ElevationOverlay.applySurfaceTint(
        appBarTheme.backgroundColor ?? theme.primaryColor,
        appBarTheme.surfaceTintColor,
        elevation,
      ).withAlpha(0);
    }
    return SizedBox(
      height: math.max(minExtent, maxExtent - shrinkOffset),
      child: AnimatedPhysicalModel(
        duration: kThemeAnimationDuration,
        child: ListTileTheme.merge(
          horizontalTitleGap: 4,
          textColor: foregroundColor,
          minVerticalPadding: 24,
          contentPadding: horizontalPadding16,
          child: ListTile(
            visualDensity: const .new(vertical: -2),
            minLeadingWidth: 16,
            leading: Image.asset(
              asset,
              cacheHeight: 16,
              cacheWidth: 16,
              height: 16,
              width: 16,
              colorBlendMode: .srcATop,
              color: foregroundColor,
            ),
            title: Text(
              title,
              style: const .new(fontSize: 14, fontWeight: .bold),
            ),
          ),
        ),
        shape: .rectangle,
        animateShadowColor: false,
        elevation: 0,
        color: color,
        shadowColor: theme.colorScheme.shadow,
      ),
    );
  }

  @override
  final TickerProvider? vsync;

  @override
  double get maxExtent => _maxExtent;

  @override
  double get minExtent => _minExtent;

  @override
  bool shouldRebuild(_SliverAnimatedPersistentHeader oldDelegate) {
    return asset != oldDelegate.asset && title != oldDelegate.title;
  }
}
