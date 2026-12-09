import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';

/// Mağaza puanlaması: sistemin kendi "Puan ver" penceresi ve mağaza sayfası.
abstract class ReviewPrompter {
  /// Sistemin puanlama penceresini ister (sistem sıklığı kendisi sınırlar).
  Future<void> requestReview();

  /// Uygulamanın mağaza sayfasını açar.
  Future<void> openStoreListing();
}

/// Puanlama olmayan ortamlar (testler) için boş uygulama.
class NoReviews implements ReviewPrompter {
  const NoReviews();

  @override
  Future<void> requestReview() async {}

  @override
  Future<void> openStoreListing() async {}
}

/// App Store / Google Play.
class PlatformReviews implements ReviewPrompter {
  /// App Store Connect > App Information > Apple ID.
  static const String appStoreId = '6839507831';

  final InAppReview _review = InAppReview.instance;

  @override
  Future<void> requestReview() async {
    try {
      if (await _review.isAvailable()) await _review.requestReview();
    } catch (error) {
      debugPrint('Puanlama penceresi açılamadı: $error');
    }
  }

  @override
  Future<void> openStoreListing() async {
    try {
      await _review.openStoreListing(appStoreId: appStoreId);
    } catch (error) {
      debugPrint('Mağaza sayfası açılamadı: $error');
    }
  }
}
