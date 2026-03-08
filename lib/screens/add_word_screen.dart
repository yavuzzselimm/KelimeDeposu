import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../data/word_box.dart';
import '../models/word_entry.dart';

class AddWordScreen extends StatefulWidget {
  const AddWordScreen({super.key});

  @override
  State<AddWordScreen> createState() => _AddWordScreenState();
}

class _AddWordScreenState extends State<AddWordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _enCtrl = TextEditingController();
  final _trCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  final _exampleCtrl = TextEditingController();
  final _tagCtrl = TextEditingController();

  final List<String> _tags = [];
  final List<String> _examples = [];
  bool _saving = false;

  @override
  void dispose() {
    _enCtrl.dispose();
    _trCtrl.dispose();
    _noteCtrl.dispose();
    _exampleCtrl.dispose();
    _tagCtrl.dispose();
    super.dispose();
  }

  void _addTag() {
    final tag = _tagCtrl.text.trim();
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
        _tagCtrl.clear();
      });
    }
  }

  void _addExample() {
    final ex = _exampleCtrl.text.trim();
    if (ex.isNotEmpty) {
      setState(() {
        _examples.add(ex);
        _exampleCtrl.clear();
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final entry = WordEntry(
      id: const Uuid().v4(),
      english: _enCtrl.text.trim(),
      turkish: _trCtrl.text.trim(),
      notes: _noteCtrl.text.trim(),
      tags: _tags,
      examples: _examples,
      createdAt: DateTime.now(),
    );

    await WordBox.add(entry);

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Yeni Kelime'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: TextButton(
              onPressed: _saving ? null : _save,
              child: Text(
                _saving ? '...' : 'Kaydet',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Temel Bilgiler', style: theme.textTheme.titleSmall?.copyWith(color: cs.primary, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _enCtrl,
                label: 'English Word',
                hint: 'e.g. Serendipity',
                validator: (v) => v!.isEmpty ? 'Boş bırakılamaz' : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _trCtrl,
                label: 'Türkçe Karşılığı',
                hint: 'ör. Beklenmedik güzel keşif',
                validator: (v) => v!.isEmpty ? 'Boş bırakılamaz' : null,
              ),
              const SizedBox(height: 32),
              
              Text('Ek Detaylar (Opsiyonel)', style: theme.textTheme.titleSmall?.copyWith(color: cs.primary, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _noteCtrl,
                label: 'Notlar',
                hint: 'Kelime hakkında küçük bir not...',
                maxLines: 2,
              ),
              const SizedBox(height: 24),

              // Tags
              Row(
                children: [
                   Expanded(
                     child: _buildTextField(
                       controller: _tagCtrl,
                       label: 'Etiketler',
                       hint: 'ör. Akademik, Fiil...',
                       onSubmitted: (_) => _addTag(),
                     ),
                   ),
                   const SizedBox(width: 8),
                   IconButton.filledTonal(
                     onPressed: _addTag,
                     icon: const Icon(Icons.add),
                   ),
                ],
              ),
              if (_tags.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: _tags.map((tag) => Chip(
                    label: Text(tag),
                    onDeleted: () => setState(() => _tags.remove(tag)),
                    deleteIcon: const Icon(Icons.close, size: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  )).toList(),
                ),
              ],
              const SizedBox(height: 24),

              // Examples
              Row(
                children: [
                   Expanded(
                     child: _buildTextField(
                       controller: _exampleCtrl,
                       label: 'Örnek Cümle',
                       hint: 'Cümle içinde kullanımı...',
                       onSubmitted: (_) => _addExample(),
                     ),
                   ),
                   const SizedBox(width: 8),
                   IconButton.filledTonal(
                     onPressed: _addExample,
                     icon: const Icon(Icons.add_comment_rounded),
                   ),
                ],
              ),
              if (_examples.isNotEmpty) ...[
                const SizedBox(height: 12),
                ..._examples.map((ex) => Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cs.surfaceVariant.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(child: Text('"$ex"', style: theme.textTheme.bodyMedium)),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => setState(() => _examples.remove(ex)),
                          child: Icon(Icons.remove_circle_outline, color: cs.error, size: 20),
                        ),
                      ],
                    ),
                  ),
                )),
              ],
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    int maxLines = 1,
    String? Function(String?)? validator,
    void Function(String)? onSubmitted,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: maxLines > 1,
      ),
      validator: validator,
      onFieldSubmitted: onSubmitted,
    );
  }
}