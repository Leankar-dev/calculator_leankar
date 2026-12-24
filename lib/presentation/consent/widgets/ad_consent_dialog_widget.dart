import 'dart:async';

import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/consent/ad_consent_view_model.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/widgets/privacy_policy_link_widget.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class AdConsentDialogWidget extends StatelessWidget {
  final AdConsentViewModel viewModel;

  const AdConsentDialogWidget({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        constraints: const BoxConstraints(
          minWidth: AppSizes.minWidth,
          maxWidth: AppSizes.maxCalculatorWidth,
        ),
        child: Neumorphic(
          style: NeumorphicStyle(
            boxShape: NeumorphicBoxShape.roundRect(
              BorderRadius.circular(AppSizes.adConsentDialogBorderRadius),
            ),
          ),
          padding: const EdgeInsets.all(AppSizes.adConsentDialogPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.adConsentDialogTitle,
                style: TextStyle(
                  fontSize: AppSizes.adConsentDialogTitleFontSize,
                  fontWeight: FontWeight.bold,
                  color: NeumorphicTheme.defaultTextColor(context),
                ),
              ),
              const SizedBox(height: AppSizes.adConsentDialogTitleBodySpacing),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.adConsentDialogBody,
                        style: TextStyle(
                          fontSize: AppSizes.adConsentDialogBodyFontSize,
                          color: NeumorphicTheme.defaultTextColor(context),
                        ),
                      ),
                      const PrivacyPolicyLinkWidget(),
                    ],
                  ),
                ),
              ),
              const SizedBox(
                height: AppSizes.adConsentDialogBodyButtonsSpacing,
              ),
              Row(
                children: [
                  Expanded(
                    child: _AdConsentDialogButton(
                      label: l10n.adConsentDecline,
                      color: AppColors.clearButton,
                      onPressed: () => _submit(context, false),
                    ),
                  ),
                  const SizedBox(width: AppSizes.adConsentDialogButtonSpacing),
                  Expanded(
                    child: _AdConsentDialogButton(
                      label: l10n.adConsentAccept,
                      color: AppColors.equalsButton,
                      onPressed: () => _submit(context, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit(BuildContext context, bool accepted) {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    Navigator.of(context).pop();
    unawaited(viewModel.submitUserChoice(accepted));
  }
}

class _AdConsentDialogButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onPressed;

  const _AdConsentDialogButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return NeumorphicButton(
      style: NeumorphicStyle(
        depth: AppSizes.adConsentDialogButtonDepth,
        intensity: AppSizes.adConsentDialogButtonIntensity,
        boxShape: NeumorphicBoxShape.roundRect(
          BorderRadius.circular(AppSizes.adConsentDialogButtonBorderRadius),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.adConsentDialogButtonPaddingH,
        vertical: AppSizes.adConsentDialogButtonPaddingV,
      ),
      onPressed: onPressed,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: AppSizes.adConsentDialogButtonFontSize,
          color: color,
        ),
      ),
    );
  }
}
