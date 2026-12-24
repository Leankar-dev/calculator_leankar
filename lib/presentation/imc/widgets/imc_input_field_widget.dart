import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:flutter/services.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class ImcInputFieldWidget extends StatefulWidget {
  final String label;
  final String unit;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;
  final bool hasError;

  const ImcInputFieldWidget({
    super.key,
    required this.label,
    required this.unit,
    required this.hint,
    required this.icon,
    required this.controller,
    required this.onChanged,
    required this.textInputAction,
    this.onSubmitted,
    this.hasError = false,
  });

  @override
  State<ImcInputFieldWidget> createState() => _ImcInputFieldWidgetState();
}

class _ImcInputFieldWidgetState extends State<ImcInputFieldWidget> {
  static final RegExp _allowedCharacters = RegExp(r'[0-9.,]');

  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  Color _borderColor(BuildContext context) {
    if (widget.hasError) return context.errorTextColor;
    if (_focusNode.hasFocus) return context.imcAccentColor;
    return Colors.transparent;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(text: widget.label, icon: widget.icon),
        const SizedBox(height: AppSizes.imcInputLabelSpacing),
        GestureDetector(
          excludeFromSemantics: true,
          onTap: _focusNode.requestFocus,
          child: ListenableBuilder(
            listenable: _focusNode,
            builder: (context, child) => Neumorphic(
              style: NeumorphicStyle(
                depth: AppSizes.imcInputDepth,
                intensity: AppSizes.imcInputIntensity,
                border: NeumorphicBorder(
                  color: _borderColor(context),
                  width: AppSizes.imcInputBorderWidth,
                ),
                boxShape: NeumorphicBoxShape.roundRect(
                  BorderRadius.circular(AppSizes.imcInputBorderRadius),
                ),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.imcInputInnerPaddingH,
                vertical: AppSizes.imcInputInnerPaddingV,
              ),
              child: child,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    label: '${widget.label} (${widget.unit})',
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _focusNode,
                      cursorColor: context.imcAccentColor,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(_allowedCharacters),
                      ],
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: widget.hint,
                        hintStyle: TextStyle(
                          fontWeight: FontWeight.w400,
                          color: context.supportingTextColor.withValues(
                            alpha: AppColors.imcHintAlpha,
                          ),
                        ),
                      ),
                      style: TextStyle(
                        fontSize: AppSizes.imcInputFontSize,
                        fontWeight: FontWeight.w600,
                        color: context.primaryTextColor,
                      ),
                      onChanged: widget.onChanged,
                      textInputAction: widget.textInputAction,
                      onSubmitted: (_) => widget.onSubmitted?.call(),
                    ),
                  ),
                ),
                ExcludeSemantics(
                  child: Text(
                    widget.unit,
                    style: TextStyle(
                      fontSize: AppSizes.imcInputUnitFontSize,
                      color: context.supportingTextColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  final IconData icon;

  const _FieldLabel({required this.text, required this.icon});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        children: [
          Icon(
            icon,
            size: AppSizes.imcInputLabelIconSize,
            color: context.supportingTextColor,
          ),
          const SizedBox(width: AppSizes.imcInputLabelIconSpacing),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontSize: AppSizes.imcInputLabelFontSize,
                fontWeight: FontWeight.w500,
                color: context.supportingTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
