import 'package:amiibo_network/app/state/amiibo/amiibo_information.dart';
import 'package:amiibo_network/app/state/theme/service/theme_mode_scheme_repository.dart';
import 'package:amiibo_network/app/state/user_preferences/lock_provider.dart';
import 'package:amiibo_network/entity/amiibo_info/model/amiibo_user_collection_attributes.dart';
import 'package:amiibo_network/feature/collection/application/input/update_collection_input.dart';
import 'package:amiibo_network/feature/collection/infrastructure/configuration/configuration.dart';
import 'package:amiibo_network/shared/generated/l10n.dart';
import 'package:amiibo_network/shared/utils/gap_helper.dart';
import 'package:amiibo_network/shared/utils/theme_extensions.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class PreferencesSliver extends StatelessWidget {
  const PreferencesSliver({super.key});

  @override
  Widget build(BuildContext context) {
    return const SliverToBoxAdapter(child: UserColectionAmiiboCard());
  }
}

class const UserColectionAmiiboCard({super.key}) extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const _Buttons();
  }
}

class const _Buttons() extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final key = ref.watch(keyAmiiboProvider);
    final asyncAmiibo = ref.watch(detailAmiiboProvider(key));
    final value = asyncAmiibo.asData?.value;
    final isLock = ref.watch(lockProvider);

    return Card(
      margin: allPadding12,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: .all(.circular(16)),
        side: .new(color: Colors.grey),
      ),
      child: Padding(
        padding: allPadding8,
        child: Row(
          mainAxisAlignment: .center,
          children: <Widget>[
            Expanded(
              child: _CollectionButton(
                isOwned: true,
                amiiboId: value?.id,
                attributes: value?.details.userAttributes,
                isLock: isLock,
              ),
            ),
            gap8,
            Expanded(
              child: _CollectionButton(
                isOwned: false,
                amiiboId: value?.id,
                attributes: value?.details.userAttributes,
                isLock: isLock,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CollectionButton extends HookConsumerWidget {
  _CollectionButton({
    required this.amiiboId,
    required this.attributes,
    required this.isOwned,
    required bool isLock,
  }) : isLock = isLock || amiiboId == null || attributes == null,
       isActive = isOwned
           ? attributes is OwnedUserAttributes
           : attributes is WishedUserAttributes;

  final bool isLock;
  final int? amiiboId;
  final bool isActive;
  final bool isOwned;
  final UserAttributes? attributes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final S translate = S.of(context);
    final theme = Theme.of(context);
    final preferencesPalette = theme.extension<PreferencesExtension>()!;
    final (background, foreground) = isOwned
        ? (preferencesPalette.ownPalette, preferencesPalette.onOwnPrimary)
        : (preferencesPalette.wishPalette, preferencesPalette.onWishPrimary);

    final String title;
    final Widget icon;
    if (isOwned) {
      icon = isActive
          ? const Icon(iconOwned)
          : const Icon(Icons.bookmark_outline_outlined);
      title = translate.owned;
    } else {
      icon = isActive
          ? const Icon(iconWished)
          : const Icon(Icons.favorite_border_outlined);
      title = translate.wished;
    }

    final onPressed = isLock
        ? null
        : () async {
            final bool newValue = !isActive;
            final CollectionAttributes newAttributes = newValue
                ? (isOwned ? .owned() : .wished())
                : const .none();

            final useCase = ref.read(updateCollectionUseCaseProvider);
            useCase(
              UpdateCollectionInput(
                amiibos: [.new(id: amiiboId!, attributes: newAttributes)],
                bundles: const [],
              ),
            );
          };
    final state = useWidgetStatesController(
      values: {if (isActive && !isLock) .selected},
      keys: [isActive, isLock],
    );
    return ElevatedButton.icon(
      statesController: state,
      style: ButtonStyle(
        tapTargetSize: .padded,
        padding: const WidgetStatePropertyAll(allPadding12),
        elevation: const WidgetStatePropertyAll(0),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: .all(.circular(12))),
        ),
        backgroundColor: WidgetStateProperty.fromMap({
          WidgetState.selected: background,
          WidgetState.disabled: theme.disabledColor.withAlpha(128),
          WidgetState.any: Colors.transparent,
        }),
        foregroundColor: WidgetStateProperty.fromMap({
          WidgetState.selected: foreground,
          WidgetState.any: theme.colorScheme.onSurface,
        }),
        textStyle: const WidgetStatePropertyAll(
          .new(fontSize: 14, fontWeight: .w600, letterSpacing: -.5),
        ),
      ),
      iconAlignment: .start,
      icon: icon,
      isSelected: isActive,
      label: Text(title),
      onPressed: onPressed,
    );
  }
}
