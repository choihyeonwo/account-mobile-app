import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';

// ── 데이터 모델 ───────────────────────────────────────────────────────

class BudgetCat {
  final String name;
  final IconData icon;
  final Color color;
  int budget;
  final int spent;
  bool alertEnabled;
  int alertThreshold; // 퍼센트 (예: 80)

  BudgetCat({
    required this.name,
    required this.icon,
    required this.color,
    required this.budget,
    required this.spent,
    this.alertEnabled = true,
    this.alertThreshold = 80,
  });
}

// ── 추가 가능한 카테고리 풀 ──────────────────────────────────────────

class _CatPool {
  final String name;
  final IconData icon;
  final Color color;
  const _CatPool(this.name, this.icon, this.color);
}

const List<_CatPool> _categoryPool = [
  _CatPool('식비',    Icons.restaurant_rounded,       AppTheme.categoryFood),
  _CatPool('교통',    Icons.directions_bus_rounded,   AppTheme.categoryTransport),
  _CatPool('쇼핑',    Icons.shopping_bag_rounded,     AppTheme.categoryShopping),
  _CatPool('생활',    Icons.home_rounded,             AppTheme.categoryLiving),
  _CatPool('카페',    Icons.coffee_rounded,           AppTheme.categoryCafe),
  _CatPool('의료/건강', Icons.local_hospital_rounded, Color(0xFFEF4444)),
  _CatPool('교육',    Icons.school_rounded,           Color(0xFF8B5CF6)),
  _CatPool('문화/여가', Icons.movie_rounded,           Color(0xFFF97316)),
  _CatPool('경조사',  Icons.card_giftcard_rounded,    Color(0xFFEC4899)),
  _CatPool('보험',    Icons.health_and_safety_rounded, Color(0xFF06B6D4)),
  _CatPool('통신',    Icons.phone_rounded,            Color(0xFF3B82F6)),
  _CatPool('운동',    Icons.fitness_center_rounded,   Color(0xFF22C55E)),
  _CatPool('기타',    Icons.more_horiz_rounded,       Color(0xFF9CA3AF)),
];

// ── 공유 데이터 ───────────────────────────────────────────────────────

final _fmt = NumberFormat('#,###');

final List<BudgetCat> defaultBudgetCats = [
  BudgetCat(name: '식비',    icon: Icons.restaurant_rounded,       color: AppTheme.categoryFood,      budget: 400000, spent: 312000),
  BudgetCat(name: '교통',    icon: Icons.directions_bus_rounded,   color: AppTheme.categoryTransport, budget: 100000, spent: 84600),
  BudgetCat(name: '쇼핑',    icon: Icons.shopping_bag_rounded,     color: AppTheme.categoryShopping,  budget: 200000, spent: 54990),
  BudgetCat(name: '생활',    icon: Icons.home_rounded,             color: AppTheme.categoryLiving,    budget: 150000, spent: 42300),
  BudgetCat(name: '카페',    icon: Icons.coffee_rounded,           color: AppTheme.categoryCafe,      budget: 80000,  spent: 63450),
  BudgetCat(name: '의료/건강', icon: Icons.local_hospital_rounded, color: const Color(0xFFEF4444),    budget: 100000, spent: 0),
  BudgetCat(name: '교육',    icon: Icons.school_rounded,           color: const Color(0xFF8B5CF6),    budget: 80000,  spent: 0),
  BudgetCat(name: '문화/여가', icon: Icons.movie_rounded,          color: const Color(0xFFF97316),    budget: 90000,  spent: 0),
];

// ── Screen 1: 예산 설정 메인 ──────────────────────────────────────────

class BudgetSettingScreen extends StatefulWidget {
  const BudgetSettingScreen({super.key});

  @override
  State<BudgetSettingScreen> createState() => _BudgetSettingScreenState();
}

class _BudgetSettingScreenState extends State<BudgetSettingScreen> {
  final List<BudgetCat> _cats = List.of(defaultBudgetCats);
  int _totalBudget = 1200000;

  int get _totalSpent => _cats.fold(0, (s, c) => s + c.spent);
  int get _catBudgetSum => _cats.fold(0, (s, c) => s + c.budget);

  void _editTotalBudget() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AmountKeypadSheet(
        title: '총 예산 설정',
        initial: _totalBudget,
        onSave: (v) => setState(() => _totalBudget = v),
      ),
    );
  }

  void _goToCategoryBudget() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryBudgetScreen(
          cats: _cats,
          totalBudget: _totalBudget,
          onChanged: () => setState(() {}),
        ),
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final ratio = _totalBudget > 0 ? _totalSpent / _totalBudget : 0.0;
    final remaining = _totalBudget - _totalSpent;

    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 18, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('예산 설정',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 총 예산 카드
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6B7BFF), Color(0xFF5B6BF8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withValues(alpha: 0.35),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text('이번 달 총 예산',
                                style: TextStyle(color: Colors.white70, fontSize: 14)),
                            const Spacer(),
                            GestureDetector(
                              onTap: _editTotalBudget,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(Icons.edit_rounded, color: context.cardColor, size: 16),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('₩${_fmt.format(_totalBudget)}',
                            style: TextStyle(
                                color: context.cardColor, fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -0.5)),
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(100),
                          child: LinearProgressIndicator(
                            value: ratio.clamp(0.0, 1.0),
                            minHeight: 8,
                            backgroundColor: Colors.white.withValues(alpha: 0.3),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              ratio >= 1.0 ? const Color(0xFFFF6B6B) : Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('사용 ₩${_fmt.format(_totalSpent)}',
                                style: const TextStyle(color: Colors.white70, fontSize: 13)),
                            Text('남은 금액 ₩${_fmt.format(remaining)}',
                                style: TextStyle(
                                    color: remaining < 0 ? const Color(0xFFFFCDD2) : Colors.white70,
                                    fontSize: 13)),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text('카테고리별 예산 현황',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(16)),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: _cats.length,
                      separatorBuilder: (_, __) =>
                          const Divider(height: 1, indent: 68, color: Color(0xFFF3F4F6)),
                      itemBuilder: (_, i) => _BudgetCatRow(cat: _cats[i]),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F0FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline_rounded, size: 16, color: AppTheme.primary),
                        const SizedBox(width: 8),
                        Text('카테고리 예산 합계: ₩${_fmt.format(_catBudgetSum)}',
                            style: const TextStyle(fontSize: 13, color: AppTheme.primary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).padding.bottom),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _goToCategoryBudget,
                icon: const Icon(Icons.tune_rounded, size: 20),
                label: const Text('카테고리 예산 설정',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 카테고리 행 (메인 화면용) ─────────────────────────────────────────

class _BudgetCatRow extends StatelessWidget {
  final BudgetCat cat;
  const _BudgetCatRow({required this.cat});

  @override
  Widget build(BuildContext context) {
    final ratio = cat.budget > 0 ? cat.spent / cat.budget : 0.0;
    final over = cat.spent > cat.budget;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(color: cat.color, shape: BoxShape.circle),
            child: Icon(cat.icon, color: context.cardColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(cat.name,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
                    Text('₩${_fmt.format(cat.spent)} / ₩${_fmt.format(cat.budget)}',
                        style: TextStyle(
                            fontSize: 12,
                            color: over ? const Color(0xFFEF4444) : AppTheme.textSecondary)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: LinearProgressIndicator(
                    value: ratio.clamp(0.0, 1.0),
                    minHeight: 6,
                    backgroundColor: const Color(0xFFF3F4F6),
                    valueColor: AlwaysStoppedAnimation<Color>(
                        over ? const Color(0xFFEF4444) : cat.color),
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

// ── Screen 2: 카테고리별 예산 편집 ────────────────────────────────────

class CategoryBudgetScreen extends StatefulWidget {
  final List<BudgetCat> cats;
  final int totalBudget;
  final VoidCallback onChanged;

  const CategoryBudgetScreen({
    super.key,
    required this.cats,
    required this.totalBudget,
    required this.onChanged,
  });

  @override
  State<CategoryBudgetScreen> createState() => _CategoryBudgetScreenState();
}

class _CategoryBudgetScreenState extends State<CategoryBudgetScreen> {
  late final List<BudgetCat> _cats;

  @override
  void initState() {
    super.initState();
    _cats = widget.cats;
  }

  int get _sum => _cats.fold(0, (s, c) => s + c.budget);
  int get _remaining => widget.totalBudget - _sum;

  void _openDetail(BudgetCat cat) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CategoryBudgetDetailScreen(cat: cat)),
    );
    setState(() {});
    widget.onChanged();
  }

  void _showAddCategory() {
    final existingNames = _cats.map((c) => c.name).toSet();
    final available = _categoryPool.where((p) => !existingNames.contains(p.name)).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddCategorySheet(
        available: available,
        onSelect: (pool) {
          final newCat = BudgetCat(
            name: pool.name,
            icon: pool.icon,
            color: pool.color,
            budget: 0,
            spent: 0,
          );
          setState(() => _cats.add(newCat));
          widget.onChanged();
          Navigator.pop(context);
          _openDetail(newCat);
        },
      ),
    );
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
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 18, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('카테고리 예산 편집',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + MediaQuery.of(context).padding.bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 총 예산 배분 현황 바
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(14)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('총 예산 배분',
                          style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                      Text(
                        _remaining >= 0
                            ? '₩${_fmt.format(_remaining)} 남음'
                            : '₩${_fmt.format(-_remaining)} 초과',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _remaining >= 0 ? AppTheme.primary : const Color(0xFFEF4444),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: LinearProgressIndicator(
                      value: (_sum / widget.totalBudget).clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: const Color(0xFFF3F4F6),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _sum > widget.totalBudget ? const Color(0xFFEF4444) : AppTheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('₩${_fmt.format(_sum)} / ₩${_fmt.format(widget.totalBudget)}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // 카테고리 목록 + 새 카테고리 추가
            Container(
              decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: _cats.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, indent: 68, color: Color(0xFFF3F4F6)),
                    itemBuilder: (_, i) => _CategoryBudgetTile(
                      cat: _cats[i],
                      onTap: () => _openDetail(_cats[i]),
                    ),
                  ),

                  // 구분선
                  const Divider(height: 1, color: Color(0xFFF3F4F6)),

                  // 새 카테고리 추가 버튼
                  GestureDetector(
                    onTap: _showAddCategory,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_circle_outline_rounded,
                              size: 18, color: AppTheme.primary.withValues(alpha: 0.8)),
                          const SizedBox(width: 6),
                          Text('새 카테고리 추가',
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.primary.withValues(alpha: 0.8))),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 카테고리 예산 편집 타일 ────────────────────────────────────────────

class _CategoryBudgetTile extends StatelessWidget {
  final BudgetCat cat;
  final VoidCallback onTap;

  const _CategoryBudgetTile({required this.cat, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 42, height: 42,
              decoration: BoxDecoration(color: cat.color, shape: BoxShape.circle),
              child: Icon(cat.icon, color: context.cardColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(cat.name,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
            ),
            Text('₩${_fmt.format(cat.budget)}',
                style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded, size: 20, color: AppTheme.textSecondary),
          ],
        ),
      ),
    );
  }
}

// ── 새 카테고리 추가 시트 ─────────────────────────────────────────────

class _AddCategorySheet extends StatelessWidget {
  final List<_CatPool> available;
  final ValueChanged<_CatPool> onSelect;

  const _AddCategorySheet({required this.available, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color: const Color(0xFFDDDDDD), borderRadius: BorderRadius.circular(2)),
            ),
          ),
          Row(
            children: [
              const Text('카테고리 추가',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 4),

          if (available.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text('추가할 수 있는 카테고리가 없습니다.',
                    style: TextStyle(color: context.secondaryText, fontSize: 14)),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: available.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, indent: 62, color: Color(0xFFF3F4F6)),
              itemBuilder: (_, i) {
                final p = available[i];
                return GestureDetector(
                  onTap: () => onSelect(p),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 42, height: 42,
                          decoration: BoxDecoration(color: p.color, shape: BoxShape.circle),
                          child: Icon(p.icon, color: context.cardColor, size: 20),
                        ),
                        const SizedBox(width: 14),
                        Text(p.name,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
                        const Spacer(),
                        const Icon(Icons.add_rounded, size: 20, color: AppTheme.primary),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

// ── Screen 3: 카테고리 예산 상세 설정 ────────────────────────────────

class CategoryBudgetDetailScreen extends StatefulWidget {
  final BudgetCat cat;
  const CategoryBudgetDetailScreen({super.key, required this.cat});

  @override
  State<CategoryBudgetDetailScreen> createState() => _CategoryBudgetDetailScreenState();
}

class _CategoryBudgetDetailScreenState extends State<CategoryBudgetDetailScreen> {
  late int _budget;
  late bool _alertEnabled;
  late int _alertThreshold;

  @override
  void initState() {
    super.initState();
    _budget = widget.cat.budget;
    _alertEnabled = widget.cat.alertEnabled;
    _alertThreshold = widget.cat.alertThreshold;
  }

  int get _alertAmount => (_budget * _alertThreshold / 100).round();

  void _openKeypad() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AmountKeypadSheet(
        title: '${widget.cat.name} 예산',
        icon: widget.cat.icon,
        color: widget.cat.color,
        initial: _budget,
        onSave: (v) => setState(() => _budget = v),
      ),
    );
  }

  void _save() {
    widget.cat.budget = _budget;
    widget.cat.alertEnabled = _alertEnabled;
    widget.cat.alertThreshold = _alertThreshold;
    Navigator.pop(context);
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
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 18, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('${widget.cat.name} 설정',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                children: [
                  // 카테고리 아이콘
                  Container(
                    width: 72, height: 72,
                    decoration: BoxDecoration(color: widget.cat.color, shape: BoxShape.circle),
                    child: Icon(widget.cat.icon, color: context.cardColor, size: 34),
                  ),
                  const SizedBox(height: 10),
                  Text(widget.cat.name,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),

                  const SizedBox(height: 24),

                  // 월 예산 금액 카드
                  Align(
                    alignment: Alignment.centerLeft,
                    child: const Text('월 예산 금액',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _openKeypad,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                      decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: widget.cat.color.withValues(alpha: 0.4), width: 1.5),
                      ),
                      child: Row(
                        children: [
                          Text('₩',
                              style: TextStyle(
                                  fontSize: 22, fontWeight: FontWeight.w600,
                                  color: widget.cat.color)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _fmt.format(_budget),
                              style: TextStyle(
                                  fontSize: 28, fontWeight: FontWeight.w700,
                                  color: context.primaryText, letterSpacing: -0.5),
                            ),
                          ),
                          Icon(Icons.edit_rounded, size: 18, color: widget.cat.color),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 알림 설정 카드
                  Container(
                    decoration: BoxDecoration(
                        color: context.cardColor, borderRadius: BorderRadius.circular(14)),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                          child: Row(
                            children: [
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('예산 초과 알림 설정',
                                        style: TextStyle(
                                            fontSize: 15, fontWeight: FontWeight.w600,
                                            color: AppTheme.textPrimary)),
                                    SizedBox(height: 3),
                                    Text('예산 초과 알림이 등록되고 관리됩니다.',
                                        style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                                  ],
                                ),
                              ),
                              Switch(
                                value: _alertEnabled,
                                onChanged: (v) => setState(() => _alertEnabled = v),
                                activeColor: AppTheme.primary,
                              ),
                            ],
                          ),
                        ),

                        if (_alertEnabled) ...[
                          const Divider(height: 1, color: Color(0xFFF3F4F6)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('알림 기준',
                                        style: TextStyle(
                                            fontSize: 14, fontWeight: FontWeight.w500,
                                            color: AppTheme.textPrimary)),
                                    Text('$_alertThreshold%',
                                        style: TextStyle(
                                            fontSize: 14, fontWeight: FontWeight.w700,
                                            color: widget.cat.color)),
                                  ],
                                ),
                                Slider(
                                  value: _alertThreshold.toDouble(),
                                  min: 50,
                                  max: 100,
                                  divisions: 10,
                                  activeColor: widget.cat.color,
                                  inactiveColor: widget.cat.color.withValues(alpha: 0.2),
                                  onChanged: (v) => setState(() => _alertThreshold = v.round()),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 미리 보기 카드
                  Container(
                    decoration: BoxDecoration(
                        color: context.cardColor, borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('미리 보기',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                        const SizedBox(height: 12),
                        _PreviewRow(
                          label: '월 예산',
                          amount: _budget,
                          color: context.primaryText,
                        ),
                        if (_alertEnabled) ...[
                          const SizedBox(height: 10),
                          _PreviewRow(
                            label: '$_alertThreshold% 도달 시 알림',
                            amount: _alertAmount,
                            color: const Color(0xFFF59E0B),
                          ),
                          const SizedBox(height: 10),
                          _PreviewRow(
                            label: '100% 도달 시 알림',
                            amount: _budget,
                            color: const Color(0xFFEF4444),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 저장 버튼
          Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).padding.bottom),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _budget > 0 ? _save : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.cat.color,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFE5E7EB),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text('저장', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  final String label;
  final int amount;
  final Color color;

  const _PreviewRow({required this.label, required this.amount, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
        Text('₩${_fmt.format(amount)}',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
      ],
    );
  }
}

// ── 금액 키패드 시트 ──────────────────────────────────────────────────

class _AmountKeypadSheet extends StatefulWidget {
  final String title;
  final IconData? icon;
  final Color? color;
  final int initial;
  final ValueChanged<int> onSave;

  const _AmountKeypadSheet({
    required this.title,
    required this.initial,
    required this.onSave,
    this.icon,
    this.color,
  });

  @override
  State<_AmountKeypadSheet> createState() => _AmountKeypadSheetState();
}

class _AmountKeypadSheetState extends State<_AmountKeypadSheet> {
  String _input = '';

  @override
  void initState() {
    super.initState();
    _input = widget.initial == 0 ? '' : widget.initial.toString();
  }

  void _onKey(String key) {
    setState(() {
      if (key == '←') {
        if (_input.isNotEmpty) _input = _input.substring(0, _input.length - 1);
      } else {
        if (_input.isEmpty && key == '00') return;
        if (_input.length >= 9) return;
        _input += key;
      }
    });
  }

  int get _amount => int.tryParse(_input) ?? 0;

  void _save() {
    widget.onSave(_amount);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final color = widget.color ?? AppTheme.primary;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottom),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color: const Color(0xFFDDDDDD), borderRadius: BorderRadius.circular(2)),
            ),
          ),
          Row(
            children: [
              if (widget.icon != null) ...[
                Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  child: Icon(widget.icon, color: context.cardColor, size: 20),
                ),
                const SizedBox(width: 10),
              ],
              Text(widget.title,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 금액 표시
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F8FF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  _input.isEmpty ? '0' : '₩${_fmt.format(_amount)}',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: _input.isEmpty ? AppTheme.textSecondary : AppTheme.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 숫자 키패드
          ...[
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
            ['00', '0', '←'],
          ].map(
            (row) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: row.map((k) {
                  final isBack = k == '←';
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: GestureDetector(
                        onTap: () => _onKey(k),
                        child: Container(
                          height: 54,
                          decoration: BoxDecoration(
                            color: isBack ? const Color(0xFFF5F5F5) : const Color(0xFFF0F0FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: isBack
                              ? const Icon(Icons.backspace_outlined, size: 22, color: AppTheme.textPrimary)
                              : Text(k,
                                  style: const TextStyle(
                                      fontSize: 22, fontWeight: FontWeight.w600,
                                      color: AppTheme.textPrimary)),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          const SizedBox(height: 4),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _amount > 0 ? _save : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFFE5E7EB),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: const Text('저장하기', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}

// ── [비활성화] 목표 달성 알림 ────────────────────────────────────────
//
// class BudgetAchievementScreen extends StatelessWidget {
//   final List<BudgetCat> cats;
//   final int totalBudget;
//   final int totalSpent;
//   final double ratio;
//
//   const BudgetAchievementScreen({
//     super.key,
//     required this.cats,
//     required this.totalBudget,
//     required this.totalSpent,
//     required this.ratio,
//   });
//
//   Color get _statusColor {
//     if (ratio >= 1.0) return const Color(0xFFEF4444);
//     if (ratio >= 0.8) return const Color(0xFFF59E0B);
//     return const Color(0xFF22C55E);
//   }
//
//   String get _statusEmoji {
//     if (ratio >= 1.0) return '😰';
//     if (ratio >= 0.8) return '⚠️';
//     return '🎉';
//   }
//
//   String get _statusTitle {
//     if (ratio >= 1.0) return '예산을 초과했어요!';
//     if (ratio >= 0.8) return '예산 주의 구간이에요';
//     return '절약 달성 알림!';
//   }
//
//   String get _statusSubtitle {
//     if (ratio >= 1.0) return '이번 달 예산을 초과했습니다.\n지출을 줄여보세요.';
//     if (ratio >= 0.8) return '예산의 80% 이상 사용했어요.\n조금만 더 아껴볼까요?';
//     return '예산을 잘 지키고 있어요!\n이 페이스로 절약을 이어가세요.';
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final remaining = totalBudget - totalSpent;
//     final percent = (ratio * 100).clamp(0.0, 100.0);
//
//     return Scaffold(
//       backgroundColor: context.bgColor,
//       appBar: AppBar(
//         backgroundColor: context.bgColor,
//         elevation: 0,
//         scrolledUnderElevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios_rounded, size: 18, color: AppTheme.textPrimary),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: const Text('예산 현황',
//             style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
//         centerTitle: true,
//       ),
//       body: SingleChildScrollView(
//         physics: const BouncingScrollPhysics(),
//         padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
//         child: Column(
//           children: [
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(28),
//               decoration: BoxDecoration(
//                 color: context.cardColor,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Column(
//                 children: [
//                   Text(_statusEmoji, style: const TextStyle(fontSize: 36)),
//                   const SizedBox(height: 8),
//                   Text(_statusTitle,
//                       style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _statusColor)),
//                   const SizedBox(height: 6),
//                   Text(_statusSubtitle,
//                       textAlign: TextAlign.center,
//                       style: TextStyle(fontSize: 13, color: context.secondaryText, height: 1.5)),
//                   const SizedBox(height: 28),
//                   SizedBox(
//                     width: 160, height: 160,
//                     child: Stack(
//                       alignment: Alignment.center,
//                       children: [
//                         SizedBox(
//                           width: 160, height: 160,
//                           child: CircularProgressIndicator(
//                             value: ratio.clamp(0.0, 1.0),
//                             strokeWidth: 14,
//                             backgroundColor: const Color(0xFFF3F4F6),
//                             valueColor: AlwaysStoppedAnimation<Color>(_statusColor),
//                           ),
//                         ),
//                         Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Text('${percent.toStringAsFixed(0)}%',
//                                 style: TextStyle(
//                                     fontSize: 32, fontWeight: FontWeight.w800, color: _statusColor)),
//                             const Text('사용',
//                                 style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 24),
//                   Row(
//                     children: [
//                       _StatBox(label: '사용한 금액', amount: totalSpent, color: _statusColor),
//                       const SizedBox(width: 12),
//                       _StatBox(
//                         label: remaining >= 0 ? '남은 금액' : '초과 금액',
//                         amount: remaining.abs(),
//                         color: remaining >= 0 ? const Color(0xFF22C55E) : const Color(0xFFEF4444),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                     decoration: BoxDecoration(
//                         color: const Color(0xFFF8F8FF), borderRadius: BorderRadius.circular(10)),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         const Text('이번 달 총 예산',
//                             style: TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
//                         Text('₩${_fmt.format(totalBudget)}',
//                             style: const TextStyle(
//                                 fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 20),
//             Align(
//               alignment: Alignment.centerLeft,
//               child: const Text('카테고리별 현황',
//                   style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
//             ),
//             const SizedBox(height: 10),
//             Container(
//               decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(16)),
//               child: ListView.separated(
//                 shrinkWrap: true,
//                 physics: const NeverScrollableScrollPhysics(),
//                 padding: EdgeInsets.zero,
//                 itemCount: cats.length,
//                 separatorBuilder: (_, __) =>
//                     const Divider(height: 1, indent: 68, color: Color(0xFFF3F4F6)),
//                 itemBuilder: (_, i) => _AchievementCatRow(cat: cats[i]),
//               ),
//             ),
//             const SizedBox(height: 20),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: () =>
//                     Navigator.popUntil(context, (route) => route.isFirst || route.settings.name == '/'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: _statusColor,
//                   foregroundColor: Colors.white,
//                   padding: const EdgeInsets.symmetric(vertical: 14),
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                   elevation: 0,
//                 ),
//                 child: const Text('확인', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _StatBox extends StatelessWidget {
//   final String label;
//   final int amount;
//   final Color color;
//   const _StatBox({required this.label, required this.amount, required this.color});
//   @override
//   Widget build(BuildContext context) {
//     return Expanded(
//       child: Container(
//         padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
//         decoration: BoxDecoration(
//           color: color.withValues(alpha: 0.08),
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: color.withValues(alpha: 0.2)),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(label, style: TextStyle(fontSize: 12, color: color)),
//             const SizedBox(height: 4),
//             Text('₩${_fmt.format(amount)}',
//                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _AchievementCatRow extends StatelessWidget {
//   final BudgetCat cat;
//   const _AchievementCatRow({required this.cat});
//   @override
//   Widget build(BuildContext context) {
//     final ratio = cat.budget > 0 ? cat.spent / cat.budget : 0.0;
//     final over = cat.spent > cat.budget;
//     final barColor = over ? const Color(0xFFEF4444) : cat.color;
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       child: Row(
//         children: [
//           Container(
//             width: 42, height: 42,
//             decoration: BoxDecoration(color: cat.color, shape: BoxShape.circle),
//             child: Icon(cat.icon, color: context.cardColor, size: 20),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(cat.name,
//                         style: const TextStyle(
//                             fontSize: 14, fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
//                     Text(
//                       over ? '초과' : '${(ratio * 100).toStringAsFixed(0)}%',
//                       style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: barColor),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 6),
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(100),
//                   child: LinearProgressIndicator(
//                     value: ratio.clamp(0.0, 1.0),
//                     minHeight: 6,
//                     backgroundColor: const Color(0xFFF3F4F6),
//                     valueColor: AlwaysStoppedAnimation<Color>(barColor),
//                   ),
//                 ),
//                 const SizedBox(height: 3),
//                 Text('₩${_fmt.format(cat.spent)} / ₩${_fmt.format(cat.budget)}',
//                     style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
