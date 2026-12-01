import 'package:flutter_test/flutter_test.dart';
import 'package:network_simulator_example/main.dart';

void main() {
  testWidgets('Example app loads with HTTP buttons', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    expect(find.text('Example'), findsOneWidget);
    expect(find.text('GET /posts'), findsOneWidget);
    expect(find.text('GET /posts/1'), findsOneWidget);
    expect(find.text('POST /posts'), findsOneWidget);
    expect(find.textContaining('10 seconds'), findsOneWidget);
  });

  test('formatResponsePreview pretty-prints a post object', () {
    const body = '{"id":1,"title":"hello","body":"world","userId":1}';
    final preview = formatResponsePreview(body);
    expect(preview, contains('"id": 1'));
    expect(preview, contains('"title": "hello"'));
  });

  test('formatResponsePreview shows a short list preview', () {
    const body = '[{"id":1},{"id":2},{"id":3},{"id":4}]';
    final preview = formatResponsePreview(body);
    expect(preview, startsWith('4 items (showing first 3)'));
    expect(preview, contains('"id": 1'));
    expect(preview, isNot(contains('"id": 4')));
  });
}
