import 'package:icrave_mobile/utils/constants/crave_constants.dart';

enum GenderEnum {
  male,
  female,
  // other
}

extension GenderExtensions on GenderEnum {
  int getGender() {
    switch (this) {
      case GenderEnum.male:
        return 1;
      case GenderEnum.female:
        return 2;

      /*
      case GenderEnum.other:
        return 3;
         */
    }
  }

  String getAsset() {
    switch (this) {
      case GenderEnum.male:
        return "${CraveConstants.baseSvg}/GenderMale.svg";
      case GenderEnum.female:
        return "${CraveConstants.baseSvg}/GenderFemale.svg";
      //case GenderEnum.other: return "${CraveConstants.baseSvg}/google_ic.svg";
    }
  }
}

enum InterestEnum { ltc, ltps, ffc, stpl, nf, fs }

extension InterestExtensions on InterestEnum {
  int getInterest() {
    switch (this) {
      case InterestEnum.ltc:
        return 1;
      case InterestEnum.ltps:
        return 2;
      case InterestEnum.ffc:
        return 4;
      case InterestEnum.stpl:
        return 5;
      case InterestEnum.nf:
        return 6;
      case InterestEnum.fs:
        return 7;
    }
  }

  String getAsset() {
    switch (this) {
      case InterestEnum.ltc:
        return "${CraveConstants.baseImg}/hrt.png";
      case InterestEnum.ltps:
        return "${CraveConstants.baseImg}/love.png";
      case InterestEnum.ffc:
        return "${CraveConstants.baseImg}/celebrate.png";
      case InterestEnum.stpl:
        return "${CraveConstants.baseImg}/hand_shake.png";
      case InterestEnum.nf:
        return "${CraveConstants.baseImg}/two_hands.png";
      case InterestEnum.fs:
        return "${CraveConstants.baseImg}/search_love.png";
    }
  }

  String getName() {
    switch (this) {
      case InterestEnum.ltc:
        return "Long lasting craving";
      case InterestEnum.ltps:
        return "Long-term but still open to short";
      case InterestEnum.ffc:
        return "Fun fling ";
      case InterestEnum.stpl:
        return "Short-term but still open to Long";
      case InterestEnum.nf:
        return "New Friends";
      case InterestEnum.fs:
        return "Free Styling";
    }
  }
}

enum DateType {
  casualCoffee,
  fancyDinner,
  outdoorActivity,
  virtualDate,
  inPerson,
  weekend,
  weekday,
}

extension DateTypeExtension on DateType {
  String get label {
    switch (this) {
      case DateType.casualCoffee:
        return "causal-coffee";
      case DateType.fancyDinner:
        return "fancy-dinner";
      case DateType.outdoorActivity:
        return "outdoor-activity";
      case DateType.virtualDate:
        return "virtual-date";
      case DateType.inPerson:
        return "in-person";
      case DateType.weekend:
        return "weekend";
      case DateType.weekday:
        return "weekday";
    }
  }

  String get displayLabel {
    switch (this) {
      case DateType.casualCoffee:
        return "Casual Coffee";
      case DateType.fancyDinner:
        return "Fancy Dinner";
      case DateType.outdoorActivity:
        return "Outdoor Activity";
      case DateType.virtualDate:
        return "Virtual Date";
      case DateType.inPerson:
        return "In-Person";
      case DateType.weekend:
        return "Weekend";
      case DateType.weekday:
        return "Weekday";
    }
  }

  static DateType? fromString(String value) {
    switch (value.toLowerCase().replaceAll(' ', '-')) {
      case "causal-coffee":
      case "casual-coffee":
        return DateType.casualCoffee;
      case "fancy-dinner":
        return DateType.fancyDinner;
      case "outdoor-activity":
        return DateType.outdoorActivity;
      case "virtual-date":
        return DateType.virtualDate;
      case "in-person":
        return DateType.inPerson;
      case "weekend":
        return DateType.weekend;
      case "weekday":
        return DateType.weekday;
      default:
        return null;
    }
  }
}

enum AgePreferenceType {
  ageMate,
  younger,
  older,
  slightDifference,
  any,
}

extension AgePreferenceTypeExtension on AgePreferenceType {
  String get label {
    switch (this) {
      case AgePreferenceType.ageMate:
        return "AGE_MATE";
      case AgePreferenceType.younger:
        return "YOUNGER";
      case AgePreferenceType.older:
        return "OLDER";
      case AgePreferenceType.slightDifference:
        return "SLIGHT_DIFFERENCE";
      case AgePreferenceType.any:
        return "ANY";
    }
  }

  static AgePreferenceType? fromString(String value) {
    switch (value.toUpperCase()) {
      case "AGE_MATE":
        return AgePreferenceType.ageMate;
      case "YOUNGER":
        return AgePreferenceType.younger;
      case "OLDER":
        return AgePreferenceType.older;
      case "SLIGHT_DIFFERENCE":
        return AgePreferenceType.slightDifference;
      case "ANY":
        return AgePreferenceType.any;
      default:
        return null;
    }
  }
}

enum NotificationType {
  blindDateFeedbackRequest,
  blindDateDetails,
  blindDateAccepted,
  blindDateMatches,
  blindDateReview,
  blindDateRequest,
  unknown,
}

extension NotificationTypeExtension on NotificationType {
  String get label {
    switch (this) {
      case NotificationType.blindDateFeedbackRequest:
        return "BLIND_DATE_FEEDBACK_REQUEST";
      case NotificationType.blindDateDetails:
        return "BLIND_DATE_DETAILS";
      case NotificationType.blindDateAccepted:
        return "BLIND_DATE_ACCEPTED";
      case NotificationType.blindDateMatches:
        return "BLIND_DATE_MATCHES";

      case NotificationType.blindDateReview:
        return "BLIND_DATE_IN_REVIEW";

      case NotificationType.blindDateRequest:
        return "BLIND_DATE_REQUEST";

      case NotificationType.unknown:
        return "UNKNOWN";
    }
  }

  static NotificationType fromString(String value) {
    switch (value.toUpperCase()) {
      case "BLIND_DATE_FEEDBACK_REQUEST":
        return NotificationType.blindDateFeedbackRequest;
      case "BLIND_DATE_DETAILS":
        return NotificationType.blindDateDetails;
      case "BLIND_DATE_ACCEPTED":
        return NotificationType.blindDateAccepted;
      case "BLIND_DATE_MATCHES":
        return NotificationType.blindDateMatches;
      case "BLIND_DATE_IN_REVIEW":
        return NotificationType.blindDateReview;
      case "BLIND_DATE_REQUEST":
        return NotificationType.blindDateRequest;
      default:
        return NotificationType.unknown;
    }
  }
}
