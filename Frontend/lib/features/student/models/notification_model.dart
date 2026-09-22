class NotificationModel {
  const NotificationModel({required this.title, required this.message, this.isRead = false});

  final String title;
  final String message;
  final bool isRead;
}