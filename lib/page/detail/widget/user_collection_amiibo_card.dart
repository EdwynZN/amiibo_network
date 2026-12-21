import 'package:amiibo_network/app/configuration/local/service_provider.dart';
import 'package:amiibo_network/app/state/amiibo/amiibo_information.dart';
import 'package:amiibo_network/app/state/theme/service/theme_mode_scheme_repository.dart';
import 'package:amiibo_network/app/state/user_preferences/lock_provider.dart';
import 'package:amiibo_network/app/state/user_preferences/preferences_provider.dart';
import 'package:amiibo_network/entity/amiibo_info/model/amiibo_user_collection_attributes.dart';
import 'package:amiibo_network/feature/amiibo/application/input/update_amiibo_user_attributes.dart';
import 'package:amiibo_network/feature/collection/application/input/update_collection_input.dart';
import 'package:amiibo_network/feature/collection/infrastructure/configuration/configuration.dart';
import 'package:amiibo_network/page/detail/widget/column_button.dart';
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
    final showOwnerCategories = ref.watch(ownTypesCategoryProvider);
    if (!showOwnerCategories) return const _Buttons();

    final amiiboKey = ref.watch(keyAmiiboProvider);
    final userAttributes = ref.watch(
      detailAmiiboProvider(amiiboKey)
          .select((value) => value.value?.details.userAttributes),
    );
    final isLock = ref.watch(lockProvider);
    final isDisable = useMemoized(() => isLock || userAttributes == null, [
      isLock,
      userAttributes == null,
    ]);
    final disableClear = isDisable || userAttributes is EmptyUserAttributes;

    final theme = Theme.of(context);

    return Card.outlined(
      margin: allPadding12,
      shape: RoundedRectangleBorder(
        borderRadius: .all(.circular(16)),
        side: .new(color: theme.colorScheme.primaryContainer),
      ),
      color: theme.colorScheme.surface,
      elevation: 2,
      child: Padding(
        padding: allPadding8,
        child: Column(
          children: [
            Align(
              alignment: .centerRight,
              child: IconButton.filledTonal(
                onPressed: disableClear
                    ? null
                    : () {
                        ref.read(amiiboServiceProvider).update([
                          UpdateAmiiboUserAttributes(
                            id: amiiboKey,
                            attributes: const .none(),
                          ),
                        ]);
                      },
                icon: const Icon(Icons.clear_outlined),
                iconSize: 16,
                visualDensity: const .new(vertical: -4, horizontal: 2),
              ),
            ),
            gap4,
            _InnerUserCaterogies(
              isDisable: isDisable,
              amiiboKey: amiiboKey,
              userAttributes: userAttributes,
            ),
          ],
        ),
      ),
    );
  }
}

class _InnerUserCaterogies extends HookConsumerWidget {
  final bool isDisable;
  final int amiiboKey;
  final UserAttributes? userAttributes;

  const _InnerUserCaterogies({
    // ignore: unused_element
    required this.amiiboKey,
    required this.isDisable,
    required this.userAttributes,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translate = S.of(context);
    final openedTextController = useTextEditingController(text: '0');
    final boxedTextController = useTextEditingController(text: '0');

    /// initialize controllers with attributes
    useEffect(() {
      if (userAttributes != null) {
        final ({String boxed, String opened}) values = switch (userAttributes) {
          OwnedUserAttributes(boxed: final boxed, opened: final opened) => (
            boxed: boxed.toString(),
            opened: opened.toString(),
          ),
          _ => (boxed: '0', opened: '0'),
        };

        if (openedTextController.text != values.opened) {
          openedTextController.text = values.opened;
        }
        if (boxedTextController.text != values.boxed) {
          boxedTextController.text = values.boxed;
        }
      }
      return;
    }, [userAttributes, openedTextController, boxedTextController]);

    final onChangeOwned = useCallback(({int? boxed, int? opened}) {
      final UserAttributes newAttributes;
      if (boxed != null) {
        newAttributes = UserAttributes.fromOwnedOrEmpty(
          boxed: boxed,
          opened: int.parse(openedTextController.text),
        );
      } else if (opened != null) {
        newAttributes = UserAttributes.fromOwnedOrEmpty(
          boxed: int.parse(boxedTextController.text),
          opened: opened,
        );
      } else {
        return null;
      }
      return ref.read(amiiboServiceProvider).update([
        UpdateAmiiboUserAttributes(id: amiiboKey, attributes: newAttributes),
      ]);
    }, [openedTextController, boxedTextController, ref, amiiboKey]);

    return Row(
      mainAxisAlignment: .center,
      spacing: 4,
      children: [
        Expanded(
          child: ColumnButton(
            textController: openedTextController,
            title: translate.unboxed,
            isDisabled: isDisable,
            onChanged: (value) => onChangeOwned(opened: value),
          ),
        ),
        Expanded(
          child: ColumnButton(
            textController: boxedTextController,
            title: translate.boxed,
            isDisabled: isDisable,
            onChanged: (value) => onChangeOwned(boxed: value),
          ),
        ),
        Expanded(
          child: _OutlinedColumnButton(
            isSelected: userAttributes is WishedUserAttributes,
            title: translate.wished,
            onPressed: isDisable
                ? null
                : () {
                    if (userAttributes == null) return;
                    final bool newValue =
                        userAttributes is! WishedUserAttributes;
                    ref.read(amiiboServiceProvider).update([
                      UpdateAmiiboUserAttributes(
                        id: amiiboKey,
                        attributes: newValue
                            ? const WishedUserAttributes()
                            : const EmptyUserAttributes(),
                      ),
                    ]);
                  },
          ),
        ),
      ],
    );
  }
}

class _OutlinedColumnButton extends HookWidget {
  final String title;
  final VoidCallback? onPressed;
  final bool isSelected;

  const _OutlinedColumnButton({
    // ignore: unused_element
    required this.title,
    required this.isSelected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final preferencesPalette = theme.extension<PreferencesExtension>()!;

    return IconButton(
      style: ButtonStyle(
        tapTargetSize: .padded,
        minimumSize: WidgetStatePropertyAll(.fromHeight(140)),
        padding: const WidgetStatePropertyAll(allPadding12),
        elevation: WidgetStateProperty.fromMap({
          WidgetState.selected: 4,
          WidgetState.any: 0,
        }),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: .all(.circular(12))),
        ),
        backgroundColor: WidgetStateProperty.fromMap({
          WidgetState.selected: preferencesPalette.wishPalette.withAlpha(32),
          WidgetState.disabled: theme.disabledColor.withAlpha(128),
          WidgetState.any: theme.colorScheme.surface,
        }),
        foregroundColor: WidgetStateProperty.fromMap({
          WidgetState.selected: preferencesPalette.wishPalette,
          WidgetState.any: theme.colorScheme.onSurface,
        }),
        side: WidgetStateProperty.fromMap({
          WidgetState.selected: .new(color: preferencesPalette.wishPalette),
          WidgetState.disabled: .new(color: theme.disabledColor),
          WidgetState.any: .new(color: theme.colorScheme.primaryContainer),
        }),
        textStyle: const WidgetStatePropertyAll(
          .new(fontSize: 14, fontWeight: .w600, letterSpacing: -.5),
        ),
      ),
      icon: Column(
        children: [
          Icon(Icons.favorite_border_outlined),
          gap4,
          Text(S.of(context).wished),
        ],
      ),
      selectedIcon: Column(
        children: [Icon(iconWished), gap4, Text(S.of(context).wished)],
      ),
      color: preferencesPalette.wishPrimary,
      isSelected: isSelected,
      onPressed: onPressed,
    );
  }
}

/// Buttons when not using boxed/unboxed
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
