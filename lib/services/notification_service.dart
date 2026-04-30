import 'package:flutter/foundation.dart';
import '../models/notification_item.dart';

final notificationService = NotificationService();

class NotificationService extends ChangeNotifier {
  final List<NotificationItem> _items = [
    NotificationItem(
      id: 'r1',
      type: NotificationType.record,
      title: '오늘 지출을 기록해보세요',
      body: '아직 오늘 지출이 없어요. 잊기 전에 빠르게 기록해 두세요!',
      time: DateTime.now().subtract(const Duration(minutes: 12)),
    ),
    NotificationItem(
      id: 'b1',
      type: NotificationType.budget,
      title: '예산 80% 도달',
      body: '이번 달 예산의 80%를 사용했어요. 남은 예산은 ₩240,000입니다.',
      time: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    NotificationItem(
      id: 'w1',
      type: NotificationType.weekly,
      title: '4월 4주차 리포트 생성',
      body: '이번 주 지출은 총 ₩87,300이에요. 지난 주 대비 12% 감소했어요.',
      time: DateTime.now().subtract(const Duration(hours: 9)),
    ),
    NotificationItem(
      id: 's1',
      type: NotificationType.system,
      title: 'MoneyLog 1.0.1 업데이트',
      body: '더 빠르고 안정적인 버전이 출시됐어요. 지금 업데이트해 보세요.',
      time: DateTime.now().subtract(const Duration(days: 1)),
    ),
    NotificationItem(
      id: 'r2',
      type: NotificationType.record,
      title: '기록 리마인드',
      body: '어제 지출을 아직 입력하지 않았어요. 지금 확인해 보세요.',
      time: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
      isRead: true,
    ),
    NotificationItem(
      id: 'b2',
      type: NotificationType.budget,
      title: '예산 50% 도달',
      body: '이번 달 예산의 절반을 사용했어요. 남은 예산은 ₩600,000입니다.',
      time: DateTime.now().subtract(const Duration(days: 3)),
      isRead: true,
    ),
    NotificationItem(
      id: 'w2',
      type: NotificationType.weekly,
      title: '4월 3주차 리포트 생성',
      body: '이번 주 지출은 총 ₩99,500이에요. 식비 지출이 가장 많았어요.',
      time: DateTime.now().subtract(const Duration(days: 7)),
      isRead: true,
    ),
    NotificationItem(
      id: 's2',
      type: NotificationType.system,
      title: '개인정보 처리방침 업데이트',
      body: '2026년 5월 1일부터 적용되는 개인정보 처리방침이 변경되었습니다.',
      time: DateTime.now().subtract(const Duration(days: 8)),
      isRead: true,
    ),
  ];

  List<NotificationItem> get all => List.unmodifiable(_items);

  int get unreadCount => _items.where((n) => !n.isRead).length;

  List<NotificationItem> byType(NotificationType? type) =>
      type == null ? _items : _items.where((n) => n.type == type).toList();

  void markRead(String id) {
    final idx = _items.indexWhere((n) => n.id == id);
    if (idx != -1 && !_items[idx].isRead) {
      _items[idx] = _items[idx].copyWith(isRead: true);
      notifyListeners();
    }
  }

  void markAllRead() {
    bool changed = false;
    for (int i = 0; i < _items.length; i++) {
      if (!_items[i].isRead) {
        _items[i] = _items[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void remove(String id) {
    final before = _items.length;
    _items.removeWhere((n) => n.id == id);
    if (_items.length != before) notifyListeners();
  }

  void clearAll() {
    if (_items.isNotEmpty) {
      _items.clear();
      notifyListeners();
    }
  }
}
