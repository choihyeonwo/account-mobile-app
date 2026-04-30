import 'package:flutter/material.dart';
import '../models/notification_item.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationType? _selectedType; // null = 전체

  static const _filters = <({String label, NotificationType? type})>[
    (label: '전체',       type: null),
    (label: '기록 리마인드', type: NotificationType.record),
    (label: '예산 경고',   type: NotificationType.budget),
    (label: '주간 리포트', type: NotificationType.weekly),
    (label: '시스템',     type: NotificationType.system),
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: notificationService,
      builder: (context, _) {
        final items = notificationService.byType(_selectedType);
        return Scaffold(
          backgroundColor: context.bgColor,
          appBar: AppBar(
            backgroundColor: context.bgColor,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new_rounded,
                  color: context.primaryText, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text('알림',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: context.primaryText)),
            centerTitle: true,
            actions: [
              if (notificationService.unreadCount > 0)
                TextButton(
                  onPressed: () {
                    notificationService.markAllRead();
                  },
                  child: const Text('모두 읽음',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primary)),
                ),
            ],
          ),
          body: Column(
            children: [
              // 필터 칩
              SizedBox(
                height: 44,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final f = _filters[i];
                    final sel = _selectedType == f.type;
                    final typeCount = f.type == null
                        ? notificationService.unreadCount
                        : notificationService
                            .byType(f.type)
                            .where((n) => !n.isRead)
                            .length;
                    return GestureDetector(
                      onTap: () =>
                          setState(() => _selectedType = f.type),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color:
                              sel ? AppTheme.primary : context.cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: sel
                                ? AppTheme.primary
                                : context.dividerColor,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(f.label,
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: sel
                                        ? Colors.white
                                        : context.secondaryText)),
                            if (typeCount > 0) ...[
                              const SizedBox(width: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 5, vertical: 1),
                                decoration: BoxDecoration(
                                  color: sel
                                      ? Colors.white.withValues(alpha: 0.3)
                                      : AppTheme.primary,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text('$typeCount',
                                    style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: sel
                                            ? Colors.white
                                            : Colors.white)),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 8),

              // 목록
              Expanded(
                child: items.isEmpty
                    ? _buildEmpty()
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        padding:
                            const EdgeInsets.fromLTRB(20, 4, 20, 32),
                        itemCount: items.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 8),
                        itemBuilder: (_, i) => _NotificationCard(
                          item: items[i],
                          onTap: () =>
                              notificationService.markRead(items[i].id),
                          onDismiss: () =>
                              notificationService.remove(items[i].id),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.notifications_off_outlined,
                color: AppTheme.primary, size: 34),
          ),
          const SizedBox(height: 16),
          Text('알림이 없어요',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: context.primaryText)),
          const SizedBox(height: 6),
          Text('새로운 알림이 오면 여기에 표시돼요.',
              style: TextStyle(
                  fontSize: 13, color: context.secondaryText)),
        ],
      ),
    );
  }
}

// ── 알림 카드 ──────────────────────────────────────────────────────────

class _NotificationCard extends StatelessWidget {
  final NotificationItem item;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const _NotificationCard({
    required this.item,
    required this.onTap,
    required this.onDismiss,
  });

  static IconData _iconFor(NotificationType t) => switch (t) {
        NotificationType.record => Icons.edit_note_rounded,
        NotificationType.budget => Icons.warning_amber_rounded,
        NotificationType.weekly => Icons.bar_chart_rounded,
        NotificationType.system => Icons.info_outline_rounded,
      };

  static Color _colorFor(NotificationType t) => switch (t) {
        NotificationType.record => const Color(0xFF22C55E),
        NotificationType.budget => const Color(0xFFF59E0B),
        NotificationType.weekly => const Color(0xFF5B6BF8),
        NotificationType.system => const Color(0xFF9CA3AF),
      };

  static String _labelFor(NotificationType t) => switch (t) {
        NotificationType.record => '기록 리마인드',
        NotificationType.budget => '예산 경고',
        NotificationType.weekly => '주간 리포트',
        NotificationType.system => '시스템',
      };

  String _relativeTime(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inMinutes < 1)  return '방금';
    if (diff.inMinutes < 60) return '${diff.inMinutes}분 전';
    if (diff.inHours < 24)   return '${diff.inHours}시간 전';
    if (diff.inDays == 1)    return '어제';
    if (diff.inDays < 7)     return '${diff.inDays}일 전';
    return '${t.month}월 ${t.day}일';
  }

  @override
  Widget build(BuildContext context) {
    final color  = _colorFor(item.type);
    final icon   = _iconFor(item.type);
    final label  = _labelFor(item.type);
    final unread = !item.isRead;

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismiss(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444).withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline_rounded,
            color: Color(0xFFEF4444), size: 24),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: unread
                ? color.withValues(alpha: 0.04)
                : context.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: unread
                ? Border.all(color: color.withValues(alpha: 0.2))
                : Border.all(color: Colors.transparent),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 아이콘
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const SizedBox(width: 12),

              // 텍스트
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // 타입 배지
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(label,
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: color)),
                        ),
                        const Spacer(),
                        Text(_relativeTime(item.time),
                            style: TextStyle(
                                fontSize: 11,
                                color: context.secondaryText)),
                        if (unread) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                                color: color, shape: BoxShape.circle),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(item.title,
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: unread
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: context.primaryText)),
                    const SizedBox(height: 3),
                    Text(item.body,
                        style: TextStyle(
                            fontSize: 12,
                            color: context.secondaryText,
                            height: 1.5)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
