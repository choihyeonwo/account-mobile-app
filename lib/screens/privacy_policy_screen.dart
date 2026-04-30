import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  final Set<int> _expanded = {};

  void _toggle(int index) {
    setState(() {
      if (_expanded.contains(index)) {
        _expanded.remove(index);
      } else {
        _expanded.add(index);
      }
    });
  }

  void _expandAll() {
    setState(() {
      if (_expanded.length == _sections.length) {
        _expanded.clear();
      } else {
        _expanded.addAll(List.generate(_sections.length, (i) => i));
      }
    });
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
          '개인정보 처리방침',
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
            // 상단 히어로 카드
            _HeroCard(),

            const SizedBox(height: 16),

            // 개요 안내 카드
            _OverviewCard(),

            const SizedBox(height: 16),

            // 섹션 목록
            ...List.generate(_sections.length, (i) {
              final s = _sections[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _SectionTile(
                  index: i,
                  section: s,
                  isExpanded: _expanded.contains(i),
                  onTap: () => _toggle(i),
                ),
              );
            }),

            const SizedBox(height: 6),

            // 문의하기 카드
            _ContactCard(),

            const SizedBox(height: 16),

            // 전체 내용 보기 버튼
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _expandAll,
                icon: Icon(
                  _expanded.length == _sections.length
                      ? Icons.unfold_less_rounded
                      : Icons.unfold_more_rounded,
                  size: 18,
                ),
                label: Text(
                  _expanded.length == _sections.length ? '전체 접기' : '전체 내용 보기',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  side: const BorderSide(color: AppTheme.primary, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 데이터 모델 ──────────────────────────────────────────────────────

class _PolicySection {
  final String title;
  final IconData icon;
  final Color iconColor;
  final List<_PolicyItem> items;

  const _PolicySection({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.items,
  });
}

class _PolicyItem {
  final String heading;
  final String body;

  const _PolicyItem({required this.heading, required this.body});
}

// ── 정책 내용 ────────────────────────────────────────────────────────

const List<_PolicySection> _sections = [
  _PolicySection(
    title: '1. 수집하는 정보',
    icon: Icons.person_outline_rounded,
    iconColor: Color(0xFF3B82F6),
    items: [
      _PolicyItem(
        heading: '사용자가 직접 입력하는 정보',
        body: '• 지출 및 수입 내역 (금액, 날짜, 메모)\n'
            '• 카테고리 정보 (식비, 교통, 쇼핑 등)\n'
            '• 예산 설정 정보\n'
            '• 계좌 별명 및 메모',
      ),
      _PolicyItem(
        heading: '자동으로 수집되는 정보',
        body: '• 앱 사용 패턴 및 오류 로그 (익명 처리)\n'
            '• 기기 정보 (OS 버전, 화면 해상도)\n'
            '• 앱 버전 정보',
      ),
      _PolicyItem(
        heading: '수집하지 않는 정보',
        body: '• 실제 계좌번호, 카드번호 등 금융 계좌 정보\n'
            '• 주민등록번호, 여권번호 등 민감한 개인 식별 정보\n'
            '• 위치 정보\n'
            '• 연락처, 사진 등 기기 내 정보',
      ),
    ],
  ),
  _PolicySection(
    title: '2. 이용 목적',
    icon: Icons.track_changes_rounded,
    iconColor: Color(0xFF22C55E),
    items: [
      _PolicyItem(
        heading: '서비스 제공',
        body: '수집된 가계부 데이터는 오직 사용자 본인의 지출·수입 관리 서비스를 '
            '제공하기 위해 사용됩니다. 모든 데이터는 사용자의 기기에만 저장되며 '
            '외부 서버로 전송되지 않습니다.',
      ),
      _PolicyItem(
        heading: '통계 및 분석 기능',
        body: '입력한 내역을 기반으로 월별·카테고리별 지출 통계, 예산 대비 사용 현황, '
            '소비 패턴 분석 등의 기능을 제공합니다. 이 과정에서 데이터는 기기 내에서만 처리됩니다.',
      ),
      _PolicyItem(
        heading: '앱 개선',
        body: '익명화된 오류 로그와 충돌 보고서는 앱의 안정성 향상과 버그 수정을 위해 '
            '활용될 수 있습니다. 이 정보는 개인을 식별할 수 없도록 처리됩니다.',
      ),
      _PolicyItem(
        heading: '알림 서비스',
        body: '사용자가 설정한 예산 초과 알림, 정기 지출 알림 등을 제공하기 위해 '
            '알림 설정 정보를 사용합니다.',
      ),
    ],
  ),
  _PolicySection(
    title: '3. 보관 기간',
    icon: Icons.calendar_today_outlined,
    iconColor: Color(0xFFF59E0B),
    items: [
      _PolicyItem(
        heading: '기본 보관 원칙',
        body: '모든 가계부 데이터는 사용자의 기기 내 로컬 저장소에 보관됩니다. '
            '앱을 삭제하면 저장된 모든 데이터는 즉시 영구 삭제됩니다.',
      ),
      _PolicyItem(
        heading: '백업 데이터',
        body: '사용자가 직접 내보내기(엑셀/CSV) 기능을 통해 저장한 파일은 사용자가 '
            '선택한 위치에 보관되며, 앱과 무관하게 사용자가 직접 관리합니다.',
      ),
      _PolicyItem(
        heading: '법령에 따른 보관',
        body: '관련 법령(전자상거래법, 소비자보호법 등)에 의해 일정 기간 보관이 '
            '요구되는 경우, 해당 법령에서 정한 기간 동안 보관 후 파기합니다.\n\n'
            '• 소비자 불만 처리 기록: 3년\n'
            '• 전자금융 거래 기록: 5년',
      ),
    ],
  ),
  _PolicySection(
    title: '4. 제3자 제공 여부',
    icon: Icons.share_outlined,
    iconColor: Color(0xFFA855F7),
    items: [
      _PolicyItem(
        heading: '원칙적 미제공',
        body: 'MoneyLog는 사용자의 개인정보를 원칙적으로 외부에 제공하지 않습니다. '
            '모든 데이터는 사용자의 기기 내에서만 처리되며, 어떠한 제3자에게도 '
            '판매하거나 공유하지 않습니다.',
      ),
      _PolicyItem(
        heading: '예외적 제공 사유',
        body: '아래의 경우에 한해 예외적으로 제공될 수 있습니다.\n\n'
            '• 사용자가 사전에 동의한 경우\n'
            '• 법령의 규정에 의거하거나 수사 목적으로 법령에 정해진 절차와 방법에 따라 수사기관의 요구가 있는 경우',
      ),
      _PolicyItem(
        heading: '광고 및 마케팅',
        body: 'MoneyLog는 사용자의 금융 데이터를 광고, 마케팅, 또는 제3자 서비스 추천에 '
            '활용하지 않습니다.',
      ),
    ],
  ),
  _PolicySection(
    title: '5. 사용자 권리 및 삭제 요청',
    icon: Icons.manage_accounts_outlined,
    iconColor: Color(0xFFEF4444),
    items: [
      _PolicyItem(
        heading: '사용자 권리',
        body: '사용자는 언제든지 다음 권리를 행사할 수 있습니다.\n\n'
            '• 개인정보 열람: 앱 내 데이터를 직접 조회\n'
            '• 개인정보 수정: 입력한 내역을 직접 수정\n'
            '• 개인정보 삭제: 특정 내역 또는 전체 데이터 삭제\n'
            '• 처리 정지: 앱 삭제를 통해 모든 처리 중단',
      ),
      _PolicyItem(
        heading: '데이터 삭제 방법',
        body: '① 개별 내역 삭제: 내역 상세 화면에서 삭제 버튼 사용\n'
            '② 전체 데이터 초기화: 설정 > 데이터 관리 > 전체 데이터 초기화\n'
            '③ 앱 삭제: 기기에서 앱 삭제 시 모든 데이터 자동 삭제',
      ),
      _PolicyItem(
        heading: '데이터 내보내기',
        body: '사용자는 설정 > 데이터 관리에서 모든 가계부 데이터를 엑셀(XLSX) 또는 '
            'CSV 형식으로 내보낼 수 있습니다. 이를 통해 데이터 이동권을 보장합니다.',
      ),
    ],
  ),
  _PolicySection(
    title: '6. 보안 조치',
    icon: Icons.lock_outline_rounded,
    iconColor: Color(0xFF6C63FF),
    items: [
      _PolicyItem(
        heading: '기술적 보안',
        body: '• 모든 데이터는 기기의 암호화된 로컬 저장소에 보관됩니다.\n'
            '• 외부 네트워크로의 금융 데이터 전송은 없습니다.\n'
            '• 앱 잠금 기능(PIN, 생체인증)으로 무단 접근을 차단합니다.',
      ),
      _PolicyItem(
        heading: '관리적 보안',
        body: '• 개인정보 처리 관련 내부 지침을 수립하여 운영합니다.\n'
            '• 개인정보 침해 사고 발생 시 즉시 사용자에게 통지합니다.\n'
            '• 정기적인 보안 점검을 실시합니다.',
      ),
    ],
  ),
  _PolicySection(
    title: '7. 쿠키 및 추적 기술',
    icon: Icons.cookie_outlined,
    iconColor: Color(0xFF9CA3AF),
    items: [
      _PolicyItem(
        heading: '쿠키 사용 여부',
        body: 'MoneyLog 앱은 웹 기반 쿠키를 사용하지 않습니다. '
            '앱의 설정 및 환경 정보는 기기의 로컬 스토리지에만 저장됩니다.',
      ),
      _PolicyItem(
        heading: '분석 도구',
        body: '앱 개선을 위해 익명화된 앱 사용 통계를 수집할 수 있습니다. '
            '이는 개인을 식별할 수 없으며, 설정에서 비활성화할 수 있습니다.',
      ),
    ],
  ),
  _PolicySection(
    title: '8. 아동 개인정보 보호',
    icon: Icons.child_care_rounded,
    iconColor: Color(0xFFEC4899),
    items: [
      _PolicyItem(
        heading: '14세 미만 아동',
        body: 'MoneyLog는 만 14세 미만 아동의 개인정보를 의도적으로 수집하지 않습니다. '
            '만 14세 미만의 경우 법정 대리인의 동의가 필요합니다.',
      ),
      _PolicyItem(
        heading: '아동 데이터 발견 시',
        body: '만 14세 미만 아동의 정보가 수집된 것을 인지한 경우, '
            '즉시 해당 정보를 삭제합니다. 관련 문의는 개인정보 보호 책임자에게 연락해 주세요.',
      ),
    ],
  ),
  _PolicySection(
    title: '9. 방침 변경 안내',
    icon: Icons.update_rounded,
    iconColor: Color(0xFF3B82F6),
    items: [
      _PolicyItem(
        heading: '변경 시 공지',
        body: '개인정보 처리방침이 변경될 경우, 변경 사항 적용 최소 7일 전에 앱 내 공지사항을 통해 안내합니다. '
            '중요한 변경의 경우 30일 전에 사전 공지합니다.',
      ),
      _PolicyItem(
        heading: '현행 방침',
        body: '최초 시행일: 2026년 1월 1일\n'
            '최종 수정일: 2026년 1월 1일\n'
            '버전: v1.0',
      ),
    ],
  ),
];

// ── 위젯 ─────────────────────────────────────────────────────────────

class _HeroCard extends StatelessWidget {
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
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFF5B6BF8).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.shield_rounded,
                color: Color(0xFF5B6BF8), size: 36),
          ),
          const SizedBox(height: 14),
          Text(
            '사용자의 개인정보를 안전하게 보호합니다',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: context.primaryText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'MoneyLog는 관련 법령을 준수하여 사용자의 개인정보를\n안전하게 보호하고 있습니다.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: context.secondaryText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.calendar_today_outlined,
                    size: 13, color: AppTheme.textSecondary),
                SizedBox(width: 5),
                Text(
                  '최종 업데이트: 2026.01.01',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.secondaryText,
                    fontWeight: FontWeight.w500,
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

class _OverviewCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF5B6BF8).withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF5B6BF8).withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFF5B6BF8).withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.info_outline_rounded,
                color: Color(0xFF5B6BF8), size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '개인정보 처리방침 안내',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.primaryText,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '본 개인정보처리방침은 MoneyLog 앱(이하 \'앱\')이 수집하는 개인정보의 항목, 이용 목적, 보유 및 이용기간, 제3자 제공 등 개인정보 처리에 관한 사항을 설명합니다.',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.secondaryText,
                    height: 1.6,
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

class _SectionTile extends StatelessWidget {
  final int index;
  final _PolicySection section;
  final bool isExpanded;
  final VoidCallback onTap;

  const _SectionTile({
    required this.index,
    required this.section,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isExpanded
            ? [
                BoxShadow(
                  color: section.iconColor.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                )
              ]
            : [],
      ),
      child: Column(
        children: [
          // 헤더 행
          GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: section.iconColor.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child:
                        Icon(section.icon, color: section.iconColor, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      section.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: context.primaryText,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.keyboard_arrow_down_rounded,
                        color: context.secondaryText, size: 22),
                  ),
                ],
              ),
            ),
          ),

          // 펼쳐지는 내용
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: _ExpandedContent(section: section),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 250),
          ),
        ],
      ),
    );
  }
}

class _ExpandedContent extends StatelessWidget {
  final _PolicySection section;

  const _ExpandedContent({required this.section});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Divider(height: 1, color: section.iconColor.withValues(alpha: 0.1)),
        ...section.items.map((item) => _PolicyItemTile(
              item: item,
              accentColor: section.iconColor,
              isLast: item == section.items.last,
            )),
      ],
    );
  }
}

class _PolicyItemTile extends StatelessWidget {
  final _PolicyItem item;
  final Color accentColor;
  final bool isLast;

  const _PolicyItemTile({
    required this.item,
    required this.accentColor,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 14, 16, isLast ? 16 : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 14,
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                item.heading,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: accentColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              item.body,
              style: TextStyle(
                fontSize: 13,
                color: context.primaryText,
                height: 1.65,
              ),
            ),
          ),
          if (!isLast)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Divider(
                  height: 1, color: accentColor.withValues(alpha: 0.08)),
            ),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.headset_mic_outlined,
                  color: AppTheme.primary, size: 20),
              SizedBox(width: 8),
              Text(
                '문의하기',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: context.primaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '개인정보 처리와 관련 문의사항이 있으시면 아래의 연락처로 연락해주세요.',
            style: TextStyle(
              fontSize: 13,
              color: context.secondaryText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          _ContactRow(
            icon: Icons.email_outlined,
            text: 'privacy@moneylog.app',
          ),
          const SizedBox(height: 6),
          _ContactRow(
            icon: Icons.access_time_rounded,
            text: '평일 09:00 ~ 18:00 (KST)',
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ContactRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppTheme.textSecondary),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 13,
            color: context.secondaryText,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
