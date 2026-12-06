import 'package:smart_car_dashboard/core/constants/app_language.dart';

enum NearbyCategory {
  fuel('cat_fuel', 'gas station', 'cây xăng'),
  restaurant('cat_food', 'restaurant', 'nhà hàng'),
  parking('cat_parking', 'parking', 'bãi đỗ xe'),
  evCharging('cat_ev', 'EV charging station', 'trạm sạc xe điện');

  const NearbyCategory(this.labelKey, this._queryEn, this._queryVi);

  final String labelKey;
  final String _queryEn;
  final String _queryVi;

  String query(AppLanguage lang) => lang == AppLanguage.vi ? _queryVi : _queryEn;
}
