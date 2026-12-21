import 'package:amiibo_network/app/state/amiibo/amiibo_information.dart';
import 'package:amiibo_network/entity/amiibo_info/model/amiibo_detail_info.dart';
import 'package:amiibo_network/page/detail/provider/asset_id_provider.dart';
import 'package:amiibo_network/shared/generated/l10n.dart';
import 'package:amiibo_network/shared/resources/resources.dart';
import 'package:amiibo_network/shared/utils/amiibo_asset_util.dart';
import 'package:amiibo_network/shared/utils/format_date.dart';
import 'package:amiibo_network/shared/utils/gap_helper.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class const AmiiboInfoCard({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = ref.watch(keyAmiiboProvider);
    final theme = Theme.of(context);
    final cardColor = theme.colorScheme.surface;

    final initialAsset = ref.watch(assetAmiiboProvider);
    final image = ref.watch(
      detailAmiiboProvider(key).select((s) {
        if (!s.hasValue) return amiiboAsset(initialAsset);
        final image = s.whenOrNull(
          data: (data) {
            final images = data?.details.images;
            if (images == null) return null;
            return images.isEmpty ? null : images.first;
          },
        );
        return amiiboAsset(image);
      }),
    );

    final Widget asset = SizedBox(
      width: double.infinity,
      child: Hero(
        transitionOnUserGestures: true,
        tag: image,
        child: Image.asset(image, filterQuality: .high, fit: .contain),
      ),
    );

    final letf = ConstrainedBox(
      constraints: const .tightForFinite(width: 120.0, height: 200.0),
      child: Column(
        crossAxisAlignment: .center,
        mainAxisAlignment: .center,
        mainAxisSize: .min,
        children: [
          gap2,
          Flexible(child: asset),
          gap8,
          Center(
            child: Container(
              margin: const .symmetric(vertical: 4),
              padding: const .symmetric(vertical: 4, horizontal: 16),
              decoration: ShapeDecoration(
                shape: const StadiumBorder(),
                color: theme.colorScheme.primaryContainer,
              ),
              child: Consumer(
                builder: (context, ref, _) {
                  final S translate = S.of(context);
                  final id = ref.watch(keyAmiiboProvider);
                  final text = ref
                      .watch(detailAmiiboProvider(id))
                      .maybeWhen(
                        data: (amiibo) {
                          if (amiibo == null) return '';
                          final details = amiibo.details;
                          final title = StringBuffer(
                            translate.types(details.type),
                          );
                          if (details.cardNumber != null) {
                            title.write(' · #${details.cardNumber}');
                          }
                          return title.toString();
                        },
                        orElse: () => '...',
                      );
                  return Text(
                    text,
                    maxLines: 1,
                    overflow: .fade,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: .w600,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );

    return Card(
      margin: .zero,
      borderOnForeground: true,
      color: cardColor,
      elevation: 2.0,
      shape: const RoundedRectangleBorder(
        borderRadius: .vertical(bottom: .circular(24.0)),
      ),
      child: Padding(
        padding: const .all(12.0),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: theme.colorScheme.onSecondaryContainer),
          child: Row(
            crossAxisAlignment: .start,
            children: [
              letf,
              gap16,
              const Expanded(child: _AmiiboInfo()),
            ],
          ),
        ),
      ),
    );
  }
}

class _AmiiboInfo extends ConsumerWidget {
  const _AmiiboInfo({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(keyAmiiboProvider);
    final theme = Theme.of(context);
    final cardColor = theme.colorScheme.surface;

    final Widget info = ref
        .watch(detailAmiiboProvider(id))
        .maybeWhen(
          data: (generalAmiibo) {
            if (generalAmiibo == null) return const SizedBox();
            final amiibo = generalAmiibo.details;
            return _Details(amiibo);
          },
          orElse: () => const SizedBox(height: 48),
        );
    return Card(
      margin: .zero,
      color: cardColor,
      clipBehavior: .antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: .all(.circular(16)),
        side: .new(color: theme.primaryColor),
      ),
      elevation: 6.0,
      child: Padding(padding: allPadding16, child: info),
    );
  }
}

class const _Details(final AmiiboMetadata amiibo) extends HookWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryTextTheme = theme.primaryTextTheme.apply(
      bodyColor: theme.colorScheme.onPrimaryContainer,
      displayColor: theme.colorScheme.onPrimaryContainer,
    );
    final S translate = S.of(context);

    final au = amiibo.au;
    final eu = amiibo.eu;
    final jp = amiibo.jp;
    final na = amiibo.na;
    final regions = useMemoized<Map<String, List<_RegionData>>>(() {
      final map = {
        if (au != null) (asset: NetworkIcons.au, description: translate.au): au,
        if (eu != null) (asset: NetworkIcons.eu, description: translate.eu): eu,
        if (jp != null) (asset: NetworkIcons.jp, description: translate.jp): jp,
        if (na != null) (asset: NetworkIcons.na, description: translate.na): na,
      };
      Map<String, List<_RegionData>> invertMap(Map<_RegionData, String> map) {
        final inverted = <String, List<_RegionData>>{};
        for (final entry in map.entries) {
          inverted.putIfAbsent(entry.value, () => []).add(entry.key);
        }
        return inverted;
      }

      final inverted = invertMap(map);

      return Map.fromEntries(
        inverted.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
      );
    }, [au, eu, jp, na, translate]);

    return Column(
      crossAxisAlignment: .start,
      mainAxisAlignment: .start,
      mainAxisSize: .min,
      children: [
        Text(
          amiibo.gameSeries,
          maxLines: 2,
          overflow: .ellipsis,
          style: primaryTextTheme.titleSmall?.copyWith(
            fontWeight: .bold,
            fontSize: 16.0,
            height: 1.25,
            letterSpacing: -0.15,
          ),
        ),
        if (amiibo.amiiboSeries != amiibo.gameSeries) ...[
          gap8,
          Text(
            amiibo.amiiboSeries,
            maxLines: 2,
            overflow: .ellipsis,
            style: primaryTextTheme.bodyLarge?.copyWith(
              fontSize: 14,
              fontWeight: .normal,
              height: 1.15,
              letterSpacing: -0.25,
            ),
          ),
        ],
        gap16,
        for (final region in regions.entries) ...[
          _RegionDetail(region.key, region.value),
          gap4,
        ],
      ],
    );
  }
}

typedef _RegionData = ({String asset, String description});

class _RegionDetail extends StatelessWidget {
  final List<_RegionData> data;
  final FormatDate formatDate;

  _RegionDetail(String dateString, this.data)
    : formatDate = dateString.isEmpty ? .NoDateAvailable() : .new(dateString);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: .center,
      children: [
        for (final region in data) ...[
          ClipRRect(
            clipBehavior: .hardEdge,
            borderRadius: .all(.circular(2)),
            child: Image.asset(
              region.asset,
              height: 12,
              width: 16,
              fit: .fill,
              semanticLabel: region.description,
            ),
          ),
          gap4,
        ],
        gap4,
        Flexible(
          child: FittedBox(
            child: Padding(
              padding: const .only(right: 8),
              child: Text(
                formatDate.localizedDate(context),
                style: .new(
                  fontSize: 12,
                  fontWeight: .w500,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
