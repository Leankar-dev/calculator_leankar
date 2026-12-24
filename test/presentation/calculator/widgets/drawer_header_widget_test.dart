import 'package:calculator_05122025/presentation/calculator/widgets/drawer_header_widget.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

import '../../../helpers/l10n_test_app.dart';

void main() {
  testWidgets('logo preenche todo o espaço reservado no menu', (tester) async {
    await tester.pumpWidget(
      const L10nTestApp(child: Scaffold(body: DrawerHeaderWidget())),
    );

    final logo = find.image(const AssetImage(AppStrings.logoAssetPath));
    final tile = find.ancestor(of: logo, matching: find.byType(Neumorphic));

    expect(
      tester.getSize(logo),
      const Size(AppSizes.drawerLogoWidth, AppSizes.drawerLogoHeight),
    );
    expect(tester.getSize(tile.first), tester.getSize(logo));
  });
}
