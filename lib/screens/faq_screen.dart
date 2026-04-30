import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  String _selectedTag = '전체';
  String _query = '';
  final _searchCtrl = TextEditingController();

  static const _tags = ['전체', '기본 사용', '데이터', '알림', '예산', '기타'];

  static const _faqs = [
    _FaqItem(
      tag: '기본 사용',
      q: '지출 내역은 어떻게 추가하나요?',
      a: '하단 + 버튼을 탭하거나 홈 화면의 빠른 입력 버튼을 통해 지출을 추가할 수 있습니다. 금액, 카테고리, 메모를 입력한 뒤 저장하세요.',
    ),
    _FaqItem(
      tag: '기본 사용',
      q: '지출 내역을 수정하거나 삭제하려면?',
      a: '내역 화면에서 수정하려는 항목을 탭하면 상세 화면이 열립니다. 상세 화면 우측 상단의 편집 아이콘을 통해 수정하거나, 삭제 버튼으로 삭제할 수 있습니다.',
    ),
    _FaqItem(
      tag: '기본 사용',
      q: '카테고리를 직접 만들 수 있나요?',
      a: '설정 > 카테고리 관리에서 원하는 이름과 색상으로 카테고리를 자유롭게 추가·편집·삭제할 수 있습니다.',
    ),
    _FaqItem(
      tag: '데이터',
      q: '데이터가 삭제되면 복구할 수 있나요?',
      a: '현재 버전에서는 삭제된 데이터를 복구하는 기능이 제공되지 않습니다. 설정 > 데이터 관리에서 정기적으로 백업을 권장합니다.',
    ),
    _FaqItem(
      tag: '데이터',
      q: '엑셀로 내보내기가 가능한가요?',
      a: '설정 > 데이터 관리 > 내보내기를 통해 지출 내역을 엑셀(.xlsx) 형식으로 내보낼 수 있습니다.',
    ),
    _FaqItem(
      tag: '데이터',
      q: '다른 기기로 데이터를 옮기려면?',
      a: '설정 > 데이터 관리에서 백업 파일을 내보낸 후 새 기기에서 불러오기 기능을 사용하세요. 현재 클라우드 동기화는 지원되지 않습니다.',
    ),
    _FaqItem(
      tag: '알림',
      q: '알림이 오지 않아요.',
      a: '기기 설정 > 앱 > MoneyLog에서 알림 권한이 허용되어 있는지 확인하세요. 앱 내 설정 > 알림 설정에서 각 항목의 스위치도 켜져 있어야 합니다.',
    ),
    _FaqItem(
      tag: '알림',
      q: '알림 시간을 변경하고 싶어요.',
      a: '설정 > 알림 설정 > 지출 기록 알림 항목을 탭하면 알림 시간을 분 단위로 설정할 수 있습니다.',
    ),
    _FaqItem(
      tag: '예산',
      q: '예산을 초과하면 어떻게 되나요?',
      a: '예산 경고 알림이 설정된 경우, 설정한 퍼센트에 도달하면 알림을 보내드립니다. 홈 화면의 예산 카드에서도 현재 지출 비율을 확인할 수 있습니다.',
    ),
    _FaqItem(
      tag: '예산',
      q: '카테고리별 예산 설정이 가능한가요?',
      a: '설정 > 예산 설정에서 전체 예산 및 카테고리별 예산을 개별적으로 설정할 수 있습니다.',
    ),
    _FaqItem(
      tag: '기타',
      q: '앱은 무료인가요?',
      a: 'MoneyLog는 완전 무료 앱입니다. 광고 없이 모든 기능을 자유롭게 사용하실 수 있습니다.',
    ),
    _FaqItem(
      tag: '기타',
      q: '다크 모드를 지원하나요?',
      a: '네, 지원합니다. 설정 > 테마에서 라이트 / 다크 / 시스템 기본값 중 선택할 수 있습니다.',
    ),
  ];

  List<_FaqItem> get _filtered {
    return _faqs.where((f) {
      final matchTag = _selectedTag == '전체' || f.tag == _selectedTag;
      final matchQuery = _query.isEmpty ||
          f.q.contains(_query) ||
          f.a.contains(_query);
      return matchTag && matchQuery;
    }).toList();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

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
        title: Text('자주 묻는 질문',
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: context.primaryText)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 검색바
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: context.cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.dividerColor),
              ),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v),
                style: TextStyle(fontSize: 14, color: context.primaryText),
                decoration: InputDecoration(
                  hintText: '궁금한 내용을 검색해보세요.',
                  hintStyle:
                      TextStyle(fontSize: 14, color: context.secondaryText),
                  prefixIcon: Icon(Icons.search_rounded,
                      color: context.secondaryText, size: 20),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.close_rounded,
                              color: context.secondaryText, size: 18),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 13),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // 태그 필터
          SizedBox(
            height: 36,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: _tags.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final sel = _tags[i] == _selectedTag;
                return GestureDetector(
                  onTap: () => setState(() => _selectedTag = _tags[i]),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel ? AppTheme.primary : context.cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: sel ? AppTheme.primary : context.dividerColor,
                      ),
                    ),
                    child: Text(
                      _tags[i],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: sel ? Colors.white : context.secondaryText,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          // 결과 카운트
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  '총 ${filtered.length}개의 질문',
                  style: TextStyle(
                      fontSize: 13, color: context.secondaryText),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // FAQ 목록
          Expanded(
            child: filtered.isEmpty
                ? _buildEmpty()
                : ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) => _FaqTile(item: filtered[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_rounded,
              size: 52, color: context.secondaryText),
          const SizedBox(height: 12),
          Text('검색 결과가 없어요.',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: context.primaryText)),
          const SizedBox(height: 6),
          Text('다른 키워드로 검색하거나\n문의하기를 이용해 주세요.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 13,
                  color: context.secondaryText,
                  height: 1.6)),
        ],
      ),
    );
  }
}

// ── FAQ 데이터 ─────────────────────────────────────────────────────────

class _FaqItem {
  final String tag;
  final String q;
  final String a;
  const _FaqItem({required this.tag, required this.q, required this.a});
}

// ── FAQ 타일 (확장형) ───────────────────────────────────────────────────

class _FaqTile extends StatefulWidget {
  final _FaqItem item;
  const _FaqTile({required this.item});

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _expand;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 250));
    _expand = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _open = !_open);
    _open ? _ctrl.forward() : _ctrl.reverse();
  }

  static const _tagColors = {
    '기본 사용': Color(0xFF5B6BF8),
    '데이터': Color(0xFF3B82F6),
    '알림': Color(0xFFF59E0B),
    '예산': Color(0xFF22C55E),
    '기타': Color(0xFF9CA3AF),
  };

  @override
  Widget build(BuildContext context) {
    final tagColor =
        _tagColors[widget.item.tag] ?? const Color(0xFF9CA3AF);

    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: _open
            ? Border.all(
                color: AppTheme.primary.withValues(alpha: 0.3))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: _toggle,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Q 뱃지
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text('Q',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primary)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: tagColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(widget.item.tag,
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: tagColor)),
                        ),
                        const SizedBox(height: 6),
                        Text(widget.item.q,
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: context.primaryText,
                                height: 1.4)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  RotationTransition(
                    turns:
                        Tween(begin: 0.0, end: 0.5).animate(_expand),
                    child: Icon(Icons.keyboard_arrow_down_rounded,
                        color: context.secondaryText, size: 22),
                  ),
                ],
              ),
            ),
          ),
          SizeTransition(
            sizeFactor: _expand,
            child: Column(
              children: [
                Divider(
                    height: 1,
                    color: AppTheme.primary.withValues(alpha: 0.15)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: const Color(0xFF22C55E)
                              .withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text('A',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF22C55E))),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(widget.item.a,
                            style: TextStyle(
                                fontSize: 13,
                                color: context.secondaryText,
                                height: 1.6)),
                      ),
                    ],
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
