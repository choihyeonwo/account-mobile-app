import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'budget_setting_screen.dart';

// ── 알림 설정 메인 ────────────────────────────────────────────────────

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  // 푸시 알림 전체 허용
  bool _pushEnabled = false;

  // 지출 기록 알림
  bool _recordingEnabled = true;
  TimeOfDay _recordingTime = const TimeOfDay(hour: 21, minute: 0);

  // 예산 경고 알림
  bool _budgetEnabled = true;
  int _budgetThreshold = 80;

  // 주간 리포트
  bool _weeklyEnabled = true;
  String _reportDay = '월요일';
  TimeOfDay _reportTime = const TimeOfDay(hour: 9, minute: 0);

  String _fmtTime(TimeOfDay t) {
    final isPM = t.hour >= 12;
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '${isPM ? "오후" : "오전"} $h:$m';
  }

  String _fmtHour(TimeOfDay t) {
    final isPM = t.hour >= 12;
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    return '${isPM ? "오후" : "오전"} ${h}시';
  }

  // 예산 경고 알림 상세 페이지
  Future<void> _goToBudgetAlarm() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BudgetAlarmDetailScreen(
          initialThreshold: _budgetThreshold,
          onConfirm: (v) => setState(() => _budgetThreshold = v),
        ),
      ),
    );
  }

  // 주간 리포트 요일 + 시간 선택 상세 페이지
  Future<void> _goToWeeklyReport() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WeeklyReportDayScreen(
          initialDay: _reportDay,
          initialTime: _reportTime,
          onConfirm: (d, t) => setState(() {
            _reportDay = d;
            _reportTime = t;
          }),
        ),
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
          icon: const Icon(Icons.arrow_back_ios_rounded,
              size: 18, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('알림 설정',
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 안내 배너
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF0FF),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppTheme.primary.withValues(alpha: 0.2)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.notifications_outlined,
                            size: 18, color: AppTheme.primary),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '알림을 설정하려면 기기 관리 설정에서 알림 허용이 필요해요.',
                            style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.primary,
                                height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── 기록 및 관리 알림 ──────────────────────────────
                  const Text('기록 및 관리 알림',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary)),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      children: [
                        // 지출 기록 알림
                        _AlarmTile(
                          icon: Icons.edit_rounded,
                          iconColor: const Color(0xFF22C55E),
                          title: '지출 기록 알림',
                          subtitle: '알림 시간: ${_fmtTime(_recordingTime)}',
                          enabled: _recordingEnabled,
                          onToggle: (v) =>
                              setState(() => _recordingEnabled = v),
                          onTap: _recordingEnabled
                              ? () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          NotificationTimeSettingScreen(
                                        alarmTitle: '지출 기록 알림',
                                        initialTime: _recordingTime,
                                        onConfirm: (t) => setState(
                                            () => _recordingTime = t),
                                      ),
                                    ),
                                  );
                                }
                              : null,
                        ),
                        const Divider(
                            height: 1,
                            indent: 60,
                            color: Color(0xFFF3F4F6)),
                        // 예산 경고 알림
                        _AlarmTile(
                          icon: Icons.warning_amber_rounded,
                          iconColor: const Color(0xFFF59E0B),
                          title: '예산 경고 알림',
                          subtitle: '알림 기준: $_budgetThreshold%',
                          enabled: _budgetEnabled,
                          onToggle: (v) =>
                              setState(() => _budgetEnabled = v),
                          onTap:
                              _budgetEnabled ? _goToBudgetAlarm : null,
                        ),
                        const Divider(
                            height: 1,
                            indent: 60,
                            color: Color(0xFFF3F4F6)),
                        // 주간 리포트
                        _AlarmTile(
                          icon: Icons.bar_chart_rounded,
                          iconColor: const Color(0xFFEF4444),
                          title: '주간 리포트',
                          subtitle:
                              '알림 요일: $_reportDay / ${_fmtHour(_reportTime)}',
                          enabled: _weeklyEnabled,
                          onToggle: (v) =>
                              setState(() => _weeklyEnabled = v),
                          onTap: _weeklyEnabled
                              ? _goToWeeklyReport
                              : null,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── 기타 설정 ──────────────────────────────────────
                  const Text('기타 설정',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary)),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: (_pushEnabled
                                      ? AppTheme.primary
                                      : const Color(0xFF9CA3AF))
                                  .withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _pushEnabled
                                  ? Icons.notifications_active_rounded
                                  : Icons.notifications_off_outlined,
                              color: _pushEnabled
                                  ? AppTheme.primary
                                  : const Color(0xFF9CA3AF),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('푸시 알림 허용 상태',
                                    style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        color: AppTheme.textPrimary)),
                                const SizedBox(height: 2),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  child: Text(
                                    _pushEnabled ? '알림이 허용되었어요.' : '알림이 꺼져 있어요.',
                                    key: ValueKey(_pushEnabled),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: _pushEnabled
                                          ? AppTheme.primary
                                          : const Color(0xFF9CA3AF),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _pushEnabled,
                            onChanged: (v) => setState(() => _pushEnabled = v),
                            activeColor: AppTheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 안내
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded,
                            size: 16, color: AppTheme.textSecondary),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "알림이 오지 않나요?\n기기 설정 > 앱 > 'Money.Log'의 알림 권한을 확인해주세요.",
                            style: TextStyle(
                                fontSize: 12,
                                color: context.secondaryText,
                                height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 저장하기
          Padding(
            padding: EdgeInsets.fromLTRB(
                20, 0, 20, 20 + MediaQuery.of(context).padding.bottom),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('알림 설정이 저장되었습니다.'),
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: AppTheme.primary,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text('저장하기',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 알림 항목 타일 ─────────────────────────────────────────────────────

class _AlarmTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool enabled;
  final ValueChanged<bool> onToggle;
  final VoidCallback? onTap;

  const _AlarmTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.enabled,
    required this.onToggle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary)),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Text(subtitle,
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary)),
                      if (onTap != null) ...[
                        const SizedBox(width: 2),
                        const Icon(Icons.chevron_right_rounded,
                            size: 14, color: AppTheme.textSecondary),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            value: enabled,
            onChanged: onToggle,
            activeColor: AppTheme.primary,
          ),
        ],
      ),
    );
  }
}

// ── 알림 시간 설정 상세 ───────────────────────────────────────────────

class NotificationTimeSettingScreen extends StatefulWidget {
  final String alarmTitle;
  final TimeOfDay initialTime;
  final ValueChanged<TimeOfDay> onConfirm;

  const NotificationTimeSettingScreen({
    super.key,
    required this.alarmTitle,
    required this.initialTime,
    required this.onConfirm,
  });

  @override
  State<NotificationTimeSettingScreen> createState() =>
      _NotificationTimeSettingScreenState();
}

class _NotificationTimeSettingScreenState
    extends State<NotificationTimeSettingScreen> {
  late bool _isPM;
  late int _hourIdx; // 0-based → hour = _hourIdx + 1 (1~12)
  late int _minute;  // 0-59

  late FixedExtentScrollController _amPmCtrl;
  late FixedExtentScrollController _hourCtrl;
  late FixedExtentScrollController _minCtrl;

  static const _amPmLabels = ['오전', '오후'];
  static final _hourLabels =
      List.generate(12, (i) => '${i + 1}');
  static final _minLabels =
      List.generate(60, (i) => i.toString().padLeft(2, '0'));

  @override
  void initState() {
    super.initState();
    final t = widget.initialTime;
    _isPM = t.hour >= 12;
    final raw = t.hour % 12; // 0 if 12:xx
    _hourIdx = raw == 0 ? 11 : raw - 1;
    _minute = t.minute;

    _amPmCtrl = FixedExtentScrollController(initialItem: _isPM ? 1 : 0);
    _hourCtrl = FixedExtentScrollController(initialItem: _hourIdx);
    _minCtrl  = FixedExtentScrollController(initialItem: _minute);
  }

  @override
  void dispose() {
    _amPmCtrl.dispose();
    _hourCtrl.dispose();
    _minCtrl.dispose();
    super.dispose();
  }

  TimeOfDay get _result {
    int h = _hourIdx + 1;
    if (_isPM && h != 12) h += 12;
    if (!_isPM && h == 12) h = 0;
    return TimeOfDay(hour: h, minute: _minute);
  }

  String get _previewText {
    final t = _result;
    final isPM = t.hour >= 12;
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '매일 ${isPM ? "오후" : "오전"} $h:$m';
  }

  Widget _buildColumn({
    required FixedExtentScrollController ctrl,
    required List<String> labels,
    required int selectedIdx,
    required ValueChanged<int> onChanged,
  }) {
    return Expanded(
      child: SizedBox(
        height: 220,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 선택 강조 바
            Positioned(
              left: 6, right: 6,
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            ListWheelScrollView.useDelegate(
              controller: ctrl,
              itemExtent: 48,
              physics: const FixedExtentScrollPhysics(),
              diameterRatio: 2.8,
              squeeze: 1.0,
              overAndUnderCenterOpacity: 0.35,
              onSelectedItemChanged: onChanged,
              childDelegate: ListWheelChildBuilderDelegate(
                childCount: labels.length,
                builder: (_, i) {
                  final sel = i == selectedIdx;
                  return Center(
                    child: Text(
                      labels[i],
                      style: TextStyle(
                        fontSize: sel ? 22 : 17,
                        fontWeight: sel
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: sel
                            ? AppTheme.textPrimary
                            : AppTheme.textSecondary
                                .withValues(alpha: 0.4),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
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
          icon: const Icon(Icons.arrow_back_ios_rounded,
              size: 18, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('알림 시간 설정',
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Column(
                children: [
                  // 아이콘
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.access_time_rounded,
                        color: AppTheme.primary, size: 32),
                  ),
                  const SizedBox(height: 14),
                  Text('${widget.alarmTitle} 시간',
                      style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary)),
                  const SizedBox(height: 6),
                  const Text('매일 선택한 시간에 알림이 울려요.',
                      style: TextStyle(
                          fontSize: 13, color: AppTheme.textSecondary)),

                  const SizedBox(height: 28),

                  // 드럼롤 피커
                  Container(
                    decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(16)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        _buildColumn(
                          ctrl: _amPmCtrl,
                          labels: _amPmLabels,
                          selectedIdx: _isPM ? 1 : 0,
                          onChanged: (i) =>
                              setState(() => _isPM = i == 1),
                        ),
                        _buildColumn(
                          ctrl: _hourCtrl,
                          labels: _hourLabels,
                          selectedIdx: _hourIdx,
                          onChanged: (i) =>
                              setState(() => _hourIdx = i),
                        ),
                        _buildColumn(
                          ctrl: _minCtrl,
                          labels: _minLabels,
                          selectedIdx: _minute,
                          onChanged: (i) =>
                              setState(() => _minute = i),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 미리보기
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(14)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('미리보기',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary)),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.notifications_rounded,
                                color: AppTheme.primary, size: 18),
                            const SizedBox(width: 8),
                            Text(widget.alarmTitle,
                                style: const TextStyle(
                                    fontSize: 14,
                                    color: AppTheme.textPrimary)),
                            const Spacer(),
                            Text(_previewText,
                                style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textSecondary)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 확인 버튼
          Padding(
            padding: EdgeInsets.fromLTRB(
                20, 0, 20, 20 + MediaQuery.of(context).padding.bottom),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  widget.onConfirm(_result);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text('확인',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 예산 경고 알림 상세 페이지 ────────────────────────────────────────

class BudgetAlarmDetailScreen extends StatefulWidget {
  final int initialThreshold;
  final ValueChanged<int> onConfirm;

  const BudgetAlarmDetailScreen({
    super.key,
    required this.initialThreshold,
    required this.onConfirm,
  });

  @override
  State<BudgetAlarmDetailScreen> createState() =>
      _BudgetAlarmDetailScreenState();
}

class _BudgetAlarmDetailScreenState extends State<BudgetAlarmDetailScreen> {
  late int _threshold;

  static const int _totalBudget = 1200000;
  static final int _totalSpent =
      defaultBudgetCats.fold(0, (s, c) => s + c.spent);
  static final double _ratio =
      _totalBudget > 0 ? _totalSpent / _totalBudget : 0.0;

  @override
  void initState() {
    super.initState();
    _threshold = widget.initialThreshold;
  }

  Color get _statusColor {
    if (_ratio >= 1.0) return const Color(0xFFEF4444);
    if (_ratio >= 0.7) return const Color(0xFFF59E0B);
    return const Color(0xFF22C55E);
  }

  String get _statusEmoji {
    if (_ratio >= 1.0) return '🛑';
    if (_ratio >= 0.7) return '⚠️';
    return '✅';
  }

  String get _statusLabel {
    if (_ratio >= 1.0) return '이제 그만~';
    if (_ratio >= 0.7) return '위험해요';
    return '잘하고 있어요';
  }

  int get _alertAmount => (_totalBudget * _threshold / 100).round();

  static String _fmtKr(int v) {
    if (v >= 100000000) return '${(v / 100000000).toStringAsFixed(1)}억원';
    if (v >= 10000) {
      final man = v ~/ 10000;
      final rem = v % 10000;
      return rem == 0 ? '${man}만원' : '${man}만 ${rem}원';
    }
    return '${v}원';
  }

  @override
  Widget build(BuildContext context) {
    final pct = (_ratio * 100).clamp(0.0, 100.0);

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
        title: const Text('예산 경고 알림',
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                children: [
                  // 현재 예산 상태 카드
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(20)),
                    child: Column(
                      children: [
                        SizedBox(
                          width: 140,
                          height: 140,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 140,
                                height: 140,
                                child: CircularProgressIndicator(
                                  value: _ratio.clamp(0.0, 1.0),
                                  strokeWidth: 13,
                                  backgroundColor: const Color(0xFFF3F4F6),
                                  valueColor: AlwaysStoppedAnimation(
                                      _statusColor),
                                  strokeCap: StrokeCap.round,
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(_statusEmoji,
                                      style: const TextStyle(fontSize: 28)),
                                  const SizedBox(height: 2),
                                  Text('${pct.toStringAsFixed(0)}%',
                                      style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w800,
                                          color: _statusColor)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: _statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(_statusLabel,
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: _statusColor)),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${_fmtKr(_totalSpent)} 사용  /  ${_fmtKr(_totalBudget)} 예산',
                          style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 알림 기준 슬라이더
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('알림 기준',
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary)),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.primary
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text('$_threshold%',
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.primary)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text('예산의 몇 %를 사용했을 때 알림을 받을까요?',
                            style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary)),
                        Slider(
                          value: _threshold.toDouble(),
                          min: 50,
                          max: 100,
                          divisions: 10,
                          activeColor: AppTheme.primary,
                          inactiveColor: const Color(0xFFE5E7EB),
                          onChanged: (v) =>
                              setState(() => _threshold = v.round()),
                        ),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('50%',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textSecondary)),
                            Text('100%',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textSecondary)),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 알림 미리보기
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('알림 미리보기',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary)),
                        const SizedBox(height: 14),
                        _PreviewItem(
                          icon: Icons.notifications_rounded,
                          iconColor: const Color(0xFFF59E0B),
                          title: '$_threshold% 도달 시',
                          subtitle: '예산 경고 알림이 발송됩니다.',
                          badge: _fmtKr(_alertAmount),
                          badgeColor: const Color(0xFFF59E0B),
                        ),
                        const Divider(height: 20, color: Color(0xFFF3F4F6)),
                        _PreviewItem(
                          icon: Icons.notifications_rounded,
                          iconColor: const Color(0xFFEF4444),
                          title: '100% 도달 시',
                          subtitle: '예산 초과 알림이 발송됩니다.',
                          badge: _fmtKr(_totalBudget),
                          badgeColor: const Color(0xFFEF4444),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 카테고리별 현황
                  Container(
                    decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                          child: Text('카테고리별 예산 현황',
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary)),
                        ),
                        ...defaultBudgetCats
                            .where((c) => c.budget > 0)
                            .toList()
                            .asMap()
                            .entries
                            .map((entry) {
                          final i = entry.key;
                          final c = entry.value;
                          final filtered = defaultBudgetCats
                              .where((x) => x.budget > 0)
                              .toList();
                          final r = c.budget > 0
                              ? (c.spent / c.budget).clamp(0.0, 1.0)
                              : 0.0;
                          final over = c.spent > c.budget;
                          final nearThreshold =
                              (r * 100) >= _threshold && !over;
                          return Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 11),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                          color: c.color,
                                          shape: BoxShape.circle),
                                      child: Icon(c.icon,
                                          color: context.cardColor, size: 18),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment
                                                    .spaceBetween,
                                            children: [
                                              Text(c.name,
                                                  style: const TextStyle(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: AppTheme
                                                          .textPrimary)),
                                              if (over)
                                                const Text('초과',
                                                    style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: Color(
                                                            0xFFEF4444)))
                                              else if (nearThreshold)
                                                Text('$_threshold% 근접',
                                                    style: const TextStyle(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: Color(
                                                            0xFFF59E0B)))
                                              else
                                                Text(
                                                    '${(r * 100).toStringAsFixed(0)}%',
                                                    style: const TextStyle(
                                                        fontSize: 11,
                                                        color: AppTheme
                                                            .textSecondary)),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(100),
                                            child:
                                                LinearProgressIndicator(
                                              value: r,
                                              minHeight: 5,
                                              backgroundColor: const Color(
                                                  0xFFF3F4F6),
                                              valueColor:
                                                  AlwaysStoppedAnimation(
                                                over
                                                    ? const Color(
                                                        0xFFEF4444)
                                                    : nearThreshold
                                                        ? const Color(
                                                            0xFFF59E0B)
                                                        : c.color,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (i < filtered.length - 1)
                                const Divider(
                                    height: 1,
                                    indent: 64,
                                    color: Color(0xFFF3F4F6)),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.fromLTRB(
                20, 0, 20, 20 + MediaQuery.of(context).padding.bottom),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  widget.onConfirm(_threshold);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text('저장하기',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String badge;
  final Color badgeColor;

  const _PreviewItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary)),
              Text(subtitle,
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.textSecondary)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(badge,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: badgeColor)),
        ),
      ],
    );
  }
}

// ── 주간 리포트 요일 + 시간 선택 상세 페이지 ──────────────────────────

class WeeklyReportDayScreen extends StatefulWidget {
  final String initialDay;
  final TimeOfDay initialTime;
  final void Function(String day, TimeOfDay time) onConfirm;

  const WeeklyReportDayScreen({
    super.key,
    required this.initialDay,
    required this.initialTime,
    required this.onConfirm,
  });

  @override
  State<WeeklyReportDayScreen> createState() =>
      _WeeklyReportDayScreenState();
}

class _WeeklyReportDayScreenState extends State<WeeklyReportDayScreen> {
  late String _selectedDay;
  late bool _isPM;
  late int _hourIdx; // 0-based → hour = _hourIdx + 1 (1~12)

  late FixedExtentScrollController _amPmCtrl;
  late FixedExtentScrollController _hourCtrl;

  static const _days     = ['월', '화', '수', '목', '금', '토', '일'];
  static const _daysFull = ['월요일', '화요일', '수요일', '목요일', '금요일', '토요일', '일요일'];
  static const _amPmLabels = ['오전', '오후'];
  static final _hourLabels = List.generate(12, (i) => '${i + 1}시');

  @override
  void initState() {
    super.initState();
    _selectedDay = widget.initialDay;
    _isPM = widget.initialTime.hour >= 12;
    final raw = widget.initialTime.hour % 12;
    _hourIdx = raw == 0 ? 11 : raw - 1;

    _amPmCtrl = FixedExtentScrollController(initialItem: _isPM ? 1 : 0);
    _hourCtrl = FixedExtentScrollController(initialItem: _hourIdx);
  }

  @override
  void dispose() {
    _amPmCtrl.dispose();
    _hourCtrl.dispose();
    super.dispose();
  }

  String get _shortDay {
    final idx = _daysFull.indexOf(_selectedDay);
    return idx >= 0 ? _days[idx] : '월';
  }

  TimeOfDay get _selectedTime {
    int h = _hourIdx + 1;
    if (_isPM && h != 12) h += 12;
    if (!_isPM && h == 12) h = 0;
    return TimeOfDay(hour: h, minute: 0);
  }

  String get _previewTimeText {
    final amPm = _isPM ? '오후' : '오전';
    return '$amPm ${_hourIdx + 1}시';
  }

  Widget _buildHourColumn({
    required FixedExtentScrollController ctrl,
    required List<String> labels,
    required int selectedIdx,
    required ValueChanged<int> onChanged,
  }) {
    return Expanded(
      child: SizedBox(
        height: 180,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 6, right: 6,
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            ListWheelScrollView.useDelegate(
              controller: ctrl,
              itemExtent: 48,
              physics: const FixedExtentScrollPhysics(),
              diameterRatio: 2.8,
              overAndUnderCenterOpacity: 0.3,
              onSelectedItemChanged: onChanged,
              childDelegate: ListWheelChildBuilderDelegate(
                childCount: labels.length,
                builder: (_, i) {
                  final sel = i == selectedIdx;
                  return Center(
                    child: Text(
                      labels[i],
                      style: TextStyle(
                        fontSize: sel ? 20 : 16,
                        fontWeight:
                            sel ? FontWeight.w700 : FontWeight.w400,
                        color: sel
                            ? AppTheme.textPrimary
                            : AppTheme.textSecondary
                                .withValues(alpha: 0.35),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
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
          icon: const Icon(Icons.arrow_back_ios_rounded,
              size: 18, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('요일 및 시간 선택',
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── 요일 선택 ──────────────────────────────────────
                  const Text('알림 요일',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: context.cardColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(_days.length, (i) {
                        final sel = _daysFull[i] == _selectedDay;
                        return GestureDetector(
                          onTap: () => setState(
                              () => _selectedDay = _daysFull[i]),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: sel
                                  ? AppTheme.primary
                                  : const Color(0xFFF3F4F6),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              _days[i],
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: sel
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: sel
                                    ? Colors.white
                                    : AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── 시간 선택 (오전/오후 + 시) ───────────────────
                  const Text('알림 시간',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary)),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(16)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        _buildHourColumn(
                          ctrl: _amPmCtrl,
                          labels: _amPmLabels,
                          selectedIdx: _isPM ? 1 : 0,
                          onChanged: (i) =>
                              setState(() => _isPM = i == 1),
                        ),
                        _buildHourColumn(
                          ctrl: _hourCtrl,
                          labels: _hourLabels,
                          selectedIdx: _hourIdx,
                          onChanged: (i) =>
                              setState(() => _hourIdx = i),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── 미리보기 ──────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(14)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('미리보기',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary)),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.notifications_rounded,
                                color: AppTheme.primary, size: 18),
                            const SizedBox(width: 8),
                            const Text('주간 리포트',
                                style: TextStyle(
                                    fontSize: 14,
                                    color: AppTheme.textPrimary)),
                            const Spacer(),
                            Text(
                              '매주 ${_shortDay}요일 $previewTimeText',
                              style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.fromLTRB(
                20, 0, 20, 20 + MediaQuery.of(context).padding.bottom),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  widget.onConfirm(_selectedDay, _selectedTime);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text('확인',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String get previewTimeText => _previewTimeText;
}
