import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/message_service.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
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
  RxList<Map<String, dynamic>> chatThreads = <Map<String, dynamic>>[].obs;
  RxBool loadingData = false.obs;


  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadInitialData();
  }



  fetchNewMatches() async {
    ApiResponse response = await _apiService.loadNewMatches();

    if (response.isSuccess) {
      potentialMatches!.value = response.data
          .map<PotentialMatch>((q) => PotentialMatch.fromJson(q))
          .toList();
    } else {
      showError(response.message ?? "failed to load matches ");
    }
  }

  fetchChatThreads() async {
    try {
      List<ChatConversation> conversations =
          await AgoraChatService.client.chatManager.getConversationsFromServer();

      var threads = await Future.wait(

        conversations.map(
          (conv) async {
            int unread = await conv.unreadCount();
            ChatMessage? latestMsg = await conv.latestMessage();

            Message? mssg;

            if(latestMsg!=null) {
              mssg= Message.fromJson(latestMsg!.toJson());
            }

            return {
              'conversation': conv,
              'unreadCount': unread,
              'latestMessage': mssg
            };
          },
        ),
      );

      chatThreads.value = threads;

    } on PlatformException catch (e) {
      print('Failed to fetch chat threads: ${e.message}');
    } catch (e) {
      print('Unexpected error fetching chat threads: $e');
    } finally {}
  }

  loadInitialData() async {
    loadingData.value = true;

    try {
      await fetchNewMatches();
      await fetchChatThreads();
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

  void mergePotentialMatchesAndChatThreads() {

    for (int i = 0; i < chatThreads.length; i++) {

      ChatConversation conv = chatThreads[i]['conversation'];

        int index = potentialMatches.indexWhere((match) => match.profile.id == conv.id);
      if (index != -1) {

     PotentialMatch pm = potentialMatches[index];
        // Update the chat thread map with info from the potential match:
        chatThreads[i]['pm'] = pm;
       chatThreads[i]['message'] = chatThreads[i]['latestMessage']?.text ?? "New match";
        chatThreads[i]['isRead'] = (chatThreads[i]['unreadCount'] as int) == 0;
        chatThreads[i]['timestamp'] = chatThreads[i]['latestMessage'] != null
            ? formatTimestamp(chatThreads[i]['latestMessage'].timestamp)
            : "";

        potentialMatches.removeAt(index);
      }
    }
  }



}
