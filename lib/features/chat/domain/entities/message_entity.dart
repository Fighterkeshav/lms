class MessageEntity {
  final String id;
  final String channelId;
  final String senderId;
  final String senderName;
  final String? senderAvatar;
  final String content;
  final MessageType type;
  final DateTime timestamp;
  final bool isEdited;
  final DateTime? editedAt;
  final bool isDeleted;
  final String? replyToId; // Thread/reply feature
  final List<MessageAttachment> attachments;
  final Map<String, List<String>> reactions; // emoji -> [userIds]
  final MessageStatus status;
  final bool isPinned;
  final List<String> mentions; // @mentions

  const MessageEntity({
    required this.id,
    required this.channelId,
    required this.senderId,
    required this.senderName,
    this.senderAvatar,
    required this.content,
    required this.type,
    required this.timestamp,
    this.isEdited = false,
    this.editedAt,
    this.isDeleted = false,
    this.replyToId,
    this.attachments = const [],
    this.reactions = const {},
    required this.status,
    this.isPinned = false,
    this.mentions = const [],
  });
}

enum MessageType {
  text,
  image,
  file,
  announcement,
  system, // "User joined", "Channel created", etc.
}

enum MessageStatus {
  pending, // Awaiting moderation
  approved,
  rejected,
  flagged, // Flagged for review
}

class MessageAttachment {
  final String id;
  final String name;
  final String url;
  final AttachmentType type;
  final int size;
  final String? thumbnail;

  const MessageAttachment({
    required this.id,
    required this.name,
    required this.url,
    required this.type,
    required this.size,
    this.thumbnail,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'url': url,
        'type': type.name,
        'size': size,
        'thumbnail': thumbnail,
      };

  factory MessageAttachment.fromJson(Map<String, dynamic> json) =>
      MessageAttachment(
        id: json['id'],
        name: json['name'],
        url: json['url'],
        type: AttachmentType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => AttachmentType.file,
        ),
        size: json['size'],
        thumbnail: json['thumbnail'],
      );
}

enum AttachmentType {
  image,
  video,
  audio,
  document,
  file,
}
