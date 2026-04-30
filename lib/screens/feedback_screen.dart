import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen>
    with SingleTickerProviderStateMixin {
  int _rating = 0;
  String _selectedType = '개선 제안';
  final _bodyCtrl = TextEditingController();
  bool _allowContact = false;
  bool _submitted = false;

  late AnimationController _starCtrl;

  static const _types = ['개선 제안', 'UI/UX', '버그 신고', '새 기능 요청', '기타'];

  static const _ratingLabels = [
    '',
    '많이 실망했어요',
    '조금 아쉬워요',
    '보통이에요',
    '좋아요!',
    '완전 만족해요!',
  ];

  static const _ratingEmojis = ['', '😞', '😕', '😐', '😊', '🤩'];

  @override
  void initState() {
    super.initState();
    _starCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
  }

  @override
  void dispose() {
    _starCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  void _onStar(int v) {
    setState(() => _rating = v);
    _starCtrl.forward(from: 0);
  }

  void _submit() {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('별점을 선택해주세요.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFEF4444),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    if (_bodyCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('피드백 내용을 입력해주세요.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFEF4444),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    setState(() => _submitted = true);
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
        title: Text('피드백 보내기',
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: context.primaryText)),
        centerTitle: true,
      ),
      body: _submitted ? _buildSuccess() : _buildForm(),
    );
  }

  // ── 완료 화면 ──────────────────────────────────────────────────────────
  Widget _buildSuccess() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.5, end: 1.0),
              duration: const Duration(milliseconds: 400),
              curve: Curves.elasticOut,
              builder: (_, v, child) =>
                  Transform.scale(scale: v, child: child),
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.favorite_rounded,
                    color: Color(0xFFF59E0B), size: 44),
              ),
            ),
            const SizedBox(height: 20),
            Text('감사합니다!',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: context.primaryText)),
            const SizedBox(height: 8),
            Text(
              '소중한 피드백이 MoneyLog를\n더 좋은 앱으로 만드는 데 큰 힘이 됩니다.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 14,
                  color: context.secondaryText,
                  height: 1.6),
            ),
            const SizedBox(height: 12),
            // 별점 표시
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (i) => Icon(
                  i < _rating ? Icons.star_rounded : Icons.star_border_rounded,
                  color: const Color(0xFFF59E0B),
                  size: 28,
                ),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text('확인',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 피드백 폼 ─────────────────────────────────────────────────────────
  Widget _buildForm() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 별점 카드
                _StarCard(
                  rating: _rating,
                  onStar: _onStar,
                  ratingLabel: _rating > 0
                      ? _ratingLabels[_rating]
                      : '앱을 얼마나 만족하시나요?',
                  ratingEmoji: _rating > 0 ? _ratingEmojis[_rating] : '',
                ),

                const SizedBox(height: 20),

                // 피드백 유형
                _SectionLabel(label: '피드백 유형'),
                const SizedBox(height: 8),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _types.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final sel = _types[i] == _selectedType;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedType = _types[i]),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color:
                                sel ? AppTheme.primary : context.cardColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: sel
                                  ? AppTheme.primary
                                  : context.dividerColor,
                            ),
                          ),
                          child: Text(
                            _types[i],
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: sel
                                  ? Colors.white
                                  : context.secondaryText,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // 내용
                _SectionLabel(label: '피드백 내용'),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: context.cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: context.dividerColor),
                  ),
                  child: TextField(
                    controller: _bodyCtrl,
                    maxLines: 7,
                    style:
                        TextStyle(fontSize: 14, color: context.primaryText),
                    decoration: InputDecoration(
                      hintText:
                          '어떤 점이 좋았나요? 어떤 점을 개선하면 좋을까요?\n솔직한 의견을 남겨주세요!',
                      hintStyle: TextStyle(
                          fontSize: 14, color: context.secondaryText),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // 연락 허용 토글
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: context.cardColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('추가 답변 받기',
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: context.primaryText)),
                            const SizedBox(height: 2),
                            Text(
                              '피드백에 대한 추가 답변을 이메일로 받습니다.',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: context.secondaryText),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _allowContact,
                        onChanged: (v) =>
                            setState(() => _allowContact = v),
                        activeColor: AppTheme.primary,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // 안내
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppTheme.primary.withValues(alpha: 0.1)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.lightbulb_outline_rounded,
                          size: 16, color: AppTheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '여러분의 피드백은 앱 개선에 직접 반영됩니다. 솔직한 의견 감사합니다!',
                          style: TextStyle(
                              fontSize: 12,
                              color: context.secondaryText,
                              height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // 제출 버튼
        Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, 20 + MediaQuery.of(context).padding.bottom),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: const Text('피드백 보내기',
                  style:
                      TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ],
    );
  }
}

// ── 별점 카드 ──────────────────────────────────────────────────────────

class _StarCard extends StatelessWidget {
  final int rating;
  final ValueChanged<int> onStar;
  final String ratingLabel;
  final String ratingEmoji;

  const _StarCard({
    required this.rating,
    required this.onStar,
    required this.ratingLabel,
    required this.ratingEmoji,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: rating > 0
            ? Border.all(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.3))
            : null,
      ),
      child: Column(
        children: [
          if (ratingEmoji.isNotEmpty)
            TweenAnimationBuilder<double>(
              key: ValueKey(rating),
              tween: Tween(begin: 0.5, end: 1.0),
              duration: const Duration(milliseconds: 350),
              curve: Curves.elasticOut,
              builder: (_, v, child) =>
                  Transform.scale(scale: v, child: child),
              child: Text(ratingEmoji,
                  style: const TextStyle(fontSize: 36)),
            ),
          if (ratingEmoji.isNotEmpty) const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              ratingLabel,
              key: ValueKey(ratingLabel),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: rating > 0
                    ? context.primaryText
                    : context.secondaryText,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final filled = i < rating;
              return GestureDetector(
                onTap: () => onStar(i + 1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Icon(
                    filled
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: filled
                        ? const Color(0xFFF59E0B)
                        : context.dividerColor,
                    size: filled ? 42 : 38,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ── 공통 위젯 ──────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(label,
        style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: context.secondaryText));
  }
}
