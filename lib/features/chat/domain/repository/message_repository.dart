import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';


abstract class MessageRepository {
  Future<void> cacheMessages(List<Message> messages);
  Future<List<Message>?> getLocalMessages(String channelId);

   fetchRtmToken(String userId);

}
