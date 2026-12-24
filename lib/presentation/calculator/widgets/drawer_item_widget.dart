import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class DrawerItemWidget extends StatelessWidget {
  final IconData icon;
  final Color tileColor;
  final String label;
  final VoidCallback onTap;

  const DrawerItemWidget({
    super.key,
    required this.icon,
    required this.tileColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return NeumorphicButton(
      margin: const EdgeInsets.only(bottom: AppSizes.drawerItemSpacing),
      padding: const EdgeInsets.all(AppSizes.drawerItemPadding),
      style: NeumorphicStyle(
        depth: AppSizes.drawerItemDepth,
        intensity: AppSizes.drawerItemIntensity,
        boxShape: NeumorphicBoxShape.roundRect(
          BorderRadius.circular(AppSizes.drawerItemBorderRadius),
        ),
      ),
      onPressed: () {
        Navigator.of(context).pop();
        onTap();
      },
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: tileColor.withValues(alpha: AppColors.drawerIconTileAlpha),
              borderRadius: BorderRadius.circular(
                AppSizes.drawerItemIconTileBorderRadius,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.drawerItemIconTilePadding),
              child: Icon(
                icon,
                size: AppSizes.drawerItemIconSize,
                color: context.primaryTextColor,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.drawerItemIconSpacing),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: AppSizes.drawerItemFontSize,
                fontWeight: FontWeight.w500,
                color: context.primaryTextColor,
              ),
            ),
          ),
          Icon(
            Icons.chevron_right,
            size: AppSizes.drawerItemChevronSize,
            color: context.mutedIconColor,
          ),
        ],
      ),
    );
  }
}
