import 'package:integration_test/integration_test.dart';

import '../test/storefront_checkout_test.dart' as storefront;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // HTTP fixtures are test-only: never use the owner's catalog or database.
  storefront.main();
}
