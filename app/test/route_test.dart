import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/controllers/marks_controller.dart';
import 'package:jeju_hanbakwi/storage/local_marks.dart';

import 'controllers_test.dart' show FakeAuth;
import 'support.dart';

void main() {
  test('내 동선: 넣은 순서가 지켜지고, 기기에 저장되어 다시 켜도 남는다', () async {
    final store = MemoryMarks();
    final first = MarksController(api: FakeApi(), auth: FakeAuth(false), store: store);
    await first.init();
    await first.toggleRoute(3);
    await first.toggleRoute(1);
    await first.toggleRoute(2);
    expect(first.route.toList(), [3, 1, 2]);
    expect(first.inRoute(1), isTrue);

    await first.toggleRoute(1); // 빼면 순서는 나머지끼리 그대로
    expect(first.route.toList(), [3, 2]);

    final again = MarksController(api: FakeApi(), auth: FakeAuth(false), store: store);
    await again.init();
    expect(again.route.toList(), [3, 2]);
  });
}
