// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:typed_data';

import 'package:excel/excel.dart' hide Border;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/mock_transactions.dart';
import '../theme/app_theme.dart';

// ── 내부 거래 타입 ────────────────────────────────────────────────────

enum _TxType { income, expense, transfer }

class _TxRow {
  final DateTime date;
  final String title;
  final String category;
  final int amount;
  final _TxType type;

  const _TxRow({
    required this.date,
    required this.title,
    required this.category,
    required this.amount,
    required this.type,
  });
}

// 기존 mock 데이터 + 이체 샘플 데이터
List<_TxRow> get _allRows {
  final rows = allTransactions.map((t) {
    return _TxRow(
      date: t.date,
      title: t.title,
      category: t.category,
      amount: t.amount,
      type: t.amount >= 0 ? _TxType.income : _TxType.expense,
    );
  }).toList();

  rows.addAll([
    _TxRow(date: DateTime(2026, 4, 10), title: '주거래 통장 이체', category: '이체', amount: 500000, type: _TxType.transfer),
    _TxRow(date: DateTime(2026, 4, 5),  title: '적금 자동 이체',   category: '이체', amount: 300000, type: _TxType.transfer),
    _TxRow(date: DateTime(2026, 3, 20), title: '비상금 통장 이체', category: '이체', amount: 200000, type: _TxType.transfer),
  ]);

  rows.sort((a, b) => b.date.compareTo(a.date));
  return rows;
}

final _fmt      = NumberFormat('#,###');
final _dateFmt  = DateFormat('yyyy.MM.dd');
final _excelFmt = DateFormat('yyyy-MM-dd');

// ── Screen 1: 데이터 관리 현황 ────────────────────────────────────────

class DataManagementScreen extends StatelessWidget {
  const DataManagementScreen({super.key});

  static const double _totalMB = 50.0;
  static const double _usedMB  = 12.4;
  static const double _availMB = _totalMB - _usedMB;

  @override
  Widget build(BuildContext context) {
    final rows    = _allRows;
    final income  = rows.where((r) => r.type == _TxType.income).length;
    final expense = rows.where((r) => r.type == _TxType.expense).length;
    final total   = rows.length;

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
        title: const Text('데이터 관리',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── 데이터 사용 현황 ──────────────────────────────────
            const Text('데이터 사용 현황',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  // 도넛 차트
                  SizedBox(
                    width: 110,
                    height: 110,
                    child: Stack(
                      children: [
                        PieChart(
                          PieChartData(
                            sections: [
                              PieChartSectionData(
                                value: _usedMB,
                                color: AppTheme.primary,
                                radius: 20,
                                showTitle: false,
                              ),
                              PieChartSectionData(
                                value: _availMB,
                                color: const Color(0xFFE5E7EB),
                                radius: 20,
                                showTitle: false,
                              ),
                            ],
                            centerSpaceRadius: 34,
                            sectionsSpace: 2,
                          ),
                        ),
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('12.4 MB',
                                  style: TextStyle(
                                      fontSize: 13, fontWeight: FontWeight.w800,
                                      color: context.primaryText, letterSpacing: -0.3)),
                              Text('사용 중',
                                  style: TextStyle(fontSize: 9.5, color: AppTheme.textSecondary)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  // 용량 지표
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _capacityItem('전체 용량', '${_totalMB.toInt()} MB', AppTheme.textSecondary),
                      const SizedBox(height: 18),
                      _capacityItem('사용 가능', '${_availMB.toStringAsFixed(1)} MB', AppTheme.primary),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ── 통계 테이블 ──────────────────────────────────────
            Container(
              decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  _statRow(Icons.list_alt_rounded,       AppTheme.primary,           '전체 내역 수', '${_fmt.format(total)} 건'),
                  const Divider(height: 1, indent: 52, color: Color(0xFFF3F4F6)),
                  _statRow(Icons.arrow_downward_rounded,  const Color(0xFFEF4444),   '지출 내역',   '${_fmt.format(expense)} 건'),
                  const Divider(height: 1, indent: 52, color: Color(0xFFF3F4F6)),
                  _statRow(Icons.arrow_upward_rounded,    const Color(0xFF22C55E),   '수입 내역',   '${_fmt.format(income)} 건'),
                  const Divider(height: 1, indent: 52, color: Color(0xFFF3F4F6)),
                  _statRow(Icons.grid_view_rounded,       const Color(0xFFA855F7),   '카테고리 수', '28 개'),
                  const Divider(height: 1, indent: 52, color: Color(0xFFF3F4F6)),
                  _statRow(Icons.attach_file_rounded,     const Color(0xFFF59E0B),   '첨부 파일',   '24 개 (2.1 MB)'),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── 관리 메뉴 ────────────────────────────────────────
            Container(
              decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  _ManageTile(
                    icon: Icons.file_download_outlined,
                    iconColor: const Color(0xFF22C55E),
                    title: 'CSV 내보내기',
                    subtitle: '내역 데이터를 파일로 저장합니다.',
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const ExcelExportScreen())),
                  ),
                  const Divider(height: 1, indent: 60, color: Color(0xFFF3F4F6)),
                  _ManageTile(
                    icon: Icons.delete_sweep_outlined,
                    iconColor: const Color(0xFFF59E0B),
                    title: '오래된 데이터 정리',
                    subtitle: '선택한 기간 이전의 데이터를 정리합니다.',
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const OldDataCleanupScreen())),
                  ),
                  const Divider(height: 1, indent: 60, color: Color(0xFFF3F4F6)),
                  _ManageTile(
                    icon: Icons.delete_forever_rounded,
                    iconColor: const Color(0xFFEF4444),
                    title: '모든 데이터 삭제',
                    subtitle: '모든 데이터를 삭제하고 초기화합니다.',
                    titleColor: const Color(0xFFEF4444),
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => DeleteAllDataScreen(total: total))),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── 안내 카드 ────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF0FF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 18, color: AppTheme.primary),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '데이터 관리는 기기 내 저장된 정보만 관리할 수 있습니다.\n클라우드 동기화가 필요한 경우 별도 설정이 필요합니다.\n백업 후 진행하시는 것을 권장합니다.',
                      style: TextStyle(fontSize: 12, color: AppTheme.primary, height: 1.5),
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

  Widget _capacityItem(String label, String value, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        const SizedBox(height: 3),
        Text(value,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: valueColor)),
      ],
    );
  }

  Widget _statRow(IconData icon, Color iconColor, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label,
                style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary)),
          ),
          Text(value,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
        ],
      ),
    );
  }
}

class _ManageTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Color? titleColor;
  final VoidCallback onTap;

  const _ManageTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.titleColor,
  });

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
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500,
                          color: titleColor ?? AppTheme.textPrimary)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 20, color: AppTheme.textSecondary),
          ],
        ),
      ),
    );
  }
}

// ── Screen 2: 엑셀 내보내기 ───────────────────────────────────────────

class ExcelExportScreen extends StatefulWidget {
  const ExcelExportScreen({super.key});

  @override
  State<ExcelExportScreen> createState() => _ExcelExportScreenState();
}

class _ExcelExportScreenState extends State<ExcelExportScreen> {
  DateTime _startDate = DateTime(DateTime.now().year, 1, 1);
  DateTime _endDate   = DateTime.now();

  bool _includeExpense  = true;
  bool _includeIncome   = true;
  bool _includeTransfer = false;

  bool _isExporting = false;

  Future<void> _pickRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
      locale: const Locale('ko'),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppTheme.primary,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;
    setState(() {
      _startDate = picked.start;
      _endDate   = picked.end;
    });
  }

  List<_TxRow> get _filtered {
    return _allRows.where((r) {
      if (r.date.isBefore(_startDate)) return false;
      if (r.date.isAfter(_endDate.add(const Duration(days: 1)))) return false;
      if (r.type == _TxType.expense  && !_includeExpense)  return false;
      if (r.type == _TxType.income   && !_includeIncome)   return false;
      if (r.type == _TxType.transfer && !_includeTransfer) return false;
      return true;
    }).toList();
  }

  String _typeName(_TxType t) {
    switch (t) {
      case _TxType.income:   return '수입';
      case _TxType.expense:  return '지출';
      case _TxType.transfer: return '이체';
    }
  }

  Future<void> _export() async {
    final rows = _filtered;
    if (rows.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('내보낼 데이터가 없습니다.'), behavior: SnackBarBehavior.floating),
      );
      return;
    }

    setState(() => _isExporting = true);

    try {
      final excel = Excel.createExcel();
      final sheet = excel['거래내역'];

      // 헤더
      sheet.appendRow([
        TextCellValue('날짜'),
        TextCellValue('내용'),
        TextCellValue('카테고리'),
        TextCellValue('유형'),
        TextCellValue('금액'),
      ]);

      // 헤더 스타일
      for (int col = 0; col < 5; col++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0));
        cell.cellStyle = CellStyle(
          bold: true,
          backgroundColorHex: ExcelColor.fromHexString('#6B7BFF'),
          fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
        );
      }

      // 데이터 행
      for (final r in rows) {
        sheet.appendRow([
          TextCellValue(_excelFmt.format(r.date)),
          TextCellValue(r.title),
          TextCellValue(r.category),
          TextCellValue(_typeName(r.type)),
          IntCellValue(r.amount.abs()),
        ]);
      }

      // 컬럼 너비
      sheet.setColumnWidth(0, 14);
      sheet.setColumnWidth(1, 24);
      sheet.setColumnWidth(2, 14);
      sheet.setColumnWidth(3, 8);
      sheet.setColumnWidth(4, 14);

      final bytes = excel.encode();
      if (bytes == null) throw Exception('encode failed');

      final fileName =
          '거래내역_${_dateFmt.format(_startDate).replaceAll('.', '')}_${_dateFmt.format(_endDate).replaceAll('.', '')}.xlsx';

      final blob = html.Blob(
        [Uint8List.fromList(bytes)],
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: url)
        ..setAttribute('download', fileName)
        ..click();
      html.Url.revokeObjectUrl(url);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$fileName 다운로드 완료 (${rows.length}건)'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFF22C55E),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('내보내기 실패: $e'), behavior: SnackBarBehavior.floating),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = _filtered.length;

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
        title: const Text('엑셀 내보내기',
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
                  // 안내 문구
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFBBF7D0)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.file_download_outlined, size: 18, color: Color(0xFF16A34A)),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '선택한 기간과 항목의 거래 내역을 엑셀 파일(.xlsx)로 다운로드합니다.',
                            style: TextStyle(fontSize: 12, color: Color(0xFF166534), height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 내보내기 기간
                  const Text('내보내기 기간',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: _DateButton(
                            label: '시작일',
                            date: _startDate,
                            onTap: _pickRange,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text('~', style: TextStyle(fontSize: 18, color: AppTheme.textSecondary)),
                        ),
                        Expanded(
                          child: _DateButton(
                            label: '종료일',
                            date: _endDate,
                            onTap: _pickRange,
                            crossAxisAlignment: CrossAxisAlignment.end,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 항목 선택
                  const Text('항목 선택',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(14)),
                    child: Column(
                      children: [
                        _CheckTile(
                          icon: Icons.arrow_downward_rounded,
                          iconColor: const Color(0xFFEF4444),
                          label: '지출 내역',
                          value: _includeExpense,
                          onChanged: (v) => setState(() => _includeExpense = v),
                        ),
                        const Divider(height: 1, indent: 58, color: Color(0xFFF3F4F6)),
                        _CheckTile(
                          icon: Icons.arrow_upward_rounded,
                          iconColor: const Color(0xFF22C55E),
                          label: '수입 내역',
                          value: _includeIncome,
                          onChanged: (v) => setState(() => _includeIncome = v),
                        ),
                        const Divider(height: 1, indent: 58, color: Color(0xFFF3F4F6)),
                        _CheckTile(
                          icon: Icons.swap_horiz_rounded,
                          iconColor: const Color(0xFF3B82F6),
                          label: '이체 내역',
                          value: _includeTransfer,
                          onChanged: (v) => setState(() => _includeTransfer = v),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 필터 결과 안내
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F0FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.receipt_long_outlined, size: 16, color: AppTheme.primary),
                        const SizedBox(width: 8),
                        Text('내보낼 거래: $count건',
                            style: const TextStyle(fontSize: 13, color: AppTheme.primary, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 내보내기 버튼
          Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).padding.bottom),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isExporting ? null : _export,
                icon: _isExporting
                    ? const SizedBox(width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.download_rounded, size: 20),
                label: Text(_isExporting ? '내보내는 중...' : '내보내기',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF22C55E),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFE5E7EB),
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

class _DateButton extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;
  final CrossAxisAlignment crossAxisAlignment;
  const _DateButton({
    required this.label,
    required this.date,
    required this.onTap,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    final isEnd = crossAxisAlignment == CrossAxisAlignment.end;
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: crossAxisAlignment,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: isEnd
                  ? [
                      const Icon(Icons.calendar_today_rounded, size: 14, color: AppTheme.textSecondary),
                      const SizedBox(width: 4),
                      Text(_dateFmt.format(date),
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                    ]
                  : [
                      Text(_dateFmt.format(date),
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                      const SizedBox(width: 4),
                      const Icon(Icons.calendar_today_rounded, size: 14, color: AppTheme.textSecondary),
                    ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _CheckTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
            ),
            Checkbox(
              value: value,
              onChanged: (v) => onChanged(v ?? false),
              activeColor: AppTheme.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Screen 3: 오래된 데이터 정리 ──────────────────────────────────────

enum _CleanupPreset { months3, months6, year1, year2, custom }

class OldDataCleanupScreen extends StatefulWidget {
  const OldDataCleanupScreen({super.key});

  @override
  State<OldDataCleanupScreen> createState() => _OldDataCleanupScreenState();
}

class _OldDataCleanupScreenState extends State<OldDataCleanupScreen> {
  _CleanupPreset _preset = _CleanupPreset.months3;
  DateTime _customStart  = DateTime(DateTime.now().year - 1, 1, 1);
  DateTime _customEnd    = DateTime(DateTime.now().year - 1, 12, 31);

  DateTime _computeCutoff() {
    final now = DateTime.now();
    switch (_preset) {
      case _CleanupPreset.months3:
        return DateTime(now.year, now.month - 3, now.day);
      case _CleanupPreset.months6:
        return DateTime(now.year, now.month - 6, now.day);
      case _CleanupPreset.year1:
        return DateTime(now.year - 1, now.month, now.day);
      case _CleanupPreset.year2:
        return DateTime(now.year - 2, now.month, now.day);
      case _CleanupPreset.custom:
        return _customEnd;
    }
  }

  List<_TxRow> get _targetRows {
    if (_preset == _CleanupPreset.custom) {
      return _allRows.where((r) =>
          !r.date.isBefore(_customStart) &&
          r.date.isBefore(_customEnd.add(const Duration(days: 1)))).toList();
    }
    final cutoff = _computeCutoff();
    return _allRows.where((r) => r.date.isBefore(cutoff)).toList();
  }

  String _cutoffLabel() {
    if (_preset == _CleanupPreset.custom) {
      return '${_dateFmt.format(_customStart)} ~ ${_dateFmt.format(_customEnd)}';
    }
    return '~ ${_dateFmt.format(_computeCutoff())} 이전';
  }

  Future<void> _pickCustomDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _customStart : _customEnd,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale('ko'),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _customStart = picked;
        if (_customStart.isAfter(_customEnd)) _customEnd = _customStart;
      } else {
        _customEnd = picked;
        if (_customEnd.isBefore(_customStart)) _customStart = _customEnd;
      }
    });
  }

  void _execute() {
    final count = _targetRows.length;
    if (count == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('해당 기간에 정리할 데이터가 없습니다.'),
            behavior: SnackBarBehavior.floating),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('데이터 정리 확인',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        content: Text(
          '${_cutoffLabel()} 데이터 $count건을 삭제하시겠습니까?',
          style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$count건 정리 완료'),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: AppTheme.primary,
                ),
              );
            },
            child: const Text('정리하기',
                style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count   = _targetRows.length;
    final spaceMB = (count * 0.011).toStringAsFixed(1);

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
        title: const Text('오래된 데이터 정리',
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
                  // 경고 카드
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.warning_amber_rounded, size: 18, color: Color(0xFFF59E0B)),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '정리된 데이터는 복구할 수 없습니다.\n중요한 데이터는 백업 후 진행해주세요.',
                            style: TextStyle(fontSize: 12.5, color: Color(0xFF92400E), height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 정리 기준
                  const Text('정리 기준',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(14)),
                    child: Column(
                      children: [
                        _PresetTile(label: '3개월 이전', value: _CleanupPreset.months3, groupValue: _preset,
                            onChanged: (v) => setState(() => _preset = v)),
                        const Divider(height: 1, indent: 52, color: Color(0xFFF3F4F6)),
                        _PresetTile(label: '6개월 이전', value: _CleanupPreset.months6, groupValue: _preset,
                            onChanged: (v) => setState(() => _preset = v)),
                        const Divider(height: 1, indent: 52, color: Color(0xFFF3F4F6)),
                        _PresetTile(label: '1년 이전',   value: _CleanupPreset.year1,   groupValue: _preset,
                            onChanged: (v) => setState(() => _preset = v)),
                        const Divider(height: 1, indent: 52, color: Color(0xFFF3F4F6)),
                        _PresetTile(label: '2년 이전',   value: _CleanupPreset.year2,   groupValue: _preset,
                            onChanged: (v) => setState(() => _preset = v)),
                        const Divider(height: 1, indent: 52, color: Color(0xFFF3F4F6)),
                        _PresetTile(label: '직접 선택',  value: _CleanupPreset.custom,  groupValue: _preset,
                            onChanged: (v) => setState(() => _preset = v)),
                        if (_preset == _CleanupPreset.custom) ...[
                          const Divider(height: 1, color: Color(0xFFF3F4F6)),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                            child: Row(
                              children: [
                                Expanded(child: _CustomDateField(
                                    label: '시작일', date: _customStart,
                                    onTap: () => _pickCustomDate(isStart: true))),
                                const SizedBox(width: 12),
                                Expanded(child: _CustomDateField(
                                    label: '종료일', date: _customEnd,
                                    onTap: () => _pickCustomDate(isStart: false))),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 삭제될 데이터 미리보기
                  const Text('삭제될 데이터 미리보기',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(14)),
                    child: Column(
                      children: [
                        _PreviewRow(label: '삭제 기간', value: _cutoffLabel()),
                        const Divider(height: 18, color: Color(0xFFF3F4F6)),
                        _PreviewRow(label: '삭제될 내역 수', value: '${_fmt.format(count)} 건'),
                        const Divider(height: 18, color: Color(0xFFF3F4F6)),
                        _PreviewRow(label: '예상 확보 공간', value: '$spaceMB MB'),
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
              child: ElevatedButton(
                onPressed: count > 0 ? _execute : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFE5E7EB),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text('데이터 정리하기',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetTile extends StatelessWidget {
  final String label;
  final _CleanupPreset value;
  final _CleanupPreset groupValue;
  final ValueChanged<_CleanupPreset> onChanged;
  const _PresetTile({
    required this.label, required this.value,
    required this.groupValue, required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    return GestureDetector(
      onTap: () => onChanged(value),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 20, height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppTheme.primary : const Color(0xFFD1D5DB),
                  width: selected ? 6 : 2,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Text(label,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected ? AppTheme.textPrimary : AppTheme.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _CustomDateField extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;
  const _CustomDateField({required this.label, required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                  const SizedBox(height: 2),
                  Text(_dateFmt.format(date),
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                ],
              ),
            ),
            const Icon(Icons.calendar_today_rounded, size: 14, color: AppTheme.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  final String label;
  final String value;
  const _PreviewRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
        Text(value,
            style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
      ],
    );
  }
}

// ── Screen 4: 모든 데이터 삭제 ───────────────────────────────────────

class DeleteAllDataScreen extends StatefulWidget {
  final int total;
  const DeleteAllDataScreen({super.key, required this.total});

  @override
  State<DeleteAllDataScreen> createState() => _DeleteAllDataScreenState();
}

class _DeleteAllDataScreenState extends State<DeleteAllDataScreen> {
  bool _confirm1 = false;
  bool _confirm2 = false;

  bool get _canDelete => _confirm1 && _confirm2;

  void _deleteAll() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('정말 삭제하시겠습니까?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFFEF4444))),
        content: const Text(
          '모든 거래 내역이 영구적으로 삭제됩니다.\n이 작업은 되돌릴 수 없습니다.',
          style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // 다이얼로그 닫기
              Navigator.pop(context); // 이전 페이지로
            },
            child: const Text('취소', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // 다이얼로그 닫기
              Navigator.pop(context); // 이전 페이지로
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('모든 데이터가 삭제되었습니다.'),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: Color(0xFFEF4444),
                ),
              );
            },
            child: const Text('확인',
                style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.w700)),
          ),
        ],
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
        title: const Text('모든 데이터 삭제',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Color(0xFFEF4444))),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                children: [
                  // 심각 경고 카드
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFFECACA), width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 56, height: 56,
                          decoration: const BoxDecoration(
                            color: Color(0xFFEF4444),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.delete_forever_rounded, color: context.cardColor, size: 28),
                        ),
                        const SizedBox(height: 14),
                        const Text('모든 데이터가 영구 삭제됩니다',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFFEF4444))),
                        const SizedBox(height: 6),
                        const Text(
                          '모든 거래 내역이 영구적으로 삭제되며\n복구가 불가능합니다.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: Color(0xFF991B1B), height: 1.5),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 삭제될 항목 통계
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(14)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('삭제될 항목',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                        const SizedBox(height: 12),
                        _DeleteStatRow(icon: Icons.receipt_long_rounded, label: '전체 거래 내역', value: '${widget.total}건'),
                        const SizedBox(height: 10),
                        const _DeleteStatRow(icon: Icons.swap_horiz_rounded, label: '이체 설정', value: '전체'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 확인 체크박스
                  Container(
                    decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(14)),
                    child: Column(
                      children: [
                        _ConfirmCheckTile(
                          label: '모든 거래 내역이 삭제됨을 이해합니다.',
                          value: _confirm1,
                          onChanged: (v) => setState(() => _confirm1 = v),
                        ),
                        const Divider(height: 1, indent: 16, color: Color(0xFFF3F4F6)),
                        _ConfirmCheckTile(
                          label: '삭제된 데이터는 다시 복구할 수 없음을 이해합니다.',
                          value: _confirm2,
                          onChanged: (v) => setState(() => _confirm2 = v),
                        ),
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
                onPressed: _canDelete ? _deleteAll : null,
                icon: const Icon(Icons.delete_forever_rounded, size: 20),
                label: const Text('모든 데이터 삭제',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFFE5E7EB),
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

class _DeleteStatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _DeleteStatRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFFEF4444)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
        ),
        Text(value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFFEF4444))),
      ],
    );
  }
}

class _ConfirmCheckTile extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ConfirmCheckTile({required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Checkbox(
              value: value,
              onChanged: (v) => onChanged(v ?? false),
              activeColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(label,
                  style: TextStyle(fontSize: 13, color: context.primaryText, height: 1.4)),
            ),
          ],
        ),
      ),
    );
  }
}
