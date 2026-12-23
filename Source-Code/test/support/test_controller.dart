import 'package:trackiva/data/local_storage_service.dart';
import 'package:trackiva/state/trackiva_controller.dart';

import 'fake_auth_service.dart';

Future<TrackivaController> createSignedInController({
  LocalStorageService? storage,
  FakeAuthService? authService,
  String email = 'tester@example.com',
}) async {
  final auth = authService ?? FakeAuthService();
  final controller = TrackivaController(storage: storage, authService: auth);
  await controller.initialize();
  await controller.signIn(email: email, password: 'password123');
  return controller;
}
