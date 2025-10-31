import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_lms/features/chat/domain/entities/message.dart';

class MessageModel {
  static Message fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return Message(
      id: doc.id,
      channelId: data['channelId'] ?? '',
      senderId: data['senderId'] ?? '',
      senderName: data['senderName'] ?? '',
      senderAvatar: data['senderAvatar'],
      content: data['content'] ?? '',
      type: MessageType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => MessageType.text,
      ),
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      isEdited: data['isEdited'] ?? false,
      editedAt: data['editedAt'] != null
          ? (data['editedAt'] as Timestamp).toDate()
          : null,
      isDeleted: data['isDeleted'] ?? false,
      replyToId: data['replyToId'],
      attachments: (data['attachments'] as List<dynamic>?)
              ?.map((a) => MessageAttachment(
                    id: a['id'] ?? '',
                    name: a['name'] ?? '',
                    url: a['url'] ?? '',
                    type: AttachmentType.values.firstWhere(
                      (e) => e.name == a['type'],
                      orElse: () => AttachmentType.file,
                    ),
                    size: a['size'] ?? 0,
                    thumbnail: a['thumbnail'],
                  ))
              .toList() ??
          [],
      reactions: Map<String, List<String>>.from(
        (data['reactions'] as Map<String, dynamic>?)?.map(
              (key, value) => MapEntry(key, List<String>.from(value)),
            ) ??
            {},
      ),
      status: MessageStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => MessageStatus.approved,
      ),
      isPinned: data['isPinned'] ?? false,
      mentions: List<String>.from(data['mentions'] ?? []),
    );
  }

  static Map<String, dynamic> toFirestore(Message message) {
    return {
      'channelId': message.channelId,
      'senderId': message.senderId,
      'senderName': message.senderName,
      'senderAvatar': message.senderAvatar,
      'content': message.content,
      'type': message.type.name,
      'timestamp': Timestamp.fromDate(message.timestamp),
      'isEdited': message.isEdited,
      'editedAt': message.editedAt != null
          ? Timestamp.fromDate(message.editedAt!)
          : null,
      'isDeleted': false, // Always set to false for new messages
      'replyToId': message.replyToId,
      'attachments': message.attachments
          .map((a) => {
                'id': a.id,
                'name': a.name,
                'url': a.url,
                'type': a.type.name,
                'size': a.size,
                'thumbnail': a.thumbnail,
              })
          .toList(),
      'reactions': message.reactions,
      'status': message.status.name,
      'isPinned': message.isPinned,
      'mentions': message.mentions,
    };
  }
}
