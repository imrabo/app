import 'package:imrabo/core/services/notifications/notification_service.dart';

class NotificationCapability {
  final NotificationService service;
  const NotificationCapability({required this.service});
  Future<void> requestPermission() => service.requestPermission();
  Future<void> show({
    required String id,
    required String title,
    required String body,
    String? payload,
  }) => service.show(id: id, title: title, body: body, payload: payload);
  Future<void> schedule({
    required String id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    String? payload,
  }) => service.schedule(
    id: id,
    title: title,
    body: body,
    scheduledAt: scheduledAt,
    payload: payload,
  );
  Future<void> cancel(String id) => service.cancel(id);
  Future<void> cancelAll() => service.cancelAll();
}
