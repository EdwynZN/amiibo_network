import 'package:amiibo_network/entity/amiibo_info/model/amiibo_user_collection_attributes.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'amiibo.freezed.dart';
part 'amiibo.g.dart';

List<Amiibo> entityFromMap(Map<String, dynamic> amiibo) =>
    List<Amiibo>.from(amiibo["amiibo"].map((x) => Amiibo.fromJson(x)));

@freezed
@JsonSerializable(createToJson: false)
class const Amiibo({
  required final int key,
  required final AmiiboDetails details,
  final UserAttributes userAttributes = const EmptyUserAttributes(),
}) with _$Amiibo {
  factory fromJson(Map<String, dynamic> json) => _$AmiiboFromJson(json);
}

@freezed
@JsonSerializable(createToJson: false)
class const AmiiboDetails({
  @JsonKey(includeIfNull: true) final String? id,
  @JsonKey(required: true) required final String amiiboSeries,
  @JsonKey(required: true) required final String character,
  @JsonKey(required: true) required final String gameSeries,
  @JsonKey(required: true) required final String name,
  @JsonKey(includeIfNull: true) final String? image,
  @JsonKey(includeIfNull: true) final String? au,
  @JsonKey(includeIfNull: true) final String? eu,
  @JsonKey(includeIfNull: true) final String? jp,
  @JsonKey(includeIfNull: true) final String? na,
  @JsonKey(required: true) required final String type,
  final int? cardNumber,
}) with _$AmiiboDetails {
  factory fromJson(Map<String, dynamic> json) => _$AmiiboDetailsFromJson(json);
}
