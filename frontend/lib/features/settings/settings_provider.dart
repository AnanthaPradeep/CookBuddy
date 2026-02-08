import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);
final localeProvider = StateProvider<Locale?>((ref) => null);
final isPremiumProvider = StateProvider<bool>((ref) => false);
final notificationsProvider = StateProvider<bool>((ref) => true);
final downloadsEnabledProvider = StateProvider<bool>((ref) => true);
final storageUsageProvider = StateProvider<int>((ref) => 320);

enum UnitsType { metric, imperial }

final unitsProvider = StateProvider<UnitsType>((ref) => UnitsType.metric);
