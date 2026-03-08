import 'package:flutter/material.dart';
import '../data/word_box.dart';
import '../models/word_entry.dart';
import '../widgets/word_tile.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _visibleMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _selectedDay = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

  Map<DateTime, List<WordEntry>> _groupedByDay = {};

  @override
  void initState() {
    super.initState();
    _rebuildGroups();
  }

  DateTime _dayKey(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  void _rebuildGroups() {
    final all = WordBox.getAll();
    final map = <DateTime, List<WordEntry>>{};

    for (final w in all) {
      final k = _dayKey(w.createdAt);
      map.putIfAbsent(k, () => []);
      map[k]!.add(w);
    }

    setState(() {
      _groupedByDay = map;
    });
  }

  int _daysInMonth(DateTime month) {
    final nextMonth = DateTime(month.year, month.month + 1, 1);
    return nextMonth.subtract(const Duration(days: 1)).day;
  }

  int _leadingEmptyCells(DateTime month) {
    final firstWeekday = DateTime(month.year, month.month, 1).weekday;
    return firstWeekday - 1;
  }

  String _monthTitle(DateTime month) {
    const monthsTr = [
      'Ocak','Şubat','Mart','Nisan','Mayıs','Haziran',
      'Temmuz','Ağustos','Eylül','Ekim','Kasım','Aralık'
    ];
    return '${monthsTr[month.month - 1]} ${month.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final days = _daysInMonth(_visibleMonth);
    final leading = _leadingEmptyCells(_visibleMonth);

    final cells = <Widget>[];
    const weekdayLabels = ['Pzt','Sal','Çar','Per','Cum','Cmt','Paz'];

    for (int i = 0; i < leading; i++) {
      cells.add(const SizedBox.shrink());
    }

    for (int day = 1; day <= days; day++) {
      final date = DateTime(_visibleMonth.year, _visibleMonth.month, day);
      final key = _dayKey(date);

      final words = _groupedByDay[key] ?? [];
      final isSelected = _dayKey(_selectedDay) == key;
      final isToday = _dayKey(DateTime.now()) == key;

      cells.add(
        _DayCell(
          day: day,
          count: words.length,
          isSelected: isSelected,
          isToday: isToday,
          onTap: () => setState(() => _selectedDay = date),
        ),
      );
    }

    final selectedWords = _groupedByDay[_dayKey(_selectedDay)] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Öğrenme Takvimi'),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _visibleMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
                _selectedDay = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
              });
            },
            icon: const Icon(Icons.today_rounded),
            tooltip: 'Bugüne Git',
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  // Month Switcher
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton.filledTonal(
                        onPressed: () => setState(() => _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month - 1, 1)),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Text(_monthTitle(_visibleMonth), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      IconButton.filledTonal(
                        onPressed: () => setState(() => _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1, 1)),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Weekday labels
                  Row(
                    children: weekdayLabels.map((l) => Expanded(
                      child: Center(child: Text(l, style: theme.textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant, fontWeight: FontWeight.bold))),
                    )).toList(),
                  ),
                  const SizedBox(height: 8),
                  // Grid
                  GridView.count(
                    crossAxisCount: 7,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    children: cells,
                  ),
                ],
              ),
            ),
          ),
          
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Text(
                '${_selectedDay.day} ${_monthTitle(_selectedDay).split(" ")[0]} için Kelimeler',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ),

          if (selectedWords.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Text('Bu günde eklenen kelime yok.', style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: WordTile(
                      entry: selectedWords[index],
                      onDelete: () async {
                        await WordBox.remove(selectedWords[index].id);
                        _rebuildGroups();
                      },
                    ),
                  ),
                  childCount: selectedWords.length,
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  final int day;
  final int count;
  final bool isSelected;
  final bool isToday;
  final VoidCallback onTap;

  const _DayCell({
    required this.day,
    required this.count,
    required this.isSelected,
    required this.isToday,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    Color bgColor = Colors.transparent;
    Color textColor = cs.onSurface;

    if (isSelected) {
      bgColor = cs.primary;
      textColor = cs.onPrimary;
    } else if (isToday) {
      bgColor = cs.primaryContainer.withOpacity(0.5);
      textColor = cs.primary;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: isToday && !isSelected ? Border.all(color: cs.primary.withOpacity(0.5)) : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$day',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: isSelected || isToday ? FontWeight.bold : FontWeight.normal,
                color: textColor,
              ),
            ),
            if (count > 0 && !isSelected)
              Container(
                margin: const EdgeInsets.only(top: 2),
                width: 4,
                height: 4,
                decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
              )
            else if (count > 0 && isSelected)
               Text(
                '$count',
                style: theme.textTheme.labelSmall?.copyWith(color: textColor, fontSize: 8),
              ),
          ],
        ),
      ),
    );
  }
}