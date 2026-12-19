import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/core/services/tour_service.dart';
import 'package:arena_soccer/features/ads/presentation/bloc/ads_cubit.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/event_polls/presentation/widgets/event_poll_parts.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/qr_codes/domain/qr_target.dart';
import 'package:arena_soccer/features/qr_codes/presentation/page/qr_poster_page.dart';
import 'package:arena_soccer/features/registrations/domain/registration_entry.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';
import 'package:arena_soccer/features/registrations/presentation/bloc/registration_cubit.dart';
import 'package:arena_soccer/features/registrations/presentation/bloc/registration_state.dart';
import 'package:arena_soccer/features/registrations/presentation/widgets/registration_parts.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/arena_empty_state.dart';
import 'package:arena_soccer/utils/components/arena_hero_background.dart';
import 'package:arena_soccer/utils/components/arena_submit_bar.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';
import 'package:arena_soccer/utils/components/rewarded_ad_info.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/components/tour/tour_step.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Página do evento com inscrição: cabeçalho com capa, faixa, prazo e vagas;
/// o checklist dos requisitos (vídeos premiados contados pelo servidor e o
/// perfil completo); "Preencher inscrição" com tudo cumprido; depois de
/// enviar, a situação (com o motivo) e editar/cancelar enquanto não
/// aprovada. O admin abre os inscritos, edita, gera o QR e encerra/reabre.
class RegistrationPage extends StatefulWidget {
  final String eventId;
  final NewsDTO? initial;

  const RegistrationPage({super.key, required this.eventId, this.initial});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  late final RegistrationCubit _cubit;
  Timer? _clock;
  final _tourHeader = GlobalKey();
  final _tourChecklist = GlobalKey();
  bool _tourRequested = false;

  @override
  void initState() {
    super.initState();
    _cubit = BlocProvider.of<RegistrationCubit>(context);
    final session = BlocProvider.of<SessionCubit>(context).state;
    _cubit.start(id: widget.eventId, initial: widget.initial, userId: session.user?.id);
    // A contagem do prazo anda com a tela aberta.
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  /// Tour na 1ª visita (evento aberto, logado e ainda sem inscrição).
  void _requestTour() {
    if (_tourRequested) return;
    _tourRequested = true;
    final l10n = AppLocalizations.of(context);
    TourService.request(
      context,
      TourIds.registration,
      () => [
        TourStep(
          target: _tourHeader,
          icon: Icons.how_to_reg_rounded,
          title: l10n.tourRegistrationHeaderTitle,
          body: l10n.tourRegistrationHeaderBody,
        ),
        TourStep(
          target: _tourChecklist,
          icon: Icons.checklist_rounded,
          title: l10n.tourRegistrationChecklistTitle,
          body: l10n.tourRegistrationChecklistBody,
        ),
      ],
    );
  }

  /// Os anúncios estão ligados (sem o `AdsCubit` na árvore — testes —, vale o
  /// serviço do cubit).
  bool _videosAvailable(BuildContext context) {
    try {
      return context.read<AdsCubit>().state.config.enabled;
    } on ProviderNotFoundException {
      return _cubit.ads != null;
    }
  }

  void _openForm(RegistrationState state) {
    final news = state.news;
    if (news == null) return;
    Navigator.pushNamed(context, AppRoutes.registrationFormPage, arguments: {'news': news, 'entry': state.entry});
  }

  void _openAdmin(NewsDTO news) =>
      Navigator.pushNamed(context, AppRoutes.registrationAdminPage, arguments: {'news': news});

  Future<void> _confirmCancel() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showArenaConfirm(
      context,
      title: l10n.registrationCancelTitle,
      message: l10n.registrationCancelMessage,
      confirmLabel: l10n.registrationCancel,
      icon: Icons.cancel_outlined,
      tone: ArenaAlertTone.danger,
    );
    if (confirmed) await _cubit.cancel();
  }

  Future<void> _confirmClosed(bool close) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showArenaConfirm(
      context,
      title: close ? l10n.registrationCloseTitle : l10n.registrationReopenTitle,
      message: close ? l10n.registrationCloseMessage : l10n.registrationReopenMessage,
      confirmLabel: close ? l10n.registrationCloseNow : l10n.registrationReopen,
      icon: close ? Icons.lock_clock_rounded : Icons.lock_open_rounded,
      tone: close ? ArenaAlertTone.danger : ArenaAlertTone.primary,
    );
    if (confirmed) await _cubit.setClosed(close);
  }

  void _onNotice(BuildContext context, RegistrationState state) {
    final l10n = AppLocalizations.of(context);
    switch (state.notice) {
      case RegistrationNotice.cancelled:
        showSnackBar(context: context, message: l10n.registrationCancelled);
      case RegistrationNotice.closed:
        showSnackBar(context: context, message: l10n.registrationClosedNotice);
      case RegistrationNotice.reopened:
        showSnackBar(context: context, message: l10n.registrationReopenedNotice);
      case RegistrationNotice.error:
        showSnackBar(context: context, message: state.errorMessage, isSuccess: false);
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = context.watch<SessionCubit>().state;
    final user = session.user;
    final isAdmin = session.isAdmin;

    return BlocConsumer<RegistrationCubit, RegistrationState>(
      listenWhen: (previous, current) => previous.noticeSeq != current.noticeSeq,
      listener: _onNotice,
      builder: (context, state) {
        final news = state.news;
        final event = state.event;
        final now = _cubit.now();
        final open = event.isOpenAt(now);
        final progress = RegistrationProgress.of(
          event.requirements,
          videosDone: state.videosDone,
          profileComplete: user != null &&
              registrationProfileComplete(
                teamId: user.favoriteTeamId,
                teamName: user.favoriteTeam,
                photoUrl: user.photoUrl,
              ),
        );
        final canFill = news != null && open && user != null && state.entryLoaded && !state.registered;
        if (canFill) _requestTour();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.primaryDark,
            foregroundColor: AppColors.white,
            surfaceTintColor: AppColors.transparent,
            titleSpacing: 0,
            title: Text(
              l10n.registrationTitle,
              style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s20),
            ),
            actions: [
              if (news != null)
                IconButton(
                  key: const ValueKey('registration-share'),
                  tooltip: l10n.registrationShare,
                  icon: const Icon(Icons.share_rounded),
                  onPressed: () => shareRegistration(context, news),
                ),
              if (isAdmin && news != null) ...[
                IconButton(
                  key: const ValueKey('registration-admin'),
                  tooltip: l10n.registrationAdminTitle,
                  icon: const Icon(Icons.groups_rounded),
                  onPressed: () => _openAdmin(news),
                ),
                PopupMenuButton<int>(
                  key: const ValueKey('registration-admin-menu'),
                  onSelected: (value) {
                    switch (value) {
                      case 0:
                        Navigator.pushNamed(context, AppRoutes.registrationEditorPage, arguments: {'news': news});
                      case 1:
                        openQrPoster(context, QrTarget.event(news));
                      case 2:
                        _confirmClosed(open);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 0, child: Text(l10n.registrationEditorTitleEdit)),
                    PopupMenuItem(value: 1, child: Text(l10n.qrMenu)),
                    PopupMenuItem(
                      value: 2,
                      child: Text(open ? l10n.registrationCloseNow : l10n.registrationReopen),
                    ),
                  ],
                ),
              ],
            ],
          ),
          bottomNavigationBar: canFill && progress.allMet
              ? ArenaSubmitBar(
                  title: l10n.registrationFill,
                  loading: false,
                  onPressed: () => _openForm(state),
                )
              : null,
          body: news == null
              ? (state.notFound
                  ? ArenaEmptyState(message: l10n.registrationNotFound, icon: Icons.how_to_reg_outlined)
                  : const Center(child: CircularProgressIndicator(color: AppColors.primary)))
              : ListView(
                  padding: EdgeInsets.only(bottom: canFill && progress.allMet ? AppSizes.s24 : safeBottom(context, AppSizes.s32)),
                  children: [
                    KeyedSubtree(
                      key: _tourHeader,
                      child: _Header(news: news, event: event, tally: state.tally, now: now),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (state.entry != null)
                            _MyEntryCard(
                              entry: state.entry!,
                              open: open,
                              busy: state.busy,
                              onEdit: () => _openForm(state),
                              onCancel: _confirmCancel,
                            )
                          else if (!open)
                            _Notice(icon: Icons.lock_rounded, text: l10n.registrationClosedHint)
                          else if (user == null)
                            _GuestCard(
                              onSignIn: () =>
                                  Navigator.pushNamedAndRemoveUntil(context, AppRoutes.loginPage, (_) => false),
                            )
                          else ...[
                            if (event.hasSlotLimit && state.tally.isFull(event.slots)) ...[
                              _Notice(icon: Icons.format_list_numbered_rounded, text: l10n.registrationFullHint),
                              const SizedBox(height: AppSizes.s12),
                            ],
                            KeyedSubtree(
                              key: _tourChecklist,
                              child: RegistrationChecklist(
                                progress: progress,
                                videoStatus: state.videoStatus,
                                videosAvailable: _videosAvailable(context),
                                onWatchVideo: _cubit.watchVideo,
                                onCompleteProfile: () => Navigator.pushNamed(context, AppRoutes.profilePage),
                              ),
                            ),
                          ],
                          if (event.rules.isNotEmpty) ...[
                            const SizedBox(height: AppSizes.s16),
                            _Section(
                              title: l10n.registrationRulesTitle,
                              child: Text(event.rules, style: AppTypography.body().copyWith(height: 1.4)),
                            ),
                          ],
                          if (isAdmin) ...[
                            const SizedBox(height: AppSizes.s16),
                            ArenaButton.outlined(
                              key: const ValueKey('registration-admin-button'),
                              title: l10n.registrationAdminOpen,
                              function: () => _openAdmin(news),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

/// Cabeçalho: capa (ou o fundo da marca), selo, faixa, prazo, título,
/// descrição e as vagas.
class _Header extends StatelessWidget {
  final NewsDTO news;
  final RegistrationEvent event;
  final RegistrationTally tally;
  final DateTime now;

  const _Header({required this.news, required this.event, required this.tally, required this.now});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final open = event.isOpenAt(now);
    final deadline = registrationDeadlineLabel(l10n, event, now);
    final content = Padding(
      padding: const EdgeInsets.all(AppSizes.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const RegistrationBadge(),
          const SizedBox(height: AppSizes.s12),
          Text(
            news.title.toUpperCase(),
            style: TextStyle(
              fontFamily: eventDisplayFont,
              fontSize: AppSizes.s28,
              height: 1.1,
              letterSpacing: 0.4,
              color: AppColors.white,
              shadows: [Shadow(color: AppColors.black.withValues(alpha: 0.4), offset: const Offset(0, 2))],
            ),
          ),
          if (news.description.isNotEmpty) ...[
            const SizedBox(height: AppSizes.s8),
            Text(news.description, style: AppTypography.subtitle(color: AppColors.whiteSoft)),
          ],
          const SizedBox(height: AppSizes.s12),
          Wrap(
            spacing: AppSizes.s6,
            runSpacing: AppSizes.s6,
            children: [
              if (event.ageGroup.isNotEmpty) RegistrationPill(icon: Icons.groups_rounded, label: event.ageGroup),
              if (deadline.isNotEmpty)
                RegistrationPill(
                  icon: open ? Icons.schedule_rounded : Icons.lock_rounded,
                  label: deadline,
                  alert: !open,
                ),
              RegistrationPill(icon: Icons.event_seat_rounded, label: registrationSlotsLabel(l10n, event, tally)),
            ],
          ),
          if (event.ageGroup.isNotEmpty) ...[
            const SizedBox(height: AppSizes.s8),
            Text(
              l10n.registrationAgeGroupHint,
              style: AppTypography.subtitle(color: AppColors.whiteSoft).copyWith(fontSize: AppSizes.s12),
            ),
          ],
        ],
      ),
    );

    if (news.imageUrl.isEmpty) return ArenaHeroBackground(watermarkFactor: 0.8, child: content);
    return Stack(
      children: [
        Positioned.fill(child: CachedNetworkImage(imageUrl: news.imageUrl, fit: BoxFit.cover)),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.black.withValues(alpha: 0.2), AppColors.primaryDark],
              ),
            ),
          ),
        ),
        Padding(padding: const EdgeInsets.only(top: AppSizes.s80), child: content),
      ],
    );
  }
}

/// Checklist dos requisitos: vídeos (com o botão do vídeo premiado) e perfil.
/// Pública para os testes de widget.
class RegistrationChecklist extends StatelessWidget {
  final RegistrationProgress progress;
  final RegistrationVideoStatus videoStatus;
  final bool videosAvailable;
  final VoidCallback onWatchVideo;
  final VoidCallback onCompleteProfile;

  const RegistrationChecklist({
    super.key,
    required this.progress,
    required this.videoStatus,
    required this.videosAvailable,
    required this.onWatchVideo,
    required this.onCompleteProfile,
  });

  String? _videoStatusText(AppLocalizations l10n) => switch (videoStatus) {
        RegistrationVideoStatus.waiting => l10n.registrationVideoWaiting,
        RegistrationVideoStatus.slow => l10n.registrationVideoSlow,
        RegistrationVideoStatus.granted => l10n.registrationVideoGranted,
        RegistrationVideoStatus.incomplete => l10n.registrationVideoIncomplete,
        RegistrationVideoStatus.failed => l10n.registrationVideoFailed,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final videoText = _videoStatusText(l10n);
    return _Section(
      title: l10n.registrationRequirementsTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (progress.videosRequired == 0 && !progress.profileRequired)
            _RequirementRow(done: true, title: l10n.registrationNoRequirements),
          if (progress.videosRequired > 0) ...[
            _RequirementRow(
              key: const ValueKey('registration-req-videos'),
              done: progress.videosMet,
              title: l10n.registrationReqVideos(progress.videosRequired),
              trailing: Text(
                '${progress.videosDone}/${progress.videosRequired}',
                style: AppTypography.label(color: AppColors.textPrimary),
              ),
            ),
            if (!progress.videosMet) ...[
              const SizedBox(height: AppSizes.s8),
              if (videosAvailable)
                RewardedAdButtonRow(
                  button: ArenaButton.outlined(
                    key: const ValueKey('registration-watch-video'),
                    title: l10n.registrationWatchVideo(progress.videosLeft),
                    isLoading: videoStatus.busy,
                    function: onWatchVideo,
                  ),
                )
              else
                Text(l10n.registrationVideoUnavailable, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
            ],
            if (videoText != null) ...[
              const SizedBox(height: AppSizes.s6),
              Text(
                videoText,
                key: const ValueKey('registration-video-status'),
                style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
              ),
            ],
          ],
          if (progress.profileRequired) ...[
            const SizedBox(height: AppSizes.s12),
            _RequirementRow(
              key: const ValueKey('registration-req-profile'),
              done: progress.profileComplete,
              title: l10n.registrationReqProfile,
              subtitle: l10n.registrationReqProfileHint,
            ),
            if (!progress.profileComplete) ...[
              const SizedBox(height: AppSizes.s8),
              ArenaButton.outlined(title: l10n.registrationCompleteProfile, function: onCompleteProfile),
            ],
          ],
          const SizedBox(height: AppSizes.s12),
          Text(
            progress.allMet ? l10n.registrationAllMet : l10n.registrationMissingRequirements,
            key: const ValueKey('registration-req-summary'),
            style: AppTypography.label(color: progress.allMet ? AppColors.primary : AppColors.textSecondary)
                .copyWith(fontSize: AppSizes.s12),
          ),
        ],
      ),
    );
  }
}

class _RequirementRow extends StatelessWidget {
  final bool done;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const _RequirementRow({super.key, required this.done, required this.title, this.subtitle, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          color: done ? AppColors.primary : AppColors.textSecondary,
          size: AppSizes.s24,
        ),
        const SizedBox(width: AppSizes.s10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.label(color: AppColors.textPrimary)),
              if (subtitle != null)
                Text(subtitle!, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// A inscrição enviada: situação, motivo, editar/cancelar.
class _MyEntryCard extends StatelessWidget {
  final RegistrationEntry entry;
  final bool open;
  final bool busy;
  final VoidCallback onEdit;
  final VoidCallback onCancel;

  const _MyEntryCard({
    required this.entry,
    required this.open,
    required this.busy,
    required this.onEdit,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = entry.status;
    final message = switch (status) {
      null || RegistrationStatus.pending => l10n.registrationMinePending,
      RegistrationStatus.waiting => l10n.registrationMineWaiting,
      RegistrationStatus.approved => l10n.registrationMineApproved,
      RegistrationStatus.rejected => l10n.registrationMineRejected,
    };
    return _Section(
      title: l10n.registrationSeeMine,
      child: Column(
        key: const ValueKey('registration-mine'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              RegistrationStatusChip(status: status),
              const Spacer(),
              Flexible(
                child: Text(
                  entry.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label(color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.s10),
          Text(message, style: AppTypography.body()),
          if (status == RegistrationStatus.rejected && entry.reason.isNotEmpty) ...[
            const SizedBox(height: AppSizes.s6),
            Text(
              l10n.registrationReason(entry.reason),
              style: AppTypography.body(color: AppColors.danger).copyWith(fontSize: AppSizes.s14),
            ),
          ],
          if (entry.editable) ...[
            const SizedBox(height: AppSizes.s14),
            Row(
              children: [
                if (open)
                  Expanded(
                    child: ArenaButton.outlined(
                      key: const ValueKey('registration-edit'),
                      title: l10n.registrationEdit,
                      function: onEdit,
                    ),
                  ),
                if (open) const SizedBox(width: AppSizes.s10),
                Expanded(
                  child: TextButton(
                    key: const ValueKey('registration-cancel'),
                    onPressed: busy ? null : onCancel,
                    style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                    child: Text(l10n.registrationCancel),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _GuestCard extends StatelessWidget {
  final VoidCallback onSignIn;

  const _GuestCard({required this.onSignIn});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Section(
      title: l10n.registrationRequirementsTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.registrationSignInHint, style: AppTypography.body()),
          const SizedBox(height: AppSizes.s12),
          ArenaButton.primary(title: l10n.registrationSignIn, function: onSignIn),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.s16),
        border: Border.all(color: AppColors.greyLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title.toUpperCase(),
            style: AppTypography.label(color: AppColors.textSecondary)
                .copyWith(fontSize: AppSizes.s12, letterSpacing: 1.1),
          ),
          const SizedBox(height: AppSizes.s12),
          child,
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Notice({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s12, vertical: AppSizes.s10),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSizes.s12),
      ),
      child: Row(
        children: [
          Icon(icon, size: AppSizes.s18, color: AppColors.primary),
          const SizedBox(width: AppSizes.s8),
          Expanded(child: Text(text, style: AppTypography.body().copyWith(fontSize: AppSizes.s14))),
        ],
      ),
    );
  }
}
