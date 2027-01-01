import 'package:amiibo_network/shared/generated/l10n.dart';
import 'package:amiibo_network/shared/utils/gap_helper.dart';
import 'package:material_ui/material_ui.dart';

class FeatureDisableMessageCard extends StatelessWidget {
  const FeatureDisableMessageCard({super.key});

  @override
  Widget build(BuildContext context) {
    final S translate = S.of(context);
    final ThemeData theme = Theme.of(context);
    return Card(
      margin: verticalPadding8,
      color: theme.colorScheme.tertiaryContainer,
      child: Padding(
        padding: allPadding8,
        child: Text.rich(
          TextSpan(
            children: [
              WidgetSpan(
                alignment: .baseline,
                baseline: .ideographic,
                child: Padding(
                  padding: const .only(right: 4),
                  child: Icon(
                    Icons.warning_amber_rounded,
                    size: 16,
                    color: theme.colorScheme.onTertiaryContainer,
                  ),
                ),
              ),
              TextSpan(text: translate.hide_caution),
            ],
          ),
          softWrap: true,
          style: TextStyle(
            fontWeight: .normal,
            color: theme.colorScheme.onTertiaryContainer,
            height: 1.5,
          ),
        ),
      ),
    );
  }
}
