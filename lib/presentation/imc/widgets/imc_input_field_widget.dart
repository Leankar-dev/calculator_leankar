import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:flutter/services.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class ImcInputFieldWidget extends StatelessWidget {
  final String label;
  final String unit;
  final String hint;
  final TextEditingController controller;
  final void Function(String) onChanged;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;

  static final RegExp _allowedCharacters = RegExp(r'[0-9.,]');

  const ImcInputFieldWidget({
    super.key,
    required this.label,
    required this.unit,
    required this.hint,
    required this.controller,
    required this.onChanged,
    required this.textInputAction,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: TextStyle(
              fontSize: AppSizes.imcInputLabelFontSize,
              color: context.secondaryTextColor,
            ),
          ),
        ),
        const SizedBox(height: AppSizes.imcInputLabelSpacing),
        Neumorphic(
          style: const NeumorphicStyle(
            depth: AppSizes.imcInputDepth,
            intensity: AppSizes.imcInputIntensity,
            boxShape: NeumorphicBoxShape.stadium(),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.imcInputInnerPaddingH,
            vertical: AppSizes.imcInputInnerPaddingV,
          ),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  label: '$label ($unit)',
                  child: TextField(
                    controller: controller,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(_allowedCharacters),
                    ],
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: hint,
                      hintStyle: const TextStyle(color: AppColors.inputHint),
                    ),
                    style: const TextStyle(fontSize: AppSizes.imcInputFontSize),
                    onChanged: onChanged,
                    textInputAction: textInputAction,
                    onSubmitted: (_) => onSubmitted?.call(),
                  ),
                ),
              ),
              ExcludeSemantics(
                child: Text(
                  unit,
                  style: TextStyle(
                    fontSize: AppSizes.imcInputUnitFontSize,
                    color: context.secondaryTextColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
