import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/calculator/widgets/drawer_footer_widget.dart';
import 'package:calculator_05122025/presentation/calculator/widgets/drawer_header_widget.dart';
import 'package:calculator_05122025/presentation/calculator/widgets/drawer_item_widget.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class AppDrawerWidget extends StatelessWidget {
  final VoidCallback onHistoryTap;
  final VoidCallback onImcTap;
  final VoidCallback onScientificTap;
  final VoidCallback onSettingsTap;

  const AppDrawerWidget({
    super.key,
    required this.onHistoryTap,
    required this.onImcTap,
    required this.onScientificTap,
    required this.onSettingsTap,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Scaffold.maybeOf(context)?.closeEndDrawer();
      },
      child: Drawer(
        backgroundColor: NeumorphicTheme.baseColor(context),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.drawerPadding),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _DrawerMenu(
                        onHistoryTap: onHistoryTap,
                        onImcTap: onImcTap,
                        onScientificTap: onScientificTap,
                        onSettingsTap: onSettingsTap,
                      ),
                      const Padding(
                        padding: EdgeInsets.only(
                          top: AppSizes.drawerFooterTopSpacing,
                        ),
                        child: DrawerFooterWidget(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerMenu extends StatelessWidget {
  final VoidCallback onHistoryTap;
  final VoidCallback onImcTap;
  final VoidCallback onScientificTap;
  final VoidCallback onSettingsTap;

  const _DrawerMenu({
    required this.onHistoryTap,
    required this.onImcTap,
    required this.onScientificTap,
    required this.onSettingsTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        const DrawerHeaderWidget(),
        const Divider(height: AppSizes.drawerDividerHeight),
        DrawerItemWidget(
          icon: Icons.history,
          tileColor: AppColors.operationButton,
          label: l10n.drawerItemHistory,
          onTap: onHistoryTap,
        ),
        DrawerItemWidget(
          icon: Icons.monitor_weight_outlined,
          tileColor: AppColors.equalsButton,
          label: l10n.drawerItemImc,
          onTap: onImcTap,
        ),
        DrawerItemWidget(
          icon: Icons.functions,
          tileColor: AppColors.scientificShiftActive,
          label: l10n.drawerItemScientific,
          onTap: onScientificTap,
        ),
        DrawerItemWidget(
          icon: Icons.settings_outlined,
          tileColor: AppColors.drawerSettingsIconTile,
          label: l10n.drawerItemSettings,
          onTap: onSettingsTap,
        ),
      ],
    );
  }
}
