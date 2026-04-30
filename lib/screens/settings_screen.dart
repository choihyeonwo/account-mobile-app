import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/theme_service.dart';
import 'category_management_screen.dart';
import 'budget_setting_screen.dart';
import 'data_management_screen.dart';
import 'notification_settings_screen.dart';
import 'app_info_screen.dart';
import 'profile_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool get _darkMode => themeNotifier.value == ThemeMode.dark;

  String _profileName  = '홍길동';
  String _profileEmail = 'hong@xaample.com';
  int    _profileColorIdx = 0;

  void _toggleDarkMode(bool v) {
    themeNotifier.value = v ? ThemeMode.dark : ThemeMode.light;
    setState(() {});
  }

  void _goToProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScreen(
          initialName: _profileName,
          initialEmail: _profileEmail,
          initialAvatarColorIndex: _profileColorIdx,
          onSave: (updated) => setState(() {
            _profileName      = updated.name;
            _profileEmail     = updated.email;
            _profileColorIdx  = updated.colorIndex;
          }),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Text(
                '설정',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: context.primaryText,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                child: Column(
                  children: [
                    _ProfileCard(
                      name: _profileName,
                      email: _profileEmail,
                      colorIndex: _profileColorIdx,
                      onTap: _goToProfile,
                    ),

                    const SizedBox(height: 16),

                    // 그룹 1: 카테고리 / 예산
                    _SettingsGroup(
                      items: [
                        _SettingsTile(
                          icon: Icons.grid_view_rounded,
                          label: '카테고리 관리',
                          iconColor: const Color(0xFF6C63FF),
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const CategoryManagementScreen())),
                        ),
                        _SettingsTile(
                          icon: Icons.savings_rounded,
                          label: '예산 설정',
                          iconColor: const Color(0xFF3B82F6),
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const BudgetSettingScreen())),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // 그룹 2: 나머지
                    _SettingsGroup(
                      items: [
                        _SettingsTile(
                          icon: Icons.notifications_none_rounded,
                          label: '알림 설정',
                          iconColor: const Color(0xFFF59E0B),
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const NotificationSettingsScreen())),
                        ),
                        // _SettingsTile(
                        //   icon: Icons.cloud_upload_rounded,
                        //   label: '백업 및 복원',
                        //   iconColor: const Color(0xFF22C55E),
                        // ),
                        _SettingsTile(
                          icon: Icons.storage_rounded,
                          label: '데이터 관리',
                          iconColor: const Color(0xFFEF4444),
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const DataManagementScreen())),
                        ),
                        _SettingsTile(
                          icon: Icons.info_outline_rounded,
                          label: '앱 정보',
                          iconColor: const Color(0xFF9CA3AF),
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const AppInfoScreen())),
                        ),
                        _SettingsTile(
                          icon: Icons.dark_mode_rounded,
                          label: '다크 모드',
                          iconColor: const Color(0xFF6B7280),
                          trailing: Switch(
                            value: _darkMode,
                            onChanged: _toggleDarkMode,
                            activeColor: AppTheme.primary,
                          ),
                        ),
                      ],
                    ),

                    // ── 로그아웃 (로그인 미사용으로 비활성화) ─────────────
                    // const SizedBox(height: 24),
                    // SizedBox(
                    //   width: double.infinity,
                    //   child: OutlinedButton(
                    //     onPressed: () {},
                    //     style: OutlinedButton.styleFrom(
                    //       side: const BorderSide(color: Color(0xFFFF6B6B), width: 1.5),
                    //       padding: const EdgeInsets.symmetric(vertical: 15),
                    //       shape: RoundedRectangleBorder(
                    //           borderRadius: BorderRadius.circular(12)),
                    //     ),
                    //     child: const Text(
                    //       '로그아웃',
                    //       style: TextStyle(
                    //         color: Color(0xFFFF6B6B),
                    //         fontSize: 16,
                    //         fontWeight: FontWeight.w600,
                    //       ),
                    //     ),
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 프로필 카드 ───────────────────────────────────────────────────────

class _ProfileCard extends StatelessWidget {
  final String name;
  final String email;
  final int colorIndex;
  final VoidCallback onTap;

  const _ProfileCard({
    required this.name,
    required this.email,
    required this.colorIndex,
    required this.onTap,
  });

  static const _avatarColors = [
    Color(0xFF93C5FD),
    Color(0xFF5B6BF8),
    Color(0xFF22C55E),
    Color(0xFFF59E0B),
    Color(0xFFEF4444),
    Color(0xFFA855F7),
    Color(0xFF14B8A6),
    Color(0xFFEC4899),
  ];

  String get _initials {
    final t = name.trim();
    if (t.isEmpty) return '?';
    final isKorean = t.codeUnitAt(0) >= 0xAC00;
    return isKorean ? t[0] : t.substring(0, t.length.clamp(0, 2)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final color = _avatarColors[colorIndex.clamp(0, _avatarColors.length - 1)];
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  _initials,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: context.primaryText)),
                  const SizedBox(height: 3),
                  Text(email,
                      style: TextStyle(fontSize: 13, color: context.secondaryText)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: context.secondaryText, size: 22),
          ],
        ),
      ),
    );
  }
}

// ── 설정 그룹 (카드) ──────────────────────────────────────────────────

class _SettingsGroup extends StatelessWidget {
  final List<_SettingsTile> items;
  const _SettingsGroup({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            items[i],
            if (i < items.length - 1)
              Divider(height: 1, indent: 56, endIndent: 0, color: context.dividerColor),
          ],
        ],
      ),
    );
  }
}

// ── 설정 항목 행 ──────────────────────────────────────────────────────

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.iconColor,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label,
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: context.primaryText)),
            ),
            trailing ??
                Icon(Icons.chevron_right_rounded, color: context.secondaryText, size: 20),
          ],
        ),
      ),
    );
  }
}
