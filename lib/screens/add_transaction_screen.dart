import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';

enum TransactionType { expense, income }

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  static const _expenseAccent = Color(0xFFFF6B6B);
  static const _incomeAccent = Color(0xFF4CAF50);

  TransactionType _type = TransactionType.expense;
  String _amountStr = '';
  int? _selectedQuickIndex;
  String? _etcCategoryLabel;
  late DateTime _selectedDate;
  late int _calYear;
  late int _calMonth;
  bool _showCalendar = false;
  final _memoController = TextEditingController();

  Color get _accent =>
      _type == TransactionType.expense ? _expenseAccent : _incomeAccent;

  static const _quickCategories = [
    _QuickCat(icon: Icons.restaurant_rounded, label: '식비'),
    _QuickCat(icon: Icons.directions_bus_rounded, label: '교통'),
    _QuickCat(icon: Icons.shopping_bag_rounded, label: '쇼핑'),
    _QuickCat(icon: Icons.home_rounded, label: '생활'),
    _QuickCat(icon: Icons.health_and_safety_rounded, label: '보험'),
    _QuickCat(icon: Icons.coffee_rounded, label: '카페'),
    _QuickCat(icon: Icons.grid_view_rounded, label: '기타'),
  ];

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _calYear = _selectedDate.year;
    _calMonth = _selectedDate.month;
  }

  @override
  void dispose() {
    _memoController.dispose();
    super.dispose();
  }

  void _handleNumpad(String key) {
    setState(() {
      if (key == 'back') {
        if (_amountStr.isNotEmpty) {
          _amountStr = _amountStr.substring(0, _amountStr.length - 1);
        }
      } else {
        if (_amountStr.length < 10) _amountStr += key;
      }
    });
  }

  String get _displayAmount {
    if (_amountStr.isEmpty) return '';
    final n = int.tryParse(_amountStr) ?? 0;
    return NumberFormat('#,###').format(n);
  }

  String _formatDate(DateTime d) {
    const wd = ['월', '화', '수', '목', '금', '토', '일'];
    return '${d.year}년 ${d.month}월 ${d.day}일 (${wd[d.weekday - 1]})';
  }

  void _onCategoryTap(int index) {
    if (index == 6) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => _CategoryPickerSheet(
          isExpense: _type == TransactionType.expense,
          accent: _accent,
          onSelected: (label) => setState(() {
            _selectedQuickIndex = 6;
            _etcCategoryLabel = label;
          }),
        ),
      );
    } else {
      setState(() {
        _selectedQuickIndex = index;
        _etcCategoryLabel = null;
      });
    }
  }

  void _save() => Navigator.pop(context);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          '내역 추가',
          style: TextStyle(
              color: Colors.black87, fontSize: 17, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('저장',
                style: TextStyle(
                    color: Colors.black87,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 지출 / 수입 탭
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Row(
              children: [
                _TypeTab(
                  label: '지출',
                  selected: _type == TransactionType.expense,
                  accent: _expenseAccent,
                  onTap: () => setState(() => _type = TransactionType.expense),
                ),
                const SizedBox(width: 8),
                _TypeTab(
                  label: '수입',
                  selected: _type == TransactionType.income,
                  accent: _incomeAccent,
                  onTap: () => setState(() => _type = TransactionType.income),
                ),
              ],
            ),
          ),

          // 금액 레이블
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 20, 24, 6),
            child: Text('금액',
                style: TextStyle(fontSize: 13, color: Colors.black54)),
          ),

          // 금액 표시
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _amountStr.isEmpty ? '금액 입력' : _displayAmount,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: _amountStr.isEmpty
                          ? const Color(0xFFCCCCCC)
                          : Colors.black87,
                    ),
                  ),
                ),
                if (_amountStr.isNotEmpty)
                  GestureDetector(
                    onTap: () => setState(() => _amountStr = ''),
                    child: const Icon(Icons.close,
                        color: Colors.black38, size: 20),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 숫자 키패드
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: _Numpad(onKey: _handleNumpad),
          ),

          // 캘린더 or 카테고리/날짜/메모
          Expanded(
            child: _showCalendar
                ? _CalendarSection(
                    accent: _accent,
                    year: _calYear,
                    month: _calMonth,
                    selected: _selectedDate,
                    onMonthNav: (y, m) =>
                        setState(() {
                          _calYear = y;
                          _calMonth = m;
                        }),
                    onDatePick: (d) =>
                        setState(() => _selectedDate = d),
                    onConfirm: () =>
                        setState(() => _showCalendar = false),
                  )
                : SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),

                        // 카테고리
                        const Padding(
                          padding: EdgeInsets.fromLTRB(24, 0, 24, 12),
                          child: Text('카테고리',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87)),
                        ),
                        SizedBox(
                          height: 80,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding:
                                const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: _quickCategories.length,
                            itemBuilder: (_, i) {
                              final cat = _quickCategories[i];
                              final sel = _selectedQuickIndex == i;
                              final isEtcSelected =
                                  sel && i == 6 && _etcCategoryLabel != null;
                              return GestureDetector(
                                onTap: () => _onCategoryTap(i),
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 14),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 50,
                                        height: 50,
                                        decoration: BoxDecoration(
                                          color: sel
                                              ? _accent
                                              : const Color(0xFFF2F2F2),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          cat.icon,
                                          size: 22,
                                          color: sel
                                              ? Colors.white
                                              : Colors.black45,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        isEtcSelected
                                            ? _etcCategoryLabel!
                                                .split(' · ')
                                                .last
                                            : cat.label,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: sel
                                              ? _accent
                                              : Colors.black45,
                                          fontWeight: sel
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        // 날짜
                        const Padding(
                          padding: EdgeInsets.fromLTRB(24, 20, 24, 10),
                          child: Text('날짜',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87)),
                        ),
                        GestureDetector(
                          onTap: () => setState(() {
                            _calYear = _selectedDate.year;
                            _calMonth = _selectedDate.month;
                            _showCalendar = true;
                          }),
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 24),
                            child: Row(
                              children: [
                                Icon(Icons.calendar_today_rounded,
                                    size: 17, color: _accent),
                                const SizedBox(width: 8),
                                Text(
                                  _formatDate(_selectedDate),
                                  style: TextStyle(
                                      fontSize: 15,
                                      color: _accent,
                                      fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // 메모
                        const Padding(
                          padding: EdgeInsets.fromLTRB(24, 20, 24, 10),
                          child: Text('메모',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87)),
                        ),
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 24),
                          child: TextField(
                            controller: _memoController,
                            style: const TextStyle(
                                fontSize: 14, color: Colors.black87),
                            decoration: const InputDecoration(
                              hintText: '내용을 입력하시오.',
                              hintStyle: TextStyle(
                                  color: Colors.black38, fontSize: 14),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ── 퀵 카테고리 데이터 ─────────────────────────────────────────────────

class _QuickCat {
  final IconData icon;
  final String label;
  const _QuickCat({required this.icon, required this.label});
}

// ── 타입 탭 ────────────────────────────────────────────────────────────

class _TypeTab extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _TypeTab({
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? accent : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? accent : const Color(0xFFDDDDDD),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black45,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}

// ── 숫자 키패드 ────────────────────────────────────────────────────────

class _Numpad extends StatelessWidget {
  final ValueChanged<String> onKey;
  const _Numpad({required this.onKey});

  static const _keys = [
    '1', '2', '3',
    '4', '5', '6',
    '7', '8', '9',
    '',  '0', 'back',
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 2.4,
      children: _keys.map((k) {
        if (k.isEmpty) {
          return const DecoratedBox(
            decoration: BoxDecoration(
              color: Color(0xFFEEEEEE),
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
          );
        }
        return GestureDetector(
          onTap: () => onKey(k),
          child: Container(
            decoration: BoxDecoration(
              color: k == 'back'
                  ? const Color(0xFFEEEEEE)
                  : const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: k == 'back'
                  ? const Icon(Icons.backspace_outlined,
                      size: 20, color: Colors.black54)
                  : Text(k,
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87)),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── 캘린더 섹션 ────────────────────────────────────────────────────────

class _CalendarSection extends StatelessWidget {
  final Color accent;
  final int year;
  final int month;
  final DateTime selected;
  final void Function(int y, int m) onMonthNav;
  final ValueChanged<DateTime> onDatePick;
  final VoidCallback onConfirm;

  const _CalendarSection({
    required this.accent,
    required this.year,
    required this.month,
    required this.selected,
    required this.onMonthNav,
    required this.onDatePick,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 구분선
        Container(height: 2.5, color: accent),

        // 월 네비게이션 + 완료 버튼
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, size: 22),
                color: Colors.black54,
                onPressed: () {
                  int y = year, m = month - 1;
                  if (m < 1) { m = 12; y--; }
                  onMonthNav(y, m);
                },
              ),
              Expanded(
                child: Center(
                  child: Text(
                    '$year년 $month월',
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, size: 22),
                color: Colors.black54,
                onPressed: () {
                  int y = year, m = month + 1;
                  if (m > 12) { m = 1; y++; }
                  onMonthNav(y, m);
                },
              ),
              TextButton(
                onPressed: onConfirm,
                child: Text('완료',
                    style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w700,
                        fontSize: 15)),
              ),
            ],
          ),
        ),

        // 요일 헤더
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                .map((d) => Expanded(
                      child: Center(
                        child: Text(d,
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Colors.black38)),
                      ),
                    ))
                .toList(),
          ),
        ),

        const SizedBox(height: 6),

        // 날짜 그리드
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: _DateGrid(
              year: year,
              month: month,
              selected: selected,
              accent: accent,
              onDatePick: onDatePick,
            ),
          ),
        ),
      ],
    );
  }
}

class _DateGrid extends StatelessWidget {
  final int year;
  final int month;
  final DateTime selected;
  final Color accent;
  final ValueChanged<DateTime> onDatePick;

  const _DateGrid({
    required this.year,
    required this.month,
    required this.selected,
    required this.accent,
    required this.onDatePick,
  });

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final startOffset = firstDay.weekday % 7; // Sun=0

    final cells = <int?>[
      ...List.filled(startOffset, null),
      ...List.generate(daysInMonth, (i) => i + 1),
    ];
    while (cells.length % 7 != 0) cells.add(null);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 2,
        crossAxisSpacing: 0,
        childAspectRatio: 1,
      ),
      itemCount: cells.length,
      itemBuilder: (_, i) {
        final day = cells[i];
        if (day == null) return const SizedBox.shrink();

        final date = DateTime(year, month, day);
        final isSel = date.year == selected.year &&
            date.month == selected.month &&
            date.day == selected.day;

        return GestureDetector(
          onTap: () => onDatePick(date),
          child: Center(
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: isSel ? accent : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$day',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight:
                        isSel ? FontWeight.w700 : FontWeight.w400,
                    color: isSel ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── 카테고리 대분류/중분류 피커 ────────────────────────────────────────

class _MajorCat {
  final String name;
  final IconData icon;
  final List<String> subs;
  const _MajorCat({required this.name, required this.icon, required this.subs});
}

const _expenseMajorCats = [
  _MajorCat(
    name: '식비', icon: Icons.restaurant_rounded,
    subs: ['외식', '배달음식', '마트/슈퍼', '편의점', '카페/음료', '술/유흥', '회식'],
  ),
  _MajorCat(
    name: '교통', icon: Icons.directions_bus_rounded,
    subs: ['지하철/버스', '택시', '주유', '주차', 'KTX/항공', '렌터카'],
  ),
  _MajorCat(
    name: '쇼핑', icon: Icons.shopping_bag_rounded,
    subs: ['의류/패션', '신발/잡화', '전자기기', '생활용품', '화장품/뷰티', '온라인쇼핑'],
  ),
  _MajorCat(
    name: '생활', icon: Icons.home_rounded,
    subs: ['월세/관리비', '통신비', '전기세', '가스비', '수도비', '청소/세탁'],
  ),
  _MajorCat(
    name: '의료/건강', icon: Icons.local_hospital_rounded,
    subs: ['병원', '약국', '헬스장', '보험료', '안경/콘택트'],
  ),
  _MajorCat(
    name: '교육', icon: Icons.school_rounded,
    subs: ['학원', '도서/교재', '구독서비스', '자격증'],
  ),
  _MajorCat(
    name: '문화/여가', icon: Icons.movie_rounded,
    subs: ['영화/공연', '여행', '스포츠', '게임'],
  ),
  _MajorCat(
    name: '경조사', icon: Icons.card_giftcard_rounded,
    subs: ['결혼/돌잔치', '장례', '선물', '기부'],
  ),
];

const _incomeMajorCats = [
  _MajorCat(
    name: '근로소득', icon: Icons.work_rounded,
    subs: ['급여', '부업/알바', '상여금/성과급', '퇴직금'],
  ),
  _MajorCat(
    name: '사업소득', icon: Icons.business_rounded,
    subs: ['매출', '프리랜서', '강의료'],
  ),
  _MajorCat(
    name: '금융소득', icon: Icons.account_balance_rounded,
    subs: ['이자수입', '배당금', '투자수익'],
  ),
  _MajorCat(
    name: '기타수입', icon: Icons.more_horiz_rounded,
    subs: ['용돈', '환급/캐시백', '보험금', '경품/상금'],
  ),
];

class _CategoryPickerSheet extends StatefulWidget {
  final bool isExpense;
  final Color accent;
  final ValueChanged<String> onSelected;

  const _CategoryPickerSheet({
    required this.isExpense,
    required this.accent,
    required this.onSelected,
  });

  @override
  State<_CategoryPickerSheet> createState() => _CategoryPickerSheetState();
}

class _CategoryPickerSheetState extends State<_CategoryPickerSheet> {
  int _majorIndex = 0;

  List<_MajorCat> get _cats =>
      widget.isExpense ? _expenseMajorCats : _incomeMajorCats;

  @override
  Widget build(BuildContext context) {
    final cats = _cats;
    final subs = cats[_majorIndex].subs;

    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // 핸들
          const SizedBox(height: 12),
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFDDDDDD),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // 헤더
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 8, 12),
            child: Row(
              children: [
                const Text('카테고리 선택',
                    style: TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w700)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.black54),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),

          // 대분류 | 중분류 2열
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 대분류 목록
                SizedBox(
                  width: 115,
                  child: ListView.builder(
                    itemCount: cats.length,
                    itemBuilder: (_, i) {
                      final isSel = i == _majorIndex;
                      return GestureDetector(
                        onTap: () => setState(() => _majorIndex = i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          color: isSel
                              ? widget.accent.withValues(alpha: 0.08)
                              : Colors.transparent,
                          child: Row(
                            children: [
                              if (isSel)
                                Container(
                                  width: 3,
                                  height: 14,
                                  margin: const EdgeInsets.only(right: 8),
                                  decoration: BoxDecoration(
                                    color: widget.accent,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              Expanded(
                                child: Text(
                                  cats[i].name,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isSel
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                    color: isSel
                                        ? widget.accent
                                        : Colors.black54,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // 세로 구분선
                Container(
                    width: 1, color: const Color(0xFFEEEEEE)),

                // 중분류 그리드
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 2.0,
                    ),
                    itemCount: subs.length,
                    itemBuilder: (_, i) {
                      return GestureDetector(
                        onTap: () {
                          widget.onSelected(
                              '${cats[_majorIndex].name} · ${subs[i]}');
                          Navigator.pop(context);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              subs[i],
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.black87),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      );
                    },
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
