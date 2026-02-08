import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:go_router/go_router.dart";
import "package:intl/intl.dart";
import "../../core/constants/app_constants.dart";
import "../../core/constants/pricing.dart";
import "../../core/localization/app_localizations.dart";
import "../../core/theme/app_theme.dart";
import "../auth/auth_provider.dart";
import "../region/region_provider.dart";
import "../../shared/widgets/section_header.dart";
import "settings_provider.dart";

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider) ?? Localizations.localeOf(context);
    final selectedCountry = ref.watch(selectedCountryProvider);
    final pricing = PricingCatalog.resolve(selectedCountry?.name);
    final isPremium = ref.watch(isPremiumProvider);
    final authState = ref.watch(authControllerProvider);
    final notificationsEnabled = ref.watch(notificationsProvider);
    final downloadsEnabled = ref.watch(downloadsEnabledProvider);
    final units = ref.watch(unitsProvider);
    final storageUsage = ref.watch(storageUsageProvider);
    final currencyFormat = NumberFormat.simpleCurrency(name: pricing.currency);
    final visuals = context.appVisuals;
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
      physics: const BouncingScrollPhysics(),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: visuals.brandGradient,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: scheme.onPrimary.withValues(alpha: 0.2),
                  child: Icon(Icons.person, color: scheme.onPrimary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        authState.user?.name.isNotEmpty == true
                            ? authState.user!.name
                            : t.get("profile"),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: scheme.onPrimary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        authState.user?.email ?? t.get("freePlan"),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: authState.user == null
                      ? () => context.push("/login")
                      : () =>
                            ref.read(authControllerProvider.notifier).logout(),
                  style: TextButton.styleFrom(
                    foregroundColor: scheme.onPrimary,
                  ),
                  child: Text(
                    authState.user == null ? t.get("signIn") : t.get("logout"),
                  ),
                ),
              ],
            ),
          ),
        ),
        SectionHeader(title: t.get("country")),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            child: ListTile(
              title: Text(t.get("country")),
              subtitle: Text(
                selectedCountry?.name ?? PricingCatalog.defaultCountry,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            child: ListTile(
              title: Text(t.get("currency")),
              subtitle: Text(pricing.currency),
            ),
          ),
        ),
        SectionHeader(title: t.get("subscription")),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            child: ListTile(
              title: Text(t.get("freePlan")),
              subtitle: Text(t.get("currentPlan")),
              trailing: isPremium ? const Icon(Icons.check_circle) : null,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            child: ListTile(
              title: Text(t.get("pro")),
              subtitle: Text(
                "${currencyFormat.format(pricing.monthly)} / ${t.get("monthly")} • ${currencyFormat.format(pricing.yearly)} / ${t.get("yearly")}",
              ),
              trailing: SizedBox(
                width: 90,
                height: 36,
                child: FilledButton(
                  onPressed: () {
                    ref.read(isPremiumProvider.notifier).state = true;
                  },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: Text(t.get("upgrade")),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            child: ListTile(
              title: Text(t.get("family")),
              subtitle: Text(
                "${currencyFormat.format(pricing.yearly * 1.5)} / ${t.get("yearly")}",
              ),
              trailing: SizedBox(
                width: 90,
                height: 36,
                child: FilledButton(
                  onPressed: () {
                    ref.read(isPremiumProvider.notifier).state = true;
                  },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: Text(t.get("upgrade")),
                ),
              ),
            ),
          ),
        ),
        SectionHeader(title: t.get("notifications")),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            child: SwitchListTile(
              value: notificationsEnabled,
              onChanged: (value) =>
                  ref.read(notificationsProvider.notifier).state = value,
              title: Text(t.get("notifications")),
            ),
          ),
        ),
        SectionHeader(title: t.get("downloads")),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            child: SwitchListTile(
              value: downloadsEnabled,
              onChanged: (value) =>
                  ref.read(downloadsEnabledProvider.notifier).state = value,
              title: Text(t.get("downloads")),
              subtitle: Text("$storageUsage MB ${t.get("storage")}"),
            ),
          ),
        ),
        SectionHeader(title: t.get("units")),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<UnitsType>(
            segments: [
              ButtonSegment(
                value: UnitsType.metric,
                label: Text(t.get("metric")),
              ),
              ButtonSegment(
                value: UnitsType.imperial,
                label: Text(t.get("imperial")),
              ),
            ],
            selected: {units},
            onSelectionChanged: (value) =>
                ref.read(unitsProvider.notifier).state = value.first,
          ),
        ),
        SectionHeader(title: t.get("privacy")),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            child: ListTile(
              title: Text(t.get("dataExport")),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            child: ListTile(
              title: Text(t.get("deleteAccount")),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
          ),
        ),
        SectionHeader(title: t.get("support")),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            child: ListTile(
              title: Text(t.get("help")),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            child: ListTile(
              title: Text(t.get("feedback")),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
          ),
        ),
        SectionHeader(title: t.get("theme")),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<ThemeMode>(
            segments: [
              ButtonSegment(
                value: ThemeMode.light,
                label: Text(t.get("light")),
              ),
              ButtonSegment(value: ThemeMode.dark, label: Text(t.get("dark"))),
            ],
            selected: {
              themeMode == ThemeMode.system ? ThemeMode.light : themeMode,
            },
            onSelectionChanged: (selection) {
              ref.read(themeModeProvider.notifier).state = selection.first;
            },
          ),
        ),
        SectionHeader(title: t.get("language")),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            children: AppConstants.supportedLocales
                .map(
                  (code) => ChoiceChip(
                    label: Text(code.toUpperCase()),
                    selected: locale.languageCode == code,
                    onSelected: (_) {
                      ref.read(localeProvider.notifier).state = Locale(code);
                    },
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}
