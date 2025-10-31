import 'package:freezed_annotation/freezed_annotation.dart';

part 'invitation.freezed.dart';

enum InvitationStatus {
  pending,
  accepted,
  rejected,
  expired,
  revoked,
}

@freezed
class Invitation with _$Invitation {
  const factory Invitation({
    required String id,
    required String serverId,
    String? channelId,
    required String invitedBy,
    required String invitedUserId,
    String? invitedEmail,
    required DateTime createdAt,
    DateTime? expiresAt,
    @Default(InvitationStatus.pending) InvitationStatus status,
    String? message,
    int? maxUses,
    @Default(0) int usedCount,
  }) = _Invitation;
}
