import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const LearnEnglishApp());
}

class LearnEnglishApp extends StatelessWidget {
  const LearnEnglishApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Learn English with Abdo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  void _goHome(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [scheme.primary, scheme.primaryContainer],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.school_rounded, size: 88, color: scheme.onPrimary),
                const SizedBox(height: 20),
                Text(
                  'Learn English with Abdo',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'by Yahiaoui Mohamed Abdelrahman',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 36),
                FilledButton.tonal(
                  onPressed: () => _goHome(context),
                  child: const Text('دخول للتطبيق'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WordItem {
  final String en;
  final String ar;
  final String category;
  const WordItem(this.en, this.ar, this.category);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<WordItem> allWords = [
    WordItem('Apple', 'تفاح', 'فواكه وخضار'),
    WordItem('Banana', 'موز', 'فواكه وخضار'),
    WordItem('Orange', 'برتقال', 'فواكه وخضار'),
    WordItem('Strawberry', 'فراولة', 'فواكه وخضار'),
    WordItem('Grapes', 'عنب', 'فواكه وخضار'),
    WordItem('Potato', 'بطاطا', 'فواكه وخضار'),
    WordItem('Tomato', 'طماطم', 'فواكه وخضار'),
    WordItem('Onion', 'بصل', 'فواكه وخضار'),
    WordItem('Carrot', 'جزر', 'فواكه وخضار'),
    WordItem('Bread', 'خبز', 'طعام ومشروبات'),
    WordItem('Water', 'ماء', 'طعام ومشروبات'),
    WordItem('Milk', 'حليب', 'طعام ومشروبات'),
    WordItem('Tea', 'شاي', 'طعام ومشروبات'),
    WordItem('Coffee', 'قهوة', 'طعام ومشروبات'),
    WordItem('Chicken', 'دجاج', 'طعام ومشروبات'),
    WordItem('Cake', 'كعكة', 'حلويات ومكسرات'),
    WordItem('Chocolate', 'شوكولاتة', 'حلويات ومكسرات'),
    WordItem('Honey', 'عسل', 'حلويات ومكسرات'),
    WordItem('Restaurant', 'مطعم', 'مطعم وطعم'),
    WordItem('Menu', 'قائمة الطعام', 'مطعم وطعم'),
    WordItem('Breakfast', 'فطور', 'مطعم وطعم'),
    WordItem('Accept', 'يقبل', 'أفعال'),
    WordItem('Refuse', 'يرفض', 'أفعال'),
    WordItem('Learn', 'يتعلم', 'أفعال'),
    WordItem('Fast', 'سريع', 'صفات وظروف'),
    WordItem('Carefully', 'بحذر', 'صفات وظروف'),
    WordItem('Sunny', 'مشمس', 'طبيعة وطقس'),
    WordItem('Rainy', 'ممطر', 'طبيعة وطقس'),
  ];

  static const List<String> categories = [
    'الكل',
    'فواكه وخضار',
    'طعام ومشروبات',
    'حلويات ومكسرات',
    'مطعم وطعم',
    'أفعال',
    'صفات وظروف',
    'طبيعة وطقس',
  ];

  String selectedCategory = 'الكل';
  String query = '';
  int cardIndex = 0;
  bool showMeaning = false;
  final Set<String> learned = {};

  int quizScore = 0;
  int quizTotal = 0;
  int quizIndex = 0;
  List<String> quizOptions = [];
  String? quizFeedback;
  final Random _rng = Random();

  List<WordItem> get filteredWords {
    final q = query.trim().toLowerCase();
    return allWords.where((w) {
      final catOk = selectedCategory == 'الكل' || w.category == selectedCategory;
      if (!catOk) return false;
      if (q.isEmpty) return true;
      return w.en.toLowerCase().contains(q) || w.ar.contains(q);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _prepareQuiz(0);
  }

  void _prepareQuiz(int idx) {
    final pool = filteredWords;
    if (pool.isEmpty) {
      quizOptions = [];
      return;
    }
    final safeIdx = idx % pool.length;
    final current = pool[safeIdx];
    final distractors = allWords
        .where((w) => w.ar != current.ar)
        .map((w) => w.ar)
        .toSet()
        .toList()
      ..shuffle(_rng);
    quizIndex = safeIdx;
    quizOptions = [current.ar, ...distractors.take(3)]..shuffle(_rng);
  }

  void _checkAnswer(String opt) {
    final pool = filteredWords;
    if (pool.isEmpty) return;
    final current = pool[quizIndex % pool.length];
    final ok = opt == current.ar;
    setState(() {
      quizTotal++;
      if (ok) {
        quizScore++;
        quizFeedback = 'صحيح! ${current.en} = ${current.ar}';
      } else {
        quizFeedback = 'خطأ، الصحيحة: ${current.ar}';
      }
      _prepareQuiz(quizIndex + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final pool = filteredWords;
    final currentCard = pool.isEmpty ? null : pool[cardIndex % pool.length];

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Learn English with Abdo (${learned.length}/${allWords.length})'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.style), text: 'البطاقات'),
              Tab(icon: Icon(Icons.quiz), text: 'كويز'),
              Tab(icon: Icon(Icons.list), text: 'القاموس'),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'ابحث بالإنجليزية أو العربية...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (val) {
                  setState(() {
                    query = val;
                    cardIndex = 0;
                    showMeaning = false;
                    quizFeedback = null;
                    _prepareQuiz(0);
                  });
                },
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final cat = categories[i];
                  return ChoiceChip(
                    label: Text(cat),
                    selected: cat == selectedCategory,
                    onSelected: (_) {
                      setState(() {
                        selectedCategory = cat;
                        cardIndex = 0;
                        showMeaning = false;
                        quizFeedback = null;
                        _prepareQuiz(0);
                      });
                    },
                  );
                },
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  currentCard == null
                      ? const Center(child: Text('ما كاين حتى كلمة مطابقة'))
                      : Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${currentCard.category} • ${(cardIndex % pool.length) + 1}/${pool.length}',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Column(
                                      children: [
                                        Text(
                                          currentCard.en,
                                          style: Theme.of(context).textTheme.headlineMedium,
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 14),
                                        Text(
                                          showMeaning ? currentCard.ar : 'اضغط إظهار المعنى',
                                          style: Theme.of(context).textTheme.titleLarge,
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                alignment: WrapAlignment.center,
                                children: [
                                  FilledButton(
                                    onPressed: () => setState(() => showMeaning = !showMeaning),
                                    child: Text(showMeaning ? 'إخفاء' : 'إظهار المعنى'),
                                  ),
                                  OutlinedButton(
                                    onPressed: () => setState(() => learned.add(currentCard.en)),
                                    child: Text(
                                      learned.contains(currentCard.en) ? 'محفوظة ✓' : 'حفظت الكلمة',
                                    ),
                                  ),
                                  FilledButton.tonal(
                                    onPressed: () => setState(() {
                                      cardIndex = (cardIndex + 1) % pool.length;
                                      showMeaning = false;
                                    }),
                                    child: const Text('التالية'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                  pool.isEmpty
                      ? const Center(child: Text('ما كاين حتى سؤال'))
                      : Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'النقاط: $quizScore / $quizTotal',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'ما معنى: ${pool[quizIndex % pool.length].en}؟',
                                style: Theme.of(context).textTheme.headlineSmall,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 20),
                              ...quizOptions.map(
                                (opt) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: () => _checkAnswer(opt),
                                      child: Text(opt),
                                    ),
                                  ),
                                ),
                              ),
                              if (quizFeedback != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: Text(
                                    quizFeedback!,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                            ],
                          ),
                        ),
                  ListView.separated(
                    itemCount: pool.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final w = pool[i];
                      final isLearned = learned.contains(w.en);
                      return ListTile(
                        title: Text(w.en),
                        subtitle: Text('${w.ar} • ${w.category}'),
                        trailing: IconButton(
                          icon: Icon(
                            isLearned ? Icons.check_circle : Icons.radio_button_unchecked,
                            color: isLearned ? Colors.green : null,
                          ),
                          onPressed: () => setState(() {
                            if (isLearned) {
                              learned.remove(w.en);
                            } else {
                              learned.add(w.en);
                            }
                          }),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
