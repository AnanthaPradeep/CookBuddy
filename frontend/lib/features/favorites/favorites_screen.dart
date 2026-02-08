import "package:flutter/material.dart";
import "../../core/localization/app_localizations.dart";
import "../../shared/loaders/empty_state.dart";
import "../../shared/widgets/section_header.dart";

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return ListView(
      physics: const BouncingScrollPhysics(),
      children: [
        SectionHeader(title: t.get("favorites")),
        const EmptyState(),
      ],
    );
  }
}
