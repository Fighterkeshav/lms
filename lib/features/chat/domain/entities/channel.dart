import 'package:freezed_annotation/freezed_annotation.dart';

part 'channel.freezed.dart';

enum ChannelType {
  text,
  announcement,
  general,
  study,
  project,
  social,
}

@freezed
class Channel with _$Channel {
  const factory Channel({
    required String id,
    required String name,
    required String description,
    String? icon,
    required ChannelType type,
    required String serverId,
    required String createdBy,
    required DateTime createdAt,
    required List<String> members,
    required List<String> moderators,
    required List<String> privilegedMembers,
    required ChannelSettings settings,
    required bool isPrivate,
    @Default(0) int messageCount,
    DateTime? lastMessageAt,
  }) = _Channel;
}

@freezed
class ChannelSettings with _$ChannelSettings {
  const factory ChannelSettings({
    @Default(true) bool allowStudentMessages,
    @Default(true) bool allowFileSharing,
    @Default(true) bool allowReactions,
    @Default(false) bool requireApproval,
    int? messageRateLimit,
    @Default([]) List<String> bannedWords,
    @Default(true) bool allowThreads,
  }) = _ChannelSettings;
}
