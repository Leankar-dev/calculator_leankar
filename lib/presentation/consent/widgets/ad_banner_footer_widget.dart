import 'dart:async';

import 'package:calculator_05122025/presentation/consent/ad_consent_load_status.dart';
import 'package:calculator_05122025/presentation/consent/ad_consent_view_model.dart';
import 'package:calculator_05122025/presentation/consent/widgets/banner_ad_placeholder_widget.dart';
import 'package:calculator_05122025/presentation/consent/widgets/banner_ad_widget.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class AdBannerFooterWidget extends StatefulWidget {
  final AdConsentViewModel viewModel;

  const AdBannerFooterWidget({super.key, required this.viewModel});

  @override
  State<AdBannerFooterWidget> createState() => _AdBannerFooterWidgetState();
}

class _AdBannerFooterWidgetState extends State<AdBannerFooterWidget> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: () => unawaited(widget.viewModel.retryInitialization()),
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.viewModel.isPlatformSupported) {
      return const SizedBox.shrink();
    }

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, child) {
        final state = widget.viewModel.state;

        if (state.loadStatus == AdConsentLoadStatus.loading) {
          return const BannerAdPlaceholderWidget(
            height: AppSizes.adBannerPlaceholderHeight,
          );
        }

        if (!state.canRequestAds ||
            state.loadStatus == AdConsentLoadStatus.failed) {
          return const SizedBox.shrink();
        }

        return const BannerAdWidget();
      },
    );
  }
}
