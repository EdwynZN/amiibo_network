import 'package:amiibo_network/page/settings/widget/about_settings_widget.dart';
import 'package:amiibo_network/page/settings/widget/appearance_settings_widget.dart';
import 'package:amiibo_network/page/settings/widget/collection_settings_widget.dart';
import 'package:amiibo_network/page/settings/widget/feature_settings_widget.dart';
import 'package:amiibo_network/page/settings/widget/support_settings_widget.dart';
import 'package:amiibo_network/shared/generated/l10n.dart';
import 'package:amiibo_network/shared/utils/gap_helper.dart';
import 'package:material_ui/material_ui.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final S translate = S.of(context);
    final theme = Theme.of(context);
    const divider = SliverToBoxAdapter(child: Divider(height: 16));
    final body = Scrollbar(
      child: CustomScrollView(
        slivers: [
          sliverGap16,
          const CollectionSettingsWidget(),
          divider,
          const FeatureListWidget(),
          divider,
          const AppearanceListWidget(),
          divider,
          const SupportListWidget(),
          divider,
          const AboutListWidget(),
          sliverGap16,
        ],
      ),
    );
    return ListTileTheme.merge(
      iconColor: theme.colorScheme.onSurface,
      textColor: theme.colorScheme.onSurface,
      horizontalTitleGap: 8.0,
      child: Scaffold(
        appBar: AppBar(title: Text(translate.settings)),
        body: IconTheme.merge(
          data: const IconThemeData(size: 18.0),
          child: body,
        ),
      ),
    );
  }
}
