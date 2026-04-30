import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/mock_transactions.dart';
import '../models/category.dart';
import '../theme/app_theme.dart';
import '../widgets/filter_bottom_sheet.dart';
import 'search_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  FilterState _filterState = FilterState.initial;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Transaction> _applyFilter(List<Transaction> list) {
    var result = list;

    // 구분 필터
    if (_filterState.type == '수입') {
      result = result.where((t) => t.amount > 0).toList();
    } else if (_filterState.type == '지출') {
      result = result.where((t) => t.amount < 0).toList();
    }

    // 기간 필터
    final now = DateTime.now();
    if (_filterState.period == '이번 달') {
      result = result
          .where((t) => t.date.year == now.year && t.date.month == now.month)
          .toList();
    } else if (_filterState.period == '저번 달') {
      final last = DateTime(now.year, now.month - 1);
      result = result
          .where((t) => t.date.year == last.year && t.date.month == last.month)
          .toList();
    } else if (_filterState.period == '직접 선택') {
      final start = _filterState.startDate;
      final end = _filterState.endDate;
      if (start != null) {
        result = result.where((t) => !t.date.isBefore(start)).toList();
      }
      if (end != null) {
        final endOfDay = DateTime(end.year, end.month, end.day, 23, 59, 59);
        result = result.where((t) => !t.date.isAfter(endOfDay)).toList();
      }
    }

    // 카테고리 필터
    if (_filterState.categories.isNotEmpty) {
      result = result
          .where((t) => _filterState.categories.contains(t.category))
          .toList();
    }

    return result;
  }

  List<Transaction> _tabFiltered(int tabIndex) {
    var base = allTransactions;
    if (tabIndex == 1) base = base.where((t) => t.amount < 0).toList();
    if (tabIndex == 2) base = base.where((t) => t.amount > 0).toList();
    return _applyFilter(base);
  }

  bool get _hasActiveFilter =>
      _filterState.type != '전체' ||
      _filterState.period != '이번 달' ||
      _filterState.categories.isNotEmpty;

  void _openFilter() {
    showFilterSheet(context, _filterState, (applied) {
      setState(() => _filterState = applied);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.bgColor,
        title: Text(
          '내역',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: context.primaryText,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded, color: AppTheme.textPrimary),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              );
            },
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.tune_rounded, color: AppTheme.textPrimary),
                onPressed: _openFilter,
              ),
              if (_hasActiveFilter)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          _TabBar(controller: _tabController),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: List.generate(
                3,
                (i) => _TransactionGroupList(transactions: _tabFiltered(i)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 탭바 ──────────────────────────────────────────────────────────────

class _TabBar extends StatelessWidget {
  final TabController controller;
  const _TabBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.cardColor,
      child: TabBar(
        controller: controller,
        labelColor: AppTheme.primary,
        unselectedLabelColor: AppTheme.textSecondary,
        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        unselectedLabelStyle:
            const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
        indicatorColor: AppTheme.primary,
        indicatorWeight: 2,
        indicatorSize: TabBarIndicatorSize.label,
        tabs: const [
          Tab(text: '전체'),
          Tab(text: '지출'),
          Tab(text: '수입'),
        ],
      ),
    );
  }
}

// ── 날짜별 그룹 리스트 ─────────────────────────────────────────────────

class _TransactionGroupList extends StatelessWidget {
  final List<Transaction> transactions;
  const _TransactionGroupList({required this.transactions});

  Map<String, List<Transaction>> _groupByDate() {
    final map = <String, List<Transaction>>{};
    for (final t in transactions) {
      final key = _dateKey(t.date);
      map.putIfAbsent(key, () => []).add(t);
    }
    return map;
  }

  String _dateKey(DateTime d) {
    const weekdays = ['월', '화', '수', '목', '금', '토', '일'];
    final wd = weekdays[d.weekday - 1];
    return '${d.year}년 ${d.month}월 ${d.day}일($wd)';
  }

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return Center(
        child: Text(
          '내역이 없습니다',
          style: TextStyle(color: context.secondaryText, fontSize: 14),
        ),
      );
    }

    final grouped = _groupByDate();
    final keys = grouped.keys.toList();

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: keys.length,
      itemBuilder: (_, i) {
        final key = keys[i];
        final items = grouped[key]!;
        return _DateGroup(dateLabel: key, transactions: items);
      },
    );
  }
}

class _DateGroup extends StatelessWidget {
  final String dateLabel;
  final List<Transaction> transactions;

  const _DateGroup({required this.dateLabel, required this.transactions});

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat('#,###');
    final dayTotal = transactions.fold(0, (sum, t) => sum + t.amount);
    final isPositive = dayTotal > 0;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                dateLabel,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: context.secondaryText,
                ),
              ),
              Text(
                '${isPositive ? '+' : '-'}₩${formatter.format(dayTotal.abs())}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isPositive
                      ? const Color(0xFF3B82F6)
                      : const Color(0xFFEF4444),
                ),
              ),
            ],
          ),
        ),
        Container(
          color: context.cardColor,
          child: Column(
            children: transactions
                .map((t) => _TransactionRow(transaction: t, formatter: formatter))
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _TransactionRow extends StatelessWidget {
  final Transaction transaction;
  final NumberFormat formatter;

  const _TransactionRow({required this.transaction, required this.formatter});

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.amount > 0;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: context.dividerColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(transaction.iconAsset,
                      style: const TextStyle(fontSize: 22)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: context.primaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      transaction.category,
                      style: TextStyle(
                        fontSize: 12,
                        color: context.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${isIncome ? '+' : '-'}₩${formatter.format(transaction.amount.abs())}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isIncome
                      ? const Color(0xFF3B82F6)
                      : AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
        const Divider(
            height: 1, indent: 20, endIndent: 20, color: AppTheme.divider),
      ],
    );
  }
}
