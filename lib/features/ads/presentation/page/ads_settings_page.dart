import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/features/ads/data/dtos/ads_config_dto.dart';
import 'package:arena_soccer/features/ads/presentation/bloc/ads_settings_cubit.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Painel do admin → "Anúncios" (`config/anuncios`): liga/desliga os anúncios
/// do AdMob, o intervalo do feed e o banner das telas secundárias.
class AdsSettingsPage extends StatefulWidget {
  const AdsSettingsPage({super.key});

  @override
  State<AdsSettingsPage> createState() => _AdsSettingsPageState();
}

class _AdsSettingsPageState extends State<AdsSettingsPage> {
  @override
  void initState() {
    super.initState();
    BlocProvider.of<AdsSettingsCubit>(context).load();
  }

  BoxDecoration get _cardDecoration => BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        border: Border.all(color: AppColors.greyLight),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.white,
        surfaceTintColor: AppColors.transparent,
        titleSpacing: 0,
        title: Text(
          l10n.adsSettingsTitle,
          style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s20),
        ),
      ),
      body: BlocConsumer<AdsSettingsCubit, AdsSettingsState>(
        listenWhen: (previous, current) => current.result != AdsSettingsSaveResult.none,
        listener: (context, state) {
          final failed = state.result == AdsSettingsSaveResult.failed;
          showSnackBar(
            context: context,
            message: failed ? (state.failure ?? l10n.adsSettingsSaveError) : l10n.adsSettingsSaved,
            isSuccess: !failed,
          );
        },
        builder: (context, state) {
          if (!state.loaded) return const Center(child: CircularProgressIndicator());
          final cubit = BlocProvider.of<AdsSettingsCubit>(context);
          final config = state.config;
          return ListView(
            padding: EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, safeBottom(context, AppSizes.s16)),
            children: [
              Container(
                decoration: _cardDecoration,
                child: SwitchListTile(
                  key: const ValueKey('ads-settings-enabled'),
                  value: config.enabled,
                  onChanged: state.saving ? null : cubit.setEnabled,
                  activeThumbColor: AppColors.primary,
                  title: Text(l10n.adsSettingsEnabled, style: AppTypography.title().copyWith(fontSize: AppSizes.s16)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: AppSizes.s4),
                    child: Text(
                      config.enabled ? l10n.adsSettingsEnabledOn : l10n.adsSettingsEnabledOff,
                      style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.s12),
              Container(
                decoration: _cardDecoration,
                padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s12, AppSizes.s8, AppSizes.s12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.adsSettingsFeedInterval,
                              style: AppTypography.title().copyWith(fontSize: AppSizes.s16)),
                          const SizedBox(height: AppSizes.s4),
                          Text(
                            l10n.adsSettingsFeedIntervalHint(config.feedInterval),
                            style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('ads-settings-interval-minus'),
                      onPressed: state.saving || config.feedInterval <= AdsConfigDTO.minFeedInterval
                          ? null
                          : () => cubit.changeFeedInterval(-1),
                      icon: const Icon(Icons.remove_circle_outline_rounded),
                      color: AppColors.primary,
                    ),
                    Text('${config.feedInterval}', style: AppTypography.title().copyWith(fontSize: AppSizes.s18)),
                    IconButton(
                      key: const ValueKey('ads-settings-interval-plus'),
                      onPressed: state.saving || config.feedInterval >= AdsConfigDTO.maxFeedInterval
                          ? null
                          : () => cubit.changeFeedInterval(1),
                      icon: const Icon(Icons.add_circle_outline_rounded),
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.s12),
              Container(
                decoration: _cardDecoration,
                child: SwitchListTile(
                  key: const ValueKey('ads-settings-banner'),
                  value: config.banner,
                  onChanged: state.saving ? null : cubit.setBanner,
                  activeThumbColor: AppColors.primary,
                  title: Text(l10n.adsSettingsBanner, style: AppTypography.title().copyWith(fontSize: AppSizes.s16)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: AppSizes.s4),
                    child: Text(l10n.adsSettingsBannerHint,
                        style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.s12),
              Container(
                decoration: _cardDecoration,
                child: Column(
                  children: [
                    SwitchListTile(
                      key: const ValueKey('ads-settings-video'),
                      value: config.videoPack,
                      onChanged: state.saving ? null : cubit.setVideoPack,
                      activeThumbColor: AppColors.primary,
                      title: Text(l10n.adsSettingsVideoPack,
                          style: AppTypography.title().copyWith(fontSize: AppSizes.s16)),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: AppSizes.s4),
                        child: Text(l10n.adsSettingsVideoPackHint,
                            style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                      ),
                    ),
                    if (config.videoPack)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s8, AppSizes.s8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.adsSettingsVideosPerDay(config.videosPerDay),
                                style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s14),
                              ),
                            ),
                            IconButton(
                              key: const ValueKey('ads-settings-videos-minus'),
                              onPressed: state.saving || config.videosPerDay <= AdsConfigDTO.minVideosPerDay
                                  ? null
                                  : () => cubit.changeVideosPerDay(-1),
                              icon: const Icon(Icons.remove_circle_outline_rounded),
                              color: AppColors.primary,
                            ),
                            Text('${config.videosPerDay}',
                                style: AppTypography.title().copyWith(fontSize: AppSizes.s18)),
                            IconButton(
                              key: const ValueKey('ads-settings-videos-plus'),
                              onPressed: state.saving || config.videosPerDay >= AdsConfigDTO.maxVideosPerDay
                                  ? null
                                  : () => cubit.changeVideosPerDay(1),
                              icon: const Icon(Icons.add_circle_outline_rounded),
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.s12),
              // Vídeo que libera uma troca de repetidas (depois das grátis do dia).
              Container(
                decoration: _cardDecoration,
                child: Column(
                  children: [
                    SwitchListTile(
                      key: const ValueKey('ads-settings-video-trade'),
                      value: config.videoTrade,
                      onChanged: state.saving ? null : cubit.setVideoTrade,
                      activeThumbColor: AppColors.primary,
                      title: Text(l10n.adsSettingsVideoTrade,
                          style: AppTypography.title().copyWith(fontSize: AppSizes.s16)),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: AppSizes.s4),
                        child: Text(l10n.adsSettingsVideoTradeHint,
                            style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                      ),
                    ),
                    if (config.videoTrade)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s8, AppSizes.s8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.adsSettingsTradeVideosPerDay(config.tradeVideosPerDay),
                                style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s14),
                              ),
                            ),
                            IconButton(
                              key: const ValueKey('ads-settings-trade-videos-minus'),
                              onPressed: state.saving || config.tradeVideosPerDay <= AdsConfigDTO.minTradeVideosPerDay
                                  ? null
                                  : () => cubit.changeTradeVideosPerDay(-1),
                              icon: const Icon(Icons.remove_circle_outline_rounded),
                              color: AppColors.primary,
                            ),
                            Text('${config.tradeVideosPerDay}',
                                style: AppTypography.title().copyWith(fontSize: AppSizes.s18)),
                            IconButton(
                              key: const ValueKey('ads-settings-trade-videos-plus'),
                              onPressed: state.saving || config.tradeVideosPerDay >= AdsConfigDTO.maxTradeVideosPerDay
                                  ? null
                                  : () => cubit.changeTradeVideosPerDay(1),
                              icon: const Icon(Icons.add_circle_outline_rounded),
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.s12),
              // Vídeo que dá pontos de troca no álbum (os pontos por vídeo ficam no evento).
              Container(
                decoration: _cardDecoration,
                child: Column(
                  children: [
                    SwitchListTile(
                      key: const ValueKey('ads-settings-video-points'),
                      value: config.videoPoints,
                      onChanged: state.saving ? null : cubit.setVideoPoints,
                      activeThumbColor: AppColors.primary,
                      title: Text(l10n.adsSettingsVideoPoints,
                          style: AppTypography.title().copyWith(fontSize: AppSizes.s16)),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: AppSizes.s4),
                        child: Text(l10n.adsSettingsVideoPointsHint,
                            style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                      ),
                    ),
                    if (config.videoPoints)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s8, AppSizes.s8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.adsSettingsPointsVideosPerDay(config.pointsVideosPerDay),
                                style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s14),
                              ),
                            ),
                            IconButton(
                              key: const ValueKey('ads-settings-points-videos-minus'),
                              onPressed: state.saving || config.pointsVideosPerDay <= AdsConfigDTO.minPointsVideosPerDay
                                  ? null
                                  : () => cubit.changePointsVideosPerDay(-1),
                              icon: const Icon(Icons.remove_circle_outline_rounded),
                              color: AppColors.primary,
                            ),
                            Text('${config.pointsVideosPerDay}',
                                style: AppTypography.title().copyWith(fontSize: AppSizes.s18)),
                            IconButton(
                              key: const ValueKey('ads-settings-points-videos-plus'),
                              onPressed: state.saving || config.pointsVideosPerDay >= AdsConfigDTO.maxPointsVideosPerDay
                                  ? null
                                  : () => cubit.changePointsVideosPerDay(1),
                              icon: const Icon(Icons.add_circle_outline_rounded),
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.s12),
              // Vídeo que dá uma vida extra no Desafio de Falta (só no aparelho).
              Container(
                decoration: _cardDecoration,
                child: Column(
                  children: [
                    SwitchListTile(
                      key: const ValueKey('ads-settings-video-free-kick'),
                      value: config.videoFreeKick,
                      onChanged: state.saving ? null : cubit.setVideoFreeKick,
                      activeThumbColor: AppColors.primary,
                      title: Text(l10n.adsSettingsVideoFreeKick,
                          style: AppTypography.title().copyWith(fontSize: AppSizes.s16)),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: AppSizes.s4),
                        child: Text(l10n.adsSettingsVideoFreeKickHint,
                            style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                      ),
                    ),
                    if (config.videoFreeKick)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s8, AppSizes.s8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.adsSettingsFreeKickSlotVideos(config.freeKickSlotVideos),
                                style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s14),
                              ),
                            ),
                            IconButton(
                              key: const ValueKey('ads-settings-free-kick-slot-minus'),
                              onPressed: state.saving || config.freeKickSlotVideos <= AdsConfigDTO.minFreeKickSlotVideos
                                  ? null
                                  : () => cubit.changeFreeKickSlotVideos(-1),
                              icon: const Icon(Icons.remove_circle_outline_rounded),
                              color: AppColors.primary,
                            ),
                            Text('${config.freeKickSlotVideos}',
                                style: AppTypography.title().copyWith(fontSize: AppSizes.s18)),
                            IconButton(
                              key: const ValueKey('ads-settings-free-kick-slot-plus'),
                              onPressed: state.saving || config.freeKickSlotVideos >= AdsConfigDTO.maxFreeKickSlotVideos
                                  ? null
                                  : () => cubit.changeFreeKickSlotVideos(1),
                              icon: const Icon(Icons.add_circle_outline_rounded),
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.s16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline_rounded, color: AppColors.textSecondary, size: AppSizes.s20),
                  const SizedBox(width: AppSizes.s8),
                  Expanded(
                    child: Text(
                      l10n.adsSettingsInfo,
                      style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
