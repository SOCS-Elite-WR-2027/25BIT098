import 'package:material_ui/material_ui.dartui.dart';

import 'app.dart';
import 'data/local_storage_service.dart';
import 'state/trackiva_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await LocalStorageService.create();
  final controller = TrackivaController(storage: storage);
  await controller.initialize();
  runApp(TrackivaApp(controller: controller));
}
