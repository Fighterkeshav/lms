import 'package:freezed_annotation/freezed_annotation.dart';

part 'server.freezed.dart';

@freezed
class Server with _$Server {
  const factory Server({
    required String id,
    required String name,
    required String description,
    String? icon,
    required String schoolId,
    required DateTime createdAt,
    required List<String> admins,
    required List<String> moderators,
    required List<String> members,
    required List<String> privilegedMembers,
    required ServerSettings settings,
    required List<String> channelIds,
    required bool isPublic,
  }) = _Server;
}

@freezed
class ServerSettings with _$ServerSettings {
  const factory ServerSettings({
    @Default(false) bool allowStudentChannelCreation,
    @Default(false) bool requireInvitation,
    @Default(true) bool moderationEnabled,
    @Default(true) bool autoModeration,
    @Default([]) List<String> allowedRoles,
    @Default(50) int maxChannels,
    @Default(100) int maxMembersPerChannel,
  }) = _ServerSettings;
}
