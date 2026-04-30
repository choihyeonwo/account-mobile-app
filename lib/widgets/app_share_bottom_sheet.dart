import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

// 공유 서비스 추상화 - 향후 플랫폼별 딥링크 또는 share_plus 패키지로 교체 가능
abstract class ShareService {
  Future<void> share(ShareTarget target, ShareContent content);
}

enum ShareTarget { kakao, email, sms, copyLink, more }

class ShareContent {
  final String title;
  final String text;
  final String url;

  const ShareContent({
    required this.title,
    required this.text,
    required this.url,
  });
}

/// 현재 구현: 클립보드 복사 + 안내 메시지
/// 향후 교체: share_plus 또는 각 플랫폼 SDK (KakaoSDK, mailto, sms 등)
class DefaultShareService implements ShareService {
  @override
  Future<void> share(ShareTarget target, ShareContent content) async {
    switch (target) {
      case ShareTarget.copyLink:
        await Clipboard.setData(ClipboardData(text: content.url));
      default:
        // TODO: 각 플랫폼 SDK 연동 (share_plus, KakaoSDK 등)
        break;
    }
  }
}

void showAppShareBottomSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => const _AppShareSheet(),
  );
}

// ── 공유 콘텐츠 ──────────────────────────────────────────────────────

const _shareContent = ShareContent(
  title: 'MoneyLog - 개인 가계부 앱',
  text: '지출·수입을 쉽고 빠르게 관리하세요! MoneyLog로 스마트한 가계부를 시작해보세요.',
  url: 'https://moneylog.app',
);

// ── 공유 옵션 정의 ───────────────────────────────────────────────────

class _ShareOption {
  final ShareTarget target;
  final String label;
  final IconData? icon;
  final String? letter;
  final Color color;
  final Color iconColor;

  const _ShareOption({
    required this.target,
    required this.label,
    this.icon,
    this.letter,
    required this.color,
    required this.iconColor,
  });
}

const _shareOptions = [
  _ShareOption(
    target: ShareTarget.kakao,
    label: '카카오톡',
    letter: 'K',
    color: Color(0xFFFEE500),
    iconColor: Color(0xFF3C1E1E),
  ),
  _ShareOption(
    target: ShareTarget.email,
    label: '메일',
    icon: Icons.mail_rounded,
    color: Color(0xFF4285F4),
    iconColor: Colors.white,
  ),
  _ShareOption(
    target: ShareTarget.sms,
    label: '문자',
    icon: Icons.sms_rounded,
    color: Color(0xFF22C55E),
    iconColor: Colors.white,
  ),
  _ShareOption(
    target: ShareTarget.copyLink,
    label: '링크 복사',
    icon: Icons.link_rounded,
    color: Color(0xFF6B7280),
    iconColor: Colors.white,
  ),
  _ShareOption(
    target: ShareTarget.more,
    label: '더보기',
    icon: Icons.more_horiz_rounded,
    color: Color(0xFFE5E7EB),
    iconColor: Color(0xFF374151),
  ),
];

// ── 바텀 시트 ────────────────────────────────────────────────────────

class _AppShareSheet extends StatelessWidget {
  const _AppShareSheet();

  Future<void> _handleShare(
      BuildContext context, ShareTarget target) async {
    final service = DefaultShareService();

    if (target == ShareTarget.copyLink) {
      await service.share(target, _shareContent);
      if (!context.mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle_rounded,
                  color: context.cardColor, size: 18),
              SizedBox(width: 8),
              Text('링크가 클립보드에 복사되었습니다.'),
            ],
          ),
          backgroundColor: const Color(0xFF22C55E),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    final messages = {
      ShareTarget.kakao: '카카오톡 앱을 통해 공유해 주세요.',
      ShareTarget.email: '메일 앱을 통해 공유해 주세요.',
      ShareTarget.sms: '문자 앱을 통해 공유해 주세요.',
      ShareTarget.more: '다른 앱을 선택해 공유해 주세요.',
    };

    if (!context.mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(messages[target] ?? '공유 중...'),
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 핸들
          const SizedBox(height: 12),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFD1D5DB),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // 미리보기 카드
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.savings_rounded,
                        color: context.cardColor, size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MoneyLog - 개인 가계부 앱',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: context.primaryText,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'moneylog.app',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // 공유 옵션 행
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _shareOptions.map((opt) {
                return _ShareOptionButton(
                  option: opt,
                  onTap: () => _handleShare(context, opt.target),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 24),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),

          // 공유 문구 복사
          ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.content_copy_rounded,
                  color: AppTheme.primary, size: 20),
            ),
            title: const Text(
              '공유 문구 복사',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary),
            ),
            subtitle: Text(
              _shareContent.text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 12, color: AppTheme.textSecondary),
            ),
            trailing: Icon(Icons.chevron_right_rounded,
                color: context.secondaryText, size: 20),
            onTap: () async {
              await Clipboard.setData(
                  ClipboardData(text: '${_shareContent.text}\n${_shareContent.url}'));
              if (!context.mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.check_circle_rounded,
                          color: context.cardColor, size: 18),
                      SizedBox(width: 8),
                      Text('공유 문구가 복사되었습니다.'),
                    ],
                  ),
                  backgroundColor: AppTheme.primary,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),

          SizedBox(height: MediaQuery.of(context).padding.bottom + 12),
        ],
      ),
    );
  }
}

class _ShareOptionButton extends StatelessWidget {
  final _ShareOption option;
  final VoidCallback onTap;

  const _ShareOptionButton({required this.option, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: option.color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: option.color.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: option.letter != null
                ? Center(
                    child: Text(
                      option.letter!,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: option.iconColor,
                      ),
                    ),
                  )
                : Icon(option.icon, color: option.iconColor, size: 24),
          ),
          const SizedBox(height: 7),
          Text(
            option.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: context.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
