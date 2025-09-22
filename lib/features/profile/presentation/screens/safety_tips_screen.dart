import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/info_page.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class SafetyTipsPage extends StatelessWidget {

  final String title;
  const SafetyTipsPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CraveAppBar(hasBackButton: true, title:title),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal:  24.w, vertical: 16.h),
        child: StaticInfoPage(
          sections: [
            SectionModel(
              title: "Dating Safety Tips",
              body:
                  "Meeting new people is exciting, but you should always be cautious when interacting with someone you don’t know. Use your best judgment and put your safety first, whether you are exchanging initial messages or meeting in person. While you can’t control the actions of others, there are things you can do to help you stay safe during your Tinder experience.",
            ),
            SectionModel(
                title: "Online Safety",
                body: "Never Send Money or Share Financial Information"),
            SectionModel(
                body:
                    "Never send money, especially over wire transfer, even if the person claims to be in an emergency. Wiring money is like sending cash — it’s nearly impossible to reverse the transaction or trace where the money went. Never share information that could be used to access your financial accounts. If another user asks you for money, report it to us immediately."),
            SectionModel(
                body:
                    "For tips on avoiding romance scams, check out some advice from the U.S Federal Trade Commission on the FTC website."),
            SectionModel(
                title: "Protect Your Personal Information",
                body:
                    "Never share personal information, such as your social security number, home or work address, or details about your daily routine (e.g., that you go to a certain gym every Monday) with people you don’t know. If you are a parent, limit the information that you share about your children on your profile and in early communications. Avoid sharing details such as your children’s names, where they go to school, or their ages or genders."),
            SectionModel(
                title: "Stay on the Platform",
                body:
                    "Keep conversations on the Tinder platform while you’re getting to know someone. Because exchanges on Tinder are subject to our Safe Message Filters, users with bad intentions often try to move the conversation to text, messaging apps, email, or phone right away."),
            SectionModel(
                title: "Be Wary of Long Distance and Overseas Relationships",
                body:
                    "Watch out for scammers who claim to be from your country but stuck somewhere else, especially if they ask for financial help to return home. Be wary of anyone who will not meet in person or talk on a phone/video call—they may not be who they say they are. If someone is avoiding your questions or pushing for a serious relationship without meeting or getting to know you first — that’s a red flag."),
            SectionModel(
                title: "Report All Suspicious and Offensive Behavior",
                body:
                    "You know when someone’s crossed the line and when they do, we want to know about it. Block and report anyone that violates our terms. Here are some examples of violations:",
                bullets: [
                  "Requests for money or donations",
                  "Underage users",
                  "Harassment, threats, and offensive messages"
                      "Inappropriate or harmful behavior during or after meeting in person"
                ]),

                SectionModel(title: "Fraudulent profiles",body: "Spam or solicitation including links to commercial websites or attempts to sell products or services"),
                SectionModel(body: "You can report any concerns about suspicious behavior from any profile page or messaging window. For more information, check out our Community Guidelines."),
                SectionModel(title: "Protect Your Account", body: "Be sure to pick a strong password, and always be careful when logging into your account from a public or shared computer. Tinder will never send you an email asking for your username and password information — if you receive an email asking for account information, report it immediately." ),
                SectionModel(body: "Meeting in Person"),
                SectionModel(body: "Don’t Be In A Rush"),
                SectionModel(body: "Take your time and get to know the other person before agreeing to meet or chat off Tinder. Don’t be afraid to ask questions to screen for any red flags or personal dealbreakers. A phone or video call can be a useful screening tool before meeting."),
                SectionModel(title: "Meet in Public and Stay in Public", body: "Meet for the first few times in a populated, public place — never at your home, your date’s home, or any other private location. If your date pressures you to go to a private location, end the date." ),
                SectionModel(body: "Tell Friends and Family About Your Plans"),
                SectionModel(body:"Tell a friend or family member of your plans, including when and where you’re going. Have your cell phone charged and with you at all times."),
                SectionModel(body: "Be in Control of Your Transportation"),
                SectionModel(body: "We want you to be in control of how you get to and from your date so that you can leave whenever you want. If you’re driving yourself, it’s a good idea to have a backup plan such as a ride-share app or a friend to pick you up."),
                SectionModel(title: "Know Your Limits", body: "Be aware of the effects of drugs or alcohol on you specifically — they can impair your judgment and your alertness. If your date tries to pressure you to use drugs or drink more than you’re comfortable with, hold your ground and end the date." ),
                SectionModel(title: "Don’t Leave Drinks or Personal Items Unattended" ),
                SectionModel(body: "Know where your drink comes from and know where it is at all times — only accept drinks poured or served directly from the bartender or server. Many substances that are slipped into drinks to facilitate sexual assault are odorless, colorless, and tasteless. Also, keep your phone, purse, wallet, and anything containing personal information on you at all times."),
                SectionModel(body: "If You Feel Uncomfortable, Leave"),
                SectionModel(body: "It’s okay to end the date early if you’re feeling uncomfortable. In fact, it’s encouraged. And if your instincts are telling you something is off or you feel unsafe, ask the bartender or server for help."),
                SectionModel(body: "LGBTQ+ Travel"),
                SectionModel(body: "Be careful while traveling"),
                SectionModel(body: "We recognize and believe in the importance of being inclusive of all gender identities and sexual orientations, but the reality is this: nowhere in the world is without potential risk, and some countries have specific laws that target LGBTQ+ people." ),
                SectionModel(body: "Check out the laws around you when you travel to a new place and research what types of legal protection, if any, are available to you based on sexual orientation. In the event that you’re in unsafe territory, we suggest toggling off “Show me on Tinder” which you can find under the settings page."),
                SectionModel(body: "If you have added a sexual orientation to your profile and choose to be shown on Tinder, we will hide your sexual orientation from your profile until you leave that area."),
                SectionModel(body: "It’s important to exercise extra caution if you choose to connect with new people in these countries - as some law enforcement have been known to use dating apps as tools for potential entrapment. Some countries have also recently introduced laws that criminalize communications between individuals on same-sex dating applications or websites and even aggravate penalties if that communication leads to sexual encounters."),
                SectionModel(body: "Visit ILGA World to see the latest sexual orientation laws by country, and consider donating to support their research."),
                SectionModel(body: "Source: ILGA World, Updated March 2019"),
                SectionModel(title: "Sexual Health & Consent", body: "Protect Yourself"),
                SectionModel(body: "When used correctly and consistently, condoms can significantly reduce the risk of contracting and passing on STI’s like HIV. But, be aware of STIs like herpes or HPV that can be passed on through skin-to-skin contact. The risk of contracting some STIs can be reduced through vaccination."),
                SectionModel(body: "Know Your Status"),
                SectionModel(body: "Not all STIs show symptoms, and you don’t want to be in the dark about your status. Stay on top of your health and prevent the spread of STIs by getting tested regularly. Here’s where you can find a clinic near you (US only)."),
                SectionModel(body: "Talk About It"),
                SectionModel(body: "Communication is everything: Before you get physically intimate with a partner, talk about sexual health and STI testing. And be aware — in some places, it’s actually a crime to knowingly pass on an STI. Need help starting the conversation? Here are some tips." ),
                SectionModel(body: "Consent"),
                SectionModel(body: "All sexual activity must start with consent and should include ongoing check-ins with your partner. Verbal communication can help you and your partner ensure that you respect each other’s boundaries. Consent can be withdrawn at any time, and sex is never owed to anyone. Do not proceed if your partner seems uncomfortable or unsure, or if your partner is unable to consent due to the effects of drugs or alcohol. Read more about consent from RAINN."),
                SectionModel(body: "Resources for Help, Support, or Advice Remember — even if you follow these tips, no method of risk reduction is perfect. If you have a negative experience, please know that it is not your fault and help is available. Report any incidents to Tinder, and consider reaching out to one of the resources below. If you feel you are in immediate danger or need emergency assistance, call 911 (U.S. or Canada) or your local law enforcement agency."),
                SectionModel(body: "Visit ThroughLine for help finding local mental health and crisis support"),
                SectionModel(body: "Visit RAINN for resources related to sexual violence"),
                SectionModel(body: "Contact the Crisis Text Hotline or Black Emotional And Mental Health Collective if you are experiencing an issue related to mental health")
          ],
        ),
        // child: SingleChildScrollView(
        //   child: Column(
        //     crossAxisAlignment: CrossAxisAlignment.start,
        //     children: [
        //       _sectionTitle('Dating Safety Tips'),
        //       _sectionBody(
        //           "Meeting new people is exciting, but you should always be cautious when interacting with someone you don’t know. Use your best judgment and put your safety first, whether you are exchanging initial messages or meeting in person. While you can’t control the actions of others, there are things you can do to help you stay safe during your Tinder experience."),

        //       _sectionTitle('Online Safety'),
        //       _sectionBody('Never Send Money or Share Financial Information'),
        //       _sectionBody(
        //           "Never Send Money or Share Financial Information Never send money, especially over wire transfer, even if the person claims to be in an emergency. Wiring money is like sending cash — it’s nearly impossible to reverse the transaction or trace where the money went. Never share information that could be used to access your financial accounts. If another user asks you for money, report it to us immediately. For tips on avoiding romance scams, check out some advice from the U.S Federal Trade Commission on the FTC website."),

        //       _sectionTitle('Protect Your Personal Information'),
        //       _sectionBody(
        //           "Never share personal information such as your social security number, home address..."),

        //       _sectionTitle('Stay on the Platform'),
        //       _sectionBody(
        //           "Keep conversations on the platform while you're getting to know someone..."),

        //       _sectionTitle('Be Wary of Long Distance and Overseas Relationships'),
        //       _sectionBody(
        //           "Watch out for scammers who claim to be from your country but stuck elsewhere..."),

        //       _sectionTitle('Report All Suspicious and Offensive Behavior'),
        //       _sectionBody(
        //           "If someone crosses the line, report them. Block and report anyone that violates community terms."),

        //       _bulletList([
        //         "Requests for money or donations",
        //         "Underage users",
        //         "Harassment, threats, offensive messages"
        //       ]),

        //       _sectionTitle('Fraudulent Profiles'),
        //       _sectionBody(
        //           "Spam, solicitation, and fake accounts should be reported immediately."),

        //       _sectionTitle('Protect Your Account'),
        //       _sectionBody(
        //           "Be sure to pick a strong password and always log out after using your account."),
        //     ],
        //   ),
        // ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: EdgeInsets.only(top: 16.h, bottom: 4.h),
      child: Text(
        text,
        style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _subsectionTitle(String text) {
    return Padding(
      padding: EdgeInsets.only(top: 8.h, bottom: 4.h),
      child: Text(
        text,
        style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _sectionBody(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Text(
        text,
        style: TextStyle(fontSize: 13.sp, color: Colors.black87, height: 1.5),
      ),
    );
  }

  Widget _bulletList(List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((e) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("• "),
              Expanded(child: Text(e, style: TextStyle(fontSize: 13.sp))),
            ],
          ),
        );
      }).toList(),
    );
  }
}
