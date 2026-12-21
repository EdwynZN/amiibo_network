import 'dart:async';

import 'package:amiibo_network/shared/domain/model/search_result.dart';
import 'package:amiibo_network/entity/amiibo_info/model/stat.dart';
import 'package:amiibo_network/app/state/search/query_provider.dart';
import 'package:amiibo_network/app/configuration/local/service_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'stats_amiibo_provider.g.dart';

@riverpod
Stream<List<Stat>> stats(Ref ref) async* {
  final service = ref.watch(amiiboServiceProvider);
  final streamController = StreamController<Filter>();

  void listen() {
    streamController.sink.add(ref.read(filterProvider));
  }

  service.addListener(listen);

  final subscription = ref.listen(filterProvider, (previous, next) {
    if (next != previous) streamController.sink.add(next);
  }, fireImmediately: true);

  ref.onDispose(() {
    subscription.close();
    service.removeListener(listen);
    streamController.close();
  });

  yield* streamController.stream.asyncMap(
    (filter) async => <Stat>[
      ...await service.fetchStats(
        categoryAttributes: filter.categoryAttributes,
        searchAttributes: filter.searchAttributes,
        hiddenCategories: filter.hiddenType,
      ),
      ...await service.fetchStats(
        group: true,
        categoryAttributes: filter.categoryAttributes,
        searchAttributes: filter.searchAttributes,
        hiddenCategories: filter.hiddenType,
      ),
    ],
  );
}
