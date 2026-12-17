import 'dart:convert';
import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _avatarEmojis = ['🌱', '🥑', '🍋', '🍓', '🥕', '🍎'];
const _avatarColors = [
  Color(0xFFE5F2DD),
  Color(0xFFFFE6CC),
  Color(0xFFFFE1E5),
  Color(0xFFE4E6FF),
];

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
  const Meal({
    required this.name,
    required this.calories,
    required this.time,
    this.imageBytes,
  });

  final String name;
  final int calories;
  final String time;
  final Uint8List? imageBytes;

  Map<String, Object> toJson() => {
        'name': name,
        'calories': calories,
        'time': time,
      };

  factory Meal.fromJson(Object? value) {
    if (value is! Map<String, dynamic> ||
        value['name'] is! String ||
        value['calories'] is! int ||
        value['time'] is! String) {
      throw const FormatException('Invalid saved meal');
    }
    return Meal(
      name: value['name'] as String,
      calories: value['calories'] as int,
      time: value['time'] as String,
    );
  }
}

class ProfileSettings {
  const ProfileSettings({
    required this.name,
    required this.avatarIndex,
    required this.colorIndex,
  });

  final String name;
  final int avatarIndex;
  final int colorIndex;
}

class NutritionHomePage extends StatefulWidget {
  const NutritionHomePage({super.key});

  @override
  State<NutritionHomePage> createState() => _NutritionHomePageState();
}

class _NutritionHomePageState extends State<NutritionHomePage> {
  static const _dailyTarget = 2000;
  static const _storageKey = 'nutrio.app-state';
  final _imagePicker = ImagePicker();
  final List<Meal> _meals = [];
  String _profileName = '';
  int _avatarIndex = 0;
  int _avatarColorIndex = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  int get _consumed => _meals.fold(0, (total, meal) => total + meal.calories);
  int get _remaining {
    final remaining = _dailyTarget - _consumed;
    return remaining > 0 ? remaining : 0;
  }

  Future<void> _addMeal() async {
    final meal = await showDialog<Meal>(
      context: context,
      builder: (_) => const _AddMealDialog(),
    );

    if (meal != null && mounted) {
      setState(() => _meals.insert(0, meal));
      await _saveData();
    }
  }

  Future<void> _pickMealPhoto(ImageSource source) async {
    try {
      final photo = await _imagePicker.pickImage(
        source: source,
        imageQuality: 75,
        maxWidth: 1400,
      );
      if (photo == null || !mounted) return;

      final bytes = await photo.readAsBytes();
      if (!mounted) return;
      final meal = await showDialog<Meal>(
        context: context,
        builder: (_) => _AddMealDialog(imageBytes: bytes),
      );
      if (meal != null && mounted) {
        setState(() => _meals.insert(0, meal));
        await _saveData();
      }
    } on PlatformException {
      _showMessage('Kamera yoki rasmga kirib bo‘lmadi. Ruxsatlarni tekshiring.');
    }
  }

  Future<void> _deleteMeal(Meal meal) async {
    final index = _meals.indexOf(meal);
    if (index < 0) return;
    setState(() => _meals.removeAt(index));
    await _saveData();
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Ovqat yozuvi o‘chirildi'),
          action: SnackBarAction(
            label: 'Qaytarish',
            onPressed: () async {
              setState(() => _meals.insert(index, meal));
              await _saveData();
            },
          ),
        ),
      );
  }

  Future<void> _editProfile() async {
    final profile = await showModalBottomSheet<ProfileSettings>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ProfileSettingsSheet(
        name: _profileName,
        avatarIndex: _avatarIndex,
        colorIndex: _avatarColorIndex,
      ),
    );
    if (profile == null || !mounted) return;
    setState(() {
      _profileName = profile.name;
      _avatarIndex = profile.avatarIndex;
      _avatarColorIndex = profile.colorIndex;
    });
    await _saveData();
  }

  Future<void> _loadData() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_storageKey);
    String? loadError;
    if (saved != null) {
      try {
        final decoded = jsonDecode(saved);
        if (decoded is! Map<String, dynamic>) {
          throw const FormatException('Invalid saved app state');
        }
        final savedMeals = decoded['meals'];
        if (savedMeals is! List) {
          throw const FormatException('Invalid saved meals');
        }
        final profileName = decoded['profileName'];
        if (profileName != null && profileName is! String) {
          throw const FormatException('Invalid saved profile');
        }
        final meals = savedMeals.map<Meal>(Meal.fromJson).toList();
        _meals.addAll(meals);
        _profileName = profileName as String? ?? '';
        _avatarIndex = _validIndex(
          decoded['avatarIndex'],
          _avatarEmojis.length,
        );
        _avatarColorIndex = _validIndex(
          decoded['avatarColorIndex'],
          _avatarColors.length,
        );
      } on FormatException {
        loadError = 'Saqlangan ma’lumotlarni o‘qib bo‘lmadi.';
      }
    }
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (loadError != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showMessage(loadError!);
      });
    }
  }

  int _validIndex(Object? value, int length) {
    if (value is int && value >= 0 && value < length) return value;
    return 0;
  }

  Future<void> _saveData() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _storageKey,
      jsonEncode({
        'meals': _meals.map((meal) => meal.toJson()).toList(),
        'profileName': _profileName,
        'avatarIndex': _avatarIndex,
        'avatarColorIndex': _avatarColorIndex,
      }),
    );
    if (!saved && mounted) _showMessage('Ma’lumotlarni saqlab bo‘lmadi.');
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_consumed / _dailyTarget).clamp(0.0, 1.0).toDouble();
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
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
            onPressed: _editProfile,
            icon: CircleAvatar(
              backgroundColor: _avatarColors[_avatarColorIndex],
              child: Text(_avatarEmojis[_avatarIndex]),
            ),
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
              _profileName.isEmpty
                  ? 'Kichik qadamlar ham ahamiyatli.'
                  : 'Salom, $_profileName!',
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
            _PhotoCaptureCard(
              onCamera: () => _pickMealPhoto(ImageSource.camera),
              onGallery: () => _pickMealPhoto(ImageSource.gallery),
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
              ..._meals.map(
                (meal) => _MealTile(
                  meal: meal,
                  onDelete: () => _deleteMeal(meal),
                ),
              ),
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

class _PhotoCaptureCard extends StatelessWidget {
  const _PhotoCaptureCard({
    required this.onCamera,
    required this.onGallery,
  });

  final VoidCallback onCamera;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFDCE8DF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.camera_alt_outlined, color: Color(0xFF287A5A)),
              SizedBox(width: 10),
              Text(
                'Taomni suratga olish',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            'Surat hozircha avtomatik tahlil qilinmaydi — taom nomi va kaloriyasini tasdiqlaysiz.',
            style: TextStyle(color: Colors.blueGrey.shade600, height: 1.4),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: onCamera,
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Kamerani ochish'),
              ),
              TextButton.icon(
                onPressed: onGallery,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Galereya'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileSettingsSheet extends StatefulWidget {
  const _ProfileSettingsSheet({
    required this.name,
    required this.avatarIndex,
    required this.colorIndex,
  });

  final String name;
  final int avatarIndex;
  final int colorIndex;

  @override
  State<_ProfileSettingsSheet> createState() => _ProfileSettingsSheetState();
}

class _ProfileSettingsSheetState extends State<_ProfileSettingsSheet> {
  late final TextEditingController _nameController;
  late int _avatarIndex;
  late int _colorIndex;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _avatarIndex = widget.avatarIndex;
    _colorIndex = widget.colorIndex;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Profilni bezash',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              maxLength: 30,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Ismingiz',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 4),
            const Text('Avatar'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              children: List.generate(
                _avatarEmojis.length,
                (index) => InkWell(
                  onTap: () => setState(() => _avatarIndex = index),
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _avatarIndex == index
                            ? const Color(0xFF287A5A)
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: CircleAvatar(
                      backgroundColor: _avatarColors[_colorIndex],
                      child: Text(_avatarEmojis[index]),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text('Avatar rangi'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              children: List.generate(
                _avatarColors.length,
                (index) => InkWell(
                  onTap: () => setState(() => _colorIndex = index),
                  borderRadius: BorderRadius.circular(20),
                  child: CircleAvatar(
                    backgroundColor: _avatarColors[index],
                    child: _colorIndex == index
                        ? const Icon(Icons.check_rounded, color: Color(0xFF287A5A))
                        : null,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(
                  context,
                  ProfileSettings(
                    name: _nameController.text.trim(),
                    avatarIndex: _avatarIndex,
                    colorIndex: _colorIndex,
                  ),
                ),
                child: const Text('Saqlash'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddMealDialog extends StatefulWidget {
  const _AddMealDialog({this.imageBytes});

  final Uint8List? imageBytes;

  @override
  State<_AddMealDialog> createState() => _AddMealDialogState();
}

class _AddMealDialogState extends State<_AddMealDialog> {
  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  void _saveMeal() {
    final name = _nameController.text.trim();
    final calories = int.tryParse(_caloriesController.text.trim());
    if (name.isEmpty || calories == null || calories <= 0) {
      setState(() {
        _error = 'Taom nomi va musbat kaloriya miqdorini kiriting.';
      });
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
        imageBytes: widget.imageBytes,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ovqat qo‘shish'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.imageBytes case final imageBytes?) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.memory(imageBytes, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Rasm faqat shu ilova sessiyasida ko‘rinadi; avtomatik tahlil qilinmaydi.',
                style: TextStyle(
                  color: Colors.blueGrey.shade600,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
            ],
            TextField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Taom nomi',
                hintText: 'Masalan, tuxum va non',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _caloriesController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Kaloriya (taxminiy)',
                suffixText: 'kkal',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Bekor qilish'),
        ),
        FilledButton(
          onPressed: _saveMeal,
          child: const Text('Qo‘shish'),
        ),
      ],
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
  const _MealTile({
    required this.meal,
    required this.onDelete,
  });

  final Meal meal;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: meal.imageBytes == null
              ? Container(
                  width: 44,
                  height: 44,
                  color: const Color(0xFFEAF4ED),
                  child: const Icon(
                    Icons.restaurant_rounded,
                    color: Color(0xFF287A5A),
                  ),
                )
              : Image.memory(
                  meal.imageBytes!,
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                ),
        ),
        title: Text(
          meal.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(meal.time),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${meal.calories} kkal',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Color(0xFF287A5A),
              ),
            ),
            IconButton(
              tooltip: 'Ovqat yozuvini o‘chirish',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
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
