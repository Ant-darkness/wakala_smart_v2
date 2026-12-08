import 'package:flutter_test/flutter_test.dart';
import 'package:wakala_app/core/constants/app_colors.dart';
import 'package:wakala_app/core/theme/network_theme.dart';

void main() {
  group('NetworkTheme', () {
    test('uses configured network colors', () {
      expect(NetworkTheme.mpesa, AppColors.mpesa);
      expect(NetworkTheme.airtel, AppColors.airtel);
      expect(NetworkTheme.mixx, AppColors.mixx);
      expect(NetworkTheme.halopesa, AppColors.halopesa);
    });

    test('resolves M-Pesa aliases', () {
      expect(NetworkTheme.colorFor('mpesa'), NetworkTheme.mpesa);
      expect(NetworkTheme.colorFor('M-PESA'), NetworkTheme.mpesa);
    });

    test('resolves Airtel aliases', () {
      expect(NetworkTheme.colorFor('airtel'), NetworkTheme.airtel);
      expect(NetworkTheme.colorFor('airtel money'), NetworkTheme.airtel);
    });

    test('resolves Mixx aliases', () {
      expect(NetworkTheme.colorFor('mixx'), NetworkTheme.mixx);
      expect(NetworkTheme.colorFor('tigopesa'), NetworkTheme.mixx);
    });

    test('resolves HaloPesa aliases', () {
      expect(NetworkTheme.colorFor('halopesa'), NetworkTheme.halopesa);
      expect(NetworkTheme.colorFor('halo pesa'), NetworkTheme.halopesa);
    });

    test('returns fallback color for unknown network', () {
      expect(NetworkTheme.colorFor('unknown-network'), AppColors.charcoal);
    });
  });
}
