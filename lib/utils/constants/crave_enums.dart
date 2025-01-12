import 'package:icrave_mobile/utils/constants/crave_constants.dart';

enum GenderEnum { male, female, other }

extension GenderExtensions on GenderEnum {
  int getGender() {
    switch (this) {
      case GenderEnum.male:
        return 1;
      case GenderEnum.female:
        return 2;
      case GenderEnum.other:
        return 3;
    }
  }

  String getAsset() {
    switch (this) {
      case GenderEnum.male:
        return "${CraveConstants.baseSvg}/google_ic.svg";
      case GenderEnum.female:
        return "${CraveConstants.baseSvg}/google_ic.svg";
      case GenderEnum.other:
        return "${CraveConstants.baseSvg}/google_ic.svg";
    }
  }
}

enum InterestEnum { ltp, ltps, stp, stpl, nf, fs }

extension InterestExtensions on InterestEnum {
  int getInterest() {
    switch (this) {
      case InterestEnum.ltp:
        return 1;
      case InterestEnum.ltps:
        return 2;
      case InterestEnum.stp:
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
      case InterestEnum.ltp:
        return "${CraveConstants.baseSvg}/google_ic.svg";
      case InterestEnum.ltps:
        return "${CraveConstants.baseSvg}/google_ic.svg";
      case InterestEnum.stp:
        return "${CraveConstants.baseSvg}/google_ic.svg";
      case InterestEnum.stpl:
        return "${CraveConstants.baseSvg}/google_ic.svg";
      case InterestEnum.nf:
        return "${CraveConstants.baseSvg}/google_ic.svg";
      case InterestEnum.fs:
        return "${CraveConstants.baseSvg}/google_ic.svg";

    }
  }

  String getName() {
    switch (this) {
      case InterestEnum.ltp:
        return "Long-term Partner";
      case InterestEnum.ltps:
        return "Long-term but still open to short";
      case InterestEnum.stp:
        return "Short-term Partner";
      case InterestEnum.stpl:
        return "Short-term but still open to Long";
      case InterestEnum.nf:
        return "New Friends";
      case InterestEnum.fs:
        return "Free Styling";

    }
  }
}
