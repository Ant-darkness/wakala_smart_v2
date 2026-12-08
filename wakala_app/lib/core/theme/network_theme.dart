import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

abstract final class NetworkTheme {
  static const Color mpesa = AppColors.mpesa;
  static const Color airtel = AppColors.airtel;
  static const Color mixx = AppColors.mixx;
  static const Color halopesa = AppColors.halopesa;

  static Color colorFor(String networkCode) {
    switch (networkCode.trim().toLowerCase()) {
      case 'mpesa':
      case 'm-pesa':
        return mpesa;
      case 'airtel':
      case 'airtel money':
        return airtel;
      case 'mixx':
      case 'mixx by yas':
      case 'tigopesa':
        return mixx;
      case 'halopesa':
      case 'halo pesa':
        return halopesa;
      default:
        return AppColors.charcoal;
    }
  }
}
