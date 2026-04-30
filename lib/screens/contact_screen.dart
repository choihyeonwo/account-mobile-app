import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen>
    with TickerProviderStateMixin {
  late AnimationController _headerCtrl;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;

  String _selectedCategory = '일반 문의';
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  bool _submitted = false;

  static const _categories = ['일반 문의', '버그 신고', '기능 제안', '결제 문의', '기타'];

  static const _contacts = [
    _ContactItem(
      icon: Icons.mail_outline_rounded,
      color: Color(0xFF5B6BF8),
      label: '이메일',
      value: 'support@moneylog.app',
    ),
    _ContactItem(
      icon: Icons.chat_bubble_outline_rounded,
      color: Color(0xFF22C55E),
      label: '카카오채널',
      value: '@MoneyLog',
    ),
    _ContactItem(
      icon: Icons.access_time_rounded,
      color: Color(0xFFF59E0B),
      label: '운영시간',
      value: '평일 09:00 – 18:00',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _headerCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _headerFade =
        CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut);
    _headerSlide = Tween<Offset>(
            begin: const Offset(0, 0.15), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOutCubic));
    _headerCtrl.forward();
  }

  @override
  void dispose() {
    _headerCtrl.dispose();
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_titleCtrl.text.trim().isEmpty || _bodyCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('제목과 내용을 모두 입력해주세요.'),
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
        title: Text('문의하기',
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: context.primaryText)),
        centerTitle: true,
      ),
      body: _submitted ? _buildSuccess() : _buildForm(),
    );
  }

  // ── 성공 화면 ──────────────────────────────────────────────────────────
  Widget _buildSuccess() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_outline_rounded,
                  color: Color(0xFF22C55E), size: 44),
            ),
            const SizedBox(height: 20),
            Text('문의가 접수되었어요!',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: context.primaryText)),
            const SizedBox(height: 8),
            Text(
              '빠른 시일 내에 답변 드리겠습니다.\n보통 영업일 기준 1~2일 소요됩니다.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 14,
                  color: context.secondaryText,
                  height: 1.6),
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

  // ── 문의 폼 ───────────────────────────────────────────────────────────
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
                // 헤더 카드
                FadeTransition(
                  opacity: _headerFade,
                  child: SlideTransition(
                    position: _headerSlide,
                    child: _HeaderCard(),
                  ),
                ),

                const SizedBox(height: 20),

                // 연락처 정보
                _SectionLabel(label: '고객센터 안내'),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: context.cardColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      for (int i = 0; i < _contacts.length; i++) ...[
                        _ContactRow(item: _contacts[i]),
                        if (i < _contacts.length - 1)
                          Divider(
                              height: 1,
                              indent: 56,
                              color: context.dividerColor),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // 문의 폼
                _SectionLabel(label: '문의 내용 작성'),
                const SizedBox(height: 8),

                // 카테고리
                _FieldLabel(label: '문의 유형'),
                const SizedBox(height: 8),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final sel = _categories[i] == _selectedCategory;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedCategory = _categories[i]),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: sel
                                ? AppTheme.primary
                                : context.cardColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: sel
                                  ? AppTheme.primary
                                  : context.dividerColor,
                            ),
                          ),
                          child: Text(
                            _categories[i],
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

                const SizedBox(height: 16),

                // 이메일
                _FieldLabel(label: '답변받을 이메일 (선택)'),
                const SizedBox(height: 8),
                _InputField(
                  controller: _emailCtrl,
                  hint: 'example@email.com',
                  keyboardType: TextInputType.emailAddress,
                  maxLines: 1,
                ),

                const SizedBox(height: 16),

                // 제목
                _FieldLabel(label: '제목'),
                const SizedBox(height: 8),
                _InputField(
                  controller: _titleCtrl,
                  hint: '문의 제목을 입력해주세요.',
                  maxLines: 1,
                ),

                const SizedBox(height: 16),

                // 내용
                _FieldLabel(label: '문의 내용'),
                const SizedBox(height: 8),
                _InputField(
                  controller: _bodyCtrl,
                  hint: '문의하실 내용을 자세히 입력해주세요.\n\n최대한 빠르게 답변 드리겠습니다.',
                  maxLines: 7,
                ),

                const SizedBox(height: 8),
                Text(
                  '* 개인정보(주민번호, 비밀번호 등)는 입력하지 마세요.',
                  style: TextStyle(
                      fontSize: 11, color: context.secondaryText),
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
              child: const Text('문의 제출하기',
                  style:
                      TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ],
    );
  }
}

// ── 헤더 카드 ──────────────────────────────────────────────────────────

class _HeaderCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primary,
            const Color(0xFF7C3AED),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.support_agent_rounded,
                color: Colors.white, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('무엇을 도와드릴까요?',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
                SizedBox(height: 4),
                Text(
                  '궁금한 점이나 불편한 점을\n아래 양식으로 알려주세요.',
                  style: TextStyle(
                      fontSize: 13,
                      color: Colors.white70,
                      height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── 연락처 행 ──────────────────────────────────────────────────────────

class _ContactItem {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  const _ContactItem(
      {required this.icon,
      required this.color,
      required this.label,
      required this.value});
}

class _ContactRow extends StatelessWidget {
  final _ContactItem item;
  const _ContactRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(item.icon, color: item.color, size: 19),
          ),
          const SizedBox(width: 14),
          Text(item.label,
              style: TextStyle(
                  fontSize: 14, color: context.secondaryText)),
          const Spacer(),
          Text(item.value,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: context.primaryText)),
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

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(label,
        style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: context.primaryText));
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final TextInputType? keyboardType;

  const _InputField({
    required this.controller,
    required this.hint,
    required this.maxLines,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.dividerColor),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: TextStyle(fontSize: 14, color: context.primaryText),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(fontSize: 14, color: context.secondaryText),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}
