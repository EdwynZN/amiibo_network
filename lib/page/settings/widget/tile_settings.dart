import 'package:material_ui/material_ui.dart';

class ListSettings({
  required final String title,
  final String? subtitle,
  final Widget? icon,
  final VoidCallback? onTap,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelLarge;
    return ListTile(
      minVerticalPadding: 12.0,
      visualDensity: subtitle == null ? null : const .new(vertical: -2.5),
      title: Text(
        title,
        style: style?.copyWith(letterSpacing: 0.1, fontWeight: .w500),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle!,
              softWrap: false,
              overflow: .ellipsis,
              style: style?.copyWith(letterSpacing: -0.1, fontWeight: .normal),
            ),
      onTap: onTap,
      leading: icon,
    );
  }
}

class const TitleSetting({required final String title, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      textAlign: .start,
      maxLines: 1,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(fontWeight: .w500),
    );
  }
}

class const SwitchListSettings({
  required final String title,
  required final bool value,
  final String? subtitle,
  final Widget? icon,
  final ValueChanged<bool>? onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelLarge;
    return ListTileTheme.merge(
      minVerticalPadding: 12.0,
      child: SwitchListTile.adaptive(
        contentPadding: const .only(left: 16.0, right: 8.0),
        value: value,
        onChanged: onChanged,
        visualDensity: subtitle == null ? null : const .new(vertical: -2.5),
        title: Text(
          title,
          style: style?.copyWith(letterSpacing: 0.1, fontWeight: .w500),
        ),
        subtitle: subtitle == null
            ? null
            : Text(
                subtitle!,
                softWrap: false,
                overflow: .ellipsis,
                style: style?.copyWith(
                  letterSpacing: -0.1,
                  fontWeight: .normal,
                ),
              ),
        secondary: icon,
        controlAffinity: .trailing,
      ),
    );
  }
}
