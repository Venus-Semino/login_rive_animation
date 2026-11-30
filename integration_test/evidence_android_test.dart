import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'autonomous_android_test.dart' show captureEvidence;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Capturas del emulador y teclado real', (tester) async {
    await captureEvidence(tester, binding);
  });
}
