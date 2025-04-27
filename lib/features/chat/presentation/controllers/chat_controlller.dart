import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/message_service.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/utils/utils.dart';
import 'package:icrave_mobile/features/dashboard/data/match_response.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/utilities/date_utilities.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class ChatController extends GetxController {
  final MatchesService _apiService = Get.find<MatchesService>();
 RxList<PotentialMatch> potentialMatches = <PotentialMatch>[].obs;
  RxList<Map<String, dynamic>> convThreads = <Map<String, dynamic>>[].obs;
  RxList<Map<String, dynamic>> chatThreads = <Map<String, dynamic>>[].obs;

  RxBool loadingData = false.obs;
  late AgoraChatService agoraChatService ;


  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    agoraChatService = Get.find<AgoraChatService>();
    loadInitialData();
  }



  fetchNewMatches() async {
    ApiResponse response = await _apiService.loadNewMatches();

    if (response.isSuccess) {
      potentialMatches!.value = response.data['data']
          .map<PotentialMatch>((q) => PotentialMatch.fromJson(q))
          .toList();
    } else {
      showError(response.message ?? "failed to load matches ");
    }
  }

  fetchChats() async {
    print("🔄 [fetchChats] Starting to fetch conversations...");

    try {
      List<ChatConversation> conversations =
      await AgoraChatService.client.chatManager.loadAllConversations();

      print("📥 [fetchChats] Loaded ${conversations.length} conversations.");

      var threads = await Future.wait(
        conversations.map((conv) async {
          print("➡️ [fetchChats] Processing conversation: ${conv.id}");

          int unread = await conv.unreadCount();
          ChatMessage? latestMsg = await conv.latestMessage();

          print("   🔔 Unread Count: $unread");
          if (latestMsg != null) {
            print("   📨 Latest Message: ${latestMsg.msgId} | ${latestMsg.body}");
          } else {
            print("   ⚠️ No latest message found.");
          }

          Message? mssg;
          if (latestMsg != null) {
            mssg = convertMessage(latestMsg);
            print("   ✅ Converted Message: ${mssg.text}");
          }

          return {
            'conversation': conv,
            'unreadCount': unread,
            'latestMessage': mssg
          };
        }).toList(),
      );

      convThreads.value = threads;
      print("✅ [fetchChats] Successfully updated chatThreads with ${convThreads.length} threads.");

    } on PlatformException catch (e) {
      print('❌ [fetchChats] PlatformException: ${e.message}');
    } catch (e) {
      print('❌ [fetchChats] Unexpected error: $e');
    }
  }



  void mergePotentialMatchesAndChatThreads() {

    final matchMap = {
      for (var pm in potentialMatches) pm.profile.agoraUsername: pm
    };

    print("[DEBUG] matchMap created with keys: ${matchMap.keys.toList()}");

    for (int i = 0; i < convThreads.length; i++) {


      ChatConversation conv = convThreads[i]['conversation'];
      print("[DEBUG] Checking chatThread[$i] with conversation ID: ${conv.id}");

      PotentialMatch? pm = matchMap[conv.id];

      if (pm != null) {
        print("[DEBUG] Match found for conversation ID: ${conv.id}");
        convThreads[i]['pm'] = pm;

        String messageText = convThreads[i]['latestMessage']?.text ?? "New match";
        convThreads[i]['message'] = messageText;
        print("[DEBUG] Latest message: $messageText");

        bool isRead = (convThreads[i]['unreadCount'] as int) == 0;
        convThreads[i]['isRead'] = isRead;
        print("[DEBUG] Message isRead: $isRead");

        String timestamp = convThreads[i]['latestMessage'] != null
            ? formatTimestamp(convThreads[i]['latestMessage'].timestamp)
            : "";
        convThreads[i]['timestamp'] = timestamp;
        print("[DEBUG] Formatted timestamp: $timestamp");

        chatThreads.add(convThreads[i]);
        
      } else {
        print("[DEBUG] No match found for conversation ID: ${conv.id}");
      }
    }

  }

  loadInitialData() async {
    loadingData.value = true;

    try {
      await fetchNewMatches();
      await fetchChats();
      mergePotentialMatchesAndChatThreads();

      //filter list here

    } catch (e) {
      showError("An error occurred: $e");
    } finally {
      loadingData.value = false;
    }

  }


  loadLastMessage(ChatConversation conversation)async {
    ChatMessage? message = await  conversation.latestMessage();
    return Message.fromJson(message!.toJson());
  }




}
