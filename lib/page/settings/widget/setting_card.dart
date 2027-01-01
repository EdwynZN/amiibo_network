import 'package:material_ui/material_ui.dart';

class const SettingCard({required final Widget sliver, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final outlined = theme.colorScheme.primary;
    return DecoratedSliver(
      decoration: ShapeDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: const .all(.circular(16)),
          side: .new(color: outlined, strokeAlign: 1),
        ),
      ),
      sliver: SliverClipRRect(
        borderRadius: const .all(.circular(16)),
        clipOverlap: .preserveShape,
        sliver: sliver,
      ),
    );
  }
}

class const SettingDivider({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(height: 0, color: Theme.of(context).colorScheme.primary);
  }
}
