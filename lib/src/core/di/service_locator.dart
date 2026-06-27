import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../features/auth/data/auth_repository.dart';
import '../../features/books/data/books_repository.dart';
import '../network/api_client.dart';
import '../network/network_info.dart';
import '../services/analytics_service.dart';
import '../storage/local_store.dart';
import '../storage/secure_store.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  await _tryInitializeFirebase();
  await Hive.initFlutter();

  final favorites = await Hive.openBox<Map>('favorites');
  final library = await Hive.openBox<Map>('library');
  final cache = await Hive.openBox('cache');
  final settings = await Hive.openBox('settings');
  final searches = await Hive.openBox<String>('searches');

  getIt
    ..registerLazySingleton<Dio>(() => Dio())
    ..registerLazySingleton(() => ApiClient(getIt<Dio>()))
    ..registerLazySingleton(() => NetworkInfo())
    ..registerLazySingleton(
      () => LocalStore(
        favoritesBox: favorites,
        libraryBox: library,
        cacheBox: cache,
        settingsBox: settings,
        searchesBox: searches,
      ),
    )
    ..registerLazySingleton(() => SecureStore(getIt<LocalStore>()))
    ..registerLazySingleton(() => AnalyticsService())
    ..registerLazySingleton(
      () => BooksRepository(
        apiClient: getIt<ApiClient>(),
        store: getIt<LocalStore>(),
        networkInfo: getIt<NetworkInfo>(),
      ),
    )
    ..registerLazySingleton(
      () => AuthRepository(secureStore: getIt<SecureStore>()),
    );
}

Future<void> _tryInitializeFirebase() async {
  try {
    await Firebase.initializeApp();
  } catch (error) {
    debugPrint(
      'Firebase not configured yet; auth will use demo fallback. $error',
    );
  }
}
