import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'calendar_screen.dart';
import '../data/word_box.dart';
import '../models/word_entry.dart';
import '../widgets/word_tile.dart';
import 'add_word_screen.dart';
import 'quiz_screen.dart';
import 'all_words_screen.dart';

class WordListScreen extends StatefulWidget {
  const WordListScreen({super.key});

  @override
  State<WordListScreen> createState() => _WordListScreenState();
}

class _WordListScreenState extends State<WordListScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedTag = 'Hepsi';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openQuiz(BuildContext context, List<WordEntry> pool, {required String title}) {
    if (pool.length < 4) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text('$title için yeterli kelime yok'),
          content: const Text('Quiz başlayabilmek için en az 4 kelime olmalı.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Tamam'),
            ),
          ],
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QuizScreen(allWords: pool, title: title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return ValueListenableBuilder(
      valueListenable: WordBox.box.listenable(),
      builder: (context, box, _) {
        final List<WordEntry> allItems = WordBox.getAll();
        final List<WordEntry> todayItems = WordBox.getToday();
        
        final tags = ['Hepsi', ...allItems.expand((e) => e.tags).toSet()];
        
        final filteredItems = allItems.where((w) {
          final matchesSearch = w.english.toLowerCase().contains(_searchCtrl.text.toLowerCase()) || 
                               w.turkish.toLowerCase().contains(_searchCtrl.text.toLowerCase());
          final matchesTag = _selectedTag == 'Hepsi' || w.tags.contains(_selectedTag);
          return matchesSearch && matchesTag;
        }).toList();

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 220,
                floating: false,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [cs.primary, cs.primary.withBlue(255)],
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 20, right: 20, top: 80, bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Merhaba!',
                            style: theme.textTheme.titleMedium?.copyWith(color: Colors.white70),
                          ),
                          Text(
                            'Öğrenecek ${allItems.length} kelimen var.',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _searchCtrl,
                            onChanged: (_) => setState(() {}),
                            style: const TextStyle(color: Colors.black),
                            decoration: InputDecoration(
                              hintText: 'Kelime ara...',
                              prefixIcon: const Icon(Icons.search, color: Colors.grey),
                              fillColor: Colors.white.withOpacity(0.9),
                              contentPadding: const EdgeInsets.symmetric(vertical: 0),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CalendarScreen()),
                    ),
                    icon: const Icon(Icons.calendar_month_rounded, color: Colors.white),
                  ),
                ],
              ),
              
              // Tags Filter
              if (tags.length > 1)
                SliverToBoxAdapter(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Row(
                      children: tags.map((tag) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(tag),
                          selected: _selectedTag == tag,
                          onSelected: (s) => setState(() => _selectedTag = s ? tag : 'Hepsi'),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      )).toList(),
                    ),
                  ),
                ),

              // Quick Actions
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hızlı Alıştırmalar',
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _buildQuizCard(
                            context,
                            title: 'Günlük Quiz',
                            subtitle: '${todayItems.length} yeni kelime',
                            icon: Icons.wb_sunny_rounded,
                            color: Colors.orange,
                            onTap: () => _openQuiz(context, todayItems, title: 'Günlük Quiz'),
                          ),
                          const SizedBox(width: 12),
                          _buildQuizCard(
                            context,
                            title: 'Genel Tekrar',
                            subtitle: 'Tüm kelimeler',
                            icon: Icons.auto_awesome_rounded,
                            color: cs.secondary,
                            onTap: () => _openQuiz(context, allItems, title: 'Genel Quiz'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Word List Title
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedTag == 'Hepsi' && _searchCtrl.text.isEmpty
                            ? 'Son Eklenenler'
                            : 'Sonuçlar',
                        style: theme.textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      if (allItems.isNotEmpty)
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const AllWordsScreen()),
                            );
                          },
                          child: const Text('Hepsini Gör'),
                        ),
                    ],
                  ),
                ),
              ),

              // Word List
              if (filteredItems.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_off_rounded, size: 64, color: cs.primary.withOpacity(0.2)),
                        const SizedBox(height: 16),
                        Text(
                          'Aradığın kelime bulunamadı',
                          style: theme.textTheme.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = filteredItems[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: WordTile(
                            entry: item,
                            onDelete: () => WordBox.remove(item.id),
                          ),
                        );
                      },
                      childCount: _selectedTag == 'Hepsi' && _searchCtrl.text.isEmpty ? (filteredItems.length > 10 ? 10 : filteredItems.length) : filteredItems.length,
                    ),
                  ),
                ),
                
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AddWordScreen()),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Yeni Kelime'),
          ),
        );
      },
    );
  }

  Widget _buildQuizCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 12),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}