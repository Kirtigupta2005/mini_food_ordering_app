import 'package:material_ui/material_ui.dart';

final messengerKey = GlobalKey<ScaffoldMessengerState>();

void showMessage(String text) {
  messengerKey.currentState?.showSnackBar(SnackBar(content: Text(text)));
}
