import 'package:amiibo_network/entity/amiibo_info/model/amiibo_user_collection_attributes.dart';
import 'package:amiibo_network/page/detail/widget/user_preferences_card.dart';
import 'package:amiibo_network/shared/generated/l10n.dart';
import 'package:amiibo_network/shared/utils/gap_helper.dart';
import 'package:amiibo_network/shared/utils/string_extensions.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';

class OwnedButtomSheet extends HookWidget {
  final int initialBoxed;
  final int initialUnboxed;

  const OwnedButtomSheet({
    super.key,
    this.initialBoxed = 0,
    this.initialUnboxed = 1,
  }) : assert(initialUnboxed >= 0 && initialBoxed >= 0);

  @override
  Widget build(BuildContext context) {
    final translate = S.of(context);
    final localizations = MaterialLocalizations.of(context);
    final openedTextController = useTextEditingController(
      text: initialUnboxed.toString(),
    );
    final boxedTextController = useTextEditingController(
      text: initialBoxed.toString(),
    );

    return Padding(
      padding: const EdgeInsets.all(
        16.0,
      ).add(EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ColumnButton(
                  textController: openedTextController,
                  title: translate.unboxed,
                  isDisabled: false,
                  width: 96.0,
                ),
                gap12,
                ColumnButton(
                  textController: boxedTextController,
                  title: translate.boxed,
                  isDisabled: false,
                  width: 96.0,
                ),
              ],
            ),
          ),
          gap16,
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(localizations.cancelButtonLabel),
                  ),
                ),
                gap24,
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final newAttributes = UserAttributes.fromOwnedOrEmpty(
                        boxed: int.parse(boxedTextController.text),
                        opened: int.parse(openedTextController.text),
                      );
                      Navigator.of(context).pop(newAttributes);
                    },
                    child: Text(localizations.saveButtonLabel.capitalize()),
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
