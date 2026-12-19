import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arena_soccer/app_routes.dart';
import 'package:arena_soccer/features/album/data/dtos/album_dtos.dart';
import 'package:arena_soccer/features/album/domain/album_pack_id.dart';
import 'package:arena_soccer/features/album/presentation/bloc/album_event_cubit.dart';
import 'package:arena_soccer/features/album/presentation/widgets/album_visuals.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/show_snackbar.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Abre o álbum: [eventId] ativo e visível = direto nele; um só álbum
/// visível = direto; vários = a folha de escolha. Nenhum = aviso de álbum
/// desligado. Devolve se abriu algum.
Future<bool> openAlbum(BuildContext context, {String? eventId}) async {
  AlbumEventCubit cubit;
  try {
    cubit = BlocProvider.of<AlbumEventCubit>(context, listen: false);
  } catch (_) {
    return false;
  }
  // Push que abriu o app a frio: os álbuns ativos ainda não chegaram.
  final state = await cubit.waitLoaded();
  if (!context.mounted) return false;
  final direct = (eventId != null ? state.eventById(eventId) : null) ?? state.single;
  final event = direct ?? (state.visible ? await showAlbumPicker(context) : null);
  if (!context.mounted) return false;
  if (event == null) {
    if (!state.visible) {
      showSnackBar(context: context, message: AppLocalizations.of(context).deepLinkAlbumClosed, isSuccess: false);
    }
    return false;
  }
  await Navigator.pushNamed(context, AppRoutes.albumPage, arguments: event);
  return true;
}

/// Folha com os álbuns ativos que a conta vê (progresso e o pacotinho de
/// cada um); devolve o escolhido.
Future<AlbumEventDTO?> showAlbumPicker(BuildContext context) {
  final cubit = BlocProvider.of<AlbumEventCubit>(context, listen: false);
  return showModalBottomSheet<AlbumEventDTO>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => BlocProvider<AlbumEventCubit>.value(
      value: cubit,
      child: const SafeArea(top: false, child: _AlbumPicker()),
    ),
  );
}

class _AlbumPicker extends StatelessWidget {
  const _AlbumPicker();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<AlbumEventCubit, AlbumEventState>(
      builder: (context, state) {
        final events = state.shown;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSizes.s20, 0, AppSizes.s20, AppSizes.s12),
                child: Text(l10n.albumPickerTitle, style: AppTypography.title(color: AppColors.textPrimary)),
              ),
              Flexible(
                child: ListView.separated(
                  key: const ValueKey('album-picker'),
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(AppSizes.s16, 0, AppSizes.s16, AppSizes.s16),
                  itemCount: events.length,
                  separatorBuilder: (_, __) => const SizedBox(height: AppSizes.s10),
                  itemBuilder: (context, index) => _AlbumTile(
                    event: events[index],
                    slot: state.slotOf(events[index].id),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AlbumTile extends StatelessWidget {
  final AlbumEventDTO event;
  final AlbumPackSlot slot;

  const _AlbumTile({required this.event, required this.slot});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final available = slot.packAvailable;
    final total = event.total;
    final progress = total > 0 ? (slot.collected / total).clamp(0.0, 1.0) : 0.0;
    final status = available
        ? l10n.albumBadgeOpen
        : slot.nextPackAt == null
            ? ''
            : l10n.albumNextPackIn(AlbumPackId.shortLabel(AlbumPackId.leftUntil(slot.nextPackAt, DateTime.now())));

    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(AppSizes.s16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('album-picker-${event.id}'),
        onTap: () => Navigator.pop(context, event),
        child: Container(
          padding: const EdgeInsets.all(AppSizes.s12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSizes.s16),
            border: Border.all(color: available ? AppColors.googleYellow : AppColors.greyLight),
          ),
          child: Row(
            children: [
              Transform.rotate(
                angle: -0.1,
                child: Transform.scale(scale: 0.8, child: AlbumMiniPack(dim: !available)),
              ),
              const SizedBox(width: AppSizes.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            event.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.subtitle(color: AppColors.textPrimary),
                          ),
                        ),
                        if (event.adminOnly) ...[
                          const SizedBox(width: AppSizes.s6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: AppSizes.s6, vertical: AppSizes.s2),
                            decoration: BoxDecoration(
                              color: AppColors.teamOrange,
                              borderRadius: BorderRadius.circular(AppSizes.s6),
                            ),
                            child: Text(
                              l10n.albumAdminTestTag,
                              style: AppTypography.label(color: AppColors.white).copyWith(fontSize: AppSizes.s10),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSizes.s6),
                    if (total > 0) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppSizes.s4),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: AppSizes.s6,
                          backgroundColor: AppColors.greyLight,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: AppSizes.s4),
                      Text(
                        l10n.albumPickerProgress(slot.collected, total),
                        style: AppTypography.label(color: AppColors.textSecondary),
                      ),
                    ],
                    if (status.isNotEmpty) ...[
                      const SizedBox(height: AppSizes.s2),
                      Text(
                        status,
                        style: AppTypography.label(
                          color: available ? AppColors.primaryDark : AppColors.textSecondary,
                        ).copyWith(fontWeight: available ? FontWeight.w900 : FontWeight.w600),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
