import 'package:flutter/material.dart';
import 'package:arena_soccer/core/utils/search_text.dart';
import 'package:arena_soccer/features/global_results/domain/country_names.dart';
import 'package:arena_soccer/features/global_results/domain/results_view.dart';
import 'package:arena_soccer/features/global_results/presentation/widgets/team_initials_badge.dart';
import 'package:arena_soccer/l10n/app_localizations.dart';
import 'package:arena_soccer/utils/components/arena_empty_state.dart';
import 'package:arena_soccer/utils/components/arena_search_field.dart';
import 'package:arena_soccer/utils/constants/app_colors.dart';
import 'package:arena_soccer/utils/constants/app_sizes.dart';
import 'package:arena_soccer/utils/constants/app_typography.dart';

/// Países do dia com bandeira e quantos jogos têm; devolve o país escolhido
/// (como no site), '' para "Todos os países" ou nulo se fechou.
Future<String?> showCountryPickerSheet(
  BuildContext context, {
  required List<CountryCount> countries,
  required String selected,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => SafeArea(top: false, child: _CountryPicker(countries: countries, selected: selected)),
  );
}

class _CountryPicker extends StatefulWidget {
  final List<CountryCount> countries;
  final String selected;

  const _CountryPicker({required this.countries, required this.selected});

  @override
  State<_CountryPicker> createState() => _CountryPickerState();
}

class _CountryPickerState extends State<_CountryPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final portuguese = Localizations.localeOf(context).languageCode == 'pt';
    String label(CountryCount c) => countryLabel(c.country, portuguese: portuguese);
    final term = foldForSearch(_query.trim());
    final countries = widget.countries
        .where((c) => term.isEmpty || foldForSearch(label(c)).contains(term) || foldForSearch(c.country).contains(term))
        .toList()
      ..sort((a, b) => foldForSearch(label(a)).compareTo(foldForSearch(label(b))));
    final total = widget.countries.fold(0, (sum, c) => sum + c.matches);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSizes.s20, 0, AppSizes.s20, AppSizes.s12),
              child:
                  Text(l10n.globalResultsCountryTitle, style: AppTypography.title().copyWith(fontSize: AppSizes.s18)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.s16),
              child: ArenaSearchField(
                hint: l10n.globalResultsCountrySearch,
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            const SizedBox(height: AppSizes.s8),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: AppSizes.s16),
                children: [
                  if (term.isEmpty)
                    _tile(
                      context,
                      leading: const Icon(Icons.public_rounded, color: AppColors.primaryDark),
                      title: l10n.globalResultsAllCountries,
                      count: l10n.globalResultsMatchCount(total),
                      selected: widget.selected.isEmpty,
                      value: '',
                    ),
                  for (final country in countries)
                    _tile(
                      context,
                      leading: LeagueFlag(url: country.flagUrl, width: AppSizes.s28),
                      title: label(country),
                      count: l10n.globalResultsMatchCount(country.matches),
                      selected: widget.selected == country.country,
                      value: country.country,
                    ),
                  if (countries.isEmpty && term.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSizes.s32),
                      child: ArenaEmptyState(message: l10n.globalResultsCountryEmpty, icon: Icons.public_off_rounded),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(
    BuildContext context, {
    required Widget leading,
    required String title,
    required String count,
    required bool selected,
    required String value,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSizes.s20),
      leading: SizedBox(width: AppSizes.s32, child: Center(child: leading)),
      title: Text(
        title,
        style: AppTypography.body().copyWith(fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
      ),
      subtitle: Text(count, style: AppTypography.subtitle().copyWith(fontSize: AppSizes.s12)),
      trailing: selected ? const Icon(Icons.check_circle_rounded, color: AppColors.primary) : null,
      onTap: () => Navigator.pop(context, value),
    );
  }
}
