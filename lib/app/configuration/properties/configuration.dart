import 'package:amiibo_network/shared/data/properties/app_config_properties.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'configuration.g.dart';

@Riverpod(keepAlive: true)
AppConfigProperties appConfigProperties(Ref ref) => const AppConfigProperties();
