import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class UpdateCheckScreen extends StatefulWidget {
  const UpdateCheckScreen({super.key});

  @override
  State<UpdateCheckScreen> createState() => _UpdateCheckScreenState();
}

class _UpdateCheckScreenState extends State<UpdateCheckScreen>
    with SingleTickerProviderStateMixin {
  _CheckState _state = _CheckState.idle;
  late AnimationController _rotateController;

  @override
  void initState() {
    super.initState();
    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
    _startCheck();
  }

  @override
  void dispose() {
    _rotateController.dispose();
    super.dispose();
  }

  Future<void> _startCheck() async {
    setState(() => _state = _CheckState.checking);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _state = _CheckState.upToDate);
  }

  Future<void> _recheck() async {
    setState(() => _state = _CheckState.checking);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _state = _CheckState.upToDate);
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
          '업데이트 확인',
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
            // 상태 카드
            _StatusCard(state: _state, rotateController: _rotateController),

            const SizedBox(height: 16),

            // 현재 버전 정보
            _VersionInfoCard(),

            const SizedBox(height: 16),

            // 최신 버전 변경사항
            _WhatsNewCard(),

            const SizedBox(height: 16),

            // 버전 히스토리
            _VersionHistoryCard(),

            const SizedBox(height: 24),

            // 다시 확인 버튼
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed:
                    _state == _CheckState.checking ? null : _recheck,
                icon: _state == _CheckState.checking
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppTheme.primary,
                        ),
                      )
                    : const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  _state == _CheckState.checking ? '확인 중...' : '다시 확인하기',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  side: BorderSide(
                    color: _state == _CheckState.checking
                        ? AppTheme.primary.withValues(alpha: 0.4)
                        : AppTheme.primary,
                    width: 1.5,
                  ),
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

enum _CheckState { idle, checking, upToDate, updateAvailable }

// ── 상태 카드 ────────────────────────────────────────────────────────

class _StatusCard extends StatelessWidget {
  final _CheckState state;
  final AnimationController rotateController;

  const _StatusCard({required this.state, required this.rotateController});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: state == _CheckState.checking
          ? _CheckingCard(controller: rotateController)
          : state == _CheckState.updateAvailable
              ? const _UpdateAvailableCard()
              : const _UpToDateCard(),
    );
  }
}

class _CheckingCard extends StatelessWidget {
  final AnimationController controller;
  const _CheckingCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          RotationTransition(
            turns: controller,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.refresh_rounded,
                  color: AppTheme.primary, size: 34),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '업데이트 확인 중...',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: context.primaryText,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '최신 버전과 비교하고 있습니다.',
            style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: const LinearProgressIndicator(
              backgroundColor: Color(0xFFE5E7EB),
              color: AppTheme.primary,
              minHeight: 4,
            ),
          ),
        ],
      ),
    );
  }
}

class _UpToDateCard extends StatelessWidget {
  const _UpToDateCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: const Color(0xFF22C55E).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle_rounded,
                color: Color(0xFF22C55E), size: 40),
          ),
          const SizedBox(height: 16),
          Text(
            '최신 버전입니다',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: context.primaryText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'MoneyLog 1.0.0이 현재 사용 가능한\n최신 버전입니다.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: context.secondaryText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF22C55E).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: const Color(0xFF22C55E).withValues(alpha: 0.2)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_rounded,
                    size: 14, color: Color(0xFF22C55E)),
                SizedBox(width: 5),
                Text(
                  '최신 버전 사용 중',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF22C55E),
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

class _UpdateAvailableCard extends StatelessWidget {
  const _UpdateAvailableCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.system_update_rounded,
                color: AppTheme.primary, size: 38),
          ),
          const SizedBox(height: 16),
          Text(
            '업데이트가 있습니다',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: context.primaryText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '새로운 버전 1.1.0이 출시되었습니다.\n지금 업데이트하세요.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: context.secondaryText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 160,
            child: FilledButton(
              onPressed: () {},
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                '지금 업데이트',
                style:
                    TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 현재 버전 정보 카드 ──────────────────────────────────────────────

class _VersionInfoCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Text(
              '버전 정보',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: context.primaryText,
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          _InfoRow(
            label: '현재 버전',
            value: '1.0.0',
            valueColor: AppTheme.textPrimary,
          ),
          const Divider(height: 1, indent: 16, color: Color(0xFFF3F4F6)),
          _InfoRow(
            label: '최신 버전',
            value: '1.0.0',
            valueColor: const Color(0xFF22C55E),
            valueSuffix: ' (최신)',
          ),
          const Divider(height: 1, indent: 16, color: Color(0xFFF3F4F6)),
          _InfoRow(
            label: '출시일',
            value: '2026.01.01',
            valueColor: AppTheme.textSecondary,
          ),
          const Divider(height: 1, indent: 16, color: Color(0xFFF3F4F6)),
          _InfoRow(
            label: '마지막 확인',
            value: '방금 전',
            valueColor: AppTheme.textSecondary,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final String? valueSuffix;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.valueColor,
    this.valueSuffix,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: context.secondaryText,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
          if (valueSuffix != null)
            Text(
              valueSuffix!,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF22C55E),
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
    );
  }
}

// ── 새 기능 카드 ─────────────────────────────────────────────────────

class _WhatsNewCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Text(
                  '현재 버전의 새 기능',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.primaryText,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'v1.0.0',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          ..._whatsNew.map((item) => _WhatsNewItem(item: item)),
        ],
      ),
    );
  }
}

const List<_NewFeature> _whatsNew = [
  _NewFeature(
    icon: Icons.savings_rounded,
    color: Color(0xFF5B6BF8),
    title: '앱 최초 출시',
    description: '개인 가계부 MoneyLog의 첫 번째 버전입니다.',
  ),
  _NewFeature(
    icon: Icons.bar_chart_rounded,
    color: Color(0xFF22C55E),
    title: '지출 통계 및 차트',
    description: '카테고리별·월별 지출을 차트로 한눈에 확인할 수 있습니다.',
  ),
  _NewFeature(
    icon: Icons.account_balance_wallet_rounded,
    color: Color(0xFF3B82F6),
    title: '예산 관리',
    description: '카테고리별 예산을 설정하고 초과 여부를 실시간으로 확인합니다.',
  ),
  _NewFeature(
    icon: Icons.download_rounded,
    color: Color(0xFFF59E0B),
    title: '엑셀 내보내기',
    description: '가계부 데이터를 엑셀 파일로 내보내 보관할 수 있습니다.',
  ),
  _NewFeature(
    icon: Icons.search_rounded,
    color: Color(0xFFA855F7),
    title: '내역 검색',
    description: '키워드, 카테고리, 날짜 범위로 내역을 빠르게 검색합니다.',
  ),
];

class _NewFeature {
  final IconData icon;
  final Color color;
  final String title;
  final String description;

  const _NewFeature({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });
}

class _WhatsNewItem extends StatelessWidget {
  final _NewFeature item;
  const _WhatsNewItem({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(item.icon, color: item.color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.primaryText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.description,
                  style: TextStyle(
                    fontSize: 12,
                    color: context.secondaryText,
                    height: 1.4,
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

// ── 버전 히스토리 카드 ───────────────────────────────────────────────

class _VersionHistoryCard extends StatefulWidget {
  @override
  State<_VersionHistoryCard> createState() => _VersionHistoryCardState();
}

class _VersionHistoryCardState extends State<_VersionHistoryCard> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final visible =
        _showAll ? _versionHistory : _versionHistory.take(2).toList();

    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Text(
              '버전 히스토리',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: context.primaryText,
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),

          ...visible.map((v) => _VersionHistoryItem(
                version: v,
                isLast: v == visible.last && (!_showAll || v == _versionHistory.last),
              )),

          if (_versionHistory.length > 2)
            GestureDetector(
              onTap: () => setState(() => _showAll = !_showAll),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _showAll ? '접기' : '이전 버전 모두 보기',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      AnimatedRotation(
                        turns: _showAll ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(Icons.keyboard_arrow_down_rounded,
                            color: AppTheme.primary, size: 18),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _VersionEntry {
  final String version;
  final String date;
  final bool isCurrent;
  final List<String> changes;

  const _VersionEntry({
    required this.version,
    required this.date,
    this.isCurrent = false,
    required this.changes,
  });
}

const List<_VersionEntry> _versionHistory = [
  _VersionEntry(
    version: '1.0.0',
    date: '2026.01.01',
    isCurrent: true,
    changes: [
      '앱 최초 출시',
      '수입·지출 내역 등록 및 관리',
      '카테고리별 예산 설정',
      '월별 통계 차트 제공',
      '엑셀 데이터 내보내기',
    ],
  ),
];

class _VersionHistoryItem extends StatelessWidget {
  final _VersionEntry version;
  final bool isLast;

  const _VersionHistoryItem({
    required this.version,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 14, 16, isLast ? 14 : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'v${version.version}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: context.primaryText,
                ),
              ),
              const SizedBox(width: 8),
              if (version.isCurrent)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF22C55E).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    '현재',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF22C55E),
                    ),
                  ),
                ),
              const Spacer(),
              Text(
                version.date,
                style: TextStyle(
                  fontSize: 12,
                  color: context.secondaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...version.changes.map((c) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 5),
                      child: CircleAvatar(
                        radius: 2.5,
                        backgroundColor: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        c,
                        style: TextStyle(
                          fontSize: 13,
                          color: context.secondaryText,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
          if (!isLast)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Divider(height: 1, color: Color(0xFFF3F4F6)),
            ),
        ],
      ),
    );
  }
}
