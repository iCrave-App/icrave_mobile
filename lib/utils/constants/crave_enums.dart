import 'package:icrave_mobile/utils/constants/crave_constants.dart';

enum GenderEnum { male, female,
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
