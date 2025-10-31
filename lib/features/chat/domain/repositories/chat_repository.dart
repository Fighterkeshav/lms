import 'package:dartz/dartz.dart';
import 'package:flutter_lms/core/error/failures.dart';
import 'package:flutter_lms/features/chat/domain/entities/channel.dart';
import 'package:flutter_lms/features/chat/domain/entities/message.dart';
import 'package:flutter_lms/features/chat/domain/entities/server.dart';

abstract class ChatRepository {
  // Server operations
  Future<Either<Failure, Server>> createServer(Server server);
  Future<Either<Failure, List<Server>>> getUserServers(String userId);
  Future<Either<Failure, Server>> getServer(String serverId);
  Future<Either<Failure, void>> updateServer(Server server);
  Future<Either<Failure, void>> deleteServer(String serverId);
  Future<Either<Failure, void>> addMemberToServer(String serverId, String userId);
  Future<Either<Failure, void>> removeMemberFromServer(String serverId, String userId);
  
  // Channel operations
  Future<Either<Failure, Channel>> createChannel(Channel channel);
  Future<Either<Failure, List<Channel>>> getServerChannels(String serverId);
  Stream<List<Channel>> getServerChannelsStream(String serverId);
  Future<Either<Failure, Channel>> getChannel(String channelId);
  Future<Either<Failure, void>> updateChannel(Channel channel);
  Future<Either<Failure, void>> deleteChannel(String channelId);
  Future<Either<Failure, void>> addMemberToChannel(String channelId, String userId);
  
  // Message operations
  Future<Either<Failure, Message>> sendMessage(Message message);
  Stream<List<Message>> getChannelMessages(String channelId);
  Future<Either<Failure, void>> updateMessage(Message message);
  Future<Either<Failure, void>> deleteMessage(String messageId);
  Future<Either<Failure, void>> addReaction(String messageId, String emoji, String userId);
  Future<Either<Failure, void>> removeReaction(String messageId, String emoji, String userId);
  
  // Permission checks
  Future<Either<Failure, bool>> canCreateChannel(String userId, String serverId);
  Future<Either<Failure, bool>> canSendMessage(String userId, String channelId);
  Future<Either<Failure, bool>> isModerator(String userId, String serverId);
}
