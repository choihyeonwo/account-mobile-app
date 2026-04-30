import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ── 카테고리 데이터 모델 ───────────────────────────────────────────────

class CatData {
  String name;
  IconData icon;
  Color color;

  CatData({required this.name, required this.icon, required this.color});
}

// ── 선택 가능한 아이콘 / 색상 목록 ────────────────────────────────────

const _pickableExpenseIcons = [
  Icons.restaurant_rounded,
  Icons.directions_bus_rounded,
  Icons.shopping_bag_rounded,
  Icons.home_rounded,
  Icons.coffee_rounded,
  Icons.local_hospital_rounded,
  Icons.school_rounded,
  Icons.movie_rounded,
  Icons.card_giftcard_rounded,
  Icons.work_rounded,
  Icons.account_balance_rounded,
  Icons.fitness_center_rounded,
  Icons.phone_rounded,
  Icons.pets_rounded,
  Icons.sports_soccer_rounded,
  Icons.flight_rounded,
  Icons.local_gas_station_rounded,
  Icons.health_and_safety_rounded,
  Icons.savings_rounded,
  Icons.more_horiz_rounded,
];

const _pickableIncomeIcons = [
  Icons.work_rounded,
  Icons.business_center_rounded,
  Icons.trending_up_rounded,
  Icons.account_balance_rounded,
  Icons.payments_rounded,
  Icons.laptop_rounded,
  Icons.home_work_rounded,
  Icons.stars_rounded,
  Icons.sell_rounded,
  Icons.emoji_events_rounded,
  Icons.redeem_rounded,
  Icons.currency_exchange_rounded,
  Icons.account_balance_wallet_rounded,
  Icons.volunteer_activism_rounded,
  Icons.savings_rounded,
  Icons.swap_horiz_rounded,
  Icons.real_estate_agent_rounded,
  Icons.bar_chart_rounded,
  Icons.attach_money_rounded,
  Icons.more_horiz_rounded,
];

const _pickableColors = [
  Color(0xFFEF4444),
  Color(0xFFF97316),
  Color(0xFFF59E0B),
  Color(0xFF22C55E),
  Color(0xFF14B8A6),
  Color(0xFF3B82F6),
  Color(0xFF6366F1),
  Color(0xFFA855F7),
  Color(0xFFEC4899),
  Color(0xFF9CA3AF),
];

// ── 화면 ─────────────────────────────────────────────────────────────

class CategoryManagementScreen extends StatefulWidget {
  const CategoryManagementScreen({super.key});

  @override
  State<CategoryManagementScreen> createState() =>
      _CategoryManagementScreenState();
}

class _CategoryManagementScreenState extends State<CategoryManagementScreen> {
  bool _isExpense = true;

  final List<CatData> _expenseCats = [
    CatData(name: '식비', icon: Icons.restaurant_rounded, color: AppTheme.categoryFood),
    CatData(name: '교통', icon: Icons.directions_bus_rounded, color: AppTheme.categoryTransport),
    CatData(name: '쇼핑', icon: Icons.shopping_bag_rounded, color: AppTheme.categoryShopping),
    CatData(name: '생활', icon: Icons.home_rounded, color: AppTheme.categoryLiving),
    CatData(name: '보험', icon: Icons.health_and_safety_rounded, color: const Color(0xFF06B6D4)),
    CatData(name: '카페', icon: Icons.coffee_rounded, color: AppTheme.categoryCafe),
    CatData(name: '의료/건강', icon: Icons.local_hospital_rounded, color: const Color(0xFFEF4444)),
    CatData(name: '교육', icon: Icons.school_rounded, color: const Color(0xFF8B5CF6)),
    CatData(name: '문화/여가', icon: Icons.movie_rounded, color: const Color(0xFFF97316)),
    CatData(name: '경조사', icon: Icons.card_giftcard_rounded, color: const Color(0xFFEC4899)),
  ];

  final List<CatData> _incomeCats = [
    CatData(name: '급여', icon: Icons.work_rounded, color: const Color(0xFF22C55E)),
    CatData(name: '사업소득', icon: Icons.business_rounded, color: const Color(0xFF3B82F6)),
    CatData(name: '이자/배당', icon: Icons.account_balance_rounded, color: const Color(0xFFF59E0B)),
    CatData(name: '기타수입', icon: Icons.more_horiz_rounded, color: const Color(0xFF9CA3AF)),
  ];

  List<CatData> get _current => _isExpense ? _expenseCats : _incomeCats;

  void _delete(int index) {
    setState(() => _current.removeAt(index));
  }

  void _showAddSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddCategorySheet(
        isExpense: _isExpense,
        onAdd: (cat) => setState(() => _current.add(cat)),
      ),
    );
  }

  void _showEditSheet(int index) {
    final cat = _current[index];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddCategorySheet(
        isExpense: _isExpense,
        initial: cat,
        onAdd: (updated) => setState(() {
          cat.name = updated.name;
          cat.icon = updated.icon;
          cat.color = updated.color;
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cats = _current;

    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              size: 18, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          '카테고리 관리',
          style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
        child: Column(
          children: [
            // 지출 / 수입 탭
            Container(
              height: 44,
              decoration: BoxDecoration(
                color: context.cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _Tab(
                    label: '지출',
                    selected: _isExpense,
                    onTap: () => setState(() => _isExpense = true),
                  ),
                  _Tab(
                    label: '수입',
                    selected: !_isExpense,
                    onTap: () => setState(() => _isExpense = false),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 카테고리 개수 안내
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${cats.length}개의 카테고리',
                style: const TextStyle(
                    fontSize: 13, color: AppTheme.textSecondary),
              ),
            ),

            const SizedBox(height: 10),

            // 카테고리 목록
            Expanded(
              child: cats.isEmpty
                  ? Center(
                      child: Text('카테고리가 없습니다.\n아래 버튼으로 추가해보세요.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: context.secondaryText, fontSize: 14)),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: cats.length,
                        separatorBuilder: (_, __) => const Divider(
                          height: 1,
                          indent: 68,
                          color: Color(0xFFF3F4F6),
                        ),
                        itemBuilder: (_, i) => _CatItem(
                          cat: cats[i],
                          onEdit: () => _showEditSheet(i),
                          onDelete: () => _confirmDelete(i),
                        ),
                      ),
                    ),
            ),

            const SizedBox(height: 16),

            // 카테고리 추가 버튼
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _showAddSheet,
                icon: const Icon(Icons.add, size: 20),
                label: const Text('카테고리 추가',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('카테고리 삭제',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: Text(
          '"${_current[index].name}" 카테고리를 삭제하시겠습니까?',
          style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _delete(index);
            },
            child: const Text('삭제',
                style: TextStyle(
                    color: Color(0xFFFF6B6B), fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

// ── 탭 버튼 ──────────────────────────────────────────────────────────

class _Tab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Tab({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: selected ? AppTheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                color: selected ? Colors.white : AppTheme.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── 카테고리 항목 행 ──────────────────────────────────────────────────

class _CatItem extends StatelessWidget {
  final CatData cat;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CatItem({
    required this.cat,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          // 아이콘 원형
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: cat.color,
              shape: BoxShape.circle,
            ),
            child: Icon(cat.icon, color: context.cardColor, size: 20),
          ),
          const SizedBox(width: 14),
          // 이름
          Expanded(
            child: Text(
              cat.name,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: context.primaryText,
              ),
            ),
          ),
          // 편집
          GestureDetector(
            onTap: onEdit,
            child: Container(
              padding: const EdgeInsets.all(6),
              child: const Icon(Icons.edit_rounded,
                  size: 18, color: AppTheme.textSecondary),
            ),
          ),
          const SizedBox(width: 4),
          // 삭제
          GestureDetector(
            onTap: onDelete,
            child: Container(
              padding: const EdgeInsets.all(6),
              child: const Icon(Icons.delete_outline_rounded,
                  size: 18, color: Color(0xFFFF6B6B)),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 카테고리 추가/편집 시트 ───────────────────────────────────────────

class _AddCategorySheet extends StatefulWidget {
  final CatData? initial;
  final ValueChanged<CatData> onAdd;
  final bool isExpense;

  const _AddCategorySheet({this.initial, required this.onAdd, required this.isExpense});

  @override
  State<_AddCategorySheet> createState() => _AddCategorySheetState();
}

class _AddCategorySheetState extends State<_AddCategorySheet> {
  late final TextEditingController _nameCtrl;
  late IconData _selectedIcon;
  late Color _selectedColor;

  List<IconData> get _icons =>
      widget.isExpense ? _pickableExpenseIcons : _pickableIncomeIcons;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initial?.name ?? '');
    _selectedIcon = widget.initial?.icon ??
        (widget.isExpense ? _pickableExpenseIcons.first : _pickableIncomeIcons.first);
    _selectedColor = widget.initial?.color ?? _pickableColors.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    widget.onAdd(
        CatData(name: name, icon: _selectedIcon, color: _selectedColor));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottom),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 핸들
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFDDDDDD),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // 헤더
          Row(
            children: [
              Text(
                isEdit ? '카테고리 편집' : '카테고리 추가',
                style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // 미리보기
          Center(
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: _selectedColor,
                shape: BoxShape.circle,
              ),
              child: Icon(_selectedIcon, color: context.cardColor, size: 30),
            ),
          ),

          const SizedBox(height: 20),

          // 이름 입력
          const Text('이름',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary)),
          const SizedBox(height: 8),
          TextField(
            controller: _nameCtrl,
            autofocus: false,
            style: const TextStyle(fontSize: 15),
            decoration: InputDecoration(
              hintText: '카테고리 이름 입력',
              hintStyle: const TextStyle(color: AppTheme.textSecondary),
              filled: true,
              fillColor: const Color(0xFFF5F5F5),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 20),

          // 색상 선택
          const Text('색상',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _pickableColors.map((c) {
              final sel = c.value == _selectedColor.value;
              return GestureDetector(
                onTap: () => setState(() => _selectedColor = c),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: sel
                        ? Border.all(color: context.cardColor, width: 2.5)
                        : null,
                    boxShadow: sel
                        ? [BoxShadow(color: c.withValues(alpha: 0.6), blurRadius: 6, spreadRadius: 1)]
                        : null,
                  ),
                  child: sel
                      ? Icon(Icons.check, color: context.cardColor, size: 16)
                      : null,
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 20),

          // 아이콘 선택
          const Text('아이콘',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary)),
          const SizedBox(height: 10),
          SizedBox(
            height: 110,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 10,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemCount: _icons.length,
              itemBuilder: (_, i) {
                final icon = _icons[i];
                final sel = icon == _selectedIcon;
                return GestureDetector(
                  onTap: () => setState(() => _selectedIcon = icon),
                  child: Container(
                    decoration: BoxDecoration(
                      color: sel
                          ? _selectedColor.withValues(alpha: 0.15)
                          : const Color(0xFFF5F5F5),
                      shape: BoxShape.circle,
                      border: sel
                          ? Border.all(color: _selectedColor, width: 1.5)
                          : null,
                    ),
                    child: Icon(
                      icon,
                      size: 20,
                      color: sel ? _selectedColor : AppTheme.textSecondary,
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 24),

          // 추가/저장 버튼
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: Text(
                isEdit ? '저장하기' : '추가하기',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
