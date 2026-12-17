// ignore: deprecated_member_use
import 'package:flutter/material.dart';

void main() {
  runApp(const NutrioApp());
}

class NutrioApp extends StatelessWidget {
  const NutrioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nutrio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F8F4),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF287A5A),
          surface: const Color(0xFFF7F8F4),
        ),
        fontFamily: 'Roboto',
      ),
      home: const NutritionHomePage(),
    );
  }
}

class Meal {
  const Meal({required this.name, required this.calories, required this.time});

  final String name;
  final int calories;
  final String time;
}

class NutritionHomePage extends StatefulWidget {
  const NutritionHomePage({super.key});

  @override
  State<NutritionHomePage> createState() => _NutritionHomePageState();
}

class _NutritionHomePageState extends State<NutritionHomePage> {
  static const _dailyTarget = 2000;
  final List<Meal> _meals = [
    const Meal(name: 'Nonushta', calories: 420, time: '08:30'),
    const Meal(name: 'Tushlik', calories: 610, time: '13:10'),
  ];

  int get _consumed => _meals.fold(0, (total, meal) => total + meal.calories);
  int get _remaining {
    final remaining = _dailyTarget - _consumed;
    return remaining > 0 ? remaining : 0;
  }

  Future<void> _addMeal() async {
    final nameController = TextEditingController();
    final caloriesController = TextEditingController();
    String? error;
    final meal = await showDialog<Meal>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Ovqat qo‘shish'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Taom nomi',
                  hintText: 'Masalan, tuxum va non',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: caloriesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Kaloriya (taxminiy)',
                  suffixText: 'kkal',
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(
                  error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Bekor qilish'),
            ),
            FilledButton(
              onPressed: () {
                final name = nameController.text.trim();
                final calories = int.tryParse(caloriesController.text.trim());
                if (name.isEmpty || calories == null || calories <= 0) {
                  setDialogState(
                    () => error = 'Taom nomi va musbat kaloriya miqdorini kiriting.',
                  );
                  return;
                }
                final now = TimeOfDay.now();
                Navigator.pop(
                  context,
                  Meal(
                    name: name,
                    calories: calories,
                    time:
                        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
                  ),
                );
              },
              child: const Text('Qo‘shish'),
            ),
          ],
        ),
      ),
    );
    nameController.dispose();
    caloriesController.dispose();

    if (meal != null && mounted) {
      setState(() => _meals.insert(0, meal));
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_consumed / _dailyTarget).clamp(0.0, 1.0).toDouble();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Row(
          children: [
            Icon(Icons.eco_rounded, color: Color(0xFF287A5A)),
            SizedBox(width: 8),
            Text(
              'nutrio',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -1),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Profil',
            onPressed: () {},
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Text(
              'Bugungi holat',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
            ),
            const SizedBox(height: 5),
            Text(
              'Kichik qadamlar ham ahamiyatli.',
              style: TextStyle(color: Colors.blueGrey.shade600),
            ),
            const SizedBox(height: 20),
            _DailySummaryCard(
              consumed: _consumed,
              target: _dailyTarget,
              remaining: _remaining,
              progress: progress,
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Ovqatlar',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                TextButton.icon(
                  onPressed: _addMeal,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Qo‘shish'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            if (_meals.isEmpty)
              const _EmptyMealsCard()
            else
              ..._meals.map((meal) => _MealTile(meal: meal)),
            const SizedBox(height: 18),
            const _GentleReminderCard(),
            const SizedBox(height: 16),
            Text(
              'Kaloriya qiymatlari taxminiy. Bu ilova tibbiy maslahat o‘rnini bosmaydi.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.blueGrey.shade500,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addMeal,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Ovqat qo‘shish'),
      ),
    );
  }
}

class _DailySummaryCard extends StatelessWidget {
  const _DailySummaryCard({
    required this.consumed,
    required this.target,
    required this.remaining,
    required this.progress,
  });

  final int consumed;
  final int target;
  final int remaining;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [Color(0xFF216D50), Color(0xFF338665)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2E216D50),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'KUNLIK KALORIYA',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$consumed',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 42,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(left: 7, bottom: 4),
                child: Text('kkal iste’mol qilindi',
                    style: TextStyle(color: Colors.white70)),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 9,
              backgroundColor: const Color(0x38FFFFFF),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFD5F28C)),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Maqsad: $target kkal',
                  style: const TextStyle(color: Colors.white70)),
              Text(
                '$remaining qoldi',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MealTile extends StatelessWidget {
  const _MealTile({required this.meal});

  final Meal meal;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF4ED),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.restaurant_rounded, color: Color(0xFF287A5A)),
        ),
        title: Text(meal.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(meal.time),
        trailing: Text(
          '${meal.calories} kkal',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF287A5A),
          ),
        ),
      ),
    );
  }
}

class _EmptyMealsCard extends StatelessWidget {
  const _EmptyMealsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Text(
        'Hozircha ovqat kiritilmadi. Istasangiz, birinchi taomingizni qo‘shing.',
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _GentleReminderCard extends StatelessWidget {
  const _GentleReminderCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F2E7),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline_rounded, color: Color(0xFF687942)),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Bugun yeganlaringizni qayd eting. Kiritilmagan ovqatlar kunlik hisobni o‘zgartirishi mumkin.',
              style: TextStyle(height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
