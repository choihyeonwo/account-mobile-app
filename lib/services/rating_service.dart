// 앱스토어/플레이스토어 연동을 위한 추상 서비스 레이어.
// 향후 in_app_review 패키지 또는 스토어 딥링크 방식으로 구현체를 교체하면 됩니다.

abstract class RatingService {
  Future<RatingResult> submitRating({
    required int stars,
    required List<String> tags,
    required String review,
  });

  /// 네이티브 스토어 리뷰 다이얼로그 지원 여부 (in_app_review 연동 시 활성화)
  Future<bool> isStoreReviewAvailable() async => false;

  /// 네이티브 스토어 리뷰 요청 (in_app_review 연동 시 구현)
  Future<void> requestStoreReview() async {}
}

class RatingResult {
  final bool success;
  final String? errorMessage;

  const RatingResult({required this.success, this.errorMessage});
}

/// 현재 구현: 로컬 저장 (스토어 미연동 상태)
/// 향후 교체: InAppReviewRatingService 또는 AppStoreRatingService
class LocalRatingService implements RatingService {
  @override
  Future<RatingResult> submitRating({
    required int stars,
    required List<String> tags,
    required String review,
  }) async {
    // TODO: 로컬 DB 또는 서버 저장 로직으로 교체
    await Future.delayed(const Duration(milliseconds: 800));
    return const RatingResult(success: true);
  }

  @override
  Future<bool> isStoreReviewAvailable() async => false;

  @override
  Future<void> requestStoreReview() async {}
}
