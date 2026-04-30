import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/mock_transactions.dart';
import '../models/category.dart';
import '../theme/app_theme.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  String _query = '';
  List<String> _recentSearches = List.from(recentSearches);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
    _controller.addListener(() {
      setState(() => _query = _controller.text.trim());
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  List<Transaction> get _results {
    if (_query.isEmpty) return [];
    final q = _query.toLowerCase();
    return allTransactions
        .where((t) =>
            t.title.toLowerCase().contains(q) ||
            t.category.toLowerCase().contains(q))
        .toList();
  }

  void _submitSearch(String keyword) {
    if (keyword.trim().isEmpty) return;
    _controller.text = keyword;
    _controller.selection =
        TextSelection.collapsed(offset: keyword.length);
    setState(() {
      _query = keyword;
      if (!_recentSearches.contains(keyword)) {
        _recentSearches.insert(0, keyword);
        if (_recentSearches.length > 5) _recentSearches.removeLast();
      }
    });
    _focusNode.unfocus();
  }

  void _clearRecent() {
    setState(() => _recentSearches.clear());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _SearchBar(
              controller: _controller,
              focusNode: _focusNode,
              onCancel: () => Navigator.pop(context),
              onSubmit: _submitSearch,
            ),
            Expanded(
              child: _query.isEmpty
                  ? _EmptySearchBody(
                      recentSearches: _recentSearches,
                      onRecentTap: _submitSearch,
                      onPopularTap: _submitSearch,
                      onClearRecent: _clearRecent,
                    )
                  : _SearchResults(
                      query: _query,
                      results: _results,
                      onClear: () {
                        _controller.clear();
                        _focusNode.requestFocus();
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onCancel;
  final ValueChanged<String> onSubmit;

  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.onCancel,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 16, 8),
      child: Row(
        children: [
          const SizedBox(width: 4),
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: context.dividerColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  const Icon(Icons.search_rounded,
                      size: 20, color: AppTheme.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      focusNode: focusNode,
                      textInputAction: TextInputAction.search,
                      onSubmitted: onSubmit,
                      style: TextStyle(
                        fontSize: 14,
                        color: context.primaryText,
                      ),
                      decoration: InputDecoration(
                        hintText: '검색어를 입력하세요',
                        hintStyle: TextStyle(
                          fontSize: 14,
                          color: context.secondaryText,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  StatefulBuilder(
                    builder: (_, setState) {
                      return controller.text.isNotEmpty
                          ? GestureDetector(
                              onTap: () {
                                controller.clear();
                                focusNode.requestFocus();
                              },
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8),
                                child: Icon(Icons.cancel_rounded,
                                    size: 18, color: AppTheme.textSecondary),
                              ),
                            )
                          : const SizedBox(width: 8);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onCancel,
            child: Text(
              '취소',
              style: TextStyle(
                fontSize: 14,
                color: context.secondaryText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptySearchBody extends StatelessWidget {
  final List<String> recentSearches;
  final ValueChanged<String> onRecentTap;
  final ValueChanged<String> onPopularTap;
  final VoidCallback onClearRecent;

  const _EmptySearchBody({
    required this.recentSearches,
    required this.onRecentTap,
    required this.onPopularTap,
    required this.onClearRecent,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        if (recentSearches.isNotEmpty) ...[
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '최근 검색어',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: context.primaryText,
                ),
              ),
              GestureDetector(
                onTap: onClearRecent,
                child: const Text(
                  '전체 삭제',
                  style: TextStyle(
                      fontSize: 12, color: AppTheme.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: recentSearches
                .map((s) => _Chip(label: s, onTap: () => onRecentTap(s)))
                .toList(),
          ),
        ],
        const SizedBox(height: 28),
        Text(
          '인기 검색어',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: context.primaryText,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: popularSearches
              .map((s) => _Chip(label: s, onTap: () => onPopularTap(s)))
              .toList(),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _Chip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.divider),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: context.primaryText,
          ),
        ),
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  final String query;
  final List<Transaction> results;
  final VoidCallback onClear;

  const _SearchResults({
    required this.query,
    required this.results,
    required this.onClear,
  });

  Map<String, List<Transaction>> _groupByDate() {
    final map = <String, List<Transaction>>{};
    for (final t in results) {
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
    final formatter = NumberFormat('#,###');

    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off_rounded,
                size: 48, color: AppTheme.textSecondary),
            const SizedBox(height: 12),
            Text(
              "'$query' 검색 결과가 없습니다",
              style: TextStyle(
                  color: context.secondaryText, fontSize: 14),
            ),
          ],
        ),
      );
    }

    final grouped = _groupByDate();
    final total = results.fold(0, (sum, t) => sum + t.amount);
    final isPositive = total > 0;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$query 검색 결과 (${results.length})',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: context.primaryText,
                ),
              ),
              GestureDetector(
                onTap: onClear,
                child: const Text(
                  '전체 초기화',
                  style: TextStyle(
                      fontSize: 12, color: AppTheme.textSecondary),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            children: [
              ...grouped.entries.map((entry) => _ResultGroup(
                    dateLabel: entry.key,
                    transactions: entry.value,
                    formatter: formatter,
                  )),
              const Divider(height: 1, color: AppTheme.divider),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '총 ${results.length}건',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: context.primaryText,
                      ),
                    ),
                    Text(
                      '${isPositive ? '+' : '-'}₩${formatter.format(total.abs())}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isPositive
                            ? const Color(0xFF3B82F6)
                            : const Color(0xFFEF4444),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ResultGroup extends StatelessWidget {
  final String dateLabel;
  final List<Transaction> transactions;
  final NumberFormat formatter;

  const _ResultGroup({
    required this.dateLabel,
    required this.transactions,
    required this.formatter,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Text(
            dateLabel,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: context.secondaryText,
            ),
          ),
        ),
        Container(
          color: context.cardColor,
          child: Column(
            children: transactions.map((t) {
              final isIncome = t.amount > 0;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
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
                            child: Text(t.iconAsset,
                                style: const TextStyle(fontSize: 22)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.title,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: context.primaryText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                t.category,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${isIncome ? '+' : '-'}₩${formatter.format(t.amount.abs())}',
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
                      height: 1,
                      indent: 20,
                      endIndent: 20,
                      color: AppTheme.divider),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
