import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';

enum _Period { week, month, year }

class _CatStat {
  final String name;
  final Color color;
  final IconData icon;
  final int pct;
  final int amount;

  const _CatStat({
    required this.name,
    required this.color,
    required this.icon,
    required this.pct,
    required this.amount,
  });
}

const _categoryStats = [
  _CatStat(name: '식비', color: AppTheme.categoryFood, icon: Icons.restaurant_rounded, pct: 35, amount: 148000),
  _CatStat(name: '교통', color: AppTheme.categoryTransport, icon: Icons.directions_bus_rounded, pct: 20, amount: 84000),
  _CatStat(name: '카페', color: AppTheme.categoryCafe, icon: Icons.coffee_rounded, pct: 15, amount: 63000),
  _CatStat(name: '쇼핑', color: AppTheme.categoryShopping, icon: Icons.shopping_bag_rounded, pct: 10, amount: 42000),
  _CatStat(name: '생활', color: AppTheme.categoryLiving, icon: Icons.home_rounded, pct: 10, amount: 42000),
  _CatStat(name: '기타', color: AppTheme.categoryOther, icon: Icons.more_horiz_rounded, pct: 10, amount: 42000),
];

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  _Period _period = _Period.month;
  int _year = 2026;
  int _month = 4;

  // 단위: 만원
  static const _weekValues = [5.0, 3.2, 8.5, 12.0, 7.3, 4.1, 2.0];
  static const _monthValues = [8.0, 15.0, 10.0, 28.0, 1.3];
  static const _yearValues = [28.0, 32.0, 25.0, 42.0, 38.0, 31.0, 35.0, 29.0, 40.0, 33.0, 27.0, 22.0];

  static const _weekLabels = ['월', '화', '수', '목', '금', '토', '일'];
  static const _monthLabels = ['1주', '2주', '3주', '4주', '5주'];
  static const _yearLabels = ['1월', '2월', '3월', '4월', '5월', '6월', '7월', '8월', '9월', '10월', '11월', '12월'];

  List<double> get _values => switch (_period) {
        _Period.week => _weekValues,
        _Period.month => _monthValues,
        _Period.year => _yearValues,
      };

  List<String> get _labels => switch (_period) {
        _Period.week => _weekLabels,
        _Period.month => _monthLabels,
        _Period.year => _yearLabels,
      };

  double get _maxY => switch (_period) {
        _Period.week => 15.0,
        _Period.month => 30.0,
        _Period.year => 45.0,
      };

  double get _barWidth => switch (_period) {
        _Period.week => 26.0,
        _Period.month => 36.0,
        _Period.year => 14.0,
      };

  String get _navTitle => _period == _Period.year ? '$_year년' : '$_year년 $_month월';

  void _prev() => setState(() {
        if (_period == _Period.year) {
          _year--;
        } else {
          _month--;
          if (_month < 1) {
            _month = 12;
            _year--;
          }
        }
      });

  void _next() => setState(() {
        if (_period == _Period.year) {
          _year++;
        } else {
          _month++;
          if (_month > 12) {
            _month = 1;
            _year++;
          }
        }
      });

  List<BarChartGroupData> _buildGroups() {
    final vals = _values;
    final bw = _barWidth;
    return List.generate(
      vals.length,
      (i) => BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: vals[i],
            color: AppTheme.primary,
            width: bw,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final labels = _labels;
    final interval = _maxY / 3;

    return Scaffold(
      backgroundColor: context.bgColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Text(
                '통계',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: context.primaryText,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 기간 탭
                    Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          _PeriodTab(
                            label: '주',
                            selected: _period == _Period.week,
                            onTap: () => setState(() => _period = _Period.week),
                          ),
                          _PeriodTab(
                            label: '월',
                            selected: _period == _Period.month,
                            onTap: () => setState(() => _period = _Period.month),
                          ),
                          _PeriodTab(
                            label: '년',
                            selected: _period == _Period.year,
                            onTap: () => setState(() => _period = _Period.year),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 기간 네비게이션
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left, color: AppTheme.textPrimary),
                          onPressed: _prev,
                        ),
                        Text(
                          _navTitle,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: context.primaryText,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.chevron_right, color: AppTheme.textPrimary),
                          onPressed: _next,
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // 총 지출
                    const Text(
                      '총 지출',
                      style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₩423,000',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: context.primaryText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Row(
                      children: [
                        Icon(Icons.arrow_upward_rounded, size: 13, color: Color(0xFFFF6B6B)),
                        SizedBox(width: 2),
                        Text(
                          '지난달 대비 12%',
                          style: TextStyle(fontSize: 13, color: Color(0xFFFF6B6B)),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // 막대 차트
                    SizedBox(
                      height: 190,
                      child: BarChart(
                        BarChartData(
                          maxY: _maxY,
                          minY: 0,
                          barGroups: _buildGroups(),
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: interval,
                            getDrawingHorizontalLine: (_) => const FlLine(
                              color: Color(0xFFEEEEEE),
                              strokeWidth: 1,
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: interval,
                                reservedSize: 42,
                                getTitlesWidget: (value, meta) {
                                  if (value == 0) {
                                    return const Text('0',
                                        style: TextStyle(
                                            fontSize: 10,
                                            color: AppTheme.textSecondary));
                                  }
                                  if (value == interval ||
                                      value == interval * 2 ||
                                      value == _maxY) {
                                    return Text(
                                      '${value.toInt()}만',
                                      style: const TextStyle(
                                          fontSize: 10,
                                          color: AppTheme.textSecondary),
                                    );
                                  }
                                  return const SizedBox.shrink();
                                },
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 28,
                                getTitlesWidget: (value, meta) {
                                  final i = value.toInt();
                                  if (i >= 0 && i < labels.length) {
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        labels[i],
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: context.secondaryText,
                                        ),
                                      ),
                                    );
                                  }
                                  return const SizedBox.shrink();
                                },
                              ),
                            ),
                          ),
                          barTouchData: BarTouchData(enabled: false),
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // 카테고리 헤더
                    Row(
                      children: [
                        Text(
                          '카테고리별 지출',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: context.primaryText,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const StatDetailScreen()),
                          ),
                          child: const Row(
                            children: [
                              Text(
                                '전체보기',
                                style: TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textSecondary),
                              ),
                              Icon(Icons.chevron_right_rounded,
                                  size: 16, color: AppTheme.textSecondary),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // 카테고리 목록
                    ..._categoryStats.map((s) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _CategoryItem(stat: s),
                        )),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 기간 탭 ───────────────────────────────────────────────────────────

class _PeriodTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PeriodTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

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

// ── 카테고리 항목 ─────────────────────────────────────────────────────

class _CategoryItem extends StatelessWidget {
  final _CatStat stat;

  const _CategoryItem({required this.stat});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###');
    return Row(
      children: [
        // 아이콘 원형
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(color: stat.color, shape: BoxShape.circle),
          child: Icon(stat.icon, color: context.cardColor, size: 18),
        ),
        const SizedBox(width: 12),
        // 카테고리 이름
        SizedBox(
          width: 36,
          child: Text(
            stat.name,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: context.primaryText,
            ),
          ),
        ),
        const SizedBox(width: 8),
        // 진행 바
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: stat.pct / 100,
              minHeight: 5,
              backgroundColor: const Color(0xFFF0F0F0),
              valueColor: AlwaysStoppedAnimation<Color>(stat.color),
            ),
          ),
        ),
        const SizedBox(width: 10),
        // 비율
        SizedBox(
          width: 30,
          child: Text(
            '${stat.pct}%',
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: stat.color,
            ),
          ),
        ),
        const SizedBox(width: 12),
        // 금액
        SizedBox(
          width: 72,
          child: Text(
            '₩${fmt.format(stat.amount)}',
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: context.primaryText,
            ),
          ),
        ),
      ],
    );
  }
}

// ── 세부 내역 화면 (전체보기) ─────────────────────────────────────────

class StatDetailScreen extends StatelessWidget {
  const StatDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
        title: Text(
          '세부 내역',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: context.primaryText,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '카테고리별 지출',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: context.primaryText,
                  ),
                ),
                const Spacer(),
                const Row(
                  children: [
                    Text('전체보기',
                        style: TextStyle(
                            fontSize: 13, color: AppTheme.textSecondary)),
                    Icon(Icons.chevron_right_rounded,
                        size: 16, color: AppTheme.textSecondary),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            ..._categoryStats.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: _CategoryItem(stat: s),
                )),
          ],
        ),
      ),
    );
  }
}
