import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/rating_service.dart';

class AppRatingScreen extends StatefulWidget {
  /// 서비스 주입: 향후 InAppReviewRatingService 등으로 교체 가능
  final RatingService? ratingService;

  const AppRatingScreen({super.key, this.ratingService});

  @override
  State<AppRatingScreen> createState() => _AppRatingScreenState();
}

class _AppRatingScreenState extends State<AppRatingScreen> {
  late final RatingService _service;
  int _stars = 0;
  int _hoverStars = 0;
  final Set<String> _selectedTags = {};
  final TextEditingController _reviewController = TextEditingController();
  bool _submitting = false;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _service = widget.ratingService ?? LocalRatingService();
  }

  static const _tagsByRating = {
    5: ['최고예요!', 'UI가 예뻐요', '사용하기 편해요', '기능이 다양해요', '없어선 안 될 앱'],
    4: ['꽤 좋아요', '디자인이 마음에 들어요', '유용해요', '가끔 버그가 있어요'],
    3: ['보통이에요', '개선이 필요해요', '기능이 부족해요', '가끔 느려요'],
    2: ['아쉬워요', '버그가 많아요', '불편해요', '기대 이하예요'],
    1: ['별로예요', '자주 멈춰요', '기능이 거의 없어요', '삭제할 것 같아요'],
  };

  List<String> get _currentTags =>
      _stars > 0 ? (_tagsByRating[_stars] ?? []) : [];

  String get _starLabel {
    switch (_stars) {
      case 1:
        return '별로예요';
      case 2:
        return '아쉬워요';
      case 3:
        return '보통이에요';
      case 4:
        return '좋아요';
      case 5:
        return '최고예요!';
      default:
        return '별점을 선택해 주세요';
    }
  }

  Color get _starLabelColor {
    if (_stars == 0) return AppTheme.textSecondary;
    if (_stars <= 2) return const Color(0xFFEF4444);
    if (_stars == 3) return const Color(0xFFF59E0B);
    return const Color(0xFF22C55E);
  }

  Future<void> _submit() async {
    if (_stars == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('별점을 선택해 주세요.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _submitting = true);
    final result = await _service.submitRating(
      stars: _stars,
      tags: _selectedTags.toList(),
      review: _reviewController.text.trim(),
    );
    if (!mounted) return;
    setState(() {
      _submitting = false;
      if (result.success) _submitted = true;
    });
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: context.primaryText, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          '앱 평가하기',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: context.primaryText,
          ),
        ),
        centerTitle: true,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: _submitted
            ? _SuccessView(stars: _stars)
            : _RatingForm(
                stars: _stars,
                hoverStars: _hoverStars,
                starLabel: _starLabel,
                starLabelColor: _starLabelColor,
                currentTags: _currentTags,
                selectedTags: _selectedTags,
                reviewController: _reviewController,
                submitting: _submitting,
                onStarHover: (s) => setState(() => _hoverStars = s),
                onStarTap: (s) => setState(() {
                  _stars = s;
                  _hoverStars = 0;
                  _selectedTags.clear();
                }),
                onTagToggle: (tag) => setState(() {
                  _selectedTags.contains(tag)
                      ? _selectedTags.remove(tag)
                      : _selectedTags.add(tag);
                }),
                onSubmit: _submit,
              ),
      ),
    );
  }
}

// ── 평가 폼 ──────────────────────────────────────────────────────────

class _RatingForm extends StatelessWidget {
  final int stars;
  final int hoverStars;
  final String starLabel;
  final Color starLabelColor;
  final List<String> currentTags;
  final Set<String> selectedTags;
  final TextEditingController reviewController;
  final bool submitting;
  final ValueChanged<int> onStarHover;
  final ValueChanged<int> onStarTap;
  final ValueChanged<String> onTagToggle;
  final VoidCallback onSubmit;

  const _RatingForm({
    required this.stars,
    required this.hoverStars,
    required this.starLabel,
    required this.starLabelColor,
    required this.currentTags,
    required this.selectedTags,
    required this.reviewController,
    required this.submitting,
    required this.onStarHover,
    required this.onStarTap,
    required this.onTagToggle,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final displayStars = hoverStars > 0 ? hoverStars : stars;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: Column(
          children: [
            // 앱 소개 + 별점 카드
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
              decoration: BoxDecoration(
                color: context.cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withValues(alpha: 0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(Icons.savings_rounded,
                        color: context.cardColor, size: 38),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'MoneyLog',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: context.primaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '이 앱이 마음에 드셨나요?',
                    style: TextStyle(
                        fontSize: 13, color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 20),

                  // 별점
                  MouseRegion(
                    onExit: (_) => onStarHover(0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (i) {
                        final filled = i < displayStars;
                        return MouseRegion(
                          onEnter: (_) => onStarHover(i + 1),
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () => onStarTap(i + 1),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 5),
                              child: Icon(
                                filled
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                size: filled ? 44 : 40,
                                color: filled
                                    ? const Color(0xFFFBBF24)
                                    : const Color(0xFFD1D5DB),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),

                  const SizedBox(height: 10),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: starLabelColor,
                    ),
                    child: Text(starLabel),
                  ),
                ],
              ),
            ),

            // 빠른 태그 선택
            if (currentTags.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.cardColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '어떤 점이 좋으셨나요?',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: context.primaryText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '해당하는 항목을 모두 선택해 주세요.',
                      style: TextStyle(
                          fontSize: 12, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: currentTags.map((tag) {
                        final selected = selectedTags.contains(tag);
                        return GestureDetector(
                          onTap: () => onTagToggle(tag),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppTheme.primary
                                  : AppTheme.background,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: selected
                                    ? AppTheme.primary
                                    : const Color(0xFFE5E7EB),
                              ),
                            ),
                            child: Text(
                              tag,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: selected
                                    ? Colors.white
                                    : AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],

            // 의견 작성
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '의견을 남겨주세요',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: context.primaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    '더 나은 앱을 만드는 데 소중한 도움이 됩니다.',
                    style: TextStyle(
                        fontSize: 12, color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: reviewController,
                    maxLines: 5,
                    maxLength: 500,
                    decoration: InputDecoration(
                      hintText:
                          '사용하면서 느낀 점, 개선이 필요한 부분, 원하는 기능 등을 자유롭게 적어주세요.',
                      hintStyle: TextStyle(
                        fontSize: 13,
                        color: context.secondaryText,
                        height: 1.5,
                      ),
                      filled: true,
                      fillColor: context.inputFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: AppTheme.primary, width: 1.5),
                      ),
                      contentPadding: const EdgeInsets.all(14),
                      counterStyle: const TextStyle(
                          fontSize: 11, color: AppTheme.textSecondary),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 제출 버튼
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: submitting ? null : onSubmit,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  disabledBackgroundColor:
                      AppTheme.primary.withValues(alpha: 0.4),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: submitting
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: context.cardColor,
                        ),
                      )
                    : Text(
                        '평가 저장하기',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: context.cardColor,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 12),
            const Text(
              '평가 내용은 앱 개선에만 활용되며 외부로 전송되지 않습니다.',
              textAlign: TextAlign.center,
              style:
                  TextStyle(fontSize: 11, color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 제출 완료 화면 ───────────────────────────────────────────────────

class _SuccessView extends StatelessWidget {
  final int stars;
  const _SuccessView({required this.stars});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded,
                  color: Color(0xFF22C55E), size: 52),
            ),
            const SizedBox(height: 24),
            Text(
              '평가해 주셔서 감사합니다!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: context.primaryText,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '${stars}점을 주셨군요.\n소중한 의견을 바탕으로 더 나은 MoneyLog를 만들겠습니다.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: context.secondaryText,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (i) => Icon(
                  i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: i < stars
                      ? const Color(0xFFFBBF24)
                      : const Color(0xFFD1D5DB),
                  size: 32,
                ),
              ),
            ),
            const SizedBox(height: 36),
            SizedBox(
              width: 160,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  side: const BorderSide(color: AppTheme.primary, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  '돌아가기',
                  style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
