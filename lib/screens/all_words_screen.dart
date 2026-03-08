import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../data/word_box.dart';
import '../models/word_entry.dart';
import '../widgets/word_tile.dart';

class AllWordsScreen extends StatefulWidget {
  const AllWordsScreen({super.key});

  @override
  State<AllWordsScreen> createState() => _AllWordsScreenState();
}

class _AllWordsScreenState extends State<AllWordsScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedTag = 'Hepsi';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tüm Kelimeler'),
      ),
      body: ValueListenableBuilder(
        valueListenable: WordBox.box.listenable(),
        builder: (context, box, _) {
          final allItems = WordBox.getAll();
          final tags = ['Hepsi', ...allItems.expand((e) => e.tags).toSet()];

          final filteredItems = allItems.where((w) {
            final matchesSearch =
                w.english.toLowerCase().contains(_searchCtrl.text.toLowerCase()) ||
                w.turkish.toLowerCase().contains(_searchCtrl.text.toLowerCase());
            final matchesTag =
                _selectedTag == 'Hepsi' || w.tags.contains(_selectedTag);
            return matchesSearch && matchesTag;
          }).toList();

          return Column(
            children: [
              // Search & Filter Header
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchCtrl,
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(color: Colors.black),
                      decoration: InputDecoration(
                        hintText: 'Kelimelerde ara...',
                        prefixIcon: const Icon(Icons.search),
                        fillColor: cs.surfaceVariant.withOpacity(0.3),
                      ),
                    ),
                    if (tags.length > 1) ...[
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: tags
                              .map((tag) => Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text(tag),
                                      selected: _selectedTag == tag,
                                      onSelected: (s) => setState(() =>
                                          _selectedTag = s ? tag : 'Hepsi'),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                    ),
                                  ))
                              .toList(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // List
              Expanded(
                child: filteredItems.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.search_off_rounded,
                                size: 64, color: cs.primary.withOpacity(0.1)),
                            const SizedBox(height: 16),
                            Text(
                              'Kelime bulunamadı',
                              style: theme.textTheme.bodyLarge
                                  ?.copyWith(color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: filteredItems.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: WordTile(
                              entry: filteredItems[index],
                              onDelete: () =>
                                  WordBox.remove(filteredItems[index].id),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
