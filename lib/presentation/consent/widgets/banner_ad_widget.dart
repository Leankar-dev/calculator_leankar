import 'dart:math' as math;

import 'package:calculator_05122025/app/app_scope.dart';
import 'package:calculator_05122025/domain/gateways/app_logger.dart';
import 'package:calculator_05122025/presentation/consent/app_ad_unit_ids.dart';
import 'package:calculator_05122025/presentation/consent/widgets/banner_ad_placeholder_widget.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';
import 'package:unity_levelplay_mediation/unity_levelplay_mediation.dart';

const String _bannerAdWidgetLogTag = 'BannerAdWidget';

class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key});

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget>
    implements LevelPlayBannerAdViewListener {
  final GlobalKey<LevelPlayBannerAdViewState> _bannerKey =
      GlobalKey<LevelPlayBannerAdViewState>();

  late final AppLogger _logger;
  LevelPlayAdSize? _adSize;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _logger = AppScope.of(context).logger;
    _resolveAdSize();
  }

  Future<void> _resolveAdSize() async {
    try {
      final adSize = await LevelPlayAdSize.createAdaptiveAdSize();
      if (mounted && adSize != null) {
        setState(() {
          _adSize = adSize;
        });
      }
    } catch (e) {
      _logger.warning(
        'Falha ao resolver tamanho do banner: $e',
        tag: _bannerAdWidgetLogTag,
      );
    }
  }

  @override
  void onAdLoaded(LevelPlayAdInfo adInfo) {
    if (mounted) {
      setState(() {
        _isLoaded = true;
      });
    }
  }

  @override
  void onAdLoadFailed(LevelPlayAdError error) {
    _logger.warning(
      'Banner falhou ao carregar: ${error.errorMessage}',
      tag: _bannerAdWidgetLogTag,
    );
    if (mounted) {
      setState(() {
        _isLoaded = false;
      });
    }
  }

  @override
  void onAdDisplayed(LevelPlayAdInfo adInfo) {}

  @override
  void onAdDisplayFailed(LevelPlayAdInfo adInfo, LevelPlayAdError error) {
    _logger.warning(
      'Banner falhou ao exibir: ${error.errorMessage}',
      tag: _bannerAdWidgetLogTag,
    );
  }

  @override
  void onAdClicked(LevelPlayAdInfo adInfo) {}

  @override
  void onAdExpanded(LevelPlayAdInfo adInfo) {}

  @override
  void onAdCollapsed(LevelPlayAdInfo adInfo) {}

  @override
  void onAdLeftApplication(LevelPlayAdInfo adInfo) {}

  @override
  Widget build(BuildContext context) {
    final adSize = _adSize;

    if (adSize == null) {
      return const BannerAdPlaceholderWidget(
        height: AppSizes.adBannerPlaceholderHeight,
      );
    }

    final bannerHeight = math.max(
      AppSizes.adBannerPlaceholderHeight,
      adSize.height.toDouble(),
    );

    return SizedBox(
      width: double.infinity,
      height: bannerHeight,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (!_isLoaded) BannerAdPlaceholderWidget(height: bannerHeight),
          Visibility(
            visible: _isLoaded,
            maintainState: true,
            maintainAnimation: true,
            maintainSize: true,
            child: LevelPlayBannerAdView(
              key: _bannerKey,
              adUnitId: AppAdUnitIds.bannerAdUnitId,
              adSize: adSize,
              listener: this,
              onPlatformViewCreated: () => _bannerKey.currentState?.loadAd(),
            ),
          ),
        ],
      ),
    );
  }
}
