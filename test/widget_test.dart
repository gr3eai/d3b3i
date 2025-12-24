import 'package:flutter_test/flutter_test.dart';
import 'package:neon_agent_hub/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const NeonAgentHubApp());
    
    expect(find.text('Neon Agent Hub'), findsOneWidget);
  });
}
