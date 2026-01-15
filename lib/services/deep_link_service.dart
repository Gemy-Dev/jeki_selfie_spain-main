import 'dart:async';
import 'package:app_links/app_links.dart';

/// Service for handling deep links.
/// Listens for jeki.ink/UUID links and extracts the UUID.
class DeepLinkService {
  static final DeepLinkService _instance = DeepLinkService._internal();
  factory DeepLinkService() => _instance;
  DeepLinkService._internal();

  final _linkController = StreamController<String?>.broadcast();
  Stream<String?> get linkStream => _linkController.stream;

  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;

  Future<void> init() async {
    _appLinks = AppLinks();

    // Handle initial link if app was launched from a link
    try {
      final initialLink = await _appLinks.getInitialLink();
      if (initialLink != null) {
        _handleLink(initialLink.toString());
      }
    } catch (e) {
      // Handle exception if needed
    }

    // Handle links when app is running
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (Uri uri) {
          _handleLink(uri.toString());
      },
      onError: (err) {
        // Handle error
      },
    );
  }

  void _handleLink(String link) {
    // Extract UUID from link (e.g., https://jeki.ink/UUID)
    final uri = Uri.parse(link);
    String? uuid;

    if (uri.pathSegments.isNotEmpty) {
      uuid = uri.pathSegments.last;
    }

    if (uuid != null && uuid.isNotEmpty) {
      _linkController.add(uuid);
    }
  }

  void dispose() {
    _linkSubscription?.cancel();
    _linkController.close();
  }
}
