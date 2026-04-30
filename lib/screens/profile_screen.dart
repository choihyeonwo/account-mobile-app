import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  final String initialName;
  final String initialEmail;
  final int initialAvatarColorIndex;
  final ValueChanged<({String name, String email, int colorIndex})> onSave;

  const ProfileScreen({
    super.key,
    required this.initialName,
    required this.initialEmail,
    required this.initialAvatarColorIndex,
    required this.onSave,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late int _colorIdx;
  bool _editingName = false;
  bool _editingEmail = false;
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();

  late AnimationController _avatarCtrl;
  late Animation<double> _avatarScale;

  static const _avatarColors = [
    Color(0xFF93C5FD), // 하늘
    Color(0xFF5B6BF8), // 인디고
    Color(0xFF22C55E), // 그린
    Color(0xFFF59E0B), // 앰버
    Color(0xFFEF4444), // 레드
    Color(0xFFA855F7), // 퍼플
    Color(0xFF14B8A6), // 틸
    Color(0xFFEC4899), // 핑크
  ];

  static const _stats = [
    _StatItem(icon: Icons.calendar_today_rounded, label: '가입일', value: '2025.01.01'),
    _StatItem(icon: Icons.receipt_long_rounded,   label: '총 기록', value: '247건'),
    _StatItem(icon: Icons.local_fire_department_rounded, label: '연속 기록', value: '12일'),
  ];

  @override
  void initState() {
    super.initState();
    _nameCtrl  = TextEditingController(text: widget.initialName);
    _emailCtrl = TextEditingController(text: widget.initialEmail);
    _colorIdx  = widget.initialAvatarColorIndex;

    _avatarCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _avatarScale = Tween<double>(begin: 1.0, end: 1.12).animate(
        CurvedAnimation(parent: _avatarCtrl, curve: Curves.easeOutBack));

    _nameFocus.addListener(() {
      if (!_nameFocus.hasFocus) setState(() => _editingName = false);
    });
    _emailFocus.addListener(() {
      if (!_emailFocus.hasFocus) setState(() => _editingEmail = false);
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _avatarCtrl.dispose();
    super.dispose();
  }

  bool get _hasChanges =>
      _nameCtrl.text != widget.initialName ||
      _emailCtrl.text != widget.initialEmail ||
      _colorIdx != widget.initialAvatarColorIndex;

  void _pickColor() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _ColorPickerSheet(
        colors: _avatarColors,
        selectedIndex: _colorIdx,
        onSelect: (i) {
          setState(() => _colorIdx = i);
          _avatarCtrl.forward(from: 0).then((_) => _avatarCtrl.reverse());
        },
      ),
    );
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('이름을 입력해주세요.'),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    widget.onSave((
      name: name,
      email: _emailCtrl.text.trim(),
      colorIndex: _colorIdx,
    ));
    Navigator.pop(context);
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
        title: Text('프로필',
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: context.primaryText)),
        centerTitle: true,
        actions: [
          if (_hasChanges)
            TextButton(
              onPressed: _save,
              child: const Text('저장',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary)),
            ),
        ],
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                child: Column(
                  children: [
                    // ── 아바타 섹션 ────────────────────────────────────
                    _AvatarSection(
                      name: _nameCtrl.text,
                      color: _avatarColors[_colorIdx],
                      scaleAnimation: _avatarScale,
                      onTap: _pickColor,
                    ),

                    const SizedBox(height: 24),

                    // ── 통계 카드 ──────────────────────────────────────
                    _StatsRow(stats: _stats),

                    const SizedBox(height: 24),

                    // ── 정보 편집 ──────────────────────────────────────
                    _SectionLabel(label: '프로필 정보'),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          // 이름
                          _EditRow(
                            icon: Icons.badge_outlined,
                            iconColor: AppTheme.primary,
                            label: '이름',
                            controller: _nameCtrl,
                            focusNode: _nameFocus,
                            isEditing: _editingName,
                            onEditTap: () {
                              setState(() => _editingName = true);
                              _nameFocus.requestFocus();
                            },
                            onChanged: (_) => setState(() {}),
                          ),
                          Divider(
                              height: 1,
                              indent: 56,
                              color: context.dividerColor),
                          // 이메일
                          _EditRow(
                            icon: Icons.mail_outline_rounded,
                            iconColor: const Color(0xFF3B82F6),
                            label: '이메일',
                            controller: _emailCtrl,
                            focusNode: _emailFocus,
                            isEditing: _editingEmail,
                            keyboardType: TextInputType.emailAddress,
                            onEditTap: () {
                              setState(() => _editingEmail = true);
                              _emailFocus.requestFocus();
                            },
                            onChanged: (_) => setState(() {}),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ── 아바타 색상 안내 ───────────────────────────────
                    _SectionLabel(label: '아바타 색상'),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          // 미니 팔레트 미리보기
                          ...List.generate(
                            _avatarColors.length,
                            (i) => GestureDetector(
                              onTap: () {
                                setState(() => _colorIdx = i);
                                _avatarCtrl
                                    .forward(from: 0)
                                    .then((_) => _avatarCtrl.reverse());
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: i == _colorIdx ? 28 : 22,
                                height: i == _colorIdx ? 28 : 22,
                                margin: const EdgeInsets.only(right: 6),
                                decoration: BoxDecoration(
                                  color: _avatarColors[i],
                                  shape: BoxShape.circle,
                                  border: i == _colorIdx
                                      ? Border.all(
                                          color: context.primaryText,
                                          width: 2.5)
                                      : null,
                                ),
                                child: i == _colorIdx
                                    ? const Icon(Icons.check_rounded,
                                        color: Colors.white, size: 14)
                                    : null,
                              ),
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: _pickColor,
                            child: Text('더보기',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.primary,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ── 계정 관리 (로그인 미사용으로 비활성화) ────────────
                    // _SectionLabel(label: '계정 관리'),
                    // const SizedBox(height: 8),
                    // Container(
                    //   decoration: BoxDecoration(
                    //     color: context.cardColor,
                    //     borderRadius: BorderRadius.circular(16),
                    //   ),
                    //   child: Column(
                    //     children: [
                    //       _ActionRow(
                    //         icon: Icons.lock_outline_rounded,
                    //         iconColor: const Color(0xFFF59E0B),
                    //         label: '비밀번호 변경',
                    //         onTap: () => _showComingSoon('비밀번호 변경'),
                    //       ),
                    //       Divider(height: 1, indent: 56, color: context.dividerColor),
                    //       _ActionRow(
                    //         icon: Icons.notifications_none_rounded,
                    //         iconColor: const Color(0xFF22C55E),
                    //         label: '알림 설정',
                    //         onTap: () => Navigator.pop(context),
                    //       ),
                    //       Divider(height: 1, indent: 56, color: context.dividerColor),
                    //       _ActionRow(
                    //         icon: Icons.delete_outline_rounded,
                    //         iconColor: const Color(0xFFEF4444),
                    //         label: '계정 삭제',
                    //         labelColor: const Color(0xFFEF4444),
                    //         onTap: () => _confirmDelete(),
                    //       ),
                    //     ],
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),

            // ── 저장 버튼 ──────────────────────────────────────────────
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: _hasChanges
                  ? 76 + MediaQuery.of(context).padding.bottom
                  : 0,
              child: _hasChanges
                  ? Padding(
                      padding: EdgeInsets.fromLTRB(
                          20,
                          12,
                          20,
                          12 + MediaQuery.of(context).padding.bottom),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _save,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                          child: const Text('변경사항 저장',
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  void _showComingSoon(String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label 기능은 곧 제공됩니다.'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTheme.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('계정 삭제',
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: context.primaryText)),
        content: Text(
          '계정을 삭제하면 모든 데이터가\n영구적으로 삭제됩니다.\n정말 삭제하시겠어요?',
          style: TextStyle(
              fontSize: 14, color: context.secondaryText, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('취소',
                style: TextStyle(
                    color: context.secondaryText,
                    fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('삭제',
                style: TextStyle(
                    color: Color(0xFFEF4444),
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

// ── 아바타 섹션 ────────────────────────────────────────────────────────

class _AvatarSection extends StatelessWidget {
  final String name;
  final Color color;
  final Animation<double> scaleAnimation;
  final VoidCallback onTap;

  const _AvatarSection({
    required this.name,
    required this.color,
    required this.scaleAnimation,
    required this.onTap,
  });

  String get _initials {
    final t = name.trim();
    if (t.isEmpty) return '?';
    // 한글이면 첫 글자, 영문이면 첫 두 글자 이니셜
    final isKorean = t.codeUnitAt(0) >= 0xAC00;
    return isKorean ? t[0] : t.substring(0, t.length.clamp(0, 2)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: ScaleTransition(
            scale: scaleAnimation,
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      _initials,
                      style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: Colors.white),
                    ),
                  ),
                ),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: context.bgColor, width: 2.5),
                  ),
                  child: const Icon(Icons.color_lens_rounded,
                      color: Colors.white, size: 15),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          name.isEmpty ? '이름 없음' : name,
          style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: context.primaryText),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: onTap,
          child: Text(
            '아바타 색상 변경',
            style: TextStyle(
                fontSize: 13,
                color: AppTheme.primary,
                fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}

// ── 통계 행 ────────────────────────────────────────────────────────────

class _StatItem {
  final IconData icon;
  final String label;
  final String value;
  const _StatItem(
      {required this.icon, required this.label, required this.value});
}

class _StatsRow extends StatelessWidget {
  final List<_StatItem> stats;
  const _StatsRow({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: stats.asMap().entries.map((e) {
        final i = e.key;
        final s = e.value;
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(
                left: i == 0 ? 0 : 6, right: i == stats.length - 1 ? 0 : 6),
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(s.icon, color: AppTheme.primary, size: 18),
                ),
                const SizedBox(height: 8),
                Text(s.value,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: context.primaryText)),
                const SizedBox(height: 2),
                Text(s.label,
                    style: TextStyle(
                        fontSize: 11, color: context.secondaryText)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── 편집 행 ────────────────────────────────────────────────────────────

class _EditRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isEditing;
  final VoidCallback onEditTap;
  final ValueChanged<String> onChanged;
  final TextInputType? keyboardType;

  const _EditRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.controller,
    required this.focusNode,
    required this.isEditing,
    required this.onEditTap,
    required this.onChanged,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 19),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 12, color: context.secondaryText)),
                const SizedBox(height: 3),
                isEditing
                    ? TextField(
                        controller: controller,
                        focusNode: focusNode,
                        onChanged: onChanged,
                        keyboardType: keyboardType,
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: context.primaryText),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
                          hintText: label,
                          hintStyle: TextStyle(
                              color: context.secondaryText, fontSize: 15),
                        ),
                      )
                    : Text(
                        controller.text.isEmpty ? '미입력' : controller.text,
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: controller.text.isEmpty
                                ? context.secondaryText
                                : context.primaryText),
                      ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onEditTap,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isEditing ? Icons.check_rounded : Icons.edit_rounded,
                color: AppTheme.primary,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 액션 행 ────────────────────────────────────────────────────────────

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final Color? labelColor;
  final VoidCallback? onTap;

  const _ActionRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    this.labelColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 19),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label,
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: labelColor ?? context.primaryText)),
            ),
            Icon(Icons.chevron_right_rounded,
                color: context.secondaryText, size: 20),
          ],
        ),
      ),
    );
  }
}

// ── 섹션 레이블 ────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(label,
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: context.secondaryText)),
    );
  }
}

// ── 컬러 피커 바텀시트 ─────────────────────────────────────────────────

class _ColorPickerSheet extends StatelessWidget {
  final List<Color> colors;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _ColorPickerSheet({
    required this.colors,
    required this.selectedIndex,
    required this.onSelect,
  });

  static const _labels = [
    '하늘', '인디고', '그린', '앰버', '레드', '퍼플', '틸', '핑크',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, 20 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: context.dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('아바타 색상 선택',
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: context.primaryText)),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: colors.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),
            itemBuilder: (_, i) {
              final sel = i == selectedIndex;
              return GestureDetector(
                onTap: () {
                  onSelect(i);
                  Navigator.pop(context);
                },
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: colors[i],
                        shape: BoxShape.circle,
                        border: sel
                            ? Border.all(
                                color: context.primaryText, width: 3)
                            : null,
                        boxShadow: sel
                            ? [
                                BoxShadow(
                                  color:
                                      colors[i].withValues(alpha: 0.4),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                )
                              ]
                            : null,
                      ),
                      child: sel
                          ? const Icon(Icons.check_rounded,
                              color: Colors.white, size: 26)
                          : null,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      i < _labels.length ? _labels[i] : '',
                      style: TextStyle(
                          fontSize: 12,
                          color: sel
                              ? context.primaryText
                              : context.secondaryText,
                          fontWeight: sel
                              ? FontWeight.w700
                              : FontWeight.w400),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
