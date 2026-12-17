import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A named list of choices the wheel can spin (preset or user-made).
class DecisionList {
  DecisionList({
    required this.id,
    required this.title,
    required this.emoji,
    required this.items,
    this.isPreset = false,
  });

  final String id;
  String title;
  String emoji;
  List<String> items;
  final bool isPreset;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'emoji': emoji,
    'items': items,
  };

  factory DecisionList.fromJson(Map<String, dynamic> json) => DecisionList(
    id: json['id'] as String,
    title: json['title'] as String,
    emoji: json['emoji'] as String? ?? '🎡',
    items: (json['items'] as List).cast<String>(),
  );
}

/// A friend in the "who pays" pool, with how many times they paid.
class Person {
  Person({required this.name, this.paid = 0});

  String name;
  int paid;

  Map<String, dynamic> toJson() => {'name': name, 'paid': paid};

  factory Person.fromJson(Map<String, dynamic> json) =>
      Person(name: json['name'] as String, paid: json['paid'] as int? ?? 0);
}

/// One recorded decision, shown in stats/history.
class HistoryEntry {
  HistoryEntry({required this.context, required this.result, required this.at});

  final String context; // e.g. list title or mode name
  final String result;
  final DateTime at;

  Map<String, dynamic> toJson() => {
    'context': context,
    'result': result,
    'at': at.toIso8601String(),
  };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
    context: json['context'] as String,
    result: json['result'] as String,
    at: DateTime.parse(json['at'] as String),
  );
}

/// Wheel colour themes.
class WheelTheme {
  const WheelTheme(this.name, this.emoji, this.colors);
  final String name;
  final String emoji;
  final List<Color> colors;
}

const List<WheelTheme> kWheelThemes = [
  WheelTheme('كلاسيك', '🎡', [
    Color(0xFFF97316),
    Color(0xFFFACC15),
    Color(0xFF22C55E),
    Color(0xFF06B6D4),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
    Color(0xFFEF4444),
    Color(0xFF3B82F6),
  ]),
  WheelTheme('مجرة', '🌌', [
    Color(0xFF312E81),
    Color(0xFF6D28D9),
    Color(0xFF9333EA),
    Color(0xFFDB2777),
    Color(0xFF1E3A8A),
    Color(0xFF7C3AED),
    Color(0xFFBE185D),
    Color(0xFF4338CA),
  ]),
  WheelTheme('دهبي ملكي', '👑', [
    Color(0xFFF59E0B),
    Color(0xFFB45309),
    Color(0xFFFBBF24),
    Color(0xFF92400E),
    Color(0xFFFDE68A),
    Color(0xFFD97706),
    Color(0xFFFACC15),
    Color(0xFF78350F),
  ]),
  WheelTheme('حلويات', '🍭', [
    Color(0xFFEC4899),
    Color(0xFFF9A8D4),
    Color(0xFFFB923C),
    Color(0xFFFDE68A),
    Color(0xFFA7F3D0),
    Color(0xFF93C5FD),
    Color(0xFFC4B5FD),
    Color(0xFFFCA5A5),
  ]),
  WheelTheme('ملعب', '⚽', [
    Color(0xFF065F46),
    Color(0xFF22C55E),
    Color(0xFF16A34A),
    Color(0xFFBBF7D0),
    Color(0xFF047857),
    Color(0xFF4ADE80),
    Color(0xFF15803D),
    Color(0xFF86EFAC),
  ]),
];

/// Built-in Egyptian-flavoured preset lists.
List<DecisionList> presetLists() => [
  DecisionList(
    id: 'food',
    title: 'ناكل إيه؟',
    emoji: '🍔',
    isPreset: true,
    items: [
      'كشري 🍲',
      'شاورما 🌯',
      'برجر 🍔',
      'بيتزا 🍕',
      'سوشي 🍣',
      'أكل بيتي 🍗',
      'مكرونة 🍝',
      'فراخ مشوية 🍖',
    ],
  ),
  DecisionList(
    id: 'movies',
    title: 'نتفرج على إيه؟',
    emoji: '🎬',
    isPreset: true,
    items: [
      'أكشن 💥',
      'كوميدي 😂',
      'رعب 👻',
      'دراما 🎭',
      'أنيميشن 🐭',
      'خيال علمي 🚀',
      'وثائقي 🌍',
      'مسلسل 📺',
    ],
  ),
  DecisionList(
    id: 'outings',
    title: 'نخرج فين؟',
    emoji: '🌆',
    isPreset: true,
    items: [
      'كافيه ☕',
      'كورنيش 🌊',
      'سينما 🎥',
      'مول 🛍️',
      'حديقة 🌳',
      'بولينج 🎳',
      'بيت واحد فينا 🏠',
      'تمشية 🚶',
    ],
  ),
  DecisionList(
    id: 'punishments',
    title: 'عقاب الخسران',
    emoji: '😈',
    isPreset: true,
    items: [
      'يعمل الشاي ☕',
      'يغسل المواعين 🍽️',
      'يجيب الحلو 🍰',
      'يغني أغنية 🎤',
      'يرقص دقيقة 💃',
      'يعزم على قهوة ☕',
      'يشيل الشنط 🎒',
      'يتصور صورة مضحكة 📸',
    ],
  ),
];

/// Daily challenges, picked deterministically by date.
const List<String> kDailyChallenges = [
  'جرّب أكلة عمرك ما أكلتها',
  'كلّم صاحب بقالك كتير مكلمتوش',
  'امشِ 20 دقيقة من غير موبايل',
  'اعمل حاجة صغيرة لحد من غير ما يعرف',
  'اتعلم كلمة جديدة بلغة تانية',
  'رتب درج واحد بس في أوضتك',
  'اشرب مية كفاية النهاردة',
  'اسمع أغنية من زمن تاني',
  'اكتب 3 حاجات حلوة حصلت النهاردة',
  'جرّب طريق جديد وانت رايح مشوارك',
  'اعزم حد على قهوة',
  'اقفل السوشيال ميديا ساعة كاملة',
  'اتفرج على فيلم من بلد عمرك ما شفت منها حاجة',
  'اعمل أكلة بنفسك من الصفر',
];

/// Central app state, persisted with shared_preferences as JSON.
class AppState extends ChangeNotifier {
  AppState(this._prefs) {
    _load();
  }

  final SharedPreferences _prefs;

  List<DecisionList> customLists = [];
  List<Person> people = [];
  List<HistoryEntry> history = [];
  int themeIndex = 0;
  bool darkMode = false;
  bool noRepeat = true;
  int streak = 0;
  String? lastChallengeDoneDay; // yyyy-MM-dd

  WheelTheme get theme =>
      kWheelThemes[themeIndex.clamp(0, kWheelThemes.length - 1)];
  int get totalDecisions => history.length;

  String get todayKey {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  String get todayChallenge {
    final now = DateTime.now();
    final dayNumber = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(2024, 1, 1)).inDays;
    return kDailyChallenges[dayNumber.abs() % kDailyChallenges.length];
  }

  bool get challengeDoneToday => lastChallengeDoneDay == todayKey;

  /// Most-paid person, or null if nobody paid yet.
  Person? get mostPaid {
    if (people.isEmpty) return null;
    final sorted = [...people]..sort((a, b) => b.paid.compareTo(a.paid));
    return sorted.first.paid == 0 ? null : sorted.first;
  }

  /// Pick counts per result, most frequent first.
  List<MapEntry<String, int>> get pickCounts {
    final counts = <String, int>{};
    for (final h in history) {
      counts[h.result] = (counts[h.result] ?? 0) + 1;
    }
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  void _load() {
    try {
      final listsJson = _prefs.getString('customLists');
      if (listsJson != null) {
        customLists = (jsonDecode(listsJson) as List)
            .map((e) => DecisionList.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      final peopleJson = _prefs.getString('people');
      if (peopleJson != null) {
        people = (jsonDecode(peopleJson) as List)
            .map((e) => Person.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      final historyJson = _prefs.getString('history');
      if (historyJson != null) {
        history = (jsonDecode(historyJson) as List)
            .map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Corrupted storage should never crash the app; start fresh.
    }
    if (people.isEmpty) {
      people = [
        Person(name: 'عبدالله'),
        Person(name: 'كريم'),
        Person(name: 'يوسف'),
        Person(name: 'عمر'),
      ];
    }
    themeIndex = _prefs.getInt('themeIndex') ?? 0;
    darkMode = _prefs.getBool('darkMode') ?? false;
    noRepeat = _prefs.getBool('noRepeat') ?? true;
    streak = _prefs.getInt('streak') ?? 0;
    lastChallengeDoneDay = _prefs.getString('lastChallengeDoneDay');
  }

  Future<void> _save() async {
    await _prefs.setString(
      'customLists',
      jsonEncode(customLists.map((l) => l.toJson()).toList()),
    );
    await _prefs.setString(
      'people',
      jsonEncode(people.map((p) => p.toJson()).toList()),
    );
    await _prefs.setString(
      'history',
      jsonEncode(history.map((h) => h.toJson()).toList()),
    );
    await _prefs.setInt('themeIndex', themeIndex);
    await _prefs.setBool('darkMode', darkMode);
    await _prefs.setBool('noRepeat', noRepeat);
    await _prefs.setInt('streak', streak);
    if (lastChallengeDoneDay != null) {
      await _prefs.setString('lastChallengeDoneDay', lastChallengeDoneDay!);
    }
  }

  void _changed() {
    notifyListeners();
    _save();
  }

  void recordDecision(String context, String result) {
    history.insert(
      0,
      HistoryEntry(context: context, result: result, at: DateTime.now()),
    );
    if (history.length > 200) history = history.sublist(0, 200);
    _changed();
  }

  void addList(DecisionList list) {
    customLists.add(list);
    _changed();
  }

  void updateList(DecisionList list) {
    final i = customLists.indexWhere((l) => l.id == list.id);
    if (i >= 0) customLists[i] = list;
    _changed();
  }

  void deleteList(String id) {
    customLists.removeWhere((l) => l.id == id);
    _changed();
  }

  void addPerson(String name) {
    people.add(Person(name: name));
    _changed();
  }

  void removePerson(int index) {
    people.removeAt(index);
    _changed();
  }

  void recordPayment(Person person) {
    person.paid++;
    _changed();
  }

  void setTheme(int index) {
    themeIndex = index;
    _changed();
  }

  void setDarkMode(bool value) {
    darkMode = value;
    _changed();
  }

  void setNoRepeat(bool value) {
    noRepeat = value;
    _changed();
  }

  void completeChallenge() {
    if (challengeDoneToday) return;
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final yesterdayKey =
        '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
    streak = (lastChallengeDoneDay == yesterdayKey) ? streak + 1 : 1;
    lastChallengeDoneDay = todayKey;
    _changed();
  }
}
