import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'privacy_policy_screen.dart';
import 'terms_of_service_screen.dart';
import 'open_source_license_screen.dart';
import 'update_check_screen.dart';
import 'app_rating_screen.dart';
import 'contact_screen.dart';
import 'faq_screen.dart';
import 'feedback_screen.dart';
import '../widgets/app_share_bottom_sheet.dart';

class AppInfoScreen extends StatelessWidget {
  const AppInfoScreen({super.key});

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
          '앱 정보',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: context.primaryText,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: Column(
          children: [
            // 앱 정보 카드
            _AppInfoCard(),

            const SizedBox(height: 16),

            // 보안 안내
            _SecurityBanner(),

            const SizedBox(height: 16),

            // 고객 지원
            _SectionCard(
              title: '고객 지원',
              items: [
                _InfoTile(
                  icon: Icons.chat_bubble_outline_rounded,
                  iconColor: const Color(0xFF6C63FF),
                  label: '문의하기',
                  subtitle: '궁금한 점이 있으신가요? 문의해 주세요.',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const ContactScreen()),
                  ),
                ),
                _InfoTile(
                  icon: Icons.help_outline_rounded,
                  iconColor: const Color(0xFF3B82F6),
                  label: '자주 묻는 질문',
                  subtitle: '자주 묻는 질문의 답변을 확인해 보세요.',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const FaqScreen()),
                  ),
                ),
                _InfoTile(
                  icon: Icons.send_rounded,
                  iconColor: const Color(0xFF22C55E),
                  label: '피드백 보내기',
                  subtitle: '더 나은 서비스를 위해 의견을 알려주세요.',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const FeedbackScreen()),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 정책 및 이용 안내
            _SectionCard(
              title: '정책 및 이용 안내',
              items: [
                _InfoTile(
                  icon: Icons.security_rounded,
                  iconColor: const Color(0xFF6C63FF),
                  label: '개인정보 처리방침',
                  subtitle: '개인정보 처리방침을 확인할 수 있습니다.',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const PrivacyPolicyScreen()),
                  ),
                ),
                _InfoTile(
                  icon: Icons.description_outlined,
                  iconColor: const Color(0xFF3B82F6),
                  label: '서비스 이용약관',
                  subtitle: '앱에서 사용된 약관을 확인할 수 있습니다.',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const TermsOfServiceScreen()),
                  ),
                ),
                // _InfoTile(
                //   icon: Icons.code_rounded,
                //   iconColor: const Color(0xFF22C55E),
                //   label: '오픈소스 라이선스',
                //   subtitle: '이 앱에 사용된 오픈소스 라이선스를 확인합니다.',
                //   onTap: () => Navigator.push(
                //     context,
                //     MaterialPageRoute(
                //         builder: (_) => const OpenSourceLicenseScreen()),
                //   ),
                // ),
              ],
            ),

            const SizedBox(height: 16),

            // 앱 관리
            _SectionCard(
              title: '앱 관리',
              items: [
                _InfoTile(
                  icon: Icons.refresh_rounded,
                  iconColor: const Color(0xFF6C63FF),
                  label: '업데이트 확인',
                  subtitle: '최신 버전으로 업데이트할 수 있습니다.',
                  badge: '최신',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const UpdateCheckScreen()),
                  ),
                ),
                _InfoTile(
                  icon: Icons.star_outline_rounded,
                  iconColor: const Color(0xFFF59E0B),
                  label: '앱 평가하기',
                  subtitle: '앱스토어에서 평가를 남겨주세요.',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AppRatingScreen()),
                  ),
                ),
                _InfoTile(
                  icon: Icons.ios_share_rounded,
                  iconColor: const Color(0xFF9CA3AF),
                  label: '앱 공유하기',
                  subtitle: '이 앱을 친구와 함께 공유해 보세요.',
                  onTap: () => showAppShareBottomSheet(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── 앱 정보 헤더 카드 ─────────────────────────────────────────────────

class _AppInfoCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          // 앱 아이콘
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFF5B6BF8),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF5B6BF8).withValues(alpha: 0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(Icons.savings_rounded,
                color: context.cardColor, size: 44),
          ),
          const SizedBox(height: 14),
          Text(
            'MoneyLog',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: context.primaryText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '개인 지출 관리 앱',
            style: TextStyle(
              fontSize: 14,
              color: context.secondaryText,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '버전 1.0.0',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: context.primaryText,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '최신 버전 사용 중',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF22C55E),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── 보안 배너 ─────────────────────────────────────────────────────────

class _SecurityBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF5B6BF8).withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF5B6BF8).withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.shield_rounded,
              color: Color(0xFF5B6BF8), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '모든 데이터는 안전하게 보호됩니다.',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: context.primaryText,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  '사용자의 금융 데이터는 외부로 전송되지 않습니다.',
                  style: TextStyle(
                    fontSize: 13,
                    color: context.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── 섹션 카드 ─────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final String title;
  final List<_InfoTile> items;

  const _SectionCard({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: context.secondaryText,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              for (int i = 0; i < items.length; i++) ...[
                items[i],
                if (i < items.length - 1)
                  const Divider(
                    height: 1,
                    indent: 56,
                    color: Color(0xFFF3F4F6),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ── 항목 행 ──────────────────────────────────────────────────────────

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String subtitle;
  final String? badge;
  final VoidCallback? onTap;

  const _InfoTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.subtitle,
    this.badge,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () {},
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: context.primaryText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: context.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            if (badge != null) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF22C55E),
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            Icon(Icons.chevron_right_rounded,
                color: context.secondaryText, size: 20),
          ],
        ),
      ),
    );
  }
}
