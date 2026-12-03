import 'package:ecommerce_app/core/storage/shopping_store.dart';
import 'package:ecommerce_app/features/auth/provider/auth_provider.dart';
import 'package:ecommerce_app/features/notification/model/notification.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationProvider = Provider<List<Notification>>((ref) {
  final account = ref.watch(authProvider)?.email ?? '';
  return ref.watch(shoppingStoreProvider
          .select((data) => data.notifications[account])) ??
      const [];
});

final notificationControllerProvider = Provider<NotificationController>((ref) {
  return NotificationController(ref.watch(shoppingStoreProvider.notifier),
      ref.watch(authProvider)?.email ?? '');
});

class NotificationController {
  final ShoppingStore _store;
  final String _account;

  const NotificationController(this._store, this._account);

  Future<void> _edit(List<Notification> Function(List<Notification>) change) =>
      _store.update((data) => data.copyWith(notifications: {
            ...data.notifications,
            _account: change(data.notifications[_account] ?? const []),
          }));

  Future<void> markAsRead(String id) => _edit((items) => [
        for (final item in items)
          item.id == id ? item.copyWith(isRead: true) : item,
      ]);

  Future<void> markAllAsRead() => _edit((items) => [
        for (final item in items) item.copyWith(isRead: true),
      ]);

  Future<void> removeNotification(String id) =>
      _edit((items) => items.where((item) => item.id != id).toList());
}

final notificationSectionsProvider = Provider<List<NotificationSection>>((ref) {
  final notifications = ref.watch(notificationProvider);

  final Map<String, List<Notification>> grouped = {};

  for (final notification in notifications) {
    grouped
        .putIfAbsent(
          notification.dateGroup,
          () => [],
        )
        .add(notification);
  }

  return grouped.entries.map(
    (entry) {
      return NotificationSection(
        title: entry.key,
        notifications: entry.value,
      );
    },
  ).toList();
});

final unreadNotificationCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationProvider);

  return notifications
      .where(
        (notification) => !notification.isRead,
      )
      .length;
});

final hasUnreadNotificationProvider = Provider<bool>((ref) {
  final count = ref.watch(
    unreadNotificationCountProvider,
  );

  return count > 0;
});
