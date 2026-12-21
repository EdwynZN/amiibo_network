import 'package:amiibo_network/shared/utils/number_text_input_formatters.dart';
import 'package:amiibo_network/shared/utils/theme_extensions.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';

enum _ButtonEffects { remove, delete, disable }

class ColumnButton extends StatelessWidget {
  final String title;
  final bool isDisabled;
  final TextEditingController textController;
  final ValueChanged<int>? onChanged;
  final double width;

  const ColumnButton({
    super.key,
    required this.title,
    this.onChanged,
    this.isDisabled = false,
    this.width = 72,
    required this.textController,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium;
    final preferencesPalette = theme.extension<PreferencesExtension>()!;

    return _ColumnCardWrapper(
      color: theme.colorScheme.surface,
      elevation: isDisabled ? 0.0 : 4.0,
      surfaceTintColor: isDisabled
          ? theme.disabledColor
          : preferencesPalette.ownPalette,
      borderColor: preferencesPalette.ownPrimary,
      child: ConstrainedBox(
        constraints: BoxConstraints.tightFor(
          width: width.clamp(72.0, 140.0),
          height: 140.0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ContainerTitle(
              title: title,
              background: preferencesPalette.ownPrimary,
              foreground: preferencesPalette.onOwnPrimary,
            ),
            IconButton(
              style: const ButtonStyle(
                shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
                visualDensity: const VisualDensity(vertical: -2.0),
              ),
              icon: isDisabled
                  ? const Icon(Icons.add_circle_rounded)
                  : const Icon(Icons.add),
              onPressed: isDisabled
                  ? null
                  : () {
                      int value = int.tryParse(textController.text) ?? 0;
                      textController.text = '${++value}';
                      if (onChanged != null) {
                        onChanged!(value);
                      }
                    },
            ),
            const Divider(height: 2.0),
            Expanded(
              child: Center(
                child: TextField(
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  controller: textController,
                  textInputAction: TextInputAction.done,
                  maxLines: 1,
                  enabled: !isDisabled,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: style?.copyWith(
                    color: preferencesPalette.onOwnContainer,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(
                      3,
                      maxLengthEnforcement:
                          MaxLengthEnforcement.truncateAfterCompositionEnds,
                    ),
                    const NumberInputFormatter(),
                  ],
                  onChanged: onChanged == null
                      ? null
                      : (value) => onChanged!(int.tryParse(value) ?? 0),
                ),
              ),
            ),
            const Divider(height: 2.0),
            HookBuilder(
              builder: (context) {
                final effect = useListenableSelector(textController, () {
                  int value = int.tryParse(textController.text) ?? 0;
                  return switch (value) {
                    0 => _ButtonEffects.disable,
                    1 => _ButtonEffects.delete,
                    _ => _ButtonEffects.remove,
                  };
                });
                final Color? color = effect == _ButtonEffects.delete
                    ? theme.colorScheme.error
                    : null;
                return IconButton(
                  style: const ButtonStyle(
                    shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
                    visualDensity: const VisualDensity(vertical: -2.0),
                  ),
                  highlightColor: color?.withValues(alpha: 0.16),
                  icon: isDisabled
                      ? const Icon(Icons.remove_circle_sharp)
                      : switch (effect) {
                          _ButtonEffects.delete => Icon(
                            Icons.delete,
                            color: color,
                          ),
                          _ButtonEffects.disable => Icon(
                            Icons.remove_circle_sharp,
                          ),
                          _ => Icon(Icons.remove),
                        },
                  onPressed: isDisabled || effect == _ButtonEffects.disable
                      ? null
                      : () {
                          int value = int.tryParse(textController.text) ?? 0;
                          if (value <= 0) {
                          } else {
                            textController.text = '${--value}';
                            if (onChanged != null) {
                              onChanged!(value);
                            }
                          }
                        },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ColumnCardWrapper extends Card {
  _ColumnCardWrapper({
    required Color borderColor,
    super.color,
    super.surfaceTintColor,
    super.elevation = 2.0,
    super.child,
  }) : super.outlined(
         clipBehavior: Clip.hardEdge,
         borderOnForeground: true,
         shape: RoundedRectangleBorder(
           borderRadius: const BorderRadius.all(Radius.circular(16.0)),
           side: BorderSide(color: borderColor),
         ),
       );
}

class _ContainerTitle extends StatelessWidget {
  final String title;
  final Color background;
  final Color foreground;

  const _ContainerTitle({
    // ignore: unused_element
    required this.title,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      color: background,
      child: Text(
        title,
        style: Theme.of(context).textTheme.bodySmall
            ?.merge(TextStyle(color: foreground)),
        textAlign: TextAlign.center,
        maxLines: 1,
      ),
    );
  }
}
