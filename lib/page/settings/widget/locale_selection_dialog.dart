import 'package:amiibo_network/shared/generated/l10n.dart';
import 'package:amiibo_network/app/state/user_preferences/preferences_provider.dart';
import 'package:amiibo_network/shared/utils/result_type.dart';
import 'package:amiibo_network/shared/utils/string_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class LocaleDialog extends HookConsumerWidget {
  const LocaleDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = MaterialLocalizations.of(context);
    final S translate = S.of(context);
    final selectedLocale = ref.watch(localeProvider);
    final ValueNotifier<String?> state = useState(selectedLocale?.languageCode);
    return AlertDialog(
      title: Text(translate.language),
      scrollable: true,
      alignment: .center,
      content: RadioGroup<String?>(
        groupValue: state.value,
        onChanged: (value) => state.value = value,
        child: ListBody(
          children: [
            RadioListTile<String?>(value: null, title: Text(translate.system)),
            for (final locale in S.delegate.supportedLocales)
              RadioListTile<String?>(
                value: locale.languageCode,
                title: Text(translate.localization(locale.languageCode)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          child: Text(localizations.cancelButtonLabel.capitalize()),
          onPressed: Navigator.of(context).pop,
        ),
        ElevatedButton(
          child: Text(localizations.saveButtonLabel.capitalize()),
          onPressed: () async =>
              Navigator.of(context).pop(ResultType<String?>(state.value)),
        ),
      ],
    );
  }
}
