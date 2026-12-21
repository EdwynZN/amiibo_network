import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_config_properties.freezed.dart';

@freezed
class const AppConfigProperties({
  final String amazonTag = const String.fromEnvironment('amazon_tag'),
}) with _$AppConfigProperties;
