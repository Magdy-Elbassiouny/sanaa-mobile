import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:furniflow_ai/presentation/providers/factory_dashboard_provider.dart';
import 'package:furniflow_ai/presentation/screens/dashboard/factory_dashboard_screen.dart';

/// The dashboard reads SQLite through real I/O, which fake-async widget tests
/// only advance one query per pump. Run a full load on the real event loop,
/// then rebuild with the result.
Future<void> waitForDashboardLoad(WidgetTester tester) async {
  final element = tester.element(find.byType(FactoryDashboardScreen));
  final provider = Provider.of<FactoryDashboardProvider>(
    element,
    listen: false,
  );
  await tester.runAsync(provider.loadDashboardData);
  await tester.pump();
  expect(provider.isLoading, isFalse, reason: provider.errorMessage);
}
