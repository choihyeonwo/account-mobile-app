import 'package:flutter/material.dart';
import '../models/category.dart';
import '../theme/app_theme.dart';
import '../services/notification_service.dart';
import '../widgets/budget_card.dart';
import '../widgets/category_chart.dart';
import '../widgets/transaction_list.dart';
import '../widgets/bottom_nav_bar.dart';
import 'history_screen.dart';
import 'add_transaction_screen.dart';
import 'stats_screen.dart';
import 'settings_screen.dart';
import 'budget_setting_screen.dart';
import 'notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentNavIndex = 0;

  static const _screens = [
    _HomeTab(),
    HistoryScreen(),
    SizedBox.shrink(),
    StatsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      body: IndexedStack(
        index: _currentNavIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentNavIndex,
        onTap: (index) {
          if (index == 2) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AddTransactionScreen(),
                fullscreenDialog: true,
              ),
            );
          } else {
            setState(() => _currentNavIndex = index);
          }
        },
      ),
    );
  }
}

// ── 홈 탭 ─────────────────────────────────────────────────────────────

class _HomeTab extends StatefulWidget {
  const _HomeTab();

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  int _selectedYear = 2026;
  int _selectedMonth = 4;

  // 예산 상태 팝업 (앱 시작 시 1회)
  static const int _totalBudget = 1200000;
  static final int _totalSpent =
      defaultBudgetCats.fold(0, (s, c) => s + c.spent);
  static final double _budgetRatio =
      _totalBudget > 0 ? _totalSpent / _totalBudget : 0.0;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _showBudgetStatusPopup();
    });
  }

  void _showBudgetStatusPopup() {
    final ratio = _budgetRatio;
    final Color statusColor;
    final String emoji;
    final String title;
    final String subtitle;

    if (ratio >= 1.0) {
      statusColor = const Color(0xFFEF4444);
      emoji = '🛑';
      title = '이제 그만~';
      subtitle = '이번 달 예산을 모두 사용했어요.\n지출을 멈춰 보세요!';
    } else if (ratio >= 0.7) {
      statusColor = const Color(0xFFF59E0B);
      emoji = '⚠️';
      title = '위험해요';
      subtitle = '예산의 ${(ratio * 100).toStringAsFixed(0)}%를 사용했어요.\n조금만 더 아껴볼까요?';
    } else {
      statusColor = const Color(0xFF22C55E);
      emoji = '🎉';
      title = '잘하고 있어요';
      subtitle = '예산을 잘 지키고 있어요!\n이 페이스로 절약을 이어가세요.';
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 44)),
              const SizedBox(height: 12),
              Text(title,
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: statusColor)),
              const SizedBox(height: 8),
              Text(subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 13,
                      color: context.secondaryText,
                      height: 1.6)),
              const SizedBox(height: 20),
              // 진행률 바
              ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: LinearProgressIndicator(
                  value: ratio.clamp(0.0, 1.0),
                  minHeight: 10,
                  backgroundColor: const Color(0xFFF3F4F6),
                  valueColor: AlwaysStoppedAnimation(statusColor),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('사용 ${(ratio * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: statusColor)),
                  Text(
                      '₩${_totalSpent.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} / ₩${_totalBudget.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}',
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.textSecondary)),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: statusColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Text('확인',
                      style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  final List<Category> _categories = const [
    Category(name: '식비', color: AppTheme.categoryFood, percentage: 38, amount: 160740),
    Category(name: '교통', color: AppTheme.categoryTransport, percentage: 20, amount: 84600),
    Category(name: '카페', color: AppTheme.categoryCafe, percentage: 15, amount: 63450),
    Category(name: '쇼핑', color: AppTheme.categoryShopping, percentage: 13, amount: 54990),
    Category(name: '생활', color: AppTheme.categoryLiving, percentage: 10, amount: 42300),
    Category(name: '기타', color: AppTheme.categoryOther, percentage: 8, amount: 16920),
  ];

  final List<Transaction> _transactions = [
    Transaction(
      title: '스타벅스 강남점',
      category: '카페',
      amount: -5500,
      iconAsset: '☕',
      date: DateTime(2026, 4, 25),
    ),
    Transaction(
      title: '식사',
      category: '식비',
      amount: -12500,
      iconAsset: '🍱',
      date: DateTime(2026, 4, 24),
    ),
  ];

  void _showMonthPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _MonthPickerSheet(
        selectedYear: _selectedYear,
        selectedMonth: _selectedMonth,
        onSelected: (year, month) {
          setState(() {
            _selectedYear = year;
            _selectedMonth = month;
          });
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
        automaticallyImplyLeading: false,
        title: GestureDetector(
          onTap: _showMonthPicker,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$_selectedYear년 $_selectedMonth월',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: context.primaryText,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: context.primaryText,
              ),
            ],
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ListenableBuilder(
              listenable: notificationService,
              builder: (context, _) {
                final unread = notificationService.unreadCount;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      icon: Icon(
                        unread > 0
                            ? Icons.notifications_rounded
                            : Icons.notifications_none_rounded,
                        color: context.primaryText,
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const NotificationsScreen()),
                      ),
                    ),
                    if (unread > 0)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          width: 17,
                          height: 17,
                          decoration: const BoxDecoration(
                            color: Color(0xFFEF4444),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              unread > 9 ? '9+' : '$unread',
                              style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BudgetCard(spent: 215000, budget: 300000),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: context.cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: CategoryChart(
                categories: _categories,
                totalAmount: 423000,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: context.cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: TransactionList(transactions: _transactions),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 월 선택 시트 ───────────────────────────────────────────────────────

class _MonthPickerSheet extends StatefulWidget {
  final int selectedYear;
  final int selectedMonth;
  final void Function(int year, int month) onSelected;

  const _MonthPickerSheet({
    required this.selectedYear,
    required this.selectedMonth,
    required this.onSelected,
  });

  @override
  State<_MonthPickerSheet> createState() => _MonthPickerSheetState();
}

class _MonthPickerSheetState extends State<_MonthPickerSheet> {
  late int _year;
  late int _month;

  @override
  void initState() {
    super.initState();
    _year = widget.selectedYear;
    _month = widget.selectedMonth;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => setState(() => _year--),
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                '$_year년',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              IconButton(
                onPressed: () => setState(() => _year++),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: 12,
            itemBuilder: (_, i) {
              final m = i + 1;
              final isSelected = _year == widget.selectedYear && m == _month;
              return GestureDetector(
                onTap: () {
                  widget.onSelected(_year, m);
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$m월',
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.textPrimary,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
