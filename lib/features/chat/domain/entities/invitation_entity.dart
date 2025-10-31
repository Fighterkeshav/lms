class InvitationEntity {
  final String id;
  final String serverId;
  final String? channelId; // Specific channel or whole server
  final String invitedBy;
  final String invitedUserId;
  final String? invitedEmail; // If user not registered yet
  final DateTime createdAt;
  final DateTime? expiresAt;
  final InvitationStatus status;
  final String? message;
  final int? maxUses;
  final int usedCount;

  const InvitationEntity({
    required this.id,
    required this.serverId,
    this.channelId,
    required this.invitedBy,
    required this.invitedUserId,
    this.invitedEmail,
    required this.createdAt,
    this.expiresAt,
    required this.status,
    this.message,
    this.maxUses,
    this.usedCount = 0,
  });
}

enum InvitationStatus {
  pending,
  accepted,
  rejected,
  expired,
  revoked,
}
