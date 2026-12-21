import 'package:amiibo_network/app/configuration/local/configuration.dart';
import 'package:amiibo_network/entity/amiibo_info/infrastructure/amiibo_collection_drift_service.dart';
import 'package:amiibo_network/entity/amiibo_info/service/amiibo_collection_query_service.dart';
import 'package:amiibo_network/shared/data/drift_sqlite/source/amiibo_collection_dao.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'configuration.g.dart';

@riverpod
AmiiboCollectionQueryService amiiboCollectionQueryService(Ref ref) {
  final dao = AmiiboCollectionDao(ref.watch(databaseProvider));
  return DriftAmiiboCollectionQueryService(dao);
}
