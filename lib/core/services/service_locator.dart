import 'package:get_it/get_it.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'storage_service.dart';
import 'auth_service.dart';
import 'biometric_service.dart';

final getIt = GetIt.instance;

/// Initialize all dependency injection services
Future<void> setupServiceLocator() async {
  // Storage
  final prefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(prefs);

  const secureStorage = FlutterSecureStorage();
  getIt.registerSingleton<FlutterSecureStorage>(secureStorage);

  getIt.registerLazySingleton<StorageService>(
    () => StorageService(getIt(), getIt()),
  );

  // Auth Service
  getIt.registerLazySingleton<AuthService>(
    () => AuthService(getIt()),
  );

  // Biometric Service
  getIt.registerLazySingleton<BiometricService>(
    () => BiometricService(getIt()),
  );
}
