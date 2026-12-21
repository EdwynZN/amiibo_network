import 'dart:async';

import 'package:amiibo_network/entity/amiibo_info/infrastructure/configuration.dart';
import 'package:amiibo_network/entity/amiibo_info/model/amiibo_detail_info.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'amiibo_information.g.dart';

@riverpod
int keyAmiibo(Ref ref) => throw UnimplementedError();

@riverpod
Stream<AmiiboDetailInfo?> detailAmiibo(Ref ref, int key) {
  final service = ref.watch(amiiboCollectionQueryServiceProvider);
  return service.fetchStreamDetail(amiiboId: key);
}
