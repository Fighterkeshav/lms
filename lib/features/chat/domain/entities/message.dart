import 'package:freezed_annotation/freezed_annotation.dart';

part 'message.freezed.dart';

enum MessageType {
  text,
  image,
  file,
  announcement,
  system,
}

enum MessageStatus {
  pending,
  approved,
  rejected,
  flagged,
}

@freezed
class Message with _$Message {
  const factory Message({
    required String id,
    required String channelId,
    required String senderId,
    required String senderName,
    String? senderAvatar,
    required String content,
    required MessageType type,
    required DateTime timestamp,
    @Default(false) bool isEdited,
    DateTime? editedAt,
    @Default(false) bool isDeleted,
    String? replyToId,
    @Default([]) List<MessageAttachment> attachments,
    @Default({}) Map<String, List<String>> reactions,
    @Default(MessageStatus.approved) MessageStatus status,
    @Default(false) bool isPinned,
    @Default([]) List<String> mentions,
  }) = _Message;
}

@freezed
class MessageAttachment with _$MessageAttachment {
  const factory MessageAttachment({
    required String id,
    required String name,
    required String url,
    required AttachmentType type,
    required int size,
    String? thumbnail,
  }) = _MessageAttachment;
}

enum AttachmentType {
  image,
  video,
  audio,
  document,
  file,
}
