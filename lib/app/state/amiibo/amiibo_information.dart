import 'dart:async';

import 'package:amiibo_network/entity/amiibo_info/infrastructure/configuration.dart';
import 'package:amiibo_network/entity/amiibo_info/model/amiibo_detail_info.dart';
import 'package:amiibo_network/entity/amiibo_info/model/amiibo_info.dart';
import 'package:amiibo_network/shared/domain/model/search_result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'amiibo_information.g.dart';

@riverpod
Stream<List<AmiiboInfo>> amiibos(Ref ref, {required Filter filter}) {
  final service = ref.watch(amiiboCollectionQueryServiceProvider);
  return service.fetchStreamCollection(filter: filter);
}

@riverpod
int keyAmiibo(Ref ref) => throw UnimplementedError();

@riverpod
Stream<AmiiboDetailInfo?> detailAmiibo(Ref ref, int key) async* {
  final service = ref.watch(amiiboCollectionQueryServiceProvider);
  yield* service.fetchStreamDetail(amiiboId: key);
}
