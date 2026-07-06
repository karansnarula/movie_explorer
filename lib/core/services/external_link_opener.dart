import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

part 'external_link_opener.g.dart';

/// Thin seam over url_launcher so widget tests can override the provider
/// instead of hitting the platform channel.
class ExternalLinkOpener {
  const ExternalLinkOpener();

  Future<bool> open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}

@riverpod
ExternalLinkOpener externalLinkOpener(Ref ref) => const ExternalLinkOpener();
