import 'package:amiibo_network/app/configuration/local/screenshot_service.dart';
import 'package:amiibo_network/app/configuration/local/service_provider.dart';
import 'package:amiibo_network/app/state/search/query_provider.dart';
import 'package:amiibo_network/app/state/user_preferences/preferences_provider.dart';
import 'package:amiibo_network/feature/collection/application/input/update_collection_input.dart';
import 'package:amiibo_network/feature/collection/infrastructure/configuration/configuration.dart';
import 'package:amiibo_network/page/settings/widget/setting_card.dart';
import 'package:amiibo_network/page/settings/widget/tile_settings.dart';
import 'package:amiibo_network/shared/domain/model/amiibo_category_enum.dart';
import 'package:amiibo_network/shared/domain/model/search_result.dart';
import 'package:amiibo_network/shared/generated/l10n.dart';
import 'package:amiibo_network/shared/resources/resources.dart';
import 'package:amiibo_network/shared/service/notification_service.dart';
import 'package:amiibo_network/shared/service/storage.dart';
import 'package:amiibo_network/shared/utils/gap_helper.dart';
import 'package:amiibo_network/template/selected_chip.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class const CollectionSettingsWidget({super.key})
    extends ConsumerStatefulWidget {
  @override
  ConsumerState<CollectionSettingsWidget> createState() =>
      _CollectionWidgetState();
}

class _CollectionWidgetState extends ConsumerState<CollectionSettingsWidget> {
  late S translate;
  ScaffoldMessengerState? scaffoldState;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    translate = S.of(context);
    scaffoldState = ScaffoldMessenger.maybeOf(context);
  }

  void openSnackBar(String message, {SnackBarAction? action}) {
    if (!(scaffoldState?.mounted ?? false)) return;
    scaffoldState?.hideCurrentSnackBar();
    scaffoldState?.showSnackBar(
      SnackBar(content: Text(message), action: action),
    );
  }

  Future<void> _openFileExplorer() async {
    try {
      final service = ref.read(amiiboServiceProvider);
      final file = await FilePicker.pickFile(type: .any);
      final String? _path = file?.path;
      if (_path == null) return;
      if (_path.split('.').last != 'json') {
        openSnackBar(translate.errorImporting);
      } else {
        //final Uint8List data = file!.files.single.bytes!;
        final AmiiboFile amiiboFile = await compute(readFile, _path);
        if (amiiboFile case AmiiboFileError()) {
          FirebaseCrashlytics.instance.recordError(
            amiiboFile.error,
            amiiboFile.stackTrace,
          );
          openSnackBar(translate.errorImporting);
          return;
        } else if (amiiboFile case AmiiboFileData()) {
          await service.update(amiiboFile.amiibosUserAttributes);
        }
        openSnackBar(translate.successImport);
      }
      await FilePicker.clearTemporaryFiles();
    } on PlatformException catch (e, s) {
      FirebaseCrashlytics.instance.recordError(e, s);
      debugPrint(e.message);
      openSnackBar(translate.storagePermission('denied'));
    } catch (e, s) {
      FirebaseCrashlytics.instance.recordError(e, s);
      openSnackBar(translate.errorImporting);
    }
  }

  Future<void> _writePermission() async {
    try {
      if (!(await permissionGranted(scaffoldState))) return;
      final _service = ref.read(amiiboServiceProvider);
      final amiibos = await _service.fetchAllAmiibo();
      openSnackBar(translate.savingCollectionMessage);
      await NotificationService.saveJsonFile(
        title: translate.notificationTitle,
        actionNotificationTitle: translate.actionText,
        amiibos: amiibos,
        name: 'MyAmiiboNetwork',
      );
      openSnackBar(translate.export_complete);
    } catch (e) {
      openSnackBar(translate.storagePermission('denied'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final translate = S.of(context);
    return SliverPadding(
      padding: horizontalPadding16,
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(child: TitleSetting(title: translate.collection)),
          sliverGap4,
          SettingCard(
            sliver: SliverList.list(
              children: [
                Material(type: .transparency, child: const _SaveCollection()),
                const SettingDivider(),
                Material(
                  type: .transparency,
                  child: ListSettings(
                    title: translate.export,
                    subtitle: translate.export_subtitle,
                    icon: const ImageIcon(AssetImage(NetworkIcons.fileExport)),
                    onTap: _writePermission,
                  ),
                ),
                const SettingDivider(),
                Material(
                  type: .transparency,
                  child: ListSettings(
                    title: translate.import,
                    subtitle: translate.import_subtitle,
                    icon: const ImageIcon(AssetImage(NetworkIcons.fileImport)),
                    onTap: _openFileExplorer,
                  ),
                ),
                const SettingDivider(),
                Material(type: .transparency, child: const _ResetCollection()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SaveCollection extends ConsumerStatefulWidget {
  const _SaveCollection({Key? key}) : super(key: key);

  @override
  __SaveCollectionState createState() => __SaveCollectionState();
}

class __SaveCollectionState extends ConsumerState<_SaveCollection> {
  late S translate;
  ScaffoldMessengerState? scaffoldState;

  @override
  didChangeDependencies() {
    super.didChangeDependencies();
    translate = S.of(context);
    scaffoldState = ScaffoldMessenger.maybeOf(context);
  }

  Future<void> _saveCollection(
    AmiiboCategory category,
    List<String> figures,
    List<String> cards,
  ) async {
    final _screenshot = ref.read(screenshotProvider.notifier);
    final String message = _screenshot.isLoading
        ? translate.recordMessage
        : translate.savingCollectionMessage;
    scaffoldState?.hideCurrentSnackBar();
    scaffoldState?.showSnackBar(SnackBar(content: Text(message)));
    if (!_screenshot.isLoading) {
      await _screenshot.saveAmiibos(
        context,
        search: Search(
          categoryAttributes: CategoryAttributes(
            category: category,
            cards: cards,
            figures: figures,
          ),
        ),
        useHidden: false,
      );
      if (mounted) {
        scaffoldState?.showSnackBar(
          SnackBar(content: Text(translate.export_complete)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListSettings(
      title: MaterialLocalizations.of(context).saveButtonLabel,
      subtitle: translate.saveCollectionSubtitle,
      icon: const ImageIcon(AssetImage(NetworkIcons.jpg)),
      onTap: () async {
        if (!(await permissionGranted(scaffoldState))) return;
        final hidden = ref.watch(hiddenCategoryProvider);
        final isFiguresShown = hidden == null || hidden != .Figures;
        final isCardsShown = hidden == null || hidden != .Cards;
        final filter = ref.read(queryProvider.notifier);
        final List<String> figures = isFiguresShown
            ? filter.customFigures.toList()
            : [];
        final List<String> cards = isCardsShown
            ? filter.customCards.toList()
            : [];
        bool save =
            await showDialog<bool>(
              context: context,
              builder: (_) => CustomQueryWidget(
                translate.saveCollection,
                figures: figures,
                cards: cards,
              ),
            ) ??
            false;
        if (save && (figures.isNotEmpty || cards.isNotEmpty)) {
          bool equalFigures = false;
          bool equalCards = false;
          AmiiboCategory category = .All;
          final listOfFigures = await ref.read(figuresProvider.future);
          final listOfCards = await ref.read(cardsProvider.future);
          if (figures.isNotEmpty) {
            equalFigures = QueryNotifier.checkEquality(figures, listOfFigures);
          }
          if (cards.isNotEmpty) {
            equalCards = QueryNotifier.checkEquality(cards, listOfCards);
          }
          if (equalFigures && cards.isEmpty) {
            category = .Figures;
          } else if (equalCards && figures.isEmpty) {
            category = .Cards;
          } else if (!equalCards || !equalFigures) {
            category = .AmiiboSeries;
          }
          await _saveCollection(category, figures, cards);
        }
      },
    );
  }
}

class _ResetCollection extends ConsumerWidget {
  const _ResetCollection({Key? key}) : super(key: key);

  Future<bool?> _dialog(BuildContext context) async {
    final S translate = S.of(context);
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(translate.resetTitleDialog),
          titlePadding: const EdgeInsets.all(12),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          content: Text(translate.resetContent),
          actions: <Widget>[
            TextButton(
              child: Text(translate.cancel),
              onPressed: Navigator.of(context).pop,
            ),
            TextButton(
              child: Text(translate.sure),
              onPressed: () async => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );
  }

  void _message(ScaffoldMessengerState? scaffoldState, String message) {
    if (!(scaffoldState?.mounted ?? false)) return;
    scaffoldState?.hideCurrentSnackBar();
    scaffoldState?.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final S translate = S.of(context);
    final colorScheme = ColorScheme.of(context);
    return ListSettings(
      primaryColor: colorScheme.error,
      title: translate.reset,
      subtitle: translate.resetSubtitle,
      icon: const Icon(Icons.restart_alt),
      onTap: () async {
        final bool? reset = await _dialog(context);
        if (reset ?? false) {
          final ScaffoldMessengerState? scaffoldState =
              ScaffoldMessenger.maybeOf(context)!;
          try {
            await ref
                .read(updateCollectionUseCaseProvider)
                .call(clearCollectionInput);
            _message(scaffoldState, translate.collectionReset);
          } catch (e) {
            _message(scaffoldState, translate.splashError);
          }
        }
      },
    );
  }
}
