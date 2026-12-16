class ChatModel {
  final String id;
  final String uid;
  final String name;
  final String message;
  final String time;
  final String avatar;
  final int unread;
  final bool online;

  const ChatModel({
    required this.id,
    this.uid = '',
    required this.name,
    required this.message,
    required this.time,
    required this.avatar,
    this.unread = 0,
    this.online = false,
  });
}
