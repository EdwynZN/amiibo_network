import 'package:material_ui/material_ui.dart';

class ListSettings({
  required final String title,
  final String? subtitle,
  final Widget? icon,
  final VoidCallback? onTap,
  final Color? primaryColor,
  final Widget? trailing,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelLarge;
    return ListTile(
      iconColor: primaryColor,
      titleTextStyle: style?.copyWith(
        fontSize: 16,
        height: 1.4,
        letterSpacing: -0.1,
        fontWeight: .w500,
        color: primaryColor,
      ),
      subtitleTextStyle: style?.copyWith(
        fontSize: 12,
        height: 1.3,
        letterSpacing: -0.1,
        fontWeight: .normal,
      ),
      minTileHeight: 48,
      visualDensity: .compact,
      minVerticalPadding: 8,
      contentPadding: EdgeInsetsDirectional.only(start: 16, end: 8),
      title: Text(
        title,
        style: const .new(fontSize: 16, height: 1.4, fontWeight: .w500),
      ),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, softWrap: false, overflow: .ellipsis),
      onTap: onTap,
      trailing: trailing,
      leading: icon,
    );
  }
}

class const TitleSetting({required final String title, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      title,
      textAlign: .start,
      maxLines: 1,
      style: theme.textTheme.bodyMedium?.copyWith(
        fontWeight: .w500,
        color: theme.primaryColor,
      ),
    );
  }
}

class const SwitchListSettings({
  required final String title,
  required final bool value,
  final String? subtitle,
  final Widget? icon,
  final ValueChanged<bool>? onChanged,
  final Color? primaryColor,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelLarge;
    final titleStyle = style?.copyWith(
      fontSize: 16,
      height: 1.4,
      letterSpacing: -0.1,
      fontWeight: .w500,
      color: primaryColor,
    );
    final subtitleStyle = style?.copyWith(
      fontSize: 12,
      height: 1.3,
      letterSpacing: -0.1,
      fontWeight: .normal,
    );
    return SwitchListTile.adaptive(
      minTileHeight: 56,
      visualDensity: const .new(vertical: -2.5),
      contentPadding: const .only(left: 16, right: 8),
      value: value,
      onChanged: onChanged,
      title: Text(title, style: titleStyle),
      isThreeLine: subtitle != null,
      subtitle: subtitle == null ? null : Text(subtitle!, style: subtitleStyle),
      secondary: icon,
      controlAffinity: .trailing,
    );
  }
}
