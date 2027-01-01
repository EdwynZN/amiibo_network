import 'package:amiibo_network/shared/data/drift_sqlite/source/drift_database.dart';
import 'package:amiibo_network/shared/service/notification_service.dart';
import 'package:amiibo_network/shared/service/update_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'configuration.g.dart';

@riverpod
SharedPreferences preferences(Ref ref) =>
    throw UnsupportedError('No sharedPreferences');

@Riverpod(keepAlive: true)
AppDatabase database(Ref ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
}

@riverpod
UpdateService updateService(Ref ref) =>
    .new(database: ref.watch(databaseProvider));

@Riverpod(keepAlive: true)
NotificationService notificationService(Ref ref) => NotificationService();
