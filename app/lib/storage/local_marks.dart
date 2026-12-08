import 'package:shared_preferences/shared_preferences.dart';

/// 하트·북마크를 이 기기에 저장하는 곳(웹의 localStorage 자리).
/// 테스트에서는 [MemoryMarks] 를 넣어 기기 저장소 없이 돌립니다.
abstract class LocalMarks {
  static const likedKey = 'liked';
  static const markedKey = 'marked';
  // 내 동선: 넣은 순서대로 저장합니다(Set 은 넣은 순서를 지키므로 같은 저장 방식을 씁니다).
  static const routeKey = 'myRoute';

  Future<Set<int>> read(String key);
  Future<void> write(String key, Set<int> ids);
}

/// 실제 앱: shared_preferences (안드로이드 SharedPreferences · 웹 localStorage)
class PrefsMarks implements LocalMarks {
  @override
  Future<Set<int>> read(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getStringList(key) ?? const []).map(int.tryParse).whereType<int>().toSet();
    } catch (_) {
      return {}; // 저장소를 못 읽어도 앱은 빈 목록으로 시작합니다.
    }
  }

  @override
  Future<void> write(String key, Set<int> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(key, ids.map((e) => '$e').toList());
    } catch (_) {
      // 저장에 실패해도 화면의 값은 그대로 둡니다(다음에 켜면 사라질 뿐).
    }
  }
}

/// 테스트용: 메모리에만 저장
class MemoryMarks implements LocalMarks {
  MemoryMarks([Map<String, Set<int>>? initial]) : data = initial ?? {};
  final Map<String, Set<int>> data;

  @override
  Future<Set<int>> read(String key) async => {...?data[key]};

  @override
  Future<void> write(String key, Set<int> ids) async => data[key] = {...ids};
}
