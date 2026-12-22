import 'dart:async';

import 'package:calculator_05122025/controllers/ad_consent_controller.dart';
import 'package:calculator_05122025/utils/constants/app_sizes.dart';
import 'package:calculator_05122025/utils/enums/ad_consent_load_status.dart';
import 'package:calculator_05122025/widgets/ads/banner_ad_placeholder_widget.dart';
import 'package:calculator_05122025/widgets/ads/banner_ad_widget.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class AdBannerFooterWidget extends StatefulWidget {
  final AdConsentController? controller;

  const AdBannerFooterWidget({super.key, this.controller});

  @override
  State<AdBannerFooterWidget> createState() => _AdBannerFooterWidgetState();
}

class _AdBannerFooterWidgetState extends State<AdBannerFooterWidget> {
  late final AppLifecycleListener _lifecycleListener;

  AdConsentController get _controller =>
      widget.controller ?? AdConsentController.instance;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: () => unawaited(_controller.retryInitialization()),
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.isPlatformSupported) {
      return const SizedBox.shrink();
    }

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, child) {
        final state = _controller.state;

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
