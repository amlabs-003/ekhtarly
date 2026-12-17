import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_state.dart';
import 'wheel.dart';

late AppState app;
final Random _random = Random();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  app = AppState(prefs);
  runApp(const EkhtarlyApp());
}

class EkhtarlyApp extends StatelessWidget {
  const EkhtarlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: app,
      builder: (context, _) {
        final seed = const Color(0xFF6D28D9);
        return MaterialApp(
          title: 'اختارلي',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: seed),
            scaffoldBackgroundColor: const Color(0xFFFFF7ED),
            fontFamily: 'Roboto',
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: seed,
              brightness: Brightness.dark,
            ),
          ),
          themeMode: app.darkMode ? ThemeMode.dark : ThemeMode.light,
          // The whole app is Egyptian Arabic, right-to-left.
          builder: (context, child) =>
              Directionality(textDirection: TextDirection.rtl, child: child!),
          home: const HomeScreen(),
        );
      },
    );
  }
}

void _push(BuildContext context, Widget screen) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
}

Future<void> _shareResult(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('اتنسخت النتيجة، الصقها في واتساب أو أي حتة 📋'),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Home
// ---------------------------------------------------------------------------

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final presets = presetLists();
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'اختارلي 🎡',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24),
        ),
        actions: [
          AnimatedBuilder(
            animation: app,
            builder: (context, _) => IconButton(
              tooltip: app.darkMode ? 'الوضع النهاري' : 'الوضع الليلي',
              icon: Icon(app.darkMode ? Icons.light_mode : Icons.dark_mode),
              onPressed: () => app.setDarkMode(!app.darkMode),
            ),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: app,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'مش عارف تختار؟ سيبها عليا 😄',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 14),
              _DailyBanner(),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.25,
                children: [
                  for (final list in presets)
                    _CategoryCard(
                      emoji: list.emoji,
                      title: list.title,
                      subtitle: '${list.items.length} اختيارات',
                      onTap: () => _push(context, WheelScreen(list: list)),
                    ),
                  _CategoryCard(
                    emoji: '💸',
                    title: 'مين يدفع؟',
                    subtitle: 'حسم عادل بين الصحاب',
                    onTap: () => _push(context, const WhoPaysScreen()),
                  ),
                  _CategoryCard(
                    emoji: '💀',
                    title: 'وضع الإقصاء',
                    subtitle: 'آخر واحد واقف يكسب',
                    onTap: () => _push(context, const EliminationScreen()),
                  ),
                  _CategoryCard(
                    emoji: '⚽',
                    title: 'تقسيم فرق',
                    subtitle: 'فريقين متوازنين',
                    onTap: () => _push(context, const TeamsScreen()),
                  ),
                  _CategoryCard(
                    emoji: '🪙',
                    title: 'عملة ونرد',
                    subtitle: 'حسم سريع',
                    onTap: () => _push(context, const QuickModesScreen()),
                  ),
                  _CategoryCard(
                    emoji: '📋',
                    title: 'قوائمي',
                    subtitle: '${app.customLists.length} قائمة خاصة',
                    onTap: () => _push(context, const MyListsScreen()),
                  ),
                  _CategoryCard(
                    emoji: '📊',
                    title: 'إحصائياتي',
                    subtitle: '${app.totalDecisions} قرار اتحسم',
                    onTap: () => _push(context, const StatsScreen()),
                  ),
                  _CategoryCard(
                    emoji: '🔥',
                    title: 'قرار اليوم',
                    subtitle: 'سلسلة ${app.streak} يوم',
                    onTap: () => _push(context, const DailyScreen()),
                  ),
                  _CategoryCard(
                    emoji: '🎨',
                    title: 'الثيمات',
                    subtitle: app.theme.name,
                    onTap: () => _push(context, const ThemesScreen()),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DailyBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFFF97316),
      child: ListTile(
        leading: const Text('🔥', style: TextStyle(fontSize: 28)),
        title: Text(
          'تحدي النهاردة: ${app.todayChallenge}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          app.challengeDoneToday
              ? 'خلصته، برافو عليك ✅'
              : 'سلسلتك ${app.streak} يوم، متكسرهاش',
          style: const TextStyle(color: Colors.white70),
        ),
        trailing: const Icon(Icons.chevron_left, color: Colors.white),
        onTap: () => _push(context, const DailyScreen()),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 34)),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Spinning wheel
// ---------------------------------------------------------------------------

class WheelScreen extends StatefulWidget {
  const WheelScreen({super.key, required this.list});

  final DecisionList list;

  @override
  State<WheelScreen> createState() => _WheelScreenState();
}

class _WheelScreenState extends State<WheelScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _rotation = 0;
  double _from = 0;
  double _to = 0;
  bool _spinning = false;
  String? _result;
  final Set<int> _picked = {}; // for no-repeat mode

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 4200),
        )..addListener(() {
          final t = Curves.easeOutQuart.transform(_controller.value);
          setState(() => _rotation = _from + (_to - _from) * t);
        });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _spin() {
    final items = widget.list.items;
    if (_spinning || items.length < 2) return;

    var available = List.generate(
      items.length,
      (i) => i,
    ).where((i) => !app.noRepeat || !_picked.contains(i)).toList();
    if (available.isEmpty) {
      _picked.clear();
      available = List.generate(items.length, (i) => i);
    }
    final winner = available[_random.nextInt(available.length)];
    final sweep = 2 * pi / items.length;
    // Final rotation so the winner segment's centre sits under the pointer.
    final targetMod = -(winner * sweep + sweep / 2);
    final currentMod = _rotation % (2 * pi);
    var delta = (targetMod - currentMod) % (2 * pi);
    if (delta < 0) delta += 2 * pi;

    _from = _rotation;
    _to = _rotation + 5 * 2 * pi + delta;
    setState(() {
      _spinning = true;
      _result = null;
    });
    _controller.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      setState(() {
        _spinning = false;
        _result = items[winner];
        if (app.noRepeat) _picked.add(winner);
      });
      app.recordDecision(widget.list.title, items[winner]);
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.list.items;
    return Scaffold(
      appBar: AppBar(title: Text('${widget.list.emoji} ${widget.list.title}')),
      body: AnimatedBuilder(
        animation: app,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: DecisionWheel(
                items: items,
                colors: app.theme.colors,
                rotation: _rotation,
                size: min(MediaQuery.of(context).size.width - 48, 340),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                _spinning
                    ? 'العجلة بتلف...'
                    : (_result ?? 'دوس وسيب العجلة تقرر'),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var i = 0; i < items.length; i++)
                  Chip(
                    label: Text(items[i]),
                    backgroundColor: _picked.contains(i)
                        ? Colors.grey.shade300
                        : null,
                  ),
              ],
            ),
            SwitchListTile(
              title: const Text('من غير تكرار'),
              subtitle: const Text('اللي طلع ميطلعش تاني لحد ما الكل يطلع'),
              value: app.noRepeat,
              onChanged: app.setNoRepeat,
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _spinning ? null : _spin,
              icon: const Text('🎡'),
              label: Text(
                _spinning ? 'بتلف...' : 'لف العجلة',
                style: const TextStyle(fontSize: 18),
              ),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            if (_result != null) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _shareResult(
                  context,
                  'القرار طلع: $_result 🎉\nالقرار مش قراري، العجلة قالت كده 🎡 #اختارلي',
                ),
                icon: const Icon(Icons.share),
                label: const Text('شارك النتيجة'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Who pays
// ---------------------------------------------------------------------------

class WhoPaysScreen extends StatefulWidget {
  const WhoPaysScreen({super.key});

  @override
  State<WhoPaysScreen> createState() => _WhoPaysScreenState();
}

class _WhoPaysScreenState extends State<WhoPaysScreen> {
  bool _fairness = true;
  bool _picking = false;
  String? _displayName;
  Person? _winner;
  bool _recorded = false;
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Person _weightedPick() {
    final people = app.people;
    if (!_fairness) return people[_random.nextInt(people.length)];
    // Fairness: fewer past payments => higher chance.
    final weights = people.map((p) => 1.0 / (p.paid + 1)).toList();
    final total = weights.reduce((a, b) => a + b);
    var roll = _random.nextDouble() * total;
    for (var i = 0; i < people.length; i++) {
      roll -= weights[i];
      if (roll <= 0) return people[i];
    }
    return people.last;
  }

  Future<void> _pick() async {
    if (_picking || app.people.length < 2) return;
    setState(() {
      _picking = true;
      _winner = null;
      _recorded = false;
    });
    // Shuffle names quickly, slowing down, for suspense.
    for (var i = 0; i < 18; i++) {
      if (!mounted) return;
      setState(
        () =>
            _displayName = app.people[_random.nextInt(app.people.length)].name,
      );
      await Future.delayed(Duration(milliseconds: 60 + i * 22));
    }
    final winner = _weightedPick();
    if (!mounted) return;
    setState(() {
      _picking = false;
      _winner = winner;
      _displayName = winner.name;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('💸 مين يدفع؟')),
      body: AnimatedBuilder(
        animation: app,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'العدالة أولًا، محدش يتدبس كل مرة ⚖️',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < app.people.length; i++)
              Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Text('🧑')),
                  title: Text(
                    app.people[i].name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    app.people[i].paid == 0
                        ? 'لسه مدفعش'
                        : 'دفع ${app.people[i].paid} مرة',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: app.people.length > 2
                        ? () => app.removePerson(i)
                        : null,
                  ),
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      hintText: 'ضيف اسم جديد...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: _addName,
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => _addName(_nameController.text),
                  child: const Text('ضيف'),
                ),
              ],
            ),
            SwitchListTile(
              title: const Text('وضع العدالة'),
              subtitle: const Text('اللي دفع أقل فرصته أكبر'),
              value: _fairness,
              onChanged: (v) => setState(() => _fairness = v),
            ),
            if (_displayName != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    _picking ? _displayName! : 'اللي هيدفع: $_displayName 💸',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ),
            FilledButton(
              onPressed: _picking ? null : _pick,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.green.shade600,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                _picking ? 'بيختار...' : 'اختار اللي هيدفع',
                style: const TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
            if (_winner != null && !_recorded) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                icon: const Icon(Icons.check),
                label: Text('${_winner!.name} دفع خلاص، سجلها'),
                onPressed: () {
                  app.recordPayment(_winner!);
                  app.recordDecision('مين يدفع؟', _winner!.name);
                  setState(() => _recorded = true);
                },
              ),
            ],
            if (_winner != null) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                icon: const Icon(Icons.share),
                label: const Text('شارك النتيجة'),
                onPressed: () => _shareResult(
                  context,
                  'اللي هيدفع النهاردة: ${_winner!.name} 💸\nالقرار مش قراري، اختارلي قال كده 🎡',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _addName(String value) {
    final name = value.trim();
    if (name.isEmpty) return;
    app.addPerson(name);
    _nameController.clear();
  }
}

// ---------------------------------------------------------------------------
// Elimination mode
// ---------------------------------------------------------------------------

class EliminationScreen extends StatefulWidget {
  const EliminationScreen({super.key});

  @override
  State<EliminationScreen> createState() => _EliminationScreenState();
}

class _EliminationScreenState extends State<EliminationScreen> {
  late DecisionList _list;
  late List<String> _alive;
  String? _message;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _list = presetLists().first;
    _reset();
  }

  void _reset() {
    _alive = [..._list.items];
    _message = '${_alive.length} اختيارات لسه عايشة';
  }

  Future<void> _eliminate() async {
    if (_busy) return;
    if (_alive.length <= 1) {
      setState(_reset);
      return;
    }
    setState(() => _busy = true);
    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    final gone = _alive.removeAt(_random.nextInt(_alive.length));
    setState(() {
      _busy = false;
      if (_alive.length == 1) {
        _message = 'القرار النهائي: ${_alive.first} 🎉';
        app.recordDecision('وضع الإقصاء (${_list.title})', _alive.first);
      } else {
        _message = 'طار $gone! فاضل ${_alive.length}';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final allLists = [...presetLists(), ...app.customLists];
    return Scaffold(
      appBar: AppBar(title: const Text('💀 وضع الإقصاء')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'كل ضغطة تشيل اختيار، لحد ما يفضل واحد بس 🔥',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<DecisionList>(
            initialValue: _list,
            decoration: const InputDecoration(
              labelText: 'اختار القائمة',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final l in allLists)
                DropdownMenuItem(
                  value: l,
                  child: Text('${l.emoji} ${l.title}'),
                ),
            ],
            onChanged: (l) {
              if (l == null) return;
              setState(() {
                _list = l;
                _reset();
              });
            },
          ),
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in _list.items)
                Chip(
                  label: Text(
                    item,
                    style: TextStyle(
                      decoration: _alive.contains(item)
                          ? null
                          : TextDecoration.lineThrough,
                      color: _alive.contains(item) ? null : Colors.grey,
                      fontWeight: _alive.length == 1 && _alive.first == item
                          ? FontWeight.w900
                          : null,
                    ),
                  ),
                  backgroundColor: _alive.length == 1 && _alive.first == item
                      ? Colors.green.shade200
                      : (_alive.contains(item) ? null : Colors.grey.shade200),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              _message ?? '',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _eliminate,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(
              _alive.length <= 1 ? 'العب من جديد' : 'اقصي واحد 💀',
              style: const TextStyle(fontSize: 18, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Team split
// ---------------------------------------------------------------------------

class TeamsScreen extends StatefulWidget {
  const TeamsScreen({super.key});

  @override
  State<TeamsScreen> createState() => _TeamsScreenState();
}

class _TeamsScreenState extends State<TeamsScreen> {
  final _controller = TextEditingController();
  List<String> _teamA = [];
  List<String> _teamB = [];

  @override
  void initState() {
    super.initState();
    _controller.text = app.people.map((p) => p.name).join('\n');
    _split();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _split() {
    final names =
        _controller.text
            .split('\n')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList()
          ..shuffle(_random);
    setState(() {
      _teamA = names.take((names.length / 2).ceil()).toList();
      _teamB = names.skip((names.length / 2).ceil()).toList();
    });
  }

  Widget _teamCard(String title, List<String> members, List<Color> colors) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            members.isEmpty ? '—' : members.join(' • '),
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('⚽ تقسيم فرق')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'اكتب كل اسم في سطر، والتطبيق يقسمهم فريقين',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLines: 6,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'عبدالله\nكريم\nيوسف\nعمر',
            ),
          ),
          const SizedBox(height: 16),
          _teamCard('🔵 الفريق الأزرق', _teamA, [
            Colors.blue.shade700,
            Colors.cyan.shade500,
          ]),
          const SizedBox(height: 12),
          _teamCard('🔴 الفريق الأحمر', _teamB, [
            Colors.red.shade700,
            Colors.orange.shade500,
          ]),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () {
              _split();
              app.recordDecision(
                'تقسيم فرق',
                'أزرق: ${_teamA.join('، ')} | أحمر: ${_teamB.join('، ')}',
              );
            },
            icon: const Icon(Icons.shuffle),
            label: const Text('قسّم من جديد', style: TextStyle(fontSize: 18)),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.green.shade600,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            icon: const Icon(Icons.share),
            label: const Text('شارك الفرق'),
            onPressed: () => _shareResult(
              context,
              '🔵 الأزرق: ${_teamA.join('، ')}\n🔴 الأحمر: ${_teamB.join('، ')}\nالتقسيمة من اختارلي 🎡',
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Coin flip + dice
// ---------------------------------------------------------------------------

class QuickModesScreen extends StatefulWidget {
  const QuickModesScreen({super.key});

  @override
  State<QuickModesScreen> createState() => _QuickModesScreenState();
}

class _QuickModesScreenState extends State<QuickModesScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flip;
  String _coin = '🪙';
  String _coinLabel = 'ملك ولا كتابة؟';
  int _dice = 6;
  bool _rolling = false;

  static const _diceFaces = ['⚀', '⚁', '⚂', '⚃', '⚄', '⚅'];

  @override
  void initState() {
    super.initState();
    _flip = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  void _flipCoin() {
    if (_flip.isAnimating) return;
    _flip.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      final heads = _random.nextBool();
      setState(() {
        _coin = heads ? '👑' : '✍️';
        _coinLabel = heads ? 'ملك 👑' : 'كتابة ✍️';
      });
      app.recordDecision('عملة معدنية', _coinLabel);
    });
  }

  Future<void> _rollDice() async {
    if (_rolling) return;
    setState(() => _rolling = true);
    for (var i = 0; i < 12; i++) {
      if (!mounted) return;
      setState(() => _dice = 1 + _random.nextInt(6));
      await Future.delayed(const Duration(milliseconds: 70));
    }
    if (!mounted) return;
    setState(() => _rolling = false);
    app.recordDecision('نرد', 'طلع $_dice');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🪙 عملة ونرد')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _flip,
                    builder: (context, child) {
                      final angle = _flip.value * pi * 6;
                      return Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.002)
                          ..rotateX(angle),
                        child: child,
                      );
                    },
                    child: Text(_coin, style: const TextStyle(fontSize: 90)),
                  ),
                  Text(
                    _coinLabel,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: _flipCoin,
                    child: const Text(
                      'ارمي العملة',
                      style: TextStyle(fontSize: 17),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    _diceFaces[_dice - 1],
                    style: const TextStyle(fontSize: 100),
                  ),
                  Text(
                    'طلع $_dice',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: _rolling ? null : _rollDice,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.orange.shade600,
                    ),
                    child: const Text(
                      'ارمي النرد 🎲',
                      style: TextStyle(fontSize: 17, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// My lists + editor
// ---------------------------------------------------------------------------

class MyListsScreen extends StatelessWidget {
  const MyListsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('📋 قوائمي')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _push(context, const ListEditorScreen()),
        icon: const Icon(Icons.add),
        label: const Text('قائمة جديدة'),
      ),
      body: AnimatedBuilder(
        animation: app,
        builder: (context, _) {
          if (app.customLists.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'لسه معملتش قوائم خاصة.\nاعمل قائمة على ذوقك: أكلك المفضل، شلة الكافيه، ألعاب الويك إند...',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final list in app.customLists)
                Card(
                  child: ListTile(
                    leading: Text(
                      list.emoji,
                      style: const TextStyle(fontSize: 28),
                    ),
                    title: Text(
                      list.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('${list.items.length} اختيارات'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () =>
                              _push(context, ListEditorScreen(existing: list)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => app.deleteList(list.id),
                        ),
                      ],
                    ),
                    onTap: () {
                      if (list.items.length >= 2) {
                        _push(context, WheelScreen(list: list));
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('القائمة محتاجة اختيارين على الأقل'),
                          ),
                        );
                      }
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

class ListEditorScreen extends StatefulWidget {
  const ListEditorScreen({super.key, this.existing});

  final DecisionList? existing;

  @override
  State<ListEditorScreen> createState() => _ListEditorScreenState();
}

class _ListEditorScreenState extends State<ListEditorScreen> {
  late final TextEditingController _title;
  late final TextEditingController _emoji;
  late final TextEditingController _items;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.existing?.title ?? '');
    _emoji = TextEditingController(text: widget.existing?.emoji ?? '🎡');
    _items = TextEditingController(
      text: widget.existing?.items.join('\n') ?? '',
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _emoji.dispose();
    _items.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    final items = _items.text
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (title.isEmpty || items.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتب اسم القائمة واختيارين على الأقل')),
      );
      return;
    }
    final emoji = _emoji.text.trim().isEmpty ? '🎡' : _emoji.text.trim();
    if (widget.existing == null) {
      app.addList(
        DecisionList(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: title,
          emoji: emoji,
          items: items,
        ),
      );
    } else {
      app.updateList(
        DecisionList(
          id: widget.existing!.id,
          title: title,
          emoji: emoji,
          items: items,
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'قائمة جديدة' : 'تعديل القائمة'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              SizedBox(
                width: 80,
                child: TextField(
                  controller: _emoji,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24),
                  decoration: const InputDecoration(
                    labelText: 'أيقونة',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _title,
                  decoration: const InputDecoration(
                    labelText: 'اسم القائمة',
                    hintText: 'أكلي المفضل',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _items,
            maxLines: 10,
            decoration: const InputDecoration(
              labelText: 'الاختيارات (كل اختيار في سطر)',
              hintText: 'كشري 🍲\nشاورما 🌯\nبرجر 🍔',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: const Text('احفظ القائمة', style: TextStyle(fontSize: 17)),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Stats
// ---------------------------------------------------------------------------

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('📊 إحصائياتي')),
      body: AnimatedBuilder(
        animation: app,
        builder: (context, _) {
          final counts = app.pickCounts;
          final maxCount = counts.isEmpty ? 1 : counts.first.value;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: ListTile(
                  leading: const Text('🏆', style: TextStyle(fontSize: 30)),
                  title: Text(
                    '${app.totalDecisions} قرار اتحسم',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  subtitle: const Text('العدالة باينة بالأرقام ⚖️'),
                ),
              ),
              if (app.mostPaid != null)
                Card(
                  child: ListTile(
                    leading: const Text('💸', style: TextStyle(fontSize: 28)),
                    title: Text('أكتر واحد دفع: ${app.mostPaid!.name}'),
                    subtitle: Text('دفع ${app.mostPaid!.paid} مرة'),
                  ),
                ),
              const SizedBox(height: 16),
              const Text(
                'أكتر اختيارات طلعت',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              if (counts.isEmpty)
                const Text(
                  'لسه مفيش قرارات، لف العجلة الأول 🎡',
                  style: TextStyle(color: Colors.grey),
                ),
              for (final entry in counts.take(8))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(child: Text(entry.key)),
                          Text('${entry.value} مرة'),
                        ],
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: entry.value / maxCount,
                        minHeight: 9,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
              const Text(
                'آخر القرارات',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              for (final h in app.history.take(20))
                Card(
                  child: ListTile(
                    title: Text(h.result),
                    subtitle: Text(
                      '${h.context} • ${h.at.day}/${h.at.month} ${h.at.hour.toString().padLeft(2, '0')}:${h.at.minute.toString().padLeft(2, '0')}',
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Daily challenge
// ---------------------------------------------------------------------------

class DailyScreen extends StatelessWidget {
  const DailyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🔥 قرار اليوم')),
      body: AnimatedBuilder(
        animation: app,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange.shade600, Colors.red.shade500],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  Text(
                    '${app.streak} 🔥',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 46,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Text(
                    'أيام ورا بعض من القرارات',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Text('🎯', style: TextStyle(fontSize: 30)),
                title: const Text(
                  'تحدي النهاردة',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  app.todayChallenge,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: app.challengeDoneToday
                  ? null
                  : () {
                      app.completeChallenge();
                      app.recordDecision('قرار اليوم', app.todayChallenge);
                    },
              icon: Icon(app.challengeDoneToday ? Icons.check : Icons.flag),
              label: Text(
                app.challengeDoneToday ? 'خلصته النهاردة ✅' : 'نفذت التحدي',
                style: const TextStyle(fontSize: 17),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.orange.shade600,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'كل يوم تحدي جديد، ولو نفذته كل يوم السلسلة تكبر. متكسرهاش 🔥',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Themes
// ---------------------------------------------------------------------------

class ThemesScreen extends StatelessWidget {
  const ThemesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🎨 الثيمات')),
      body: AnimatedBuilder(
        animation: app,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'غيّر ألوان العجلة على مزاجك',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.15,
              children: [
                for (var i = 0; i < kWheelThemes.length; i++)
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: app.themeIndex == i
                          ? BorderSide(
                              color: Theme.of(context).colorScheme.primary,
                              width: 3,
                            )
                          : BorderSide.none,
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => app.setTheme(i),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Mini wheel preview from the theme colours.
                            SizedBox(
                              width: 64,
                              height: 64,
                              child: CustomPaint(
                                painter: WheelPainter(
                                  items: const ['', '', '', '', '', ''],
                                  colors: kWheelThemes[i].colors,
                                  rotation: 0,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '${kWheelThemes[i].emoji} ${kWheelThemes[i].name}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (app.themeIndex == i)
                              const Text(
                                'شغال دلوقتي ✅',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.green,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: SwitchListTile(
                title: const Text('الوضع الليلي 🌙'),
                value: app.darkMode,
                onChanged: app.setDarkMode,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
