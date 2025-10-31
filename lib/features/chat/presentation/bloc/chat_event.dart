import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_lms/features/chat/domain/entities/channel.dart';
import 'package:flutter_lms/features/chat/domain/entities/message.dart';
import 'package:flutter_lms/features/chat/domain/entities/server.dart';

part 'chat_event.freezed.dart';

@freezed
class ChatEvent with _$ChatEvent {
  // Server events
  const factory ChatEvent.loadUserServers(String userId) = LoadUserServers;
  const factory ChatEvent.selectServer(String serverId) = SelectServer;
  const factory ChatEvent.createServer(Server server) = CreateServer;
  const factory ChatEvent.updateServer(Server server) = UpdateServer;
  const factory ChatEvent.deleteServer(String serverId) = DeleteServer;
  
  // Channel events
  const factory ChatEvent.loadServerChannels(String serverId) = LoadServerChannels;
  const factory ChatEvent.subscribeToChannels(String serverId) = SubscribeToChannels;
  const factory ChatEvent.channelsUpdated(List<Channel> channels) = ChannelsUpdated;
  const factory ChatEvent.selectChannel(String channelId) = SelectChannel;
  const factory ChatEvent.createChannel(Channel channel) = CreateChannel;
  const factory ChatEvent.updateChannel(Channel channel) = UpdateChannel;
  const factory ChatEvent.deleteChannel(String channelId) = DeleteChannel;
  
  // Message events
  const factory ChatEvent.loadMessages(String channelId) = LoadMessages;
  const factory ChatEvent.sendMessage(Message message) = SendMessage;
  const factory ChatEvent.updateMessage(Message message) = UpdateMessage;
  const factory ChatEvent.deleteMessage(String messageId) = DeleteMessage;
  const factory ChatEvent.addReaction(String messageId, String emoji, String userId) = AddReaction;
  const factory ChatEvent.removeReaction(String messageId, String emoji, String userId) = RemoveReaction;
}
