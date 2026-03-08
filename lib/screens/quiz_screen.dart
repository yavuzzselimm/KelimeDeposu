import 'dart:math';
import 'package:flutter/material.dart';

import '../models/word_entry.dart';
import '../data/word_box.dart';
import '../services/pronunciation_service.dart';

class QuizScreen extends StatefulWidget {
  final List<WordEntry> allWords;
  final String title;

  const QuizScreen({
    super.key,
    required this.allWords,
    required this.title,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late final List<WordEntry> _quizWords;
  int _index = 0;
  int _score = 0;

  List<String> _choices = [];
  String? _selected;
  bool _locked = false;

  @override
  void initState() {
    super.initState();
    _quizWords = _pickQuizWords(widget.allWords, count: 10);
    _buildChoices();
  }

  List<WordEntry> _pickQuizWords(List<WordEntry> all, {required int count}) {
    final list = List<WordEntry>.from(all);
    list.shuffle(Random());
    if (list.length <= count) return list;
    return list.take(count).toList();
  }

  void _buildChoices() {
    final current = _quizWords[_index];
    final correct = current.english;

    final wrongPool = widget.allWords
        .map((e) => e.english)
        .where((e) => e != correct)
        .toSet()
        .toList()
      ..shuffle(Random());

    final neededWrong = min(3, wrongPool.length);
    final wrongs = wrongPool.take(neededWrong).toList();

    _choices = [correct, ...wrongs]..shuffle(Random());
    _selected = null;
    _locked = false;
    setState(() {});
  }

  void _select(String value) {
    if (_locked) return;

    final current = _quizWords[_index];
    final correct = current.english;
    final isCorrect = value == correct;

    setState(() {
      _selected = value;
      _locked = true;
      if (isCorrect) {
        _score++;
        WordBox.incrementCorrectCount(current.id);
      }
    });
  }

  void _next() {
    if (_index == _quizWords.length - 1) {
      _showResult();
      return;
    }
    setState(() => _index++);
    _buildChoices();
  }

  void _showResult() {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      builder: (_) => Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _score > 7 ? 'Harika İş! 🚀' : 'Tamamlandı!',
              style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '$_score / ${_quizWords.length} doğru cevap verdin.',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop(); // modal
                      Navigator.of(context).pop(); // quiz screen
                    },
                    child: const Text('Kapat'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(context).pop(); // modal
                      setState(() {
                        _index = 0;
                        _score = 0;
                        _quizWords.shuffle(Random());
                      });
                      _buildChoices();
                    },
                    child: const Text('Tekrar Dene'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final current = _quizWords[_index];
    final correct = current.english;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: (_index + 1) / _quizWords.length,
            backgroundColor: cs.primary.withOpacity(0.1),
            valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Question Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: cs.primaryContainer.withOpacity(0.2),
                borderRadius: BorderRadius.circular(32),
              ),
              child: Column(
                children: [
                  Text(
                    'Türkçesi:',
                    style: theme.textTheme.labelLarge?.copyWith(color: cs.primary, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    current.turkish,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Choices
            Expanded(
              child: ListView.separated(
                itemCount: _choices.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, i) {
                  final choice = _choices[i];
                  final bool isSelected = _selected == choice;
                  final bool isCorrect = choice == correct;

                  Color bgColor = cs.surface;
                  Color borderColor = cs.outlineVariant;
                  
                  if (_locked) {
                    if (isCorrect) {
                      bgColor = Colors.green.withOpacity(0.1);
                      borderColor = Colors.green;
                    } else if (isSelected && !isCorrect) {
                      bgColor = Colors.red.withOpacity(0.1);
                      borderColor = Colors.red;
                    }
                  } else if (isSelected) {
                    borderColor = cs.primary;
                  }

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    child: InkWell(
                      onTap: () => _select(choice),
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: borderColor, width: isSelected || (_locked && isCorrect) ? 2 : 1),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                choice,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                            ),
                            if (_locked && isCorrect)
                              const Icon(Icons.check_circle, color: Colors.green)
                            else if (_locked && isSelected && !isCorrect)
                              const Icon(Icons.cancel, color: Colors.red),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Footer
            Row(
              children: [
                if (_locked)
                  IconButton.filledTonal(
                    onPressed: () => PronunciationService.speak(correct),
                    icon: const Icon(Icons.volume_up),
                    tooltip: 'Dinle',
                  ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: _locked ? _next : null,
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(_index == _quizWords.length - 1 ? 'Bitir' : 'Sonraki'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}