import 'package:amiibo_network/app/configuration/local/configuration.dart';
import 'package:amiibo_network/entity/amiibo_series/infrastructure/drift_amiibo_serie_query_service.dart';
import 'package:amiibo_network/entity/amiibo_series/service/amiibo_serie_query_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'configuration.g.dart';

@riverpod
AmiiboSerieQueryService amiiboSerieQueryService(Ref ref) {
  return DriftAmiiboSerieQueryService(ref.watch(databaseProvider).amiiboDao);
}
