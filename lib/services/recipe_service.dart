import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/recipe.dart';

class RecipeService {
  // TODO: 식품안전나라에서 발급받은 본인 인증키로 교체하세요. ('sample'은 5건만 조회됨)
  static const String apiKey = '50b05433ac8443a08485';

  Future<List<Recipe>> fetchRecipes({int start = 1, int end = 60}) async {
    final effectiveEnd = apiKey == 'sample' ? 5 : end;
    final rawUrl =
        'https://openapi.foodsafetykorea.go.kr/api/$apiKey/COOKRCP01/json/$start/$effectiveEnd';

    final candidates = [
      rawUrl,
      'https://corsproxy.io/?${Uri.encodeComponent(rawUrl)}',
      'https://api.allorigins.win/raw?url=${Uri.encodeComponent(rawUrl)}',
    ];

    Object? lastError;
    for (final candidate in candidates) {
      try {
        final res = await http.get(Uri.parse(candidate)).timeout(
              const Duration(seconds: 12),
            );
        if (res.statusCode != 200) {
          lastError = Exception('HTTP ${res.statusCode}');
          continue;
        }

        final decoded =
            jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final root = decoded['COOKRCP01'] as Map<String, dynamic>?;
        final result = root?['RESULT'] as Map<String, dynamic>?;
        if (result?['CODE'] != 'INFO-000') {
          throw Exception('API 오류: ${result?['MSG'] ?? '알 수 없는 오류'}');
        }

        final rows = (root?['row'] as List<dynamic>? ?? []);
        return rows
            .map((e) => Recipe.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      } catch (e) {
        lastError = e;
      }
    }

    throw Exception('레시피 데이터를 불러오지 못했습니다. ($lastError)');
  }
}