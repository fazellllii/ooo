import 'resources/global/app_strings.dart';

class CheckboxUtils {
  static String getWorkStateValueByAPIValue(String apiVlaue) =>
      apiVlaue == 'TRAVAUX_EN_COURS'
          ? AppStrings.workOnState
          : AppStrings.workOffState;

  static String getWorkStateAPIValueByValue(String value) =>
      value == AppStrings.workOnState ? 'TRAVAUX_EN_COURS' : 'TRAVAUX_EN_ARRET';

  static String getWorkRateValueByAPIValue(String apiVlaue) {
    switch (apiVlaue) {
      case 'BONNE':
        return AppStrings.workGoodState;
      case 'MEDIOCRE':
        return AppStrings.workMediocreState;
    }
    return AppStrings.workMediumState;
  }

  static String getWorkRateAPIValueByValue(String value) {
    if (value == AppStrings.workGoodState) {
      return 'BONNE';
    } else if (value == AppStrings.workMediocreState) {
      return 'MEDIOCRE';
    }
    return 'MOYENNE';
  }
}
