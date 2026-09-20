import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/presentation/screens/get_started.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/blind_date_form.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/blind_date_screen.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/blind_date_sent.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/blind_date_waiting.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/matches_screen.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/meet_match.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/terms_and_conditions.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/chat_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/group_conversation_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/video_incoming_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/video_ongoing_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/voice_incoming_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/voice_ongoing_screen.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/dashboard.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/matched_screen.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/birthday.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/education_bg.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/email_screen.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/first_name.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/gender.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/interest_type.dart';
import 'package:icrave_mobile/features/auth/presentation/screens/main_login.dart';
import 'package:icrave_mobile/features/auth/presentation/screens/otp_screen.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/my_location.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/name_setup.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/onboarding_questions.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/picture_upload.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/preferences.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/preferred_distance.dart';
import 'package:icrave_mobile/features/onboarding/presentation/screen/welcome_intro.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:icrave_mobile/features/rooms/presentation/screens/create_room.dart';
import 'package:icrave_mobile/features/rooms/presentation/screens/room_screen.dart';
import 'package:icrave_mobile/features/splashscreen/presentation/screens/splash_screen1.dart';
import 'package:icrave_mobile/features/splashscreen/presentation/screens/splash_screen2.dart';

import '../../features/blind_date/presentation/screens/blind_date_accepted.dart';
import '../../features/blind_date/presentation/screens/match_profile_screen.dart';
import '../../features/blind_date/presentation/screens/speed_date_roulette_screen.dart';
import '../../features/explore/presentation/screens/flash_cravings_feed_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/splashscreen/presentation/screens/splash_screen.dart';

class CravePages {
  static List<GetPage> cravePages = [
    GetPage(name: SplashScreen1.path, page: () => const SplashScreen()),
    GetPage(name: SplashScreen1.path, page: () => const SplashScreen1()),
    GetPage(name: SplashScreen2.path, page: () => const SplashScreen2()),
    GetPage(name: MainLogin.path, page: () => const MainLogin()),
    /////////
    GetPage(name: GetStarted.path, page: () => const GetStarted()),
    GetPage(name: OtpScreen.path, page: () => const OtpScreen()),
    GetPage(name: WelcomeIntro.path, page: () => const WelcomeIntro()),
    GetPage(name: EmailScreen.path, page: () => const EmailScreen()),
    GetPage(name: GenderScreen.path, page: () => GenderScreen()),
    GetPage(name: FirstNameScreen.path, page: () => const FirstNameScreen()),
    GetPage(name: InterestType.path, page: () => const InterestType()),
    GetPage(
        name: EducationBgScreen.path, page: () => const EducationBgScreen()),
    GetPage(name: BirthdayScreen.path, page: () => const BirthdayScreen()),
    GetPage(name: MainLogin.path, page: () => const MainLogin()),
    GetPage(
        name: PreferencesScreen.path, page: () => const PreferencesScreen()),
    GetPage(
        name: OnboardingScreenQuestions.path,
        page: () => const OnboardingScreenQuestions()),
    GetPage(name: NameSetup.path, page: () => const NameSetup()),

    GetPage(
        name: PreferredDistanceScreen.path,
        page: () => PreferredDistanceScreen()),

    GetPage(name: PictureUpload.path, page: () => PictureUpload()),

    GetPage(name: DashboardScreen.path, page: () => DashboardScreen()),

    GetPage(name: ChatScreen.path, page: () => ChatScreen()),

    GetPage(name: MatchedScreen.path, page: () => MatchedScreen()),
    GetPage(name: ConversationScreen.path, page: () => ConversationScreen()),
    GetPage(name: MyLocation.path, page: () => MyLocation()),
    GetPage(name: RoomScreen.path, page: () => RoomScreen()),

    GetPage(name: CreateRoom.path, page: () => CreateRoom()),
    GetPage(
        name: GroupConversationScreen.path,
        page: () => GroupConversationScreen()),


    GetPage(
        name: VoiceIncomingScreen.path, page: () => VoiceIncomingScreen()),
    GetPage(
        name: VideoIncomingScreen.path, page: () => VideoIncomingScreen()),
    GetPage(name: VoiceOngoingScreen.path, page: () => VoiceOngoingScreen()),
 

    GetPage(name: VideoOngoingScreen.path, page: () => VideoOngoingScreen()),

    GetPage(name: BlindDateScreen.path, page: () => BlindDateScreen()),

    GetPage(name: BlindDateForm.path, page: () => BlindDateForm()),

    GetPage(name: TermsAndConditions.path, page: () => TermsAndConditions()),

    GetPage(name: BlindDateSent.path, page: () => BlindDateSent()),

    GetPage(name: BlindDateWaiting.path, page: () => BlindDateWaiting()),
    GetPage(name: MatchesScreen.path, page: () => MatchesScreen()),
    GetPage(name: MeetMatch.path, page: () => MeetMatch(data: Get.arguments)),

    GetPage(name: EditProfileScreen.path, page: () => EditProfileScreen()),
    GetPage(name: NotificationScreen.path, page: () => NotificationScreen()),
    GetPage(name: MatchProfileScreen.path, page: () => MatchProfileScreen()),
    GetPage(name: BlindDateAccepted.path, page: () => BlindDateAccepted()),
    GetPage(
        name: FlashCravingsFeedScreen.path,
        page: () => const FlashCravingsFeedScreen()),
    GetPage(
        name: SpeedDateRouletteScreen.path,
        page: () => const SpeedDateRouletteScreen()),
  ];
}
