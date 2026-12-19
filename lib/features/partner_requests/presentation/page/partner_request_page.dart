import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/features/auth/presentation/bloc/session_cubit.dart';
import 'package:arena_soccer/features/highlights/data/dtos/highlight_dto.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/partner_requests/data/dtos/partner_request_dto.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_cubit.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_request_cubit.dart';
import 'package:arena_soccer/features/partner_requests/presentation/bloc/partner_request_state.dart';
import 'package:arena_soccer/features/partner_requests/presentation/widgets/partner_dashboard/partner_dashboard_view.dart';
import 'package:arena_soccer/features/partner_requests/presentation/widgets/partner_dashboard/partner_post_tiles.dart';
import 'package:arena_soccer/features/player_requests/data/dtos/player_request_dto.dart';
import 'package:arena_soccer/features/player_requests/presentation/widgets/player_request_labels.dart';
import 'package:arena_soccer/features/regions/presentation/bloc/region_cubit.dart';
import 'package:arena_soccer/features/regions/presentation/widgets/region_select_tile.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/utils/components/arena_button.dart';
import 'package:arena_soccer/utils/components/arena_empty_state.dart';
import 'package:arena_soccer/utils/components/arena_input_decoration.dart';
import 'package:arena_soccer/utils/components/arena_submit_bar.dart';
import 'package:arena_soccer/utils/components/form_section.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// "Sou parceiro": sem pedido (ou editando), o formulário; pendente,
/// rejeitado ou removido, a situação; aprovado, a área do parceiro (painel com
/// as vagas de hoje, atalhos, atenção e desempenho + abas, `PartnerDashboardView`).
class PartnerRequestPage extends StatefulWidget {
  const PartnerRequestPage({super.key});

  @override
  State<PartnerRequestPage> createState() => _PartnerRequestPageState();
}

class _PartnerRequestPageState extends State<PartnerRequestPage> {
  late final PartnerRequestCubit _cubit;
  final _name = TextEditingController();
  final _contact = TextEditingController();
  final _message = TextEditingController();
  bool _showErrors = false;

  @override
  void initState() {
    super.initState();
    _cubit = BlocProvider.of<PartnerRequestCubit>(context);
    // Modo parceiro do admin: a área do parceiro simulado, só visualização.
    final partner = BlocProvider.of<PartnerCubit>(context).state;
    if (partner.preview && partner.partner != null) {
      _cubit.startPreview(partner.partner!);
      return;
    }
    final user = BlocProvider.of<SessionCubit>(context).state.user!;
    _cubit.start(
      userId: user.id,
      userName: user.name,
      email: user.email,
      initialRegion: BlocProvider.of<RegionCubit>(context).state.selectedRegion,
    );
  }

  @override
  void dispose() {
    for (final c in [_name, _contact, _message]) {
      c.dispose();
    }
    super.dispose();
  }

  void _syncControllers(PartnerRequestForm form) {
    if (_name.text != form.name) _name.text = form.name;
    if (_contact.text != form.contact) _contact.text = form.contact;
    if (_message.text != form.message) _message.text = form.message;
  }

  void _submit(PartnerRequestForm form) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (form.error != null) {
      setState(() => _showErrors = true);
      return;
    }
    _cubit.submit();
  }

  void _edit() {
    if (_blockedByPreview()) return;
    _cubit.startEditing();
    setState(() => _showErrors = false);
  }

  Future<void> _confirmCancel(PartnerRequestDTO request, AppLocalizations l10n) async {
    if (_blockedByPreview()) return;
    final confirmed = await showArenaConfirm(
      context,
      title: l10n.partnerCancelTitle,
      message: l10n.partnerCancelMessage(request.name),
      confirmLabel: l10n.partnerCancel,
      cancelLabel: l10n.playerRequestKeep,
      icon: Icons.cancel_outlined,
      tone: ArenaAlertTone.danger,
    );
    if (confirmed) await _cubit.cancelRequest();
  }

  /// Modo parceiro do admin: o que grava só avisa.
  bool _blockedByPreview() {
    if (!_cubit.preview) return false;
    showSnackBar(context: context, message: AppLocalizations.of(context).partnerPreviewReadOnly, isSuccess: false);
    return true;
  }

  /// Abre a tela de publicar e, na volta, recarrega as vagas.
  Future<void> _publish(String route, {Object? arguments}) async {
    await Navigator.pushNamed(context, route, arguments: arguments);
    if (mounted) await _cubit.refreshSlots();
  }

  Future<void> _confirmDeleteHighlight(HighlightDTO highlight, AppLocalizations l10n) async {
    if (_blockedByPreview()) return;
    final confirmed = await showArenaConfirm(
      context,
      title: l10n.partnerHighlightDeleteTitle(highlight.title),
      confirmLabel: l10n.commonDelete,
      icon: Icons.delete_outline_rounded,
      tone: ArenaAlertTone.danger,
    );
    if (confirmed) await _cubit.deleteHighlight(highlight);
  }

  /// Editar uma publicação: o mesmo formulário do menu do card do feed.
  void _editNews(NewsDTO news) {
    if (_blockedByPreview()) return;
    _publish(news.isAd ? AppRoutes.publishAdPage : AppRoutes.registerNewsPage, arguments: {'news': news});
  }

  Future<void> _confirmDeleteNews(NewsDTO news, AppLocalizations l10n) async {
    if (_blockedByPreview()) return;
    final confirmed = await showArenaConfirm(
      context,
      title: l10n.partnerNewsDeleteTitle(news.title),
      message: l10n.partnerNewsDeleteMessage,
      confirmLabel: l10n.commonDelete,
      icon: Icons.delete_outline_rounded,
      tone: ArenaAlertTone.danger,
    );
    if (confirmed) await _cubit.deleteNews(news);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<PartnerRequestCubit, PartnerRequestState>(
      listenWhen: (previous, current) =>
          current is NoticePartnerRequestState ||
          current is ErrorPartnerRequestState ||
          previous.editing != current.editing,
      listener: (context, state) {
        if (state is NoticePartnerRequestState) {
          if (state.notice == PartnerRequestNotice.submitted) setState(() => _showErrors = false);
          showSnackBar(
            context: context,
            message: switch (state.notice) {
              PartnerRequestNotice.submitted => l10n.partnerRequestSent,
              PartnerRequestNotice.cancelled => l10n.partnerRequestCancelled,
              PartnerRequestNotice.highlightDeleted => l10n.partnerHighlightDeleted,
              PartnerRequestNotice.linkRequested => l10n.partnerLinkRequested,
              PartnerRequestNotice.pendingNewsDeleted => l10n.partnerPendingNewsDeleted,
              PartnerRequestNotice.newsDeleted => l10n.partnerNewsDeleted,
            },
          );
        }
        if (state is ErrorPartnerRequestState) {
          showSnackBar(context: context, message: state.errorMessage, isSuccess: false);
        }
        if (state.editing) _syncControllers(state.form);
      },
      builder: (context, state) {
        final request = state.request;
        final submitting = state is SubmittingPartnerRequestState;
        final ready = state is! LoadingPartnerRequestState && state is! LoadErrorPartnerRequestState;
        final showForm = state.showForm && ready;
        final approved = request != null && request.isApproved && !state.editing;

        return PopScope(
          canPop: !(state.editing && request != null),
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !submitting) _cubit.stopEditing();
          },
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.white,
              surfaceTintColor: AppColors.transparent,
              titleSpacing: 0,
              title: Text(
                approved ? l10n.partnerMenuApproved : l10n.partnerRequestTitle,
                style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s20),
              ),
            ),
            bottomNavigationBar: showForm
                ? ArenaSubmitBar(
                    title: l10n.partnerRequestSubmit,
                    loading: submitting,
                    onPressed: () => _submit(state.form),
                  )
                : null,
            body: switch (state) {
              LoadingPartnerRequestState() => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
              LoadErrorPartnerRequestState() => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ArenaEmptyState.error(message: l10n.partnerLoadError),
                    TextButton(onPressed: _cubit.retry, child: Text(l10n.commonTryAgain)),
                  ],
                ),
              _ when showForm => _buildForm(state, l10n),
              _ when approved => PartnerDashboardView(
                  state: state,
                  preview: _cubit.preview,
                  onPublish: _publish,
                  onDeleteHighlight: (highlight) => _confirmDeleteHighlight(highlight, l10n),
                  onToggleLink: (id) {
                    if (!_blockedByPreview()) _cubit.toggleLinkRequest(id);
                  },
                  onDeletePending: (pending) {
                    if (!_blockedByPreview()) _cubit.deletePendingNews(pending);
                  },
                  onEditNews: _editNews,
                  onDeleteNews: (news) => _confirmDeleteNews(news, l10n),
                ),
              _ => _StatusView(
                  request: request!,
                  busy: submitting,
                  onEdit: _edit,
                  onCancel: () => _confirmCancel(request, l10n),
                ),
            },
          ),
        );
      },
    );
  }

  Widget _buildForm(PartnerRequestState state, AppLocalizations l10n) {
    final form = state.form;
    final error = _showErrors ? form.error : null;

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, AppSizes.s24),
      children: [
        Text(l10n.partnerRequestIntro, style: AppTypography.subtitle()),
        const SizedBox(height: AppSizes.s16),
        RegionSelectTile(
          label: l10n.registerRegionLabel,
          region: form.selectedRegion ?? '',
          regions: form.regions,
          recent: BlocProvider.of<RegionCubit>(context).state.recentRegions,
          onChanged: _cubit.selectRegion,
        ),
        const SizedBox(height: AppSizes.s20),
        FormSection(
          title: l10n.teamsSectionData,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _name,
                onChanged: _cubit.changeName,
                maxLength: PartnerRequestForm.nameMaxLength,
                textCapitalization: TextCapitalization.words,
                style: AppTypography.body().copyWith(fontWeight: FontWeight.w600),
                decoration: arenaInputDecoration(
                  label: l10n.partnerNameLabel,
                  icon: Icons.storefront_outlined,
                  errorText: error == PartnerRequestFormError.name ? l10n.partnerNameRequired : null,
                ),
              ),
              TextField(
                controller: _contact,
                onChanged: _cubit.changeContact,
                keyboardType: TextInputType.phone,
                decoration: arenaInputDecoration(
                  label: l10n.teamRequestContactLabel,
                  icon: Icons.phone_iphone_rounded,
                  hintText: l10n.teamRequestContactHint,
                  errorText: error == PartnerRequestFormError.contact ? l10n.teamRequestContactRequired : null,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSizes.s12, AppSizes.s6, AppSizes.s12, AppSizes.s16),
                child: Text(
                  l10n.partnerContactInfo,
                  style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12),
                ),
              ),
              TextField(
                controller: _message,
                onChanged: _cubit.changeMessage,
                maxLength: PartnerRequestForm.messageMaxLength,
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: arenaInputDecoration(
                  label: l10n.playerRequestMessageLabel,
                  icon: Icons.chat_bubble_outline_rounded,
                ),
              ),
            ],
          ),
        ),
        if (state.unlinkedHighlights.isNotEmpty) ...[
          const SizedBox(height: AppSizes.s16),
          FormSection(
            title: l10n.partnerClaimTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.partnerClaimHint, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                for (final highlight in state.unlinkedHighlights)
                  PartnerClaimTile(
                    highlight: highlight,
                    claimed: form.claimedHighlightIds.contains(highlight.id),
                    onTap: () => _cubit.toggleClaim(highlight.id),
                  ),
              ],
            ),
          ),
        ],
        if (state.editing && state.request != null)
          Center(
            child: TextButton(
              onPressed: _cubit.stopEditing,
              child: Text(l10n.playerRequestDiscardEdit, style: AppTypography.label(color: AppColors.textSecondary)),
            ),
          ),
      ],
    );
  }
}

/// Pedido pendente, rejeitado ou removido.
class _StatusView extends StatelessWidget {
  final PartnerRequestDTO request;
  final bool busy;
  final VoidCallback onEdit;
  final VoidCallback onCancel;

  const _StatusView({required this.request, required this.busy, required this.onEdit, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rejected = request.status == PlayerRequestStatus.rejected;
    final removed = request.status == PlayerRequestStatus.removed;
    final sentOn = playerRequestDate(context, request.createdAt);

    return ListView(
      padding: EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s16, AppSizes.s16, safeBottom(context, AppSizes.s16)),
      children: [
        _Card(
          child: Column(
            children: [
              PlayerRequestStatusBadge(status: request.status),
              const SizedBox(height: AppSizes.s16),
              const Icon(Icons.handshake_outlined, size: AppSizes.s48, color: AppColors.primaryDark),
              const SizedBox(height: AppSizes.s12),
              Text(request.name, textAlign: TextAlign.center, style: AppTypography.title()),
              const SizedBox(height: AppSizes.s4),
              Text(request.region, style: AppTypography.subtitle()),
              if (sentOn.isNotEmpty)
                Text(l10n.playerRequestSentOn(sentOn),
                    style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
              const SizedBox(height: AppSizes.s16),
              Text(
                removed
                    ? l10n.partnerRemovedInfo
                    : rejected
                        ? l10n.partnerRejectedInfo
                        : l10n.partnerPendingInfo,
                textAlign: TextAlign.center,
                style: AppTypography.body(color: AppColors.textSecondary),
              ),
              if ((rejected || removed) && request.reason.isNotEmpty) ...[
                const SizedBox(height: AppSizes.s12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSizes.s12),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppSizes.s12),
                  ),
                  child: Text(l10n.playerRequestReason(request.reason), style: AppTypography.body()),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSizes.s20),
        if (rejected || removed)
          ArenaButton.primary(title: l10n.partnerResubmit, function: onEdit)
        else ...[
          ArenaButton.outlined(title: l10n.partnerEdit, function: busy ? null : onEdit),
          const SizedBox(height: AppSizes.s8),
          Center(
            child: TextButton(
              onPressed: busy ? null : onCancel,
              child: Text(l10n.partnerCancel, style: AppTypography.label(color: AppColors.danger)),
            ),
          ),
        ],
      ],
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.s20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        border: Border.all(color: AppColors.greyLight),
      ),
      child: child,
    );
  }
}
