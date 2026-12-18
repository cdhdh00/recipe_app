import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/firebase_service.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final _firebaseService = AppFirebaseService();
  final _memoController = TextEditingController();
  int _rating = 0;
  bool _initializedNote = false;
  bool _savingNote = false;

  @override
  void dispose() {
    _memoController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    setState(() => _savingNote = true);
    try {
      await _firebaseService.saveNote(
        recipe: widget.recipe,
        memo: _memoController.text,
        rating: _rating,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('별점과 한줄 메모가 마이페이지에 저장되었습니다.')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingNote = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.recipe;

    return StreamBuilder<DocumentSnapshot<JsonMap>>(
      stream: _firebaseService.bookmarkDocStream(r.id),
      builder: (context, snap) {
        final exists = snap.hasData && snap.data!.exists;
        if (exists && !_initializedNote) {
          final data = snap.data!.data() ?? {};
          _memoController.text = (data['memo'] ?? '').toString();
          _rating = (data['rating'] as num?)?.toInt() ?? 0;
          _initializedNote = true;
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(r.name),
            actions: [
              IconButton(
                tooltip: exists ? '북마크 해제' : '북마크 추가',
                icon: Icon(
                  exists ? Icons.bookmark : Icons.bookmark_border,
                  color: exists ? Colors.deepOrange : null,
                ),
                onPressed: () => _firebaseService.toggleBookmark(r),
              ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (r.imageUrl.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        r.imageUrl,
                        height: 260,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 180,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.restaurant, size: 56),
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: [
                      Chip(label: Text('조리법: ${r.way}')),
                      Chip(label: Text('종류: ${r.category}')),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _NutrientItem('열량', '${r.calories}kcal'),
                          _NutrientItem('탄수화물', '${r.carbs}g'),
                          _NutrientItem('단백질', '${r.protein}g'),
                          _NutrientItem('지방', '${r.fat}g'),
                          _NutrientItem('나트륨', '${r.sodium}mg'),
                        ],
                      ),
                    ),
                  ),
                  if (r.tip.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.eco, color: Colors.green),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '건강 조리 팁: ${r.tip}',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  const Text(
                    '재료',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(r.ingredients),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    '나만의 별점 & 한줄 메모',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    color: Colors.orange.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: List.generate(5, (index) {
                              final star = index + 1;
                              return IconButton(
                                icon: Icon(
                                  star <= _rating
                                      ? Icons.star
                                      : Icons.star_border,
                                  color: Colors.amber.shade700,
                                ),
                                onPressed: () => setState(() => _rating = star),
                              );
                            }),
                          ),
                          TextField(
                            controller: _memoController,
                            decoration: const InputDecoration(
                              hintText: '직접 만들어본 소감이나 나만의 팁을 기록하세요',
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(),
                            ),
                            maxLines: 2,
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton.icon(
                              onPressed: _savingNote ? null : _saveNote,
                              icon: const Icon(Icons.save),
                              label: const Text('기록 저장 (북마크 연동)'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    '조리 순서',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...r.steps.map(
                    (step) => Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (step.imageUrl != null) ...[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  step.imageUrl!,
                                  width: 100,
                                  height: 80,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const SizedBox.shrink(),
                                ),
                              ),
                              const SizedBox(width: 12),
                            ],
                            Expanded(
                              child: Text(
                                step.text,
                                style: const TextStyle(height: 1.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NutrientItem extends StatelessWidget {
  final String label;
  final String value;

  const _NutrientItem(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class MyPageTab extends StatelessWidget {
  final String userName;

  const MyPageTab({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    final firebaseService = AppFirebaseService();
    final user = firebaseService.currentUser;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: Column(
          children: [
            Card(
              margin: const EdgeInsets.all(16),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.deepOrange,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                title: Text(
                  userName.isNotEmpty ? userName : '회원',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(user?.email ?? ''),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '내 즐겨찾기 & 요리 기록',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot<JsonMap>>(
                stream: firebaseService.bookmarksStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return const Center(
                      child: Text('저장한 레시피가 없습니다.\n마음에 드는 레시피를 북마크해 보세요!'),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final data = docs[index].data();
                      final recipe = Recipe.fromMap(
                        JsonMap.from(data['recipe'] as Map),
                      );
                      final memo = (data['memo'] ?? '').toString();
                      final rating = (data['rating'] as num?)?.toInt() ?? 0;

                      return Card(
                        child: ListTile(
                          leading: recipe.imageUrl.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    recipe.imageUrl,
                                    width: 56,
                                    height: 56,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        const Icon(Icons.restaurant),
                                  ),
                                )
                              : const Icon(Icons.restaurant),
                          title: Text(
                            recipe.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${recipe.way} · ${recipe.calories} kcal'),
                              if (rating > 0)
                                Text(
                                  '★' * rating + '☆' * (5 - rating),
                                  style: TextStyle(color: Colors.amber.shade800),
                                ),
                              if (memo.isNotEmpty)
                                Text(
                                  '메모: $memo',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () =>
                                firebaseService.removeBookmark(recipe.id),
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    RecipeDetailScreen(recipe: recipe),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}