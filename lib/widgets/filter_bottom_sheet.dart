import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FilterState {
  final String type;
  final String period;
  final DateTime? startDate;
  final DateTime? endDate;
  final Set<String> categories;

  const FilterState({
    this.type = '전체',
    this.period = '이번 달',
    this.startDate,
    this.endDate,
    this.categories = const {},
  });

  FilterState copyWith({
    String? type,
    String? period,
    DateTime? startDate,
    DateTime? endDate,
    Set<String>? categories,
    bool clearDates = false,
  }) {
    return FilterState(
      type: type ?? this.type,
      period: period ?? this.period,
      startDate: clearDates ? null : (startDate ?? this.startDate),
      endDate: clearDates ? null : (endDate ?? this.endDate),
      categories: categories ?? this.categories,
    );
  }

  static const FilterState initial = FilterState();
}

void showFilterSheet(BuildContext context, FilterState current,
    ValueChanged<FilterState> onApply) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.cardColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _FilterSheet(current: current, onApply: onApply),
  );
}

class _FilterSheet extends StatefulWidget {
  final FilterState current;
  final ValueChanged<FilterState> onApply;

  const _FilterSheet({required this.current, required this.onApply});

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late FilterState _state;

  static const _types = ['전체', '수입', '지출'];
  static const _periods = ['전체', '이번 달', '저번 달', '직접 선택'];

  static const _categories = [
    _Cat('식비', Icons.ramen_dining_rounded),
    _Cat('카페', Icons.local_cafe_rounded),
    _Cat('교통', Icons.directions_bus_rounded),
    _Cat('문화', Icons.desktop_mac_rounded),
    _Cat('통신', Icons.phone_in_talk_rounded),
    _Cat('보험', Icons.description_rounded),
    _Cat('기타', Icons.more_horiz_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _state = widget.current;
  }

  void _reset() => setState(() => _state = const FilterState(
        type: '전체',
        period: '전체',
        categories: {},
      ));

  void _toggleCategory(String name) {
    final next = Set<String>.from(_state.categories);
    if (next.contains(name)) {
      next.remove(name);
    } else {
      next.add(name);
    }
    setState(() => _state = _state.copyWith(categories: next));
  }

  Future<void> _pickDate(bool isStart) async {
    final now = DateTime.now();
    final initial = isStart
        ? (_state.startDate ?? now)
        : (_state.endDate ?? now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: const Locale('ko'),
    );
    if (picked == null) return;
    setState(() {
      _state = isStart
          ? _state.copyWith(startDate: picked)
          : _state.copyWith(endDate: picked);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomPad),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 드래그 핸들
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          // 헤더
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '필터',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: context.primaryText,
                  ),
                ),
                _ResetButton(onTap: _reset),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppTheme.divider),
          const SizedBox(height: 20),
          // 구분
          _Section(
            title: '구분',
            child: _ChipRow(
              items: _types,
              selected: _state.type,
              onSelect: (v) => setState(() => _state = _state.copyWith(type: v)),
            ),
          ),
          const SizedBox(height: 24),
          // 기간
          _Section(
            title: '기간',
            child: Column(
              children: [
                _ChipRow(
                  items: _periods,
                  selected: _state.period,
                  onSelect: (v) => setState(
                      () => _state = _state.copyWith(period: v, clearDates: v != '직접 선택')),
                ),
                if (_state.period == '직접 선택') ...[
                  const SizedBox(height: 12),
                  _DateRangeRow(
                    startDate: _state.startDate,
                    endDate: _state.endDate,
                    onStartTap: () => _pickDate(true),
                    onEndTap: () => _pickDate(false),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          // 카테고리
          _Section(
            title: '카테고리',
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _categories.map((cat) {
                final selected = _state.categories.contains(cat.name);
                return _CategoryChip(
                  cat: cat,
                  selected: selected,
                  onTap: () => _toggleCategory(cat.name),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 28),
          // 적용 버튼
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  widget.onApply(_state);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  '필터 적용',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 섹션 래퍼 ──────────────────────────────────────────────────────────

class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: context.primaryText,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

// ── 가로 칩 행 ─────────────────────────────────────────────────────────

class _ChipRow extends StatelessWidget {
  final List<String> items;
  final String selected;
  final ValueChanged<String> onSelect;

  const _ChipRow({
    required this.items,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: items.map((item) {
        final isSelected = item == selected;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => onSelect(item),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primary : const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                item,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.white : AppTheme.textPrimary,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── 날짜 범위 행 ───────────────────────────────────────────────────────

class _DateRangeRow extends StatelessWidget {
  final DateTime? startDate;
  final DateTime? endDate;
  final VoidCallback onStartTap;
  final VoidCallback onEndTap;

  const _DateRangeRow({
    required this.startDate,
    required this.endDate,
    required this.onStartTap,
    required this.onEndTap,
  });

  String _fmt(DateTime? d) {
    if (d == null) return 'YYYY.MM.DD';
    return '${d.year}.${d.month.toString().padLeft(2, '0')}.${d.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: context.dividerColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onStartTap,
            child: Text(
              _fmt(startDate),
              style: TextStyle(
                fontSize: 14,
                color: startDate != null
                    ? AppTheme.textPrimary
                    : AppTheme.textSecondary,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Text('~',
                style: TextStyle(color: context.secondaryText, fontSize: 14)),
          ),
          Expanded(
            child: GestureDetector(
              onTap: onEndTap,
              child: Text(
                _fmt(endDate),
                style: TextStyle(
                  fontSize: 14,
                  color: endDate != null
                      ? AppTheme.textPrimary
                      : AppTheme.textSecondary,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: onEndTap,
            child: const Icon(Icons.calendar_today_rounded,
                size: 18, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ── 초기화 버튼 (hover 효과) ───────────────────────────────────────────

class _ResetButton extends StatefulWidget {
  final VoidCallback onTap;
  const _ResetButton({required this.onTap});

  @override
  State<_ResetButton> createState() => _ResetButtonState();
}

class _ResetButtonState extends State<_ResetButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: _hovered ? AppTheme.background : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '초기화',
            style: TextStyle(
              fontSize: 14,
              color: context.secondaryText,
            ),
          ),
        ),
      ),
    );
  }
}

// ── 카테고리 칩 ────────────────────────────────────────────────────────

class _Cat {
  final String name;
  final IconData icon;
  const _Cat(this.name, this.icon);
}

class _CategoryChip extends StatelessWidget {
  final _Cat cat;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.cat,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: selected ? AppTheme.primary : const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              cat.icon,
              size: 20,
              color: selected ? Colors.white : AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            cat.name,
            style: TextStyle(
              fontSize: 11,
              color: selected ? AppTheme.primary : AppTheme.textSecondary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
