import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class TermsOfServiceScreen extends StatefulWidget {
  const TermsOfServiceScreen({super.key});

  @override
  State<TermsOfServiceScreen> createState() => _TermsOfServiceScreenState();
}

class _TermsOfServiceScreenState extends State<TermsOfServiceScreen> {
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

  void _toggleAll() {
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
          '서비스 이용약관',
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
            _HeroCard(),
            const SizedBox(height: 16),
            _OverviewCard(),
            const SizedBox(height: 16),
            ...List.generate(_sections.length, (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _SectionTile(
                    section: _sections[i],
                    isExpanded: _expanded.contains(i),
                    onTap: () => _toggle(i),
                  ),
                )),
            const SizedBox(height: 6),
            _ContactCard(),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _toggleAll,
                icon: Icon(
                  _expanded.length == _sections.length
                      ? Icons.unfold_less_rounded
                      : Icons.unfold_more_rounded,
                  size: 18,
                ),
                label: Text(
                  _expanded.length == _sections.length ? '전체 접기' : '전체 내용 보기',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF3B82F6),
                  side: const BorderSide(color: Color(0xFF3B82F6), width: 1.5),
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

class _TermsSection {
  final String title;
  final IconData icon;
  final Color iconColor;
  final List<_TermsItem> items;

  const _TermsSection({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.items,
  });
}

class _TermsItem {
  final String heading;
  final String body;

  const _TermsItem({required this.heading, required this.body});
}

// ── 약관 내용 ────────────────────────────────────────────────────────

const List<_TermsSection> _sections = [
  _TermsSection(
    title: '제1조. 목적',
    icon: Icons.flag_outlined,
    iconColor: Color(0xFF3B82F6),
    items: [
      _TermsItem(
        heading: '약관의 목적',
        body: '이 약관은 MoneyLog(이하 \'앱\')가 제공하는 개인 가계부 서비스(이하 \'서비스\')의 '
            '이용과 관련하여 앱과 사용자 간의 권리, 의무 및 책임 사항, 기타 필요한 사항을 규정함을 목적으로 합니다.',
      ),
    ],
  ),
  _TermsSection(
    title: '제2조. 정의',
    icon: Icons.menu_book_outlined,
    iconColor: Color(0xFF6C63FF),
    items: [
      _TermsItem(
        heading: '용어 정의',
        body: '① "서비스"란 앱이 제공하는 개인 지출·수입 관리, 예산 설정, 통계 분석 등 일체의 기능을 의미합니다.\n\n'
            '② "사용자"란 이 약관에 동의하고 앱이 제공하는 서비스를 이용하는 자를 의미합니다.\n\n'
            '③ "콘텐츠"란 사용자가 서비스를 이용하는 과정에서 입력하는 거래 내역, 카테고리, 메모 등 일체의 데이터를 의미합니다.\n\n'
            '④ "기기"란 서비스를 실행할 수 있는 스마트폰, 태블릿, PC 등 단말기를 의미합니다.',
      ),
    ],
  ),
  _TermsSection(
    title: '제3조. 약관의 효력 및 변경',
    icon: Icons.edit_document,
    iconColor: Color(0xFFF59E0B),
    items: [
      _TermsItem(
        heading: '약관의 효력',
        body: '① 이 약관은 서비스를 이용하고자 하는 모든 사용자에게 적용됩니다.\n\n'
            '② 사용자가 앱을 설치하고 처음 실행하거나 서비스를 이용함으로써 이 약관에 동의한 것으로 간주합니다.',
      ),
      _TermsItem(
        heading: '약관의 변경',
        body: '① 앱은 필요한 경우 약관을 변경할 수 있으며, 변경된 약관은 앱 내 공지사항을 통해 공지합니다.\n\n'
            '② 중요한 변경의 경우 적용일로부터 최소 30일 전에 사전 공지합니다.\n\n'
            '③ 사용자가 변경된 약관에 동의하지 않을 경우 서비스 이용을 중단하고 앱을 삭제할 수 있습니다.',
      ),
    ],
  ),
  _TermsSection(
    title: '제4조. 서비스의 제공',
    icon: Icons.apps_rounded,
    iconColor: Color(0xFF22C55E),
    items: [
      _TermsItem(
        heading: '제공 서비스',
        body: '앱은 사용자에게 다음의 서비스를 제공합니다.\n\n'
            '• 지출·수입 내역 등록, 수정, 삭제\n'
            '• 카테고리별 분류 및 관리\n'
            '• 월별·기간별 예산 설정 및 관리\n'
            '• 지출 통계 및 소비 패턴 분석\n'
            '• 데이터 내보내기 (엑셀/CSV)\n'
            '• 알림 및 리마인더 서비스',
      ),
      _TermsItem(
        heading: '서비스 제공 시간',
        body: '서비스는 연중무휴 24시간 제공됩니다. 단, 시스템 점검, 업데이트, 불가항력적인 사유로 일시적으로 중단될 수 있으며, '
            '이 경우 사전 또는 사후에 공지합니다.',
      ),
      _TermsItem(
        heading: '서비스의 변경 및 중단',
        body: '① 앱은 서비스의 내용, 운영 방법 등을 변경할 수 있으며, 이 경우 변경 내용과 적용일을 사전에 공지합니다.\n\n'
            '② 기술적 사유, 사업상의 이유 등으로 서비스 전부 또는 일부를 중단할 수 있으며, 이 경우 최소 30일 전에 공지합니다.',
      ),
    ],
  ),
  _TermsSection(
    title: '제5조. 사용자의 의무',
    icon: Icons.person_outline_rounded,
    iconColor: Color(0xFFEF4444),
    items: [
      _TermsItem(
        heading: '준수 의무',
        body: '사용자는 다음 행위를 하여서는 안 됩니다.\n\n'
            '① 타인의 정보를 도용하거나 허위 정보를 등록하는 행위\n'
            '② 앱의 저작권 등 지식재산권을 침해하는 행위\n'
            '③ 앱의 서비스를 이용하여 법령 또는 이 약관이 금지하는 행위\n'
            '④ 앱의 서버에 과부하를 일으키거나 서비스 운영을 방해하는 행위\n'
            '⑤ 앱의 소스코드를 역컴파일하거나 분석하려는 시도\n'
            '⑥ 기타 관련 법령에 위배되는 행위',
      ),
      _TermsItem(
        heading: '기기 및 계정 보안',
        body: '사용자는 자신의 기기와 앱 잠금 설정을 스스로 관리할 책임이 있습니다. '
            '기기 분실 또는 잠금 해제로 인해 발생하는 데이터 유출에 대해 앱은 책임을 지지 않습니다.',
      ),
    ],
  ),
  _TermsSection(
    title: '제6조. 데이터 소유권',
    icon: Icons.storage_rounded,
    iconColor: Color(0xFF6C63FF),
    items: [
      _TermsItem(
        heading: '사용자 데이터 소유권',
        body: '사용자가 서비스에 입력한 모든 가계부 데이터(거래 내역, 카테고리, 예산 등)의 소유권은 사용자에게 있습니다. '
            '앱은 사용자의 동의 없이 해당 데이터를 분석, 마케팅, 제3자 제공 등에 활용하지 않습니다.',
      ),
      _TermsItem(
        heading: '로컬 저장 원칙',
        body: '모든 데이터는 사용자의 기기 내 로컬 저장소에만 저장됩니다. '
            '앱 삭제 시 모든 데이터는 즉시 영구 삭제되며, 별도의 서버에 백업되지 않습니다. '
            '중요한 데이터는 반드시 내보내기 기능을 통해 사용자가 직접 백업하시기 바랍니다.',
      ),
      _TermsItem(
        heading: '앱의 지식재산권',
        body: '앱의 디자인, 텍스트, 그래픽, 로고, 아이콘, 소프트웨어 등 서비스를 구성하는 모든 요소에 대한 지식재산권은 앱 운영자에게 있습니다. '
            '사용자는 이를 무단으로 복제, 배포, 수정할 수 없습니다.',
      ),
    ],
  ),
  _TermsSection(
    title: '제7조. 면책 조항',
    icon: Icons.gavel_rounded,
    iconColor: Color(0xFF9CA3AF),
    items: [
      _TermsItem(
        heading: '서비스 중단에 대한 면책',
        body: '앱은 다음의 사유로 서비스가 중단된 경우 책임을 지지 않습니다.\n\n'
            '① 천재지변, 전쟁, 테러 등 불가항력적 사유\n'
            '② 통신 장애, 시스템 오류 등 기술적 문제\n'
            '③ 사용자 기기의 결함 또는 OS 업데이트로 인한 문제\n'
            '④ 제3자의 고의 또는 과실로 인한 서비스 장애',
      ),
      _TermsItem(
        heading: '데이터 손실에 대한 면책',
        body: '앱은 사용자 기기의 분실, 파손, 초기화 등으로 인한 데이터 손실에 대해 책임을 지지 않습니다. '
            '중요한 데이터는 정기적으로 내보내기 기능을 통해 백업하시기 바랍니다.',
      ),
      _TermsItem(
        heading: '정보의 정확성',
        body: '앱이 제공하는 통계, 분석, 예측 정보는 사용자가 입력한 데이터를 기반으로 계산되며, '
            '실제 금융 상황과 다를 수 있습니다. 해당 정보를 중요한 재정 결정의 유일한 근거로 사용하는 것은 권장하지 않습니다.',
      ),
    ],
  ),
  _TermsSection(
    title: '제8조. 서비스 이용 제한',
    icon: Icons.block_rounded,
    iconColor: Color(0xFFEF4444),
    items: [
      _TermsItem(
        heading: '이용 제한 사유',
        body: '앱은 사용자가 다음 행위를 한 경우 서비스 이용을 제한할 수 있습니다.\n\n'
            '① 이 약관의 의무를 위반한 경우\n'
            '② 법령을 위반하거나 공공질서를 해치는 행위를 한 경우\n'
            '③ 앱의 서비스 운영을 방해한 경우',
      ),
      _TermsItem(
        heading: '이용 제한 절차',
        body: '① 이용 제한 전 사전 통지를 원칙으로 합니다.\n\n'
            '② 긴급한 경우 사전 통지 없이 즉시 제한할 수 있으며, 사후에 통지합니다.\n\n'
            '③ 이용 제한에 이의가 있는 사용자는 고객 지원 채널을 통해 이의를 제기할 수 있습니다.',
      ),
    ],
  ),
  _TermsSection(
    title: '제9조. 분쟁 해결',
    icon: Icons.handshake_outlined,
    iconColor: Color(0xFF22C55E),
    items: [
      _TermsItem(
        heading: '준거법 및 관할',
        body: '이 약관의 해석 및 앱과 사용자 간의 분쟁에 대해서는 대한민국 법률을 적용하며, '
            '분쟁이 발생할 경우 민사소송법상의 관할 법원을 제1심 관할 법원으로 합니다.',
      ),
      _TermsItem(
        heading: '분쟁 조정',
        body: '앱과 사용자는 서비스 이용과 관련하여 발생한 분쟁을 원만히 해결하기 위해 '
            '필요한 모든 노력을 기울입니다. 합의가 이루어지지 않을 경우 '
            '소비자분쟁조정위원회 등 관련 기관에 조정을 신청할 수 있습니다.',
      ),
    ],
  ),
  _TermsSection(
    title: '제10조. 기타',
    icon: Icons.more_horiz_rounded,
    iconColor: Color(0xFF3B82F6),
    items: [
      _TermsItem(
        heading: '약관의 해석',
        body: '이 약관에서 정하지 아니한 사항과 이 약관의 해석에 관하여는 관련 법령 및 상관례에 따릅니다.',
      ),
      _TermsItem(
        heading: '조항의 독립성',
        body: '이 약관의 일부 조항이 법령에 의해 무효로 판정되더라도 나머지 조항은 유효하게 존속합니다.',
      ),
      _TermsItem(
        heading: '시행일',
        body: '이 약관은 2026년 1월 1일부터 시행됩니다.\n\n'
            '최초 시행일: 2026년 1월 1일\n'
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
              color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.description_rounded,
                color: Color(0xFF3B82F6), size: 36),
          ),
          const SizedBox(height: 14),
          Text(
            '서비스를 이용해 주셔서 감사합니다',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: context.primaryText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'MoneyLog 서비스를 이용하기 전에\n아래의 이용약관을 확인해 주세요.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: context.secondaryText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
        color: const Color(0xFF3B82F6).withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF3B82F6).withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.info_outline_rounded,
                color: Color(0xFF3B82F6), size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '서비스 이용약관 안내',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.primaryText,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '본 약관은 MoneyLog 앱(이하 \'앱\')이 제공하는 서비스의 이용 조건 및 절차, 사용자와 앱 간의 권리·의무 관계를 규정합니다. 서비스 이용 시 본 약관에 동의한 것으로 간주합니다.',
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
  final _TermsSection section;
  final bool isExpanded;
  final VoidCallback onTap;

  const _SectionTile({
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
          GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: section.iconColor.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(section.icon,
                        color: section.iconColor, size: 20),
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
  final _TermsSection section;

  const _ExpandedContent({required this.section});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Divider(height: 1, color: section.iconColor.withValues(alpha: 0.1)),
        ...section.items.map((item) => _TermsItemTile(
              item: item,
              accentColor: section.iconColor,
              isLast: item == section.items.last,
            )),
      ],
    );
  }
}

class _TermsItemTile extends StatelessWidget {
  final _TermsItem item;
  final Color accentColor;
  final bool isLast;

  const _TermsItemTile({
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
                  color: Color(0xFF3B82F6), size: 20),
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
            '서비스 이용약관에 관한 문의사항은 아래 연락처로 문의해 주세요.',
            style: TextStyle(
              fontSize: 13,
              color: context.secondaryText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          const _ContactRow(
            icon: Icons.email_outlined,
            text: 'terms@moneylog.app',
          ),
          const SizedBox(height: 6),
          const _ContactRow(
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
