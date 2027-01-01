import 'package:amiibo_network/shared/utils/urls_constants.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'support_config_properties.freezed.dart';

@freezed
class const SupportConfigProperties({
  final String privacyPolicy = URLConstants.privacyPolicy,
  final String github = URLConstants.github,
  final String reportIssueWebsite = URLConstants.reportIssue,
  final String kofi = URLConstants.kofi,
}) with _$SupportConfigProperties;
