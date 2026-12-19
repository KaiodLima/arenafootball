import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/core/utils/whatsapp.dart';
import 'package:arena_soccer/features/event_polls/presentation/widgets/event_poll_parts.dart';
import 'package:arena_soccer/features/news/data/dtos/news_dto.dart';
import 'package:arena_soccer/features/registrations/domain/registration_entry.dart';
import 'package:arena_soccer/features/registrations/domain/registration_event.dart';
import 'package:arena_soccer/features/registrations/domain/registration_export.dart';
import 'package:arena_soccer/features/registrations/presentation/bloc/registration_admin_cubit.dart';
import 'package:arena_soccer/features/registrations/presentation/export/registration_export.dart';
import 'package:arena_soccer/features/registrations/presentation/widgets/registration_parts.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_alert_sheet.dart';
import 'package:arena_soccer/utils/components/arena_dialog_text_field.dart';
import 'package:arena_soccer/utils/components/arena_empty_state.dart';
import 'package:arena_soccer/utils/components/safe_bottom.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Ordem das abas do painel.
const _tabs = [
  RegistrationStatus.pending,
  RegistrationStatus.approved,
  RegistrationStatus.waiting,
  RegistrationStatus.rejected,
];

/// Painel dos inscritos (admin): abas Pendentes · Aprovadas · Espera ·
/// Rejeitadas, aprovar/rejeitar/voltar/apagar, encerrar/reabrir e exportar
/// a lista em PDF ou CSV.
class RegistrationAdminPage extends StatefulWidget {
  final NewsDTO news;

  const RegistrationAdminPage({super.key, required this.news});

  @override
  State<RegistrationAdminPage> createState() => _RegistrationAdminPageState();
}

class _RegistrationAdminPageState extends State<RegistrationAdminPage> {
  late final RegistrationAdminCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = BlocProvider.of<RegistrationAdminCubit>(context);
    _cubit.start(id: widget.news.id, initial: widget.news);
  }

  String _tabLabel(AppLocalizations l10n, RegistrationStatus status) => switch (status) {
        RegistrationStatus.pending => l10n.registrationTabPending,
        RegistrationStatus.approved => l10n.registrationTabApproved,
        RegistrationStatus.waiting => l10n.registrationTabWaiting,
        RegistrationStatus.rejected => l10n.registrationTabRejected,
      };

  String _noticeText(AppLocalizations l10n, RegistrationAdminState state) => switch (state.notice) {
        RegistrationAdminNotice.approved => l10n.registrationNoticeApproved,
        RegistrationAdminNotice.rejected => l10n.registrationNoticeRejected,
        RegistrationAdminNotice.movedToPending => l10n.registrationNoticePending,
        RegistrationAdminNotice.deleted => l10n.registrationNoticeDeleted,
        RegistrationAdminNotice.slotsFull => l10n.registrationNoticeSlotsFull,
        RegistrationAdminNotice.closed => l10n.registrationClosedNotice,
        RegistrationAdminNotice.reopened => l10n.registrationReopenedNotice,
        RegistrationAdminNotice.error => state.errorMessage,
        null => '',
      };

  Future<void> _approve(RegistrationEntry entry) async {
    final l10n = AppLocalizations.of(context);
    if (!_cubit.canApprove(entry)) {
      showSnackBar(context: context, message: l10n.registrationNoticeSlotsFull, isSuccess: false);
      return;
    }
    final confirmed = await showArenaConfirm(
      context,
      title: l10n.registrationApproveTitle,
      message: l10n.registrationApproveMessage(entry.name),
      confirmLabel: l10n.registrationApprove,
      icon: Icons.check_circle_outline_rounded,
    );
    if (confirmed) await _cubit.approve(entry);
  }

  Future<void> _reject(RegistrationEntry entry) async {
    final l10n = AppLocalizations.of(context);
    var reason = '';
    final confirmed = await showArenaConfirm(
      context,
      title: l10n.registrationRejectTitle,
      message: l10n.registrationRejectMessage(entry.name),
      content: ArenaDialogTextField(
        labelText: l10n.registrationRejectReason,
        onChanged: (value) => reason = value,
      ),
      confirmLabel: l10n.registrationReject,
      icon: Icons.block_rounded,
      tone: ArenaAlertTone.danger,
    );
    final clean = reason.trim();
    if (confirmed) await _cubit.reject(entry, clean.length > 300 ? clean.substring(0, 300) : clean);
  }

  Future<void> _delete(RegistrationEntry entry) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showArenaConfirm(
      context,
      title: l10n.registrationDeleteTitle,
      message: l10n.registrationDeleteMessage(entry.name),
      confirmLabel: l10n.registrationDelete,
      icon: Icons.delete_outline_rounded,
      tone: ArenaAlertTone.danger,
    );
    if (confirmed) await _cubit.delete(entry);
  }

  Future<void> _toggleClosed(RegistrationEvent event) async {
    final l10n = AppLocalizations.of(context);
    final closing = !event.closed;
    final confirmed = await showArenaConfirm(
      context,
      title: closing ? l10n.registrationCloseTitle : l10n.registrationReopenTitle,
      message: closing ? l10n.registrationCloseMessage : l10n.registrationReopenMessage,
      confirmLabel: closing ? l10n.registrationCloseNow : l10n.registrationReopen,
      icon: closing ? Icons.lock_rounded : Icons.lock_open_rounded,
      tone: closing ? ArenaAlertTone.warning : ArenaAlertTone.primary,
    );
    if (confirmed) await _cubit.setClosed(closing);
  }

  Future<void> _openWhatsapp(String phone) async {
    if (phone.isEmpty) return;
    final opened = await EventLinkOpener.open(Uri.parse(whatsappLink(phone)));
    if (!opened && mounted) {
      showSnackBar(context: context, message: AppLocalizations.of(context).registrationWhatsappError, isSuccess: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<RegistrationAdminCubit, RegistrationAdminState>(
      listenWhen: (previous, current) => previous.noticeSeq != current.noticeSeq && current.notice != null,
      listener: (context, state) {
        final failed = state.notice == RegistrationAdminNotice.error || state.notice == RegistrationAdminNotice.slotsFull;
        showSnackBar(context: context, message: _noticeText(l10n, state), isSuccess: !failed);
      },
      builder: (context, state) {
        final news = state.news ?? widget.news;
        final event = state.event;

        return DefaultTabController(
          length: _tabs.length,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.white,
              surfaceTintColor: AppColors.transparent,
              titleSpacing: 0,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.registrationAdminTitle,
                      style: AppTypography.title(color: AppColors.white).copyWith(fontSize: AppSizes.s18)),
                  Text(
                    news.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.subtitle(color: AppColors.whiteSoft).copyWith(fontSize: AppSizes.s12),
                  ),
                ],
              ),
              actions: [
                PopupMenuButton<String>(
                  key: const ValueKey('registration-admin-menu'),
                  icon: const Icon(Icons.more_vert_rounded),
                  onSelected: (value) {
                    switch (value) {
                      case 'pdf':
                        exportRegistrationsPdf(context, news: news, entries: state.entries);
                      case 'csv':
                        exportRegistrationsCsv(context, news: news, entries: state.entries);
                      case 'close':
                        _toggleClosed(event);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'pdf',
                      enabled: state.entries.isNotEmpty,
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.picture_as_pdf_outlined),
                        title: Text(l10n.registrationExportPdf),
                      ),
                    ),
                    PopupMenuItem(
                      value: 'csv',
                      enabled: state.entries.isNotEmpty,
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.table_chart_outlined),
                        title: Text(l10n.registrationExportCsv),
                      ),
                    ),
                    PopupMenuItem(
                      value: 'close',
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(event.closed ? Icons.lock_open_rounded : Icons.lock_rounded),
                        title: Text(event.closed ? l10n.registrationReopen : l10n.registrationCloseNow),
                      ),
                    ),
                  ],
                ),
              ],
              bottom: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicatorColor: AppColors.gold,
                labelColor: AppColors.white,
                unselectedLabelColor: AppColors.whiteSoft,
                tabs: [
                  for (final status in _tabs)
                    Tab(
                      key: ValueKey('registration-tab-${status.key}'),
                      text: '${_tabLabel(l10n, status)} (${state.countOf(status)})',
                    ),
                ],
              ),
            ),
            body: state.loading
                ? const Center(child: CircularProgressIndicator())
                : state.notFound
                    ? ArenaEmptyState(icon: Icons.search_off_rounded, message: l10n.registrationNotFound)
                    : Column(
                        children: [
                          _SummaryBar(state: state),
                          Expanded(
                            child: TabBarView(
                              children: [
                                for (final status in _tabs)
                                  _EntryList(
                                    entries: state.of(status),
                                    busy: state.busy,
                                    event: event,
                                    onApprove: _approve,
                                    onReject: _reject,
                                    onPending: _cubit.moveToPending,
                                    onDelete: _delete,
                                    onWhatsapp: _openWhatsapp,
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
          ),
        );
      },
    );
  }
}

/// Faixa com vagas, situação e o prazo.
class _SummaryBar extends StatelessWidget {
  final RegistrationAdminState state;

  const _SummaryBar({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final event = state.event;
    final approved = state.countOf(RegistrationStatus.approved);
    final open = event.isOpenAt(DateTime.now());
    final slots = event.slots > 0
        ? l10n.registrationAdminApprovedOf(approved, event.slots)
        : l10n.registrationAdminApproved(approved);

    return Container(
      key: const ValueKey('registration-admin-summary'),
      width: double.infinity,
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16, vertical: AppSizes.s10),
      child: Wrap(
        spacing: AppSizes.s8,
        runSpacing: AppSizes.s6,
        children: [
          _Chip(icon: Icons.event_seat_rounded, label: slots, color: AppColors.primary),
          _Chip(
            icon: open ? Icons.lock_open_rounded : Icons.lock_rounded,
            label: open ? l10n.registrationOpenLabel : l10n.registrationClosedLabel,
            color: open ? AppColors.success : AppColors.danger,
          ),
          if (event.ageGroup.isNotEmpty) _Chip(icon: Icons.cake_outlined, label: event.ageGroup, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _Chip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s10, vertical: AppSizes.s4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSizes.s20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSizes.s14, color: color),
          const SizedBox(width: AppSizes.s4),
          Text(label, style: AppTypography.label(color: color).copyWith(fontSize: AppSizes.s12)),
        ],
      ),
    );
  }
}

class _EntryList extends StatelessWidget {
  final List<RegistrationEntry> entries;
  final Set<String> busy;
  final RegistrationEvent event;
  final ValueChanged<RegistrationEntry> onApprove;
  final ValueChanged<RegistrationEntry> onReject;
  final ValueChanged<RegistrationEntry> onPending;
  final ValueChanged<RegistrationEntry> onDelete;
  final ValueChanged<String> onWhatsapp;

  const _EntryList({
    required this.entries,
    required this.busy,
    required this.event,
    required this.onApprove,
    required this.onReject,
    required this.onPending,
    required this.onDelete,
    required this.onWhatsapp,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (entries.isEmpty) {
      return ArenaEmptyState(icon: Icons.inbox_outlined, message: l10n.registrationAdminEmpty);
    }
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(AppSizes.s16, AppSizes.s12, AppSizes.s16, safeBottom(context, AppSizes.s24)),
      itemCount: entries.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSizes.s10),
      itemBuilder: (context, index) => _EntryCard(
        key: ValueKey('registration-entry-${entries[index].uid}'),
        entry: entries[index],
        event: event,
        busy: busy.contains(entries[index].uid),
        onApprove: () => onApprove(entries[index]),
        onReject: () => onReject(entries[index]),
        onPending: () => onPending(entries[index]),
        onDelete: () => onDelete(entries[index]),
        onWhatsapp: onWhatsapp,
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  final RegistrationEntry entry;
  final RegistrationEvent event;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onPending;
  final VoidCallback onDelete;
  final ValueChanged<String> onWhatsapp;

  const _EntryCard({
    super.key,
    required this.entry,
    required this.event,
    required this.busy,
    required this.onApprove,
    required this.onReject,
    required this.onPending,
    required this.onDelete,
    required this.onWhatsapp,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = entry.status ?? RegistrationStatus.pending;
    final age = entry.ageAt(DateTime.now());
    final subtitle = [
      if (age != null) l10n.registrationAge(age),
      displayBirthDate(entry.birthDate),
      if (entry.position.isNotEmpty) registrationPositionLabel(l10n, entry.position),
      if (entry.currentTeam.isNotEmpty) entry.currentTeam,
    ].where((part) => part.isNotEmpty).join(' · ');

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.s16),
        border: Border.all(color: AppColors.greyLight),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: AppColors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.fromLTRB(AppSizes.s12, AppSizes.s4, AppSizes.s8, AppSizes.s4),
          childrenPadding: const EdgeInsets.fromLTRB(AppSizes.s12, 0, AppSizes.s12, AppSizes.s12),
          leading: CircleAvatar(
            radius: AppSizes.s24,
            backgroundColor: AppColors.greyLight,
            backgroundImage: entry.imageUrl.isEmpty ? null : CachedNetworkImageProvider(entry.imageUrl),
            child: entry.imageUrl.isEmpty ? const Icon(Icons.person_rounded, color: AppColors.textSecondary) : null,
          ),
          title: Text(entry.name, style: AppTypography.label(color: AppColors.textPrimary)),
          subtitle: Text(subtitle, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
          trailing: busy
              ? const SizedBox(
                  width: AppSizes.s20, height: AppSizes.s20, child: CircularProgressIndicator(strokeWidth: 2))
              : RegistrationStatusChip(status: status),
          children: [
            _ContactRow(
              icon: Icons.phone_outlined,
              label: l10n.registrationFieldWhatsapp,
              value: entry.whatsapp,
              onTap: () => onWhatsapp(entry.whatsapp),
            ),
            _ContactRow(
              icon: Icons.family_restroom_rounded,
              label: l10n.registrationFieldGuardianName,
              value: '${entry.guardianName} · ${entry.guardianWhatsapp}',
              onTap: () => onWhatsapp(entry.guardianWhatsapp),
            ),
            for (final question in event.questions)
              if ((entry.answers[question.id] ?? '').isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AppSizes.s8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(question.title, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                      Text(entry.answers[question.id]!, style: AppTypography.body().copyWith(fontSize: AppSizes.s14)),
                    ],
                  ),
                ),
            if (entry.reason.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSizes.s8),
                child: Text(l10n.registrationReason(entry.reason),
                    style: AppTypography.body(color: AppColors.danger).copyWith(fontSize: AppSizes.s12)),
              ),
            const SizedBox(height: AppSizes.s10),
            Wrap(
              spacing: AppSizes.s8,
              runSpacing: AppSizes.s8,
              children: [
                if (status != RegistrationStatus.approved)
                  FilledButton.icon(
                    key: ValueKey('registration-approve-${entry.uid}'),
                    onPressed: busy ? null : onApprove,
                    style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                    icon: const Icon(Icons.check_rounded, size: AppSizes.s18),
                    label: Text(l10n.registrationApprove),
                  ),
                if (status != RegistrationStatus.rejected)
                  OutlinedButton.icon(
                    key: ValueKey('registration-reject-${entry.uid}'),
                    onPressed: busy ? null : onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: const BorderSide(color: AppColors.danger),
                    ),
                    icon: const Icon(Icons.close_rounded, size: AppSizes.s18),
                    label: Text(l10n.registrationReject),
                  ),
                if (status != RegistrationStatus.pending)
                  TextButton.icon(
                    onPressed: busy ? null : onPending,
                    icon: const Icon(Icons.undo_rounded, size: AppSizes.s18),
                    label: Text(l10n.registrationMoveToPending),
                  ),
                TextButton.icon(
                  onPressed: busy ? null : onDelete,
                  style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                  icon: const Icon(Icons.delete_outline_rounded, size: AppSizes.s18),
                  label: Text(l10n.registrationDelete),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _ContactRow({required this.icon, required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.s8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.s6),
        child: Row(
          children: [
            Icon(icon, size: AppSizes.s18, color: AppColors.textSecondary),
            const SizedBox(width: AppSizes.s8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
                  Text(value, style: AppTypography.body().copyWith(fontSize: AppSizes.s14)),
                ],
              ),
            ),
            const Icon(Icons.chat_outlined, size: AppSizes.s18, color: AppColors.success),
          ],
        ),
      ),
    );
  }
}
