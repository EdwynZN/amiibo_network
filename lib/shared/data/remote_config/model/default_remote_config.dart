import 'package:freezed_annotation/freezed_annotation.dart';

part 'default_remote_config.freezed.dart';
part 'default_remote_config.g.dart';

@freezed
abstract class DefaultRemoteConfig with _$DefaultRemoteConfig {
  const factory DefaultRemoteConfig() = _DefaultRemoteConfig;
	
  factory DefaultRemoteConfig.fromJson(Map<String, dynamic> json) =>
			_$DefaultRemoteConfigFromJson(json);
}
