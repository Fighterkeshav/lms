import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_server.freezed.dart';

enum ServerRole {
  admin,
  moderator,
  privileged,
  member,
}

@freezed
class UserServer with _$UserServer {
  const factory UserServer({
    required String serverId,
    required DateTime joinedAt,
    required ServerRole role,
    @Default(0) int unreadCount,
    DateTime? lastReadAt,
    @Default(false) bool isMuted,
  }) = _UserServer;
}
