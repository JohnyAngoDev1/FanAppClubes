// theme_providers.dart
import 'package:fan_app_base/src/data/api/constants.dart';
import 'package:fan_app_base/src/data/cache/theme/theme_cache.dart';
import 'package:fan_app_base/src/data/repositories/theme_repository.dart';
import 'package:fan_app_base/src/domain/models/theme_config.dart';
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_providers.g.dart';

@Riverpod(keepAlive: true)
String apiBaseUrl(Ref ref) => ApiConstants.matchesFilterUrl;

@Riverpod(keepAlive: true)
String tenantId(Ref ref) => '0195133506001';

@Riverpod(keepAlive: true)
ThemeRepository themeRepository(Ref ref) =>
    ThemeRepository(ref.watch(apiBaseUrlProvider));

@Riverpod(keepAlive: true)
ThemeCache themeCache(Ref ref) => ThemeCache();

/// Disable auto-retry for this provider to avoid loops on 404s, etc. (v3 feature)
Duration? _noRetry(int _, Object _) => null;

/// Loads ThemeConfig: returns cache immediately, then refreshes from API.
@Riverpod(keepAlive: true, retry: _noRetry)
class ThemeController extends _$ThemeController {
  @override
  Future<ThemeConfig> build() async {
    // 1) return cache fast
    final cached = await ref.watch(themeCacheProvider).read();
    // 2) trigger a silent refresh; when done, state will update
    _refreshSilently();
    // fallback if no cache
    return cached ??
        await _fetchAndCache(); // first launch with no cache hits API
  }

  Future<void> _refreshSilently() async {
    try {
      final cfg = await _fetchAndCache();
      // In v3, AsyncNotifier exposes `state` & `future` directly on the notifier
      state = AsyncData(cfg);
    } catch (_) {
      // keep last value
    }
  }

  Future<ThemeConfig> _fetchAndCache() async {
    final repo = ref.read(themeRepositoryProvider);
    final tenant = ref.read(tenantIdProvider);
    final cfg = await repo.fetchTheme(tenantId: tenant);
    await ref.read(themeCacheProvider).write(cfg);
    return cfg;
  }

  Future<void> refreshNow() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetchAndCache);
  }
}

/// Build ColorScheme from ThemeConfig
@riverpod
ColorScheme colorScheme(Ref ref) {
  final cfgAsync = ref.watch(themeControllerProvider);
  final fallback = ColorScheme.fromSeed(seedColor: Colors.blue);

  return cfgAsync.when(
    data: (cfg) => ColorScheme.fromSeed(seedColor: cfg.primary).copyWith(
      primary: cfg.primary,
      secondary: cfg.secondary,
      surface: cfg.backgroundColor,
    ),
    error: (_, _) => fallback,
    loading: () => fallback,
  );
}

@riverpod
ThemeData lightTheme(Ref ref) {
  final scheme = ref.watch(colorSchemeProvider);
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    appBarTheme: const AppBarTheme(centerTitle: true),
  );
}

@riverpod
ThemeData darkTheme(Ref ref) {
  final scheme = ref
      .watch(colorSchemeProvider)
      .copyWith(brightness: Brightness.dark);
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    appBarTheme: const AppBarTheme(centerTitle: true),
  );
}

/// ThemeMode controller using the new Notifier API
@Riverpod(keepAlive: true)
class ThemeModeController extends _$ThemeModeController {
  @override
  ThemeMode build() => ThemeMode.system;
  void set(ThemeMode mode) => state = mode;
}
