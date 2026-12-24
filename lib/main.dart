import 'package:flutter/material.dart';

import 'app.dart';
import 'services/storage_service.dart';
import 'state/focus_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await SharedPreferencesFocusStorage.create();
  final controller = FocusController(storage);
  await controller.load();
  runApp(FocusFlowApp(controller: controller));
}
