import 'package:amiibo_network/shared/domain/model/amiibo_category_enum.dart';

abstract interface class AmiiboSerieQueryService {
  Future<List<String>> category({required AmiiboCategory category});
}
