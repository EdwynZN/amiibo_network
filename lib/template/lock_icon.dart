import 'package:amiibo_network/shared/generated/l10n.dart';
import 'package:amiibo_network/app/state/user_preferences/lock_provider.dart';
import 'package:amiibo_network/shared/resources/resources.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class const LockButton({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lockValue = ref.watch(lockProvider);
    return IconButton(
      isSelected: lockValue,
      selectedIcon: const ImageIcon(AssetImage(NetworkIcons.lock)),
      icon: const ImageIcon(AssetImage(NetworkIcons.unlock)),
      onPressed: ref.read(lockProvider.notifier).toggle,
      tooltip: S.of(context).lockTooltip(lockValue),
    );
  }
}
