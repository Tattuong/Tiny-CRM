class IapConstants {
  IapConstants._();

  static const String productPrefix = 'tcm';

  static const String remoteConfigUrl = 'https://api2.blwsmartware.net/R225.json';

  static const Duration configTimeout = Duration(seconds: 10);

  static const String removeAdsId = 'tcm_remove_ads';

  static const List<String> coinPackIds = [
    'tcm_pack_1',
    'tcm_pack_2',
    'tcm_pack_3',
    'tcm_pack_4',
    'tcm_pack_5',
    'tcm_pack_6',
    'tcm_pack_7',
    'tcm_pack_8',
    'tcm_pack_9',
    'tcm_pack_10',
  ];

  static List<String> get allProductIds => [...coinPackIds, removeAdsId];

  static const List<int> coinPackAmounts = [
    50,
    100,
    200,
    350,
    500,
    750,
    1000,
    1500,
    2200,
    3000,
  ];

  static int coinsForProduct(String productId) {
    final index = coinPackIds.indexOf(productId);
    if (index < 0) return 0;
    return coinPackAmounts[index];
  }

  static bool isRemoveAdsProduct(String productId) => productId == removeAdsId;

  static const int freeCustomerLimit = 30;
  static const int dailyLoginReward = 15;
  static const int addCustomerReward = 5;
  static const int contactDoneReward = 10;
  static const int overdueClearedReward = 15;
  static const int maxContactRewardsPerDay = 20;
}
