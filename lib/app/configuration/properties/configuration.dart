import 'package:amiibo_network/shared/data/properties/app_config_properties.dart';
import 'package:amiibo_network/shared/data/properties/support_config_properties.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'configuration.g.dart';

@Riverpod(keepAlive: true)
AppConfigProperties appConfigProperties(Ref ref) => const AppConfigProperties();

@Riverpod(keepAlive: true)
SupportConfigProperties supportConfigProperties(Ref ref) =>
    const SupportConfigProperties();
