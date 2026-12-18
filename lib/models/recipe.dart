class RecipeStep {
  final int step;
  final String text;
  final String? imageUrl;

  RecipeStep({
    required this.step,
    required this.text,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() => {
        'step': step,
        'text': text,
        'imageUrl': imageUrl,
      };

  factory RecipeStep.fromMap(Map<String, dynamic> map) => RecipeStep(
        step: (map['step'] as num?)?.toInt() ?? 0,
        text: (map['text'] ?? '').toString(),
        imageUrl: map['imageUrl']?.toString(),
      );
}

class Recipe {
  final String id;
  final String name;
  final String way;
  final String category;
  final String ingredients;
  final String calories;
  final String carbs;
  final String protein;
  final String fat;
  final String sodium;
  final String imageUrl;
  final String tip;
  final List<RecipeStep> steps;

  Recipe({
    required this.id,
    required this.name,
    required this.way,
    required this.category,
    required this.ingredients,
    required this.calories,
    required this.carbs,
    required this.protein,
    required this.fat,
    required this.sodium,
    required this.imageUrl,
    required this.tip,
    required this.steps,
  });

  double get caloriesVal => double.tryParse(calories) ?? 0;
  double get proteinVal => double.tryParse(protein) ?? 0;
  double get sodiumVal => double.tryParse(sodium) ?? 0;

static String? _toHttps(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final clean = raw.trim();
    return 'https://wsrv.nl/?url=${Uri.encodeComponent(clean)}';
  }

  factory Recipe.fromJson(Map<String, dynamic> json) {
    final steps = <RecipeStep>[];
    for (var i = 1; i <= 20; i++) {
      final numStr = i.toString().padLeft(2, '0');
      final text = (json['MANUAL$numStr'] ?? '').toString().trim();
      final img = _toHttps(json['MANUAL_IMG$numStr']?.toString());
      if (text.isNotEmpty || img != null) {
        steps.add(RecipeStep(step: i, text: text, imageUrl: img));
      }
    }

    return Recipe(
      id: (json['RCP_SEQ'] ?? '').toString(),
      name: (json['RCP_NM'] ?? '').toString(),
      way: (json['RCP_WAY2'] ?? '').toString(),
      category: (json['RCP_PAT2'] ?? '').toString(),
      ingredients: (json['RCP_PARTS_DTLS'] ?? '').toString(),
      calories: (json['INFO_ENG'] ?? '0').toString(),
      carbs: (json['INFO_CAR'] ?? '0').toString(),
      protein: (json['INFO_PRO'] ?? '0').toString(),
      fat: (json['INFO_FAT'] ?? '0').toString(),
      sodium: (json['INFO_NA'] ?? '0').toString(),
      imageUrl: _toHttps(json['ATT_FILE_NO_MAIN']?.toString()) ?? '',
      tip: (json['RCP_NA_TIP'] ?? '').toString(),
      steps: steps,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'way': way,
        'category': category,
        'ingredients': ingredients,
        'calories': calories,
        'carbs': carbs,
        'protein': protein,
        'fat': fat,
        'sodium': sodium,
        'imageUrl': imageUrl,
        'tip': tip,
        'steps': steps.map((e) => e.toMap()).toList(),
      };

  factory Recipe.fromMap(Map<String, dynamic> map) {
    final rawSteps = (map['steps'] as List<dynamic>? ?? []);
    return Recipe(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      way: (map['way'] ?? '').toString(),
      category: (map['category'] ?? '').toString(),
      ingredients: (map['ingredients'] ?? '').toString(),
      calories: (map['calories'] ?? '0').toString(),
      carbs: (map['carbs'] ?? '0').toString(),
      protein: (map['protein'] ?? '0').toString(),
      fat: (map['fat'] ?? '0').toString(),
      sodium: (map['sodium'] ?? '0').toString(),
      imageUrl: (map['imageUrl'] ?? '').toString(),
      tip: (map['tip'] ?? '').toString(),
      steps: rawSteps
          .map((e) => RecipeStep.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}