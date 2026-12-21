import 'package:amiibo_network/shared/generated/l10n.dart';
import 'package:amiibo_network/shared/resources/resources.dart';
import 'package:amiibo_network/shared/utils/gap_helper.dart';
import 'package:material_ui/material_ui.dart';

class const EmptyGames({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: allPadding12,
      borderOnForeground: true,
      color: ElevationOverlay.applySurfaceTint(
        theme.colorScheme.surface,
        theme.brightness == .dark ? Colors.black87 : Colors.white,
        4,
      ),
      elevation: 2.0,
      shape: RoundedRectangleBorder(
        borderRadius: .all(.circular(16)),
        side: .new(color: theme.primaryColor),
      ),
      child: Padding(
        padding: allPadding16,
        child: Column(
          children: [
            ImageIcon(
              const AssetImage(GameIcons.nintendoSwitch),
              size: 32,
              color: theme.colorScheme.primary,
            ),
            gap8,
            SizedBox(
              width: 340.0,
              child: Text(
                S.of(context).no_games_found,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  fontWeight: .w500,
                  color: theme.colorScheme.primary,
                ),
                textAlign: .center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
