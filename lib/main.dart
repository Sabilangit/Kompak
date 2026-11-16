import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:record/record.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'database/app_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Foto kategori disimpan di kolom icon yang sudah ada dengan prefix photo:.
// Cara ini kompatibel dengan database lama dan tidak memerlukan migrasi tabel.
String? _categoryPhotoPath(String? iconValue) {
  if (iconValue == null || !iconValue.startsWith('photo:')) return null;
  final path = iconValue.substring('photo:'.length).trim();
  return path.isEmpty ? null : path;
}

/// Notifikasi berbentuk kartu di tengah layar, konsisten dengan palet Midnight Navy.
Future<void> showAppNotice(
  BuildContext context, {
  required String title,
  required String message,
  IconData icon = Icons.info_rounded,
  bool isError = false,
}) async {
  if (!context.mounted) return;
  final navy = const Color(0xFF172B4D);
  final gold = const Color(0xFFE4B866);
  final errorColor = const Color(0xFFB54747);

  await showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black54,
    builder: (dialogContext) => Dialog(
      backgroundColor: const Color(0xFFF7F4EC),
      elevation: 12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 66,
              height: 66,
              decoration: BoxDecoration(
                color: (isError ? errorColor : gold).withValues(alpha: 0.22),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isError ? Icons.error_rounded : icon,
                size: 36,
                color: isError ? errorColor : navy,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Baloo2',
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172B4D),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 15,
                height: 1.45,
                color: Color(0xFF526078),
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(dialogContext),
                style: FilledButton.styleFrom(
                  backgroundColor: navy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Oke, mengerti',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {

  runApp(const KomunikasiApp());

}



class KomunikasiApp extends StatelessWidget {

  const KomunikasiApp({super.key});



  @override

  

Widget build(BuildContext context) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'KOMPAK',

    
theme: ThemeData(
  useMaterial3: true,

  scaffoldBackgroundColor: const Color(0xFFFBE5E9),

  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFFF28AB2),
    brightness: Brightness.light,
    surface: const Color(0xFFFFFFFF),
    onSurface: const Color(0xFF282126),
  ),

  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFFF28AB2),
    foregroundColor: Color(0xFF282126),
    elevation: 0,
    centerTitle: true,
    titleTextStyle: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.bold,
      color: Color(0xFF282126),
    ),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFFF28AB2),
      foregroundColor: const Color(0xFF282126),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
  ),

  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: const Color(0xFF282126),
      side: const BorderSide(
        color: Color(0xFFF28AB2),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
  ),

  snackBarTheme: const SnackBarThemeData(
    backgroundColor: Color(0xFFF28AB2),
    contentTextStyle: TextStyle(
      color: Color(0xFF282126),
    ),
  ),
),

    home: const HomeScreen(),
  );
}



}





class HomeScreen extends StatefulWidget {

  const HomeScreen({super.key});



  static final List<Map<String, dynamic>> categories = [

    {

      'name': 'Makan',

      'icon': Icons.restaurant_rounded,

      'color': Color(0xFFE4B866),

    },

    {

      'name': 'Minum',

      'icon': Icons.local_drink_rounded,

      'color': Color(0xFFFFDCC7),

    },

    {

      'name': 'Mandi',

      'icon': Icons.shower_rounded,

      'color': Color(0xFFE4B866),

    },

    {

      'name': 'Toilet',

      'icon': Icons.wc_rounded,

      'color': Color(0xFFF7F4EC),

    },

    {

      'name': 'Bermain',

      'icon': Icons.toys_rounded,

      'color': Color(0xFFF7F4EC),

    },

    {

      'name': 'Belanja',

      'icon': Icons.shopping_cart_rounded,

      'color': Color(0xFFFFDCC7),

    },

    {

      'name': 'Sakit',

      'icon': Icons.medical_services_rounded,

      'color': Color(0xFFF7F4EC),

    },

        {

      'name': 'Belajar',

      'icon': Icons.menu_book_rounded,

      'color': Color(0xFFE4B866),

    },

  ];



  @override

  State<HomeScreen> createState() => _HomeScreenState();

}



class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> _categories = [];
  bool _isLoadingCategories = true;

  static const Color _cream = Color(0xFFFFF8F2);
  static const Color _ink = Color(0xFF3D2C32);
  static const List<Color> _softColors = [
    Color(0xFFFFE7EF),
    Color(0xFFFFEBDD),
    Color(0xFFF4E8F5),
    Color(0xFFE8F1D9),
    Color(0xFFFFF0C9),
    Color(0xFFFFE0D8),
  ];

  @override
  void initState() {
    super.initState();
    _setupCategories();
  }

  Future<void> _initializeCategories() async {
    try {
      final categories = await AppDatabase.getCategories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _isLoadingCategories = false;
      });
    } catch (error) {
      debugPrint('Gagal memuat kategori: $error');
      if (!mounted) return;
      setState(() => _isLoadingCategories = false);
    }
  }

  Future<void> _setupCategories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      const key = 'initial_categories_seeded';
      final alreadySeeded = prefs.getBool(key) ?? false;
      if (!alreadySeeded) {
        await AppDatabase.seedInitialCategories(HomeScreen.categories);
        await prefs.setBool(key, true);
      }
      await AppDatabase.seedInitialItems();
      await _seedRequestedDefaultItems(prefs);
      await _initializeCategories();
    } catch (error) {
      debugPrint('Gagal menyiapkan kategori: $error');
      if (!mounted) return;
      setState(() => _isLoadingCategories = false);
    }
  }

  Future<void> _seedRequestedDefaultItems(SharedPreferences prefs) async {
    // Jalankan sekali saja agar item bawaan tidak muncul kembali setelah dihapus.
    const seedKey = 'kompak_requested_default_items_seeded_v1';
    if (prefs.getBool(seedKey) ?? false) return;

    final categories = await AppDatabase.getCategories();

    const requestedItems = <String, List<Map<String, String>>>{
      'makan': [
        {'name': 'Mie Goreng', 'emoji': '🍜'},
        {'name': 'Mie Kuah', 'emoji': '🍲'},
        {'name': 'Ayam Goreng', 'emoji': '🍗'},
        {'name': 'Coklat', 'emoji': '🍫'},
        {'name': 'Nasi Goreng', 'emoji': '🍛'},
        {'name': 'Pentol', 'emoji': '🍡'},
      ],
      'minum': [
        {'name': 'Susu Coklat', 'emoji': '🥛'},
        {'name': 'Pop Ice', 'emoji': '🧋'},
      ],
      'toilet': [
        {'name': 'Kencing', 'emoji': '🚽'},
        {'name': 'BAB', 'emoji': '🚽'},
      ],
    };

    // Cocokkan nama kategori bawaan maupun variasi Makanan/Minuman.
    final categoryAliases = <String, Set<String>>{
      'makan': {'makan', 'makanan'},
      'minum': {'minum', 'minuman'},
      'toilet': {'toilet'},
    };

    for (final entry in requestedItems.entries) {
      final acceptedNames = categoryAliases[entry.key]!;
      final matchingCategories = categories.where((category) {
        final categoryName = (category['name'] as String? ?? '')
            .trim()
            .toLowerCase();
        return acceptedNames.contains(categoryName);
      });

      for (final category in matchingCategories) {
        final categoryId = category['id'] as int;
        final existingItems = await AppDatabase.getItemsByCategory(categoryId);
        final existingNames = existingItems
            .map((item) => (item['name'] as String? ?? '').trim().toLowerCase())
            .toSet();

        for (final item in entry.value) {
          final normalizedName = item['name']!.trim().toLowerCase();
          if (existingNames.contains(normalizedName)) continue;

          await AppDatabase.insertItem(
            categoryId: categoryId,
            name: item['name']!,
            emoji: item['emoji']!,
            imagePath: null,
            audioPath: null,
            phraseAudioPath: null,
          );
          existingNames.add(normalizedName);
        }
      }
    }

    await prefs.setBool(seedKey, true);
  }

  IconData _iconForCategory(String name, String? iconName) {
    switch (iconName ?? name) {
      case 'restaurant': case 'Makan': return Icons.restaurant_rounded;
      case 'local_drink': case 'Minum': return Icons.local_drink_rounded;
      case 'shower': case 'Mandi': return Icons.shower_rounded;
      case 'wc': case 'Toilet': return Icons.wc_rounded;
      case 'toys': case 'Bermain': return Icons.toys_rounded;
      case 'shopping_cart': case 'Belanja': return Icons.shopping_bag_rounded;
      case 'medical_services': case 'Sakit': return Icons.medical_services_rounded;
      case 'menu_book': case 'Belajar': return Icons.menu_book_rounded;
      case 'favorite': return Icons.favorite_rounded;
      case 'home': return Icons.home_rounded;
      default: return Icons.category_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _cream,
        foregroundColor: _ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 20,
        title: const Text(
          'KOMPAK',
          style: TextStyle(
            fontFamily: 'Baloo2', fontSize: 24,
            fontWeight: FontWeight.w800, color: _ink, letterSpacing: .4,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: IconButton(
              tooltip: 'Pengaturan',
              onPressed: () async {
                final result = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(builder: (_) => const PinScreen()),
                );
                if (!mounted) return;
                if (result == true) await _initializeCategories();
              },
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFFB95F82),
                minimumSize: const Size(46, 46),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
              ),
              icon: const Icon(Icons.tune_rounded, size: 23),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _isLoadingCategories
            ? const Center(child: CircularProgressIndicator(color: Color(0xFFF28AB2)))
            : RefreshIndicator(
                color: const Color(0xFFB95F82),
                onRefresh: _initializeCategories,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(22, 22, 14, 20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFC5D8), Color(0xFFFFDCC7)],
                              begin: Alignment.topLeft, end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [BoxShadow(
                              color: const Color(0xFFD989A7).withOpacity(.18),
                              blurRadius: 22, offset: const Offset(0, 10),
                            )],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Halo, Ica! 👋', style: TextStyle(
                                      fontFamily: 'Baloo2', fontSize: 28,
                                      height: 1.1, fontWeight: FontWeight.w800, color: _ink,
                                    )),
                                    const SizedBox(height: 10),
                                    const Text('Pilih yang kamu mau', style: TextStyle(
                                      fontFamily: 'Nunito', fontSize: 16,
                                      fontWeight: FontWeight.w700, color: _ink,
                                    )),
                                    const SizedBox(height: 16),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(.86),
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                      child: const Row(mainAxisSize: MainAxisSize.min, children: [
                                        Icon(Icons.touch_app_rounded, size: 17, color: Color(0xFFB95F82)),
                                        SizedBox(width: 6),
                                        Text('Sentuh gambar', style: TextStyle(
                                          fontSize: 12, fontWeight: FontWeight.w800, color: _ink,
                                        )),
                                      ]),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 104, height: 118,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(.72),
                                  borderRadius: BorderRadius.circular(28),
                                ),
                                child: const Center(child: Text('👧🏻', style: TextStyle(fontSize: 70))),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(22, 0, 22, 14),
                        child: Row(
                          children: [
                            const Expanded(child: Text('Mau apa hari ini?', style: TextStyle(
                              fontFamily: 'Baloo2', fontSize: 22, fontWeight: FontWeight.w800, color: _ink,
                            ))),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                              decoration: BoxDecoration(color: const Color(0xFFFFE3EC), borderRadius: BorderRadius.circular(15)),
                              child: Text('${_categories.length} pilihan', style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF9C4D6C),
                              )),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_categories.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: Text('Kategori belum tersedia', style: TextStyle(color: _ink, fontWeight: FontWeight.w700))),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
                        sliver: SliverGrid(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2, crossAxisSpacing: 13, mainAxisSpacing: 13,
                            childAspectRatio: .91,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final category = _categories[index];
                              final name = category['name'] as String? ?? 'Kategori';
                              final icon = _iconForCategory(name, category['icon'] as String?);
                              final tileColor = _softColors[index % _softColors.length];
                              return Material(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(27),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(27),
                                  onTap: () => Navigator.push(context, MaterialPageRoute(
                                    builder: (_) => CategoryScreen(
                                      categoryId: category['id'] as int,
                                      categoryName: name,
                                      categoryIconValue: category['icon'] as String?,
                                    ),
                                  )),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(27),
                                      border: Border.all(color: const Color(0xFFF0E4DF)),
                                    ),
                                    child: Column(
                                      children: [
                                        Expanded(
                                          child: Container(
                                            width: double.infinity,
                                            decoration: BoxDecoration(color: tileColor, borderRadius: BorderRadius.circular(22)),
                                            clipBehavior: Clip.antiAlias,
                                            child: Stack(
                                              fit: StackFit.expand,
                                              children: [
                                                if (_categoryPhotoPath(category['icon'] as String?) != null)
                                                  Image.file(
                                                    File(_categoryPhotoPath(category['icon'] as String?)!),
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (context, error, stackTrace) =>
                                                        ColoredBox(
                                                      color: tileColor,
                                                      child: Center(child: Icon(icon, size: 57, color: const Color(0xFF9E526F))),
                                                    ),
                                                  )
                                                else
                                                  Center(child: Icon(icon, size: 57, color: const Color(0xFF9E526F))),
                                                Positioned(
                                                  right: 8,
                                                  top: 8,
                                                  child: Container(
                                                    padding: const EdgeInsets.all(5),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white.withOpacity(.82),
                                                      borderRadius: BorderRadius.circular(12),
                                                    ),
                                                    child: const Icon(Icons.auto_awesome_rounded, size: 15, color: Color(0xFFB95F82)),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 11),
                                        Text(name, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontFamily: 'Nunito', fontSize: 17, fontWeight: FontWeight.w800, color: _ink)),
                                        const SizedBox(height: 3),
                                        const Text('Pilih', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFB88495))),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                            childCount: _categories.length,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class CategoryScreen extends StatefulWidget {
  final int categoryId;
  final String categoryName;
  final String? categoryIconValue;

  const CategoryScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
    this.categoryIconValue,
  });

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _isLoading = true;
  String? _errorMessage;

  static const Color _cream = Color(0xFFFFF8F2);
  static const Color _ink = Color(0xFF3D2C32);
  static const Color _pink = Color(0xFFF28AB2);

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    try {
      final items = await AppDatabase.getItemsByCategory(widget.categoryId);
      if (!mounted) return;
      setState(() {
        _items = items;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (error) {
      debugPrint('Gagal memuat item kategori: $error');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal memuat item.';
      });
    }
  }

  IconData _categoryIcon(String name) {
    switch (name) {
      case 'Makan': return Icons.restaurant_rounded;
      case 'Minum': return Icons.local_drink_rounded;
      case 'Mandi': return Icons.shower_rounded;
      case 'Toilet': return Icons.wc_rounded;
      case 'Bermain': return Icons.toys_rounded;
      case 'Belanja': return Icons.shopping_bag_rounded;
      case 'Sakit': return Icons.medical_services_rounded;
      case 'Belajar': return Icons.menu_book_rounded;
      default: return Icons.category_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryIcon = _categoryIcon(widget.categoryName);
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _cream,
        foregroundColor: _ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(widget.categoryName, style: const TextStyle(
          fontFamily: 'Baloo2', fontSize: 23, fontWeight: FontWeight.w800, color: _ink,
        )),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFFFFD8E4), Color(0xFFFFE9DB)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(.82),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: _categoryPhotoPath(widget.categoryIconValue) != null
                          ? Image.file(
                              File(_categoryPhotoPath(widget.categoryIconValue)!),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Icon(categoryIcon, size: 35, color: const Color(0xFF9E526F)),
                            )
                          : Icon(categoryIcon, size: 35, color: const Color(0xFF9E526F)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.categoryName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(
                          fontFamily: 'Baloo2', fontSize: 21, fontWeight: FontWeight.w800, color: _ink,
                        )),
                        const SizedBox(height: 3),
                        const Text('Pilih gambar yang kamu mau', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _ink)),
                      ],
                    )),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(.8), borderRadius: BorderRadius.circular(16)),
                      child: Text('${_items.length}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF9E526F))),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: _pink))
                  : _errorMessage != null
                      ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Text(_errorMessage!, style: const TextStyle(color: _ink)),
                          const SizedBox(height: 12),
                          ElevatedButton(onPressed: () { setState(() => _isLoading = true); _loadItems(); }, child: const Text('Coba lagi')),
                        ]))
                      : _items.isEmpty
                          ? Center(child: Padding(
                              padding: const EdgeInsets.all(28),
                              child: Column(mainAxisSize: MainAxisSize.min, children: [
                                Container(
                                  width: 126, height: 126,
                                  decoration: BoxDecoration(color: const Color(0xFFFFE7EF), borderRadius: BorderRadius.circular(38)),
                                  child: const Center(child: Text('🧸', style: TextStyle(fontSize: 66))),
                                ),
                                const SizedBox(height: 18),
                                const Text('Belum ada item', style: TextStyle(fontFamily: 'Baloo2', fontSize: 21, fontWeight: FontWeight.w800, color: _ink)),
                                const SizedBox(height: 6),
                                const Text('Item bisa ditambahkan melalui Pengaturan.', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: Color(0xFF806C72))),
                              ]),
                            ))
                          : RefreshIndicator(
                              color: const Color(0xFFB95F82),
                              onRefresh: _loadItems,
                              child: GridView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(18, 2, 18, 18),
                                itemCount: _items.length,
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2, crossAxisSpacing: 13, mainAxisSpacing: 13, childAspectRatio: .78,
                                ),
                                itemBuilder: (context, index) {
                                  final item = _items[index];
                                  return _buildItemCard(
                                    item['emoji'] as String? ?? '📦',
                                    item['name'] as String? ?? 'Item',
                                    item['image_path'] as String?,
                                    item['audio_path'] as String?,
                                    item['phrase_audio_path'] as String?,
                                    index,
                                  );
                                },
                              ),
                            ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
                child: SizedBox(
                  width: double.infinity, height: 58,
                  child: ElevatedButton.icon(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Fitur audio kalimat akan kita buat nanti.'),
                    )),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _pink, foregroundColor: const Color(0xFF3D2C32), elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(21)),
                    ),
                    icon: const Icon(Icons.record_voice_over_rounded, size: 26),
                    label: const Text('Aku mau ...', style: TextStyle(fontFamily: 'Nunito', fontSize: 17, fontWeight: FontWeight.w900)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemCard(String emoji, String name, String? imagePath, String? audioPath, String? phraseAudioPath, int index) {
    const backgrounds = [Color(0xFFFFE9EF), Color(0xFFFFEFDF), Color(0xFFF4E8F5), Color(0xFFEAF0DD)];
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(27),
      child: InkWell(
        borderRadius: BorderRadius.circular(27),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ItemDetailScreen(
          emoji: emoji, name: name, imagePath: imagePath, audioPath: audioPath, phraseAudioPath: phraseAudioPath,
        ))),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(27),
            border: Border.all(color: const Color(0xFFF0E4DF)),
          ),
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(color: backgrounds[index % backgrounds.length], borderRadius: BorderRadius.circular(21)),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Positioned(right: 8, top: 8, child: Icon(Icons.auto_awesome_rounded, size: 18, color: Colors.white.withOpacity(.9))),
                      Center(
                        child: imagePath != null && imagePath.trim().isNotEmpty
                            ? Image.file(File(imagePath), fit: BoxFit.contain, width: double.infinity, height: double.infinity,
                                errorBuilder: (_, __, ___) => Text(emoji, style: const TextStyle(fontSize: 62)))
                            : Text(emoji, style: const TextStyle(fontSize: 62)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(name, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(
                fontFamily: 'Nunito', fontSize: 16, fontWeight: FontWeight.w900, color: _ink,
              )),
              const SizedBox(height: 4),
              const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.touch_app_rounded, size: 14, color: Color(0xFFB88495)),
                SizedBox(width: 4),
                Text('Lihat', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFFB88495))),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

class ItemDetailScreen extends StatelessWidget {
  final String emoji;
  final String name;
  final String? imagePath;
  final String? audioPath;
  final String? phraseAudioPath;

  const ItemDetailScreen({
    super.key,
    required this.emoji,
    required this.name,
    this.imagePath,
    this.audioPath,
    this.phraseAudioPath,
  });

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF3D2C32);
    const cream = Color(0xFFFFF8F2);
    const pink = Color(0xFFF28AB2);

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const Text('KOMPAK', style: TextStyle(
          fontFamily: 'Baloo2', fontSize: 22, fontWeight: FontWeight.w800, color: ink, letterSpacing: .4,
        )),
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxContentWidth = constraints.maxWidth > 600 ? 520.0 : double.infinity;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 26),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxContentWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        height: constraints.maxHeight > 680 ? 340 : 280,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFFFFDFE9), Color(0xFFFFEBD9)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                          borderRadius: BorderRadius.circular(34),
                          boxShadow: [BoxShadow(color: const Color(0xFFD989A7).withOpacity(.15), blurRadius: 22, offset: const Offset(0, 9))],
                          border: Border.all(color: const Color(0xFFFFC8D9), width: 1.2),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          children: [
                            Positioned(left: -20, top: -22, child: Container(width: 100, height: 100, decoration: BoxDecoration(color: Colors.white.withOpacity(.3), shape: BoxShape.circle))),
                            Positioned(right: -16, bottom: -22, child: Container(width: 130, height: 130, decoration: BoxDecoration(color: Colors.white.withOpacity(.28), shape: BoxShape.circle))),
                            Center(
                              child: imagePath != null && imagePath!.trim().isNotEmpty
                                  ? Image.file(
                                      File(imagePath!), width: double.infinity, height: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Text(emoji, style: const TextStyle(fontSize: 112)),
                                    )
                                  : Text(emoji, style: const TextStyle(fontSize: 112)),
                            ),
                            Positioned(
                              top: 14, right: 14,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(color: Colors.white.withOpacity(.9), borderRadius: BorderRadius.circular(18)),
                                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                                  Icon(Icons.auto_awesome_rounded, size: 15, color: Color(0xFFB95F82)),
                                  SizedBox(width: 5),
                                  Text('KOMPAK', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: ink, letterSpacing: .5)),
                                ]),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(name, textAlign: TextAlign.center, style: const TextStyle(
                        fontFamily: 'Baloo2', fontSize: 32, height: 1.12, fontWeight: FontWeight.w900,
                        letterSpacing: -.4, color: ink,
                      )),
                      const SizedBox(height: 12),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
                          decoration: BoxDecoration(color: const Color(0xFFFFE3EC), borderRadius: BorderRadius.circular(20)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(Icons.chat_bubble_rounded, size: 17, color: Color(0xFF9E526F)),
                            const SizedBox(width: 8),
                            Flexible(child: Text('Aku mau $name', textAlign: TextAlign.center, style: const TextStyle(
                              fontFamily: 'Baloo2', fontSize: 16, fontWeight: FontWeight.w800, color: ink,
                            ))),
                          ]),
                        ),
                      ),
                      const SizedBox(height: 26),
                      const Text('DENGARKAN', style: TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.5, color: Color(0xFF9B8189),
                      )),
                      const SizedBox(height: 10),
                      AudioPlaybackButton(
                        path: phraseAudioPath,
                        label: 'Aku mau $name',
                        icon: Icons.record_voice_over_rounded,
                        backgroundColor: pink,
                        foregroundColor: ink,
                        height: 66,
                      ),
                      const SizedBox(height: 12),
                      AudioPlaybackButton(
                        path: audioPath,
                        label: name,
                        icon: Icons.volume_up_rounded,
                        backgroundColor: Colors.white,
                        foregroundColor: ink,
                        height: 58,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class AudioPlaybackButton extends StatefulWidget {
  final String? path;
  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final double height;

  const AudioPlaybackButton({
    super.key,
    required this.path,
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.height,
  });

  @override
  State<AudioPlaybackButton> createState() => _AudioPlaybackButtonState();
}

class _AudioPlaybackButtonState extends State<AudioPlaybackButton> {
  late final AudioPlayer _player = AudioPlayer();

  Future<void> _playAudio() async {
    final path = widget.path;
    if (path == null || path.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Audio belum ditambahkan. Buka Pengaturan → Kelola Item.'),
        ),
      );
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final audioEnabled = prefs.getBool('kompak_audio_enabled') ?? true;
      if (!audioEnabled) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Suara panduan sedang dinonaktifkan di Pengaturan Aplikasi.')),
        );
        return;
      }
      await _player.stop();
      await _player.play(DeviceFileSource(path));
    } catch (error) {
      debugPrint('Gagal memutar audio: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Audio gagal diputar. Periksa file audionya.')),
      );
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: widget.height,
      child: ElevatedButton.icon(
        onPressed: _playAudio,
        style: ElevatedButton.styleFrom(
          backgroundColor: widget.backgroundColor,
          foregroundColor: widget.foregroundColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        icon: Icon(widget.icon, size: 28),
        label: Text(
          widget.label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}


class PinScreen extends StatefulWidget {
  const PinScreen({super.key});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  final TextEditingController _pinController = TextEditingController();

  static const Color _pink = Color(0xFFE879A5);
  static const Color _pinkDeep = Color(0xFFB94F7C);
  static const Color _pinkPale = Color(0xFFFFE6EF);
  static const Color _peach = Color(0xFFFFE9D9);
  static const Color _cream = Color(0xFFFFFAF6);
  static const Color _ink = Color(0xFF49343D);
  static const Color _muted = Color(0xFF8F7A82);

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _addDigit(String digit) {
    if (_pinController.text.length >= 4) return;
    setState(() => _pinController.text += digit);
  }

  void _removeDigit() {
    if (_pinController.text.isEmpty) return;
    setState(() => _pinController.text =
        _pinController.text.substring(0, _pinController.text.length - 1));
  }

  Future<void> _submitPin() async {
    if (_pinController.text.length != 4) return;
    final prefs = await SharedPreferences.getInstance();
    final savedPin = prefs.getString('kompak_parent_pin') ?? '1234';
    if (_pinController.text != savedPin) {
      setState(() => _pinController.clear());
      _showPinMessage('PIN belum cocok. Coba masukkan kembali, ya.');
      return;
    }
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );
    if (!mounted) return;
    Navigator.of(context).pop(result == true);
  }

  void _showPinMessage(String message) {
    showDialog<void>(
      context: context,
      barrierColor: _ink.withValues(alpha: .28),
      builder: (dialogContext) => Dialog(
        backgroundColor: _cream,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_peach, _pinkPale],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.favorite_rounded, color: _pinkDeep, size: 31),
            ),
            const SizedBox(height: 16),
            const Text('Tenang, ya!',
                style: TextStyle(fontFamily: 'Baloo2', fontSize: 23,
                    fontWeight: FontWeight.w800, color: _ink)),
            const SizedBox(height: 7),
            Text(message, textAlign: TextAlign.center,
                style: const TextStyle(fontFamily: 'Nunito', fontSize: 15,
                    height: 1.45, color: _muted)),
            const SizedBox(height: 22),
            SizedBox(width: double.infinity, child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _pink,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17))),
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Baik, mengerti', style: TextStyle(
                fontFamily: 'Nunito', fontSize: 15, fontWeight: FontWeight.w800)),
            )),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entered = _pinController.text.length;
    return Scaffold(
      backgroundColor: _cream,
      body: Stack(
        children: [
          const Positioned(
            top: -90,
            right: -65,
            child: _PinBackdropOrb(size: 250, color: Color(0xFFFFD6E5)),
          ),
          const Positioned(
            top: 245,
            left: -92,
            child: _PinBackdropOrb(size: 180, color: Color(0xFFFFE7D6)),
          ),
          const Positioned(
            bottom: -110,
            right: -55,
            child: _PinBackdropOrb(size: 230, color: Color(0xFFFFE6EF)),
          ),
          SafeArea(
            child: LayoutBuilder(builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 32,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: IconButton.filledTonal(
                              onPressed: () => Navigator.of(context).pop(false),
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.white.withValues(alpha: .85),
                                foregroundColor: _ink,
                                fixedSize: const Size(46, 46),
                              ),
                              icon: const Icon(Icons.arrow_back_rounded),
                              tooltip: 'Kembali',
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: 86,
                            height: 86,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [_pink, Color(0xFFF5A9BF), Color(0xFFF7C4A5)],
                              ),
                              borderRadius: BorderRadius.circular(29),
                              boxShadow: [
                                BoxShadow(
                                  color: _pinkDeep.withValues(alpha: .20),
                                  blurRadius: 25,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.lock_rounded,
                                color: Colors.white, size: 42),
                          ),
                          const SizedBox(height: 17),
                          const Text(
                            'Area Orang Tua',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Baloo2',
                              fontSize: 30,
                              height: 1.1,
                              fontWeight: FontWeight.w800,
                              color: _ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Masukkan PIN untuk mengelola KOMPAK',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 14,
                              height: 1.4,
                              color: _muted,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .94),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: Colors.white, width: 1.5),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF8F526A).withValues(alpha: .08),
                                  blurRadius: 28,
                                  offset: const Offset(0, 13),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                const Text('PIN RAHASIA',
                                  style: TextStyle(
                                    fontFamily: 'Nunito',
                                    fontSize: 11,
                                    letterSpacing: 2.0,
                                    fontWeight: FontWeight.w900,
                                    color: _muted,
                                  )),
                                const SizedBox(height: 15),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(4, (index) {
                                    final isFilled = index < entered;
                                    return AnimatedContainer(
                                      duration: const Duration(milliseconds: 170),
                                      curve: Curves.easeOut,
                                      margin: const EdgeInsets.symmetric(horizontal: 7),
                                      width: 47,
                                      height: 52,
                                      decoration: BoxDecoration(
                                        color: isFilled ? _pinkPale : _cream,
                                        borderRadius: BorderRadius.circular(15),
                                        border: Border.all(
                                          color: isFilled ? _pink : const Color(0xFFF0DDE4),
                                          width: isFilled ? 1.8 : 1.2,
                                        ),
                                      ),
                                      child: Center(
                                        child: AnimatedContainer(
                                          duration: const Duration(milliseconds: 170),
                                          width: isFilled ? 12 : 8,
                                          height: isFilled ? 12 : 8,
                                          decoration: BoxDecoration(
                                            color: isFilled ? _pinkDeep : const Color(0xFFE7D5DC),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                                const SizedBox(height: 21),
                                LayoutBuilder(builder: (context, keyConstraints) {
                                  final keyWidth = ((keyConstraints.maxWidth - 26) / 3).clamp(66.0, 96.0).toDouble();
                                  final keyHeight = keyWidth * .78;
                                  return Column(children: [
                                    for (final row in const [
                                      ['1', '2', '3'],
                                      ['4', '5', '6'],
                                      ['7', '8', '9'],
                                    ]) ...[
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                        children: row.map((digit) => _pinKey(
                                          digit,
                                          width: keyWidth,
                                          height: keyHeight,
                                        )).toList(),
                                      ),
                                      const SizedBox(height: 9),
                                    ],
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      children: [
                                        SizedBox(
                                          width: keyWidth,
                                          height: keyHeight,
                                          child: Material(
                                            color: _cream,
                                            borderRadius: BorderRadius.circular(19),
                                            child: InkWell(
                                              borderRadius: BorderRadius.circular(19),
                                              onTap: _removeDigit,
                                              child: const Column(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Icon(Icons.backspace_outlined, color: _pinkDeep, size: 23),
                                                  SizedBox(height: 2),
                                                  Text('Hapus', style: TextStyle(
                                                    fontFamily: 'Nunito', fontSize: 10,
                                                    fontWeight: FontWeight.w800, color: _muted)),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        _pinKey('0', width: keyWidth, height: keyHeight),
                                        SizedBox(
                                          width: keyWidth,
                                          height: keyHeight,
                                          child: Material(
                                            color: _cream,
                                            borderRadius: BorderRadius.circular(19),
                                            child: InkWell(
                                              borderRadius: BorderRadius.circular(19),
                                              onTap: () => setState(() => _pinController.clear()),
                                              child: const Column(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Icon(Icons.refresh_rounded, color: _pinkDeep, size: 23),
                                                  SizedBox(height: 2),
                                                  Text('Ulangi', style: TextStyle(
                                                    fontFamily: 'Nunito', fontSize: 10,
                                                    fontWeight: FontWeight.w800, color: _muted)),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ]);
                                }),
                                const SizedBox(height: 18),
                                SizedBox(
                                  width: double.infinity,
                                  height: 54,
                                  child: FilledButton(
                                    onPressed: entered == 4 ? _submitPin : null,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: _pinkDeep,
                                      disabledBackgroundColor: const Color(0xFFF0E4E8),
                                      foregroundColor: Colors.white,
                                      disabledForegroundColor: const Color(0xFFB5A2AA),
                                      elevation: entered == 4 ? 5 : 0,
                                      shadowColor: _pinkDeep.withValues(alpha: .25),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text('Buka Pengaturan', style: TextStyle(
                                          fontFamily: 'Nunito', fontSize: 15,
                                          fontWeight: FontWeight.w900)),
                                        SizedBox(width: 9),
                                        Icon(Icons.arrow_forward_rounded, size: 19),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 15),
                          TextButton.icon(
                            onPressed: () => _showPinMessage(
                              'Minta bantuan pendamping untuk membuka area orang tua.'),
                            style: TextButton.styleFrom(foregroundColor: _pinkDeep),
                            icon: const Icon(Icons.volunteer_activism_rounded, size: 19),
                            label: const Text('Butuh bantuan?', style: TextStyle(
                              fontFamily: 'Nunito', fontSize: 13,
                              fontWeight: FontWeight.w800)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _pinKey(String digit, {required double width, required double height}) {
    return SizedBox(
      width: width,
      height: height,
      child: Material(
        color: _cream,
        borderRadius: BorderRadius.circular(19),
        child: InkWell(
          borderRadius: BorderRadius.circular(19),
          onTap: () => _addDigit(digit),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(19),
              border: Border.all(color: const Color(0xFFF4E4E9)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF8F526A).withValues(alpha: .045),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Center(
              child: Text(digit, style: const TextStyle(
                fontFamily: 'Nunito', fontSize: 25,
                fontWeight: FontWeight.w900, color: _ink)),
            ),
          ),
        ),
      ),
    );
  }
}

class _PinBackdropOrb extends StatelessWidget {
  final double size;
  final Color color;
  const _PinBackdropOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .72),
        shape: BoxShape.circle,
      ),
    ),
  );
}


/// Alur ganti PIN dengan verifikasi PIN lama, PIN baru, dan konfirmasi.
/// PIN disimpan lokal melalui SharedPreferences. PIN awal untuk instalasi lama adalah 1234.
class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({super.key});

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> {
  static const Color _pink = Color(0xFFF28AB2);
  static const Color _pinkDeep = Color(0xFFB94F7C);
  static const Color _pinkPale = Color(0xFFFFE3EE);
  static const Color _peach = Color(0xFFFFE9D9);
  static const Color _cream = Color(0xFFFFFAF6);
  static const Color _ink = Color(0xFF49343D);
  static const Color _muted = Color(0xFF8F7A82);

  final TextEditingController _pinController = TextEditingController();
  int _step = 0; // 0=PIN lama, 1=PIN baru, 2=konfirmasi PIN baru
  String? _newPin;
  bool _busy = false;

  String get _title => switch (_step) {
        0 => 'Verifikasi PIN lama',
        1 => 'Buat PIN baru',
        _ => 'Ulangi PIN baru',
      };

  String get _description => switch (_step) {
        0 => 'Masukkan PIN saat ini untuk melanjutkan.',
        1 => 'Pilih PIN baru yang mudah diingat oleh pendamping.',
        _ => 'Masukkan sekali lagi PIN baru untuk memastikan.',
      };

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _addDigit(String digit) {
    if (_busy || _pinController.text.length >= 4) return;
    setState(() => _pinController.text += digit);
  }

  void _removeDigit() {
    if (_busy || _pinController.text.isEmpty) return;
    setState(() => _pinController.text =
        _pinController.text.substring(0, _pinController.text.length - 1));
  }

  void _showMessage(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? const Color(0xFFB54747) : _pinkDeep,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _continue() async {
    final pin = _pinController.text;
    if (pin.length != 4 || _busy) return;
    setState(() => _busy = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final oldPin = prefs.getString('kompak_parent_pin') ?? '1234';

      if (_step == 0) {
        if (pin != oldPin) {
          setState(() {
            _pinController.clear();
            _busy = false;
          });
          _showMessage('PIN lama belum cocok. Coba lagi, ya.', error: true);
          return;
        }
        setState(() {
          _step = 1;
          _pinController.clear();
          _busy = false;
        });
        return;
      }

      if (_step == 1) {
        if (pin == oldPin) {
          setState(() {
            _pinController.clear();
            _busy = false;
          });
          _showMessage('Pilih PIN yang berbeda dari PIN lama.', error: true);
          return;
        }
        _newPin = pin;
        setState(() {
          _step = 2;
          _pinController.clear();
          _busy = false;
        });
        return;
      }

      if (pin != _newPin) {
        setState(() {
          _step = 1;
          _newPin = null;
          _pinController.clear();
          _busy = false;
        });
        _showMessage('PIN yang dimasukkan belum sama. Buat ulang PIN baru.', error: true);
        return;
      }

      await prefs.setString('kompak_parent_pin', pin);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      _showMessage('PIN belum bisa disimpan. Coba lagi.', error: true);
      debugPrint('Gagal menyimpan PIN KOMPAK: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final entered = _pinController.text.length;
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _cream,
        foregroundColor: _ink,
        elevation: 0,
        title: const Text('Keamanan PIN', style: TextStyle(
          fontFamily: 'Baloo2', fontWeight: FontWeight.bold, fontSize: 21)),
      ),
      body: Stack(children: [
        const Positioned(
          top: -85, right: -70,
          child: _PinBackdropOrb(size: 230, color: Color(0xFFFFD6E5)),
        ),
        const Positioned(
          bottom: -100, left: -70,
          child: _PinBackdropOrb(size: 210, color: Color(0xFFFFE7D6)),
        ),
        SafeArea(
          child: LayoutBuilder(builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight - 38),
              child: Center(child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(
                    width: 76, height: 76,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                        colors: [_pink, Color(0xFFF5A9BF), Color(0xFFF7C4A5)],
                      ),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [BoxShadow(
                        color: _pinkDeep.withValues(alpha: .18),
                        blurRadius: 22, offset: const Offset(0, 10),
                      )],
                    ),
                    child: const Icon(Icons.lock_reset_rounded, size: 38, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  Text(_title, textAlign: TextAlign.center, style: const TextStyle(
                    fontFamily: 'Baloo2', fontSize: 27, height: 1.15,
                    fontWeight: FontWeight.w800, color: _ink)),
                  const SizedBox(height: 8),
                  Text(_description, textAlign: TextAlign.center, style: const TextStyle(
                    fontFamily: 'Nunito', fontSize: 14, height: 1.45, color: _muted)),
                  const SizedBox(height: 18),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(3, (i) =>
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _step ? 28 : 8, height: 8,
                      decoration: BoxDecoration(
                        color: i <= _step ? _pinkDeep : const Color(0xFFE9D9DF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  )),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .96),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: Colors.white, width: 1.5),
                      boxShadow: [BoxShadow(
                        color: const Color(0xFF8F526A).withValues(alpha: .07),
                        blurRadius: 24, offset: const Offset(0, 10),
                      )],
                    ),
                    child: Column(children: [
                      const Text('PIN 4 ANGKA', style: TextStyle(
                        fontFamily: 'Nunito', fontSize: 11, letterSpacing: 1.8,
                        fontWeight: FontWeight.w900, color: _muted)),
                      const SizedBox(height: 14),
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(4, (i) {
                        final filled = i < entered;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          width: 46, height: 51,
                          decoration: BoxDecoration(
                            color: filled ? _pinkPale : _cream,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: filled ? _pink : const Color(0xFFF0DDE4), width: filled ? 1.7 : 1),
                          ),
                          child: Center(child: Container(
                            width: filled ? 11 : 7, height: filled ? 11 : 7,
                            decoration: BoxDecoration(
                              color: filled ? _pinkDeep : const Color(0xFFE7D5DC),
                              shape: BoxShape.circle,
                            ),
                          )),
                        );
                      })),
                      const SizedBox(height: 18),
                      LayoutBuilder(builder: (context, box) {
                        final width = ((box.maxWidth - 24) / 3).clamp(66.0, 96.0).toDouble();
                        final height = width * .72;
                        Widget key(String label, {VoidCallback? onTap, IconData? icon}) => SizedBox(
                          width: width, height: height,
                          child: Material(
                            color: _cream,
                            borderRadius: BorderRadius.circular(17),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(17),
                              onTap: _busy ? null : onTap,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(17),
                                  border: Border.all(color: const Color(0xFFF4E4E9)),
                                ),
                                alignment: Alignment.center,
                                child: icon != null
                                    ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                        Icon(icon, size: 21, color: _pinkDeep),
                                        const SizedBox(height: 2),
                                        Text(label, style: const TextStyle(fontFamily: 'Nunito', fontSize: 10, fontWeight: FontWeight.w800, color: _muted)),
                                      ])
                                    : Text(label, style: const TextStyle(fontFamily: 'Nunito', fontSize: 21, fontWeight: FontWeight.w900, color: _ink)),
                              ),
                            ),
                          ),
                        );
                        return Column(children: [
                          for (final row in const [['1','2','3'],['4','5','6'],['7','8','9']]) ...[
                            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: row.map((d) => key(d, onTap: () => _addDigit(d))).toList()),
                            const SizedBox(height: 8),
                          ],
                          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                            key('Hapus', icon: Icons.backspace_outlined, onTap: _removeDigit),
                            key('0', onTap: () => _addDigit('0')),
                            key('Ulangi', icon: Icons.refresh_rounded, onTap: () => setState(() => _pinController.clear())),
                          ]),
                        ]);
                      }),
                      const SizedBox(height: 16),
                      SizedBox(width: double.infinity, height: 52, child: FilledButton(
                        onPressed: entered == 4 && !_busy ? _continue : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: _pinkDeep,
                          disabledBackgroundColor: const Color(0xFFF0E4E8),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
                        ),
                        child: _busy
                            ? const SizedBox(width: 21, height: 21, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                Text(_step == 2 ? 'Simpan PIN Baru' : 'Lanjutkan', style: const TextStyle(fontFamily: 'Nunito', fontSize: 15, fontWeight: FontWeight.w900)),
                                const SizedBox(width: 8), const Icon(Icons.arrow_forward_rounded, size: 18),
                              ]),
                      )),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  TextButton.icon(
                    onPressed: () => Navigator.pop(context, false),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: const Text('Batal', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800)),
                    style: TextButton.styleFrom(foregroundColor: _pinkDeep),
                  ),
                ]),
              )),
            ),
          )),
        ),
      ]),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const Color _ink = Color(0xFF3D2933);
  static const Color _pink = Color(0xFFF28AB2);
  static const Color _cream = Color(0xFFFFF8F5);
  static const Color _muted = Color(0xFF887780);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _cream,
        foregroundColor: _ink,
        elevation: 0,
        title: const Text('Pengaturan', style: TextStyle(
          fontFamily: 'Baloo2', fontWeight: FontWeight.bold, fontSize: 22)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF28AB2), Color(0xFFFFB9A5)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [BoxShadow(color: _pink.withValues(alpha: .25), blurRadius: 22, offset: const Offset(0, 10))],
            ),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Ruang pengelola ✨', style: TextStyle(
                  fontFamily: 'Baloo2', fontSize: 23, height: 1.1,
                  fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 9),
                Text('Atur isi dan pengalaman belajar di KOMPAK sesuai kebutuhan anak.',
                  style: TextStyle(fontFamily: 'Nunito', fontSize: 14, height: 1.45,
                    color: Colors.white.withValues(alpha: .96))),
              ])),
              const SizedBox(width: 12),
              Container(width: 62, height: 62,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .92), shape: BoxShape.circle),
                child: const Icon(Icons.tune_rounded, color: _pink, size: 31)),
            ]),
          ),
          const SizedBox(height: 24),
          const _SettingsSectionLabel(title: 'KONTEN BELAJAR', subtitle: 'Kelola yang dilihat anak'),
          const SizedBox(height: 12),
          _SettingsMenuCard(
            icon: Icons.category_rounded, iconColor: const Color(0xFFB76C91),
            iconBackground: const Color(0xFFFFE3EE), title: 'Kelola Kategori',
            subtitle: 'Atur kelompok aktivitas belajar',
            onTap: () async {
              final result = await Navigator.push<bool>(context,
                MaterialPageRoute(builder: (_) => const ManageCategoriesScreen()));
              if (result == true && context.mounted) Navigator.pop(context, true);
            }),
          const SizedBox(height: 11),
          _SettingsMenuCard(
            icon: Icons.toys_rounded, iconColor: const Color(0xFFB56E54),
            iconBackground: const Color(0xFFFFE9DE), title: 'Kelola Item',
            subtitle: 'Atur nama, gambar, dan audio item',
            onTap: () async {
              final result = await Navigator.push<bool>(context,
                MaterialPageRoute(builder: (_) => const ManageItemsScreen()));
              if (result == true && context.mounted) Navigator.pop(context, true);
            }),
          const SizedBox(height: 24),
          const _SettingsSectionLabel(title: 'PREFERENSI', subtitle: 'Sesuaikan aplikasi'),
          const SizedBox(height: 12),
          _SettingsMenuCard(
            icon: Icons.settings_suggest_rounded, iconColor: const Color(0xFF8B719A),
            iconBackground: const Color(0xFFF0E6F7), title: 'Pengaturan Aplikasi',
            subtitle: 'Suara, informasi, dan bantuan',
            onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AppSettingsScreen())),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: const Color(0xFFFFEEDC), borderRadius: BorderRadius.circular(20)),
            child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.favorite_rounded, color: Color(0xFFCE8069), size: 22),
              SizedBox(width: 11),
              Expanded(child: Text('Tips kecil: gunakan gambar yang jelas dan nama yang mudah dipahami anak.',
                style: TextStyle(fontFamily: 'Nunito', fontSize: 13, height: 1.45, color: _ink))),
            ]),
          ),
          const SizedBox(height: 22),
          const Center(child: Text('KOMPAK • Belajar bersama, tumbuh bersama', textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Nunito', fontSize: 11, color: _muted))),
        ],
      ),
    );
  }
}

class _SettingsSectionLabel extends StatelessWidget {
  final String title;
  final String subtitle;
  const _SettingsSectionLabel({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
    Container(width: 4, height: 34, decoration: BoxDecoration(
      color: const Color(0xFFF28AB2), borderRadius: BorderRadius.circular(8))),
    const SizedBox(width: 10),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontFamily: 'Nunito', fontSize: 12,
        letterSpacing: 1.1, fontWeight: FontWeight.w900, color: Color(0xFF3D2933))),
      const SizedBox(height: 2),
      Text(subtitle, style: const TextStyle(fontFamily: 'Nunito', fontSize: 12,
        color: Color(0xFF887780))),
    ])),
  ]);
}

class _SettingsMenuCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsMenuCard({required this.icon, required this.iconColor,
    required this.iconBackground, required this.title, required this.subtitle,
    required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(22),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFF2E5E9)),
          boxShadow: [BoxShadow(color: const Color(0xFF6F4B5B).withValues(alpha: .045), blurRadius: 12, offset: const Offset(0, 4))]),
        child: Row(children: [
          Container(width: 54, height: 54,
            decoration: BoxDecoration(color: iconBackground, borderRadius: BorderRadius.circular(17)),
            child: Icon(icon, color: iconColor, size: 28)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontFamily: 'Baloo2', fontSize: 16,
              fontWeight: FontWeight.bold, color: Color(0xFF3D2933))),
            const SizedBox(height: 3),
            Text(subtitle, style: const TextStyle(fontFamily: 'Nunito', fontSize: 12,
              height: 1.35, color: Color(0xFF887780))),
          ])),
          const SizedBox(width: 8),
          const Icon(Icons.arrow_forward_ios_rounded, size: 17, color: Color(0xFFB59AA6)),
        ]),
      ),
    ),
  );
}

class AppSettingsScreen extends StatefulWidget {
  const AppSettingsScreen({super.key});

  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends State<AppSettingsScreen> {
  static const Color _ink = Color(0xFF3D2933);
  static const Color _pink = Color(0xFFF28AB2);
  static const Color _muted = Color(0xFF887780);
  bool _audioEnabled = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _audioEnabled = prefs.getBool('kompak_audio_enabled') ?? true;
      _loading = false;
    });
  }

  Future<void> _setAudioEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('kompak_audio_enabled', value);
    if (!mounted) return;
    setState(() => _audioEnabled = value);
  }

  void _showInfo(String title, String message, IconData icon) {
    showDialog<void>(context: context, builder: (dialogContext) => Dialog(
      backgroundColor: const Color(0xFFFFFBF9),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      child: Padding(padding: const EdgeInsets.fromLTRB(24, 25, 24, 20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 58, height: 58, decoration: const BoxDecoration(
            color: Color(0xFFFFE3EE), shape: BoxShape.circle),
            child: Icon(icon, size: 29, color: _pink)),
          const SizedBox(height: 14),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(
            fontFamily: 'Baloo2', fontWeight: FontWeight.bold, fontSize: 21, color: _ink)),
          const SizedBox(height: 9),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(
            fontFamily: 'Nunito', fontSize: 14, height: 1.5, color: _muted)),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _pink, foregroundColor: _ink),
            onPressed: () => Navigator.pop(dialogContext), child: const Text('Oke, siap'))),
        ]),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFFFF8F5),
    appBar: AppBar(backgroundColor: const Color(0xFFFFF8F5), foregroundColor: _ink,
      elevation: 0, title: const Text('Pengaturan Aplikasi', style: TextStyle(
        fontFamily: 'Baloo2', fontWeight: FontWeight.bold, fontSize: 21))),
    body: ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 30), children: [
      Container(padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(gradient: const LinearGradient(
          colors: [Color(0xFFF28AB2), Color(0xFFFFB9A5)],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(27),
          boxShadow: [BoxShadow(color: _pink.withValues(alpha: .22), blurRadius: 20, offset: const Offset(0, 8))]),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Bikin nyaman, yuk! 🌷', style: TextStyle(fontFamily: 'Baloo2',
              fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 7),
            Text('Sesuaikan pengalaman belajar supaya terasa nyaman untuk anak.',
              style: TextStyle(fontFamily: 'Nunito', fontSize: 13, height: 1.45,
                color: Colors.white.withValues(alpha: .96))),
          ])),
          const SizedBox(width: 10),
          const Icon(Icons.spa_rounded, size: 48, color: Colors.white),
        ]),
      ),
      const SizedBox(height: 24),
      const _SettingsSectionLabel(title: 'PENGALAMAN BELAJAR', subtitle: 'Pilihan yang tersimpan di perangkat'),
      const SizedBox(height: 12),
      Container(padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFF2E5E9))),
        child: Row(children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(
            color: const Color(0xFFFFE3EE), borderRadius: BorderRadius.circular(15)),
            child: const Icon(Icons.volume_up_rounded, color: Color(0xFFB76C91), size: 25)),
          const SizedBox(width: 13),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Suara panduan', style: TextStyle(fontFamily: 'Baloo2',
              fontSize: 15, fontWeight: FontWeight.bold, color: _ink)),
            const SizedBox(height: 3),
            Text(_audioEnabled ? 'Audio item dapat diputar' : 'Pemutaran audio dinonaktifkan',
              style: const TextStyle(fontFamily: 'Nunito', fontSize: 12, color: _muted)),
          ])),
          if (_loading) const SizedBox(width: 22, height: 22,
            child: CircularProgressIndicator(strokeWidth: 2, color: _pink))
          else Switch.adaptive(value: _audioEnabled, activeColor: _pink,
            onChanged: _setAudioEnabled),
        ]),
      ),
      const SizedBox(height: 24),
      const _SettingsSectionLabel(title: 'KEAMANAN', subtitle: 'Lindungi area pengelola'),
      const SizedBox(height: 12),
      _SettingsMenuCard(
        icon: Icons.lock_reset_rounded,
        iconColor: const Color(0xFFB76C91),
        iconBackground: const Color(0xFFFFE3EE),
        title: 'Ubah PIN orang tua',
        subtitle: 'Ganti PIN untuk membuka area pengelola',
        onTap: () async {
          final changed = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const ChangePinScreen()),
          );
          if (!mounted || changed != true) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PIN orang tua berhasil diubah.')),
          );
        },
      ),
      const SizedBox(height: 24),
      const _SettingsSectionLabel(title: 'TENTANG KOMPAK', subtitle: 'Informasi aplikasi'),
      const SizedBox(height: 12),
      _SettingsMenuCard(icon: Icons.favorite_rounded, iconColor: const Color(0xFFB76C91),
        iconBackground: const Color(0xFFFFE3EE), title: 'Tentang aplikasi',
        subtitle: 'Tujuan dan fungsi KOMPAK', onTap: () => _showInfo('Tentang KOMPAK',
          'KOMPAK membantu anak belajar mengenali item melalui tampilan visual dan audio yang disediakan. Konten kategori dan item dapat dikelola melalui menu Pengaturan.',
          Icons.favorite_rounded)),
      const SizedBox(height: 10),
      _SettingsMenuCard(icon: Icons.phone_android_rounded, iconColor: const Color(0xFFB56E54),
        iconBackground: const Color(0xFFFFE9DE), title: 'Penyimpanan data',
        subtitle: 'Konten dikelola dari perangkat ini', onTap: () => _showInfo('Penyimpanan data',
          'Kategori, item, dan jalur berkas yang dikelola aplikasi disimpan secara lokal pada perangkat ini. Menghapus data aplikasi dari pengaturan Android dapat menghilangkan data lokal.',
          Icons.phone_android_rounded)),
      const SizedBox(height: 10),
      _SettingsMenuCard(icon: Icons.help_rounded, iconColor: const Color(0xFF8B719A),
        iconBackground: const Color(0xFFF0E6F7), title: 'Bantuan penggunaan',
        subtitle: 'Cara mengelola item dan kategori', onTap: () => _showInfo('Bantuan penggunaan',
          'Masuk ke Pengaturan untuk mengelola kategori dan item. Pada Kelola Item, tambahkan nama, gambar, dan audio bila tersedia. Pilih kategori agar konten lebih mudah ditemukan.',
          Icons.help_rounded)),
      const SizedBox(height: 22),
      const Center(child: Text('KOMPAK • Versi awal', style: TextStyle(
        fontFamily: 'Nunito', fontSize: 11, color: _muted))),
    ]),
  );
}


class ManageCategoriesScreen extends StatefulWidget {
  const ManageCategoriesScreen({super.key});

  @override
  State<ManageCategoriesScreen> createState() =>
      _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState
    extends State<ManageCategoriesScreen> {
  bool _hasChanges = false;
  bool _isLoading = true;

  List<Map<String, dynamic>> _categories = [];

  final TextEditingController _categoryController =
      TextEditingController();

  final List<IconData> _availableIcons = [
    Icons.restaurant_rounded,
    Icons.local_drink_rounded,
    Icons.shower_rounded,
    Icons.wc_rounded,
    Icons.toys_rounded,
    Icons.shopping_cart_rounded,
    Icons.medical_services_rounded,
    Icons.menu_book_rounded,
    Icons.favorite_rounded,
    Icons.home_rounded,
  ];

  // Satu palet konsisten: navy untuk ikon, cream untuk latar, gold sebagai aksen.
  final List<Color> _availableColors = [
    const Color(0xFFF7F4EC),
    const Color(0xFFF7F4EC),
    const Color(0xFFF7F4EC),
    const Color(0xFFF7F4EC),
    const Color(0xFFF7F4EC),
    const Color(0xFFF7F4EC),
  ];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await AppDatabase.getCategories();

      if (!mounted) return;

      setState(() {
        _categories = categories;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint('Gagal memuat kategori: $error');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memuat kategori.'),
        ),
      );
    }
  }

  String _iconToName(IconData icon) {
    if (icon == Icons.restaurant_rounded) return 'restaurant';
    if (icon == Icons.local_drink_rounded) return 'local_drink';
    if (icon == Icons.shower_rounded) return 'shower';
    if (icon == Icons.wc_rounded) return 'wc';
    if (icon == Icons.toys_rounded) return 'toys';
    if (icon == Icons.shopping_cart_rounded) return 'shopping_cart';
    if (icon == Icons.medical_services_rounded) {
      return 'medical_services';
    }
    if (icon == Icons.menu_book_rounded) return 'menu_book';
    if (icon == Icons.favorite_rounded) return 'favorite';
    if (icon == Icons.home_rounded) return 'home';

    return 'category';
  }

  IconData _nameToIcon(String name) {
    return switch (name) {
      'restaurant' => Icons.restaurant_rounded,
      'local_drink' => Icons.local_drink_rounded,
      'shower' => Icons.shower_rounded,
      'wc' => Icons.wc_rounded,
      'toys' => Icons.toys_rounded,
      'shopping_cart' => Icons.shopping_cart_rounded,
      'medical_services' => Icons.medical_services_rounded,
      'menu_book' => Icons.menu_book_rounded,
      'favorite' => Icons.favorite_rounded,
      'home' => Icons.home_rounded,
      _ => Icons.category_rounded,
    };
  }

  Future<String?> _pickAndStoreCategoryImage() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 95,
        maxWidth: 2400,
      );
      if (picked == null) return null;

      final cropped = await ImageCropper().cropImage(
        sourcePath: picked.path,
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 95,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Atur Foto Kategori',
            toolbarColor: const Color(0xFFF28AB2),
            toolbarWidgetColor: Colors.white,
            activeControlsWidgetColor: const Color(0xFFF28AB2),
            backgroundColor: Colors.white,
            lockAspectRatio: false,
            hideBottomControls: false,
            initAspectRatio: CropAspectRatioPreset.ratio4x3,
            aspectRatioPresets: const [
              CropAspectRatioPreset.original,
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio4x3,
              CropAspectRatioPreset.ratio16x9,
            ],
          ),
          IOSUiSettings(
            title: 'Atur Foto Kategori',
            aspectRatioLockEnabled: false,
            resetAspectRatioEnabled: true,
            aspectRatioPresets: const [
              CropAspectRatioPreset.original,
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio4x3,
              CropAspectRatioPreset.ratio16x9,
            ],
          ),
        ],
      );
      if (cropped == null) return null;

      final directory = await getApplicationDocumentsDirectory();
      final imagesDirectory = Directory('${directory.path}/category_images');
      if (!await imagesDirectory.exists()) {
        await imagesDirectory.create(recursive: true);
      }

      final storedFile = File(
        '${imagesDirectory.path}/category_${DateTime.now().microsecondsSinceEpoch}.jpg',
      );
      await File(cropped.path).copy(storedFile.path);
      return storedFile.path;
    } catch (error) {
      debugPrint('Gagal memilih foto kategori: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Foto kategori gagal dipilih. Coba lagi.')),
        );
      }
      return null;
    }
  }

  Future<void> _showCategoryDialog({int? id}) async {
    final isEditing = id != null;
    final existingCategory = isEditing
        ? _categories.firstWhere((category) => category['id'] == id)
        : null;

    _categoryController.text = existingCategory?['name'] as String? ?? '';
    final existingVisual = existingCategory?['icon'] as String? ?? 'category';
    String? selectedPhotoPath = _categoryPhotoPath(existingVisual);
    String selectedIconName = selectedPhotoPath == null
        ? existingVisual
        : 'category';
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        bool isSaving = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            final iconColor = const Color(0xFFB95F82);
            Widget categoryPreview() {
              return Container(
                width: double.infinity,
                height: 132,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE6EF),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFF8D4E1)),
                ),
                clipBehavior: Clip.antiAlias,
                child: selectedPhotoPath != null
                    ? Image.file(
                        File(selectedPhotoPath!),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Center(
                          child: Icon(_nameToIcon(selectedIconName), size: 54, color: iconColor),
                        ),
                      )
                    : Center(
                        child: Icon(_nameToIcon(selectedIconName), size: 54, color: iconColor),
                      ),
              );
            }

            return AlertDialog(
              backgroundColor: const Color(0xFFFFFEFA),
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
              contentPadding: const EdgeInsets.fromLTRB(22, 8, 22, 10),
              actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              title: Text(
                isEditing ? 'Ubah Kategori' : 'Tambah Kategori',
                style: const TextStyle(
                  fontFamily: 'Baloo2', fontSize: 22,
                  fontWeight: FontWeight.bold, color: Color(0xFF553B3D),
                ),
              ),
              content: SizedBox(
                width: 420,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 590),
                  child: SingleChildScrollView(
                    child: Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          categoryPreview(),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: isSaving
                                      ? null
                                      : () async {
                                          final path = await _pickAndStoreCategoryImage();
                                          if (path == null || !dialogContext.mounted) return;
                                          setDialogState(() {
                                            selectedPhotoPath = path;
                                          });
                                        },
                                  icon: const Icon(Icons.add_photo_alternate_rounded),
                                  label: const Text('Pakai foto'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: iconColor,
                                    side: const BorderSide(color: Color(0xFFF0BFD0)),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                  ),
                                ),
                              ),
                              if (selectedPhotoPath != null) ...[
                                const SizedBox(width: 8),
                                IconButton.filledTonal(
                                  tooltip: 'Kembali ke ikon',
                                  onPressed: isSaving
                                      ? null
                                      : () => setDialogState(() => selectedPhotoPath = null),
                                  icon: const Icon(Icons.restart_alt_rounded),
                                  style: IconButton.styleFrom(
                                    foregroundColor: iconColor,
                                    backgroundColor: const Color(0xFFFFE6EF),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 17),
                          const Text(
                            'Atau pilih ikon',
                            style: TextStyle(
                              fontFamily: 'Nunito', fontSize: 13,
                              fontWeight: FontWeight.w800, color: Color(0xFF553B3D),
                            ),
                          ),
                          const SizedBox(height: 9),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _availableIcons.length,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 5, crossAxisSpacing: 8, mainAxisSpacing: 8,
                              childAspectRatio: 1,
                            ),
                            itemBuilder: (context, index) {
                              final availableIcon = _availableIcons[index];
                              final iconName = _iconToName(availableIcon);
                              final isSelected = selectedPhotoPath == null && selectedIconName == iconName;
                              return Material(
                                color: isSelected ? const Color(0xFFFFD8E5) : const Color(0xFFFFF3F6),
                                borderRadius: BorderRadius.circular(14),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: isSaving
                                      ? null
                                      : () => setDialogState(() {
                                            selectedPhotoPath = null;
                                            selectedIconName = iconName;
                                          }),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: isSelected ? iconColor : const Color(0xFFF5DFE7),
                                        width: isSelected ? 2 : 1,
                                      ),
                                    ),
                                    child: Icon(availableIcon, color: iconColor, size: 25),
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 17),
                          TextFormField(
                            controller: _categoryController,
                            autofocus: !isEditing,
                            style: const TextStyle(fontFamily: 'Nunito', fontSize: 16),
                            maxLength: 30,
                            decoration: InputDecoration(
                              labelText: 'Nama kategori',
                              hintText: 'Contoh: Istirahat',
                              labelStyle: const TextStyle(fontFamily: 'Nunito'),
                              hintStyle: const TextStyle(fontFamily: 'Nunito'),
                              filled: true,
                              fillColor: const Color(0xFFFFF8F5),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(color: Color(0xFFF0D9E1)),
                              ),
                            ),
                            validator: (value) {
                              final name = value?.trim() ?? '';
                              if (name.isEmpty) return 'Nama kategori wajib diisi.';
                              final duplicate = _categories.any((category) {
                                final sameName = (category['name'] as String).trim().toLowerCase() == name.toLowerCase();
                                return sameName && category['id'] != id;
                              });
                              if (duplicate) return 'Nama kategori sudah ada.';
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Batal', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.bold)),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setDialogState(() => isSaving = true);
                          final name = _categoryController.text.trim();
                          final visualValue = selectedPhotoPath != null
                              ? 'photo:$selectedPhotoPath'
                              : selectedIconName;
                          try {
                            if (isEditing) {
                              await AppDatabase.updateCategory(
                                id: id!,
                                name: name,
                                icon: visualValue,
                                color: existingCategory!['color'] as int? ?? const Color(0xFFFFE6EF).toARGB32(),
                              );
                            } else {
                              final color = _availableColors[_categories.length % _availableColors.length];
                              await AppDatabase.insertCategory(
                                name: name,
                                icon: visualValue,
                                color: color.toARGB32(),
                              );
                            }

                            await _loadCategories();
                            if (!mounted) return;
                            setState(() => _hasChanges = true);
                            if (dialogContext.mounted) Navigator.pop(dialogContext);
                            if (!mounted) return;
                            showAppNotice(
                              context,
                              title: 'Berhasil!',
                              message: isEditing ? 'Kategori berhasil diubah.' : 'Kategori berhasil ditambahkan.',
                              icon: Icons.check_circle_rounded,
                            );
                          } catch (error) {
                            debugPrint('Gagal menyimpan kategori: $error');
                            if (!dialogContext.mounted) return;
                            setDialogState(() => isSaving = false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Gagal menyimpan kategori.')),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF28AB2),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(isSaving ? 'Menyimpan...' : 'Simpan', style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _deleteCategory(int id) async {
    final category = _categories.firstWhere(
      (item) => item['id'] == id,
    );

    final name = category['name'] as String;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
  'Hapus kategori?',
  style: TextStyle(
    fontFamily: 'Baloo2',
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: Color(0xFF8A5A66),
  ),
),
content: Text(
  'Kategori "$name" akan dihapus dari daftar.',
  style: const TextStyle(
    fontFamily: 'Nunito',
    fontSize: 15,
    color: Color(0xFF64748B),
  ),
),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
  'Batal',
  style: TextStyle(
    fontFamily: 'Nunito',
    fontWeight: FontWeight.bold,
  ),
),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await AppDatabase.deleteCategory(id);

      await _loadCategories();

      if (!mounted) return;

      setState(() {
        _hasChanges = true;
      });

      showAppNotice(
        context,
        title: 'Kategori dihapus',
        message: 'Kategori berhasil dihapus.',
        icon: Icons.check_circle_rounded,
      );
    } catch (error) {
      debugPrint('Gagal menghapus kategori: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menghapus kategori.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFFFFF8F2);
    const ink = Color(0xFF553B3D);
    const muted = Color(0xFF967B7A);
    const pink = Color(0xFFE879A5);
    const palePink = Color(0xFFFFE6EF);
    const border = Color(0xFFF2DFDA);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'Kelola Kategori',
          style: TextStyle(
            fontFamily: 'Baloo2',
            fontWeight: FontWeight.bold,
            color: ink,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context, _hasChanges),
        ),
        backgroundColor: background,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFE7EF), Color(0xFFFFF0E5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: const Color(0xFFF8D4E1)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(19),
                    ),
                    child: const Icon(Icons.category_rounded, color: pink, size: 30),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Kelompokkan aktivitas',
                          style: TextStyle(
                            fontFamily: 'Baloo2',
                            fontSize: 19,
                            height: 1.15,
                            fontWeight: FontWeight.bold,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Buat kategori agar item lebih rapi dan mudah ditemukan.',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 12.5,
                            height: 1.35,
                            color: muted,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            '${_categories.length} kategori tersedia',
                            style: const TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Daftar kategori',
                    style: TextStyle(
                      fontFamily: 'Baloo2',
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: ink,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                  decoration: BoxDecoration(
                    color: palePink,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    '${_categories.length} item',
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFB84D7C),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: pink))
                : _categories.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 94,
                                height: 94,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFFE6EF),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.widgets_rounded, size: 43, color: pink),
                              ),
                              const SizedBox(height: 18),
                              const Text(
                                'Belum ada kategori',
                                style: TextStyle(
                                  fontFamily: 'Baloo2',
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: ink,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Tambahkan kategori pertama untuk mulai merapikan item.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 13,
                                  height: 1.4,
                                  color: muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(18, 2, 18, 100),
                        itemCount: _categories.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final category = _categories[index];
                          final id = category['id'] as int;
                          final name = category['name'] as String;
                          final iconName = category['icon'] as String? ?? 'category';
                          final categoryImagePath = _categoryPhotoPath(iconName);

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(21),
                              border: Border.all(color: border),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF8D5B5F).withValues(alpha: 0.045),
                                  blurRadius: 14,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.fromLTRB(13, 7, 8, 7),
                              leading: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: index.isEven ? const Color(0xFFFFE6EF) : const Color(0xFFFFF0D9),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: categoryImagePath != null
                                    ? Image.file(
                                        File(categoryImagePath),
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Icon(
                                          _nameToIcon('category'),
                                          color: index.isEven ? pink : const Color(0xFFBD8540),
                                          size: 25,
                                        ),
                                      )
                                    : Icon(
                                        _nameToIcon(iconName),
                                        color: index.isEven ? pink : const Color(0xFFBD8540),
                                        size: 25,
                                      ),
                              ),
                              title: Text(
                                name,
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: ink,
                                ),
                              ),
                              subtitle: const Padding(
                                padding: EdgeInsets.only(top: 3),
                                child: Text(
                                  'Kategori aktivitas',
                                  style: TextStyle(
                                    fontFamily: 'Nunito',
                                    fontSize: 11,
                                    color: muted,
                                  ),
                                ),
                              ),
                              trailing: PopupMenuButton<String>(
                                tooltip: 'Opsi kategori',
                                icon: const Icon(Icons.more_horiz_rounded, color: muted),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    _showCategoryDialog(id: id);
                                  } else if (value == 'delete') {
                                    _deleteCategory(id);
                                  }
                                },
                                itemBuilder: (context) => const [
                                  PopupMenuItem(value: 'edit', child: Text('Ubah kategori')),
                                  PopupMenuItem(value: 'delete', child: Text('Hapus kategori')),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: pink,
        foregroundColor: Colors.white,
        elevation: 4,
        onPressed: _isLoading ? null : () => _showCategoryDialog(),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Tambah Kategori',
          style: TextStyle(fontFamily: 'Baloo2', fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}


class ManageItemsScreen extends StatefulWidget {
  const ManageItemsScreen({super.key});

  @override
  State<ManageItemsScreen> createState() => _ManageItemsScreenState();
}

class _ManageItemsScreenState extends State<ManageItemsScreen> {
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _items = [];
  bool _isLoading = true;
  bool _hasChanges = false;

  final _nameController = TextEditingController();
  final _emojiController = TextEditingController(text: '📦');

  int? _selectedCategoryId;
  String? _selectedImagePath;
  String? _selectedAudioPath;
  String? _selectedPhraseAudioPath;

  AudioRecorder? _activeItemAudioRecorder;
  String? _activeItemRecordingType;
  String? _activeItemRecordingPath;

  static const List<String> _emojis = [
    '🍚', '🍞', '🥣', '🍌', '💧', '🥛', '🧃', '🫖',
    '🧼', '🧴', '🪥', '🛁', '🚽', '🧻', '⚽', '🧸',
    '🧩', '🍪', '🍬', '🤕', '🤒', '📚', '✏️', '🎨',
    '📦', '🛍️',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emojiController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final categories = await AppDatabase.getCategories();
      final items = <Map<String, dynamic>>[];

      for (final category in categories) {
        final categoryId = category['id'] as int;
        final categoryItems =
            await AppDatabase.getItemsByCategory(categoryId);

        for (final item in categoryItems) {
          items.add({
            ...item,
            'category_name': category['name'],
          });
        }
      }

      if (!mounted) return;

      setState(() {
        _categories = categories;
        _items = items;
        _isLoading = false;

        if (_selectedCategoryId != null &&
            !_categories.any(
              (category) => category['id'] == _selectedCategoryId,
            )) {
          _selectedCategoryId = null;
        }

      });
    } catch (error) {
      debugPrint('Gagal memuat item: $error');

      if (!mounted) return;

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memuat item.')),
      );
    }
  }

  Future<String?> _pickAndStoreImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 95,
      maxWidth: 2400,
    );
    if (picked == null) return null;

    // Buka editor agar pengguna bisa mengatur sendiri bagian foto yang terlihat.
    final cropped = await ImageCropper().cropImage(
      sourcePath: picked.path,
      compressFormat: ImageCompressFormat.jpg,
      compressQuality: 95,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Atur Foto Item',
          toolbarColor: const Color(0xFFF28AB2),
          toolbarWidgetColor: Colors.white,
          activeControlsWidgetColor: const Color(0xFFF28AB2),
          backgroundColor: Colors.white,
          lockAspectRatio: false,
          hideBottomControls: false,
          initAspectRatio: CropAspectRatioPreset.original,
          aspectRatioPresets: const [
            CropAspectRatioPreset.original,
            CropAspectRatioPreset.square,
            CropAspectRatioPreset.ratio4x3,
            CropAspectRatioPreset.ratio16x9,
          ],
        ),
        IOSUiSettings(
          title: 'Atur Foto Item',
          aspectRatioLockEnabled: false,
          resetAspectRatioEnabled: true,
          aspectRatioPresets: const [
            CropAspectRatioPreset.original,
            CropAspectRatioPreset.square,
            CropAspectRatioPreset.ratio4x3,
            CropAspectRatioPreset.ratio16x9,
          ],
        ),
      ],
    );
    if (cropped == null) return null;

    final directory = await getApplicationDocumentsDirectory();
    final imagesDirectory = Directory('${directory.path}/item_images');
    if (!await imagesDirectory.exists()) {
      await imagesDirectory.create(recursive: true);
    }

    final storedFile = File(
      '${imagesDirectory.path}/item_${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    await File(cropped.path).copy(storedFile.path);
    return storedFile.path;
  }

  
Future<String?> _pickAndStoreAudio() async {
  
final files = await FilePicker.pickFiles(
  type: FileType.custom,
  allowedExtensions: [
    'mp3',
    'wav',
    'm4a',
    'aac',
    'ogg',
    'flac',
    'wma',
    'opus',
  ],
);

if (files.isEmpty) return null;

final pickedFile = files.first;
final sourcePath = pickedFile.path;

if (sourcePath == null) {
  throw Exception('File audio tidak memiliki path.');
}


  final directory = await getApplicationDocumentsDirectory();
  final audioDirectory = Directory(
    '${directory.path}/item_audio',
  );

  if (!await audioDirectory.exists()) {
    await audioDirectory.create(recursive: true);
  }

  final extension = pickedFile.extension == null
      ? '.mp3'
      : '.${pickedFile.extension}';

  final storedFile = File(
    '${audioDirectory.path}/audio_${DateTime.now().microsecondsSinceEpoch}$extension',
  );

  await File(sourcePath).copy(storedFile.path);

  return storedFile.path;
}


  Future<void> _toggleItemAudioRecording({
    required String type,
    required BuildContext dialogContext,
    required StateSetter setDialogState,
  }) async {
    // Menekan tombol yang sedang merekam berarti menyelesaikan rekaman.
    if (_activeItemRecordingType == type && _activeItemAudioRecorder != null) {
      final recorder = _activeItemAudioRecorder!;
      final recordingPath = _activeItemRecordingPath;
      try {
        final resultPath = await recorder.stop();
        final finalPath = resultPath ?? recordingPath;
        await recorder.dispose();
        _activeItemAudioRecorder = null;
        _activeItemRecordingType = null;
        _activeItemRecordingPath = null;

        if (finalPath == null ||
            !await File(finalPath).exists() ||
            await File(finalPath).length() == 0) {
          if (dialogContext.mounted) {
            setDialogState(() {});
            ScaffoldMessenger.of(dialogContext).showSnackBar(
              const SnackBar(content: Text('Rekaman belum menghasilkan audio. Coba rekam lagi.')),
            );
          }
          return;
        }

        if (type == 'name') {
          _selectedAudioPath = finalPath;
        } else {
          _selectedPhraseAudioPath = finalPath;
        }
        if (dialogContext.mounted) {
          setDialogState(() {});
          ScaffoldMessenger.of(dialogContext).showSnackBar(
            const SnackBar(content: Text('Rekaman berhasil disimpan.')),
          );
        }
      } catch (error) {
        debugPrint('Gagal menyelesaikan rekaman audio: $error');
        try {
          await recorder.dispose();
        } catch (_) {}
        _activeItemAudioRecorder = null;
        _activeItemRecordingType = null;
        _activeItemRecordingPath = null;
        if (dialogContext.mounted) {
          setDialogState(() {});
          ScaffoldMessenger.of(dialogContext).showSnackBar(
            const SnackBar(content: Text('Rekaman gagal disimpan. Coba lagi.')),
          );
        }
      }
      return;
    }

    // Hanya satu audio boleh direkam pada satu waktu.
    if (_activeItemRecordingType != null || _activeItemAudioRecorder != null) {
      if (dialogContext.mounted) {
        ScaffoldMessenger.of(dialogContext).showSnackBar(
          const SnackBar(content: Text('Selesaikan rekaman yang sedang berjalan terlebih dahulu.')),
        );
      }
      return;
    }

    AudioRecorder? recorder;
    String? outputPath;
    try {
      recorder = AudioRecorder();
      final hasPermission = await recorder.hasPermission();
      if (!hasPermission) {
        await recorder.dispose();
        if (dialogContext.mounted) {
          showAppNotice(
            dialogContext,
            title: 'Izin mikrofon diperlukan',
            message: 'Izinkan akses mikrofon agar suara bisa direkam langsung dari aplikasi.',
            icon: Icons.mic_none_rounded,
            isError: true,
          );
        }
        return;
      }

      final directory = await getApplicationDocumentsDirectory();
      final audioDirectory = Directory('${directory.path}/item_audio');
      if (!await audioDirectory.exists()) {
        await audioDirectory.create(recursive: true);
      }
      final prefix = type == 'name' ? 'rekaman_nama' : 'rekaman_kalimat';
      outputPath = '${audioDirectory.path}/${prefix}_${DateTime.now().microsecondsSinceEpoch}.m4a';

      await recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: outputPath,
      );

      _activeItemAudioRecorder = recorder;
      _activeItemRecordingType = type;
      _activeItemRecordingPath = outputPath;
      if (dialogContext.mounted) {
        setDialogState(() {});
        ScaffoldMessenger.of(dialogContext).showSnackBar(
          SnackBar(
            content: Text(type == 'name'
                ? 'Sedang merekam nama item. Tekan “Selesai Rekam” jika selesai.'
                : 'Sedang merekam kalimat kebutuhan. Tekan “Selesai Rekam” jika selesai.'),
          ),
        );
      }
    } catch (error) {
      debugPrint('Gagal memulai rekaman audio: $error');
      if (recorder != null) {
        try {
          await recorder.dispose();
        } catch (_) {}
      }
      if (outputPath != null) {
        try {
          final partialFile = File(outputPath);
          if (await partialFile.exists()) await partialFile.delete();
        } catch (_) {}
      }
      if (dialogContext.mounted) {
        setDialogState(() {});
        ScaffoldMessenger.of(dialogContext).showSnackBar(
          const SnackBar(content: Text('Tidak bisa memulai rekaman. Periksa izin mikrofon lalu coba lagi.')),
        );
      }
    }
  }

  Future<void> _showItemDialog({Map<String, dynamic>? item}) async {
    if (_categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tambahkan kategori terlebih dahulu.'),
        ),
      );
      return;
    }

    final isEditing = item != null;
    final formKey = GlobalKey<FormState>();

    _nameController.text = item?['name'] as String? ?? '';
    _emojiController.text = item?['emoji'] as String? ?? '📦';
    _selectedImagePath = item?['image_path'] as String?;
    _selectedAudioPath = item?['audio_path'] as String?;
    _selectedPhraseAudioPath = item?['phrase_audio_path'] as String?;

    int selectedId = item?['category_id'] as int? ??
        _selectedCategoryId ??
        _categories.first['id'] as int;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        bool isSaving = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            final media = MediaQuery.of(context);
            final screenHeight = media.size.height;
            final dialogHeight = (screenHeight - media.viewInsets.bottom - 36)
                .clamp(320.0, screenHeight * 0.86)
                .toDouble();
            final selectedCategory = _categories.firstWhere(
              (category) => category['id'] == selectedId,
              orElse: () => _categories.first,
            );
            final hasImage = _selectedImagePath != null &&
                _selectedImagePath!.trim().isNotEmpty;
            final hasNameAudio = _selectedAudioPath != null &&
                _selectedAudioPath!.trim().isNotEmpty;
            final hasPhraseAudio = _selectedPhraseAudioPath != null &&
                _selectedPhraseAudioPath!.trim().isNotEmpty;

            InputDecoration inputDecoration(String label, String hint, IconData icon) {
              return InputDecoration(
                labelText: label,
                hintText: hint,
                prefixIcon: Icon(icon, color: const Color(0xFFB76C91)),
                filled: true,
                fillColor: const Color(0xFFFFFAF7),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFEEDDE2)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFEEDDE2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFE879A5), width: 1.7),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFD85C62)),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFD85C62), width: 1.7),
                ),
                labelStyle: const TextStyle(fontFamily: 'Nunito', color: Color(0xFF8A6C70)),
                hintStyle: const TextStyle(fontFamily: 'Nunito', color: Color(0xFFB9A6A8)),
              );
            }

            Widget sectionHeading(String number, String title, String helper) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFE3EE),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        number,
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFB84D7C),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontFamily: 'Baloo2',
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF553B3D),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            helper,
                            style: const TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 12,
                              color: Color(0xFF957E80),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            Widget audioOption({
              required IconData icon,
              required String title,
              required String helper,
              required bool isAdded,
              required bool isRecording,
              required bool recordingBlocked,
              required String pickLabel,
              required VoidCallback onPick,
              required VoidCallback onRecord,
              required VoidCallback onRemove,
            }) {
              return Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFF0E1E5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFEAF1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(icon, color: const Color(0xFFB76C91), size: 22),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF553B3D),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                helper,
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 11,
                                  color: Color(0xFF957E80),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 11),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                                    color: isRecording
                                        ? const Color(0xFFFFE6E5)
                                        : (isAdded ? const Color(0xFFEAF4E8) : const Color(0xFFFFF3E7)),
                                    borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isRecording
                                      ? Icons.fiber_manual_record_rounded
                                      : (isAdded ? Icons.check_circle_rounded : Icons.info_outline_rounded),
                                  size: 16,
                                  color: isRecording
                                      ? const Color(0xFFD64242)
                                      : (isAdded ? const Color(0xFF4E8657) : const Color(0xFFB37A42)),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    isRecording
                                        ? 'Sedang merekam suara…'
                                        : (isAdded ? 'Audio sudah ditambahkan' : 'Belum ada audio'),
                                    style: TextStyle(
                                      fontFamily: 'Nunito',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: isRecording
                                          ? const Color(0xFFD64242)
                                          : (isAdded ? const Color(0xFF4E8657) : const Color(0xFF9C6B39)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (isAdded)
                          IconButton.filledTonal(
                            tooltip: 'Hapus audio',
                            onPressed: isSaving ? null : onRemove,
                            style: IconButton.styleFrom(
                              backgroundColor: const Color(0xFFFFE6E5),
                              foregroundColor: const Color(0xFFB95151),
                              minimumSize: const Size(44, 44),
                            ),
                            icon: const Icon(Icons.delete_outline_rounded),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 46,
                            child: OutlinedButton.icon(
                              onPressed: (isSaving || isRecording || recordingBlocked) ? null : onPick,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFB14F7A),
                                side: const BorderSide(color: Color(0xFFE9B7CA)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                              ),
                              icon: Icon(isAdded ? Icons.swap_horiz_rounded : Icons.audio_file_rounded, size: 18),
                              label: Text(
                                isAdded ? 'Ganti file' : 'Pilih file',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w900, fontSize: 12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SizedBox(
                            height: 46,
                            child: FilledButton.icon(
                              onPressed: (isSaving || recordingBlocked)
                                  ? null
                                  : onRecord,
                              style: FilledButton.styleFrom(
                                backgroundColor: isRecording
                                    ? const Color(0xFFD94D55)
                                    : const Color(0xFFFFE3EE),
                                foregroundColor: isRecording
                                    ? Colors.white
                                    : const Color(0xFFB14F7A),
                                disabledBackgroundColor: const Color(0xFFF3E9EC),
                                disabledForegroundColor: const Color(0xFFB9A6AC),
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              icon: Icon(
                                isRecording ? Icons.stop_circle_rounded : Icons.mic_rounded,
                                size: 18,
                              ),
                              label: Text(
                                isRecording ? 'Selesai rekam' : 'Rekam suara',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w900, fontSize: 12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }

            return Dialog(
              backgroundColor: const Color(0xFFFFFEFA),
              surfaceTintColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
              child: SizedBox(
                width: 520,
                height: dialogHeight,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 18, 14, 18),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFFFE3EE), Color(0xFFFFF0E2)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.8),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              isEditing ? Icons.edit_rounded : Icons.add_box_rounded,
                              color: const Color(0xFFB84D7C),
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isEditing ? 'Ubah Item' : 'Tambah Item Baru',
                                  style: const TextStyle(
                                    fontFamily: 'Baloo2',
                                    fontSize: 21,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF553B3D),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'Ikuti bagian di bawah ini',
                                  style: TextStyle(
                                    fontFamily: 'Nunito',
                                    fontSize: 12,
                                    color: Color(0xFF896E72),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Tutup',
                            onPressed: isSaving ? null : () => Navigator.pop(dialogContext),
                            icon: const Icon(Icons.close_rounded, color: Color(0xFF7E6065)),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Form(
                        key: formKey,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
                          children: [
                            sectionHeading('1', 'Informasi item', 'Pilih kategori dan tulis nama yang mudah dikenali.'),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFFF0E1E5)),
                              ),
                              child: Column(
                                children: [
                                  DropdownButtonFormField<int>(
                                    value: selectedId,
                                    isExpanded: true,
                                    decoration: inputDecoration('Kategori item', 'Pilih kategori', Icons.category_rounded),
                                    style: const TextStyle(
                                      fontFamily: 'Nunito',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF553B3D),
                                    ),
                                    items: _categories.map((category) {
                                      return DropdownMenuItem<int>(
                                        value: category['id'] as int,
                                        child: Text(category['name'] as String, overflow: TextOverflow.ellipsis),
                                      );
                                    }).toList(),
                                    onChanged: isSaving
                                        ? null
                                        : (value) {
                                            if (value != null) {
                                              setDialogState(() => selectedId = value);
                                            }
                                          },
                                  ),
                                  const SizedBox(height: 13),
                                  TextFormField(
                                    controller: _nameController,
                                    maxLength: 40,
                                    onChanged: (_) => setDialogState(() {}),
                                    style: const TextStyle(
                                      fontFamily: 'Nunito',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF553B3D),
                                    ),
                                    decoration: inputDecoration('Nama item', 'Contoh: Cuci tangan', Icons.text_fields_rounded),
                                    validator: (value) {
                                      if (value == null || value.trim().isEmpty) {
                                        return 'Nama item perlu diisi.';
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 22),
                            sectionHeading('2', 'Gambar atau ikon', 'Pilih foto sendiri atau gunakan ikon yang mudah dikenali.'),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF8F3),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFFF0E1D9)),
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    height: 150,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFEAF1),
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: hasImage
                                        ? Image.file(
                                            File(_selectedImagePath!),
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => Center(
                                              child: Text(_emojiController.text, style: const TextStyle(fontSize: 65)),
                                            ),
                                          )
                                        : Center(
                                            child: Text(_emojiController.text, style: const TextStyle(fontSize: 65)),
                                          ),
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.remove_red_eye_rounded, color: Color(0xFFB76C91), size: 19),
                                        const SizedBox(width: 9),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                _nameController.text.trim().isEmpty ? 'Pratinjau nama item' : _nameController.text.trim(),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontFamily: 'Nunito',
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w900,
                                                  color: Color(0xFF553B3D),
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                'Kategori: ${selectedCategory['name']}',
                                                style: const TextStyle(fontFamily: 'Nunito', fontSize: 11, color: Color(0xFF957E80)),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: SizedBox(
                                          height: 48,
                                          child: ElevatedButton.icon(
                                            onPressed: isSaving
                                                ? null
                                                : () async {
                                                    try {
                                                      final path = await _pickAndStoreImage();
                                                      if (path != null) setDialogState(() => _selectedImagePath = path);
                                                    } catch (error) {
                                                      debugPrint('Gagal memilih gambar: $error');
                                                      if (dialogContext.mounted) {
                                                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                                                          const SnackBar(content: Text('Foto gagal dipilih. Coba lagi.')),
                                                        );
                                                      }
                                                    }
                                                  },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(0xFFE879A5),
                                              foregroundColor: Colors.white,
                                              elevation: 0,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                            ),
                                            icon: const Icon(Icons.photo_library_rounded),
                                            label: const Text('Pilih foto', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w900)),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 9),
                                      Expanded(
                                        child: SizedBox(
                                          height: 48,
                                          child: OutlinedButton.icon(
                                            onPressed: isSaving
                                                ? null
                                                : () => setDialogState(() => _selectedImagePath = null),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: const Color(0xFFB14F7A),
                                              side: const BorderSide(color: Color(0xFFE9B7CA)),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                            ),
                                            icon: const Icon(Icons.emoji_emotions_rounded),
                                            label: const Text('Pakai ikon', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w900)),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 15),
                                  const Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      'Pilih ikon',
                                      style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w900, color: Color(0xFF553B3D)),
                                    ),
                                  ),
                                  const SizedBox(height: 9),
                                  Wrap(
                                    spacing: 7,
                                    runSpacing: 7,
                                    children: _emojis.map((emoji) {
                                      final selected = _emojiController.text == emoji && !hasImage;
                                      return InkWell(
                                        onTap: isSaving
                                            ? null
                                            : () => setDialogState(() {
                                                  _emojiController.text = emoji;
                                                  _selectedImagePath = null;
                                                }),
                                        borderRadius: BorderRadius.circular(13),
                                        child: AnimatedContainer(
                                          duration: const Duration(milliseconds: 130),
                                          width: 45,
                                          height: 45,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: selected ? const Color(0xFFFFE3EE) : Colors.white,
                                            borderRadius: BorderRadius.circular(13),
                                            border: Border.all(
                                              color: selected ? const Color(0xFFE879A5) : const Color(0xFFEEDDE2),
                                              width: selected ? 2 : 1,
                                            ),
                                          ),
                                          child: Text(emoji, style: const TextStyle(fontSize: 25)),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 22),
                            sectionHeading('3', 'Suara item', 'Audio tidak wajib. Tambahkan jika file suaranya tersedia.'),
                            audioOption(
                              icon: Icons.volume_up_rounded,
                              title: 'Nama item',
                              helper: 'Pilih file audio atau rekam langsung.',
                              isAdded: hasNameAudio,
                              isRecording: _activeItemRecordingType == 'name',
                              recordingBlocked: _activeItemRecordingType != null && _activeItemRecordingType != 'name',
                              pickLabel: 'Pilih audio nama',
                              onRecord: () => _toggleItemAudioRecording(
                                type: 'name',
                                dialogContext: dialogContext,
                                setDialogState: setDialogState,
                              ),
                              onPick: () async {
                                try {
                                  final path = await _pickAndStoreAudio();
                                  if (path != null) setDialogState(() => _selectedAudioPath = path);
                                } catch (error) {
                                  debugPrint('Gagal memilih audio nama: $error');
                                  if (dialogContext.mounted) {
                                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                                      const SnackBar(content: Text('Audio nama gagal dipilih.')),
                                    );
                                  }
                                }
                              },
                              onRemove: () => setDialogState(() => _selectedAudioPath = ''),
                            ),
                            const SizedBox(height: 10),
                            audioOption(
                              icon: Icons.record_voice_over_rounded,
                              title: 'Kalimat kebutuhan',
                              helper: 'Pilih file audio atau rekam langsung.',
                              isAdded: hasPhraseAudio,
                              isRecording: _activeItemRecordingType == 'phrase',
                              recordingBlocked: _activeItemRecordingType != null && _activeItemRecordingType != 'phrase',
                              pickLabel: 'Pilih audio kalimat',
                              onRecord: () => _toggleItemAudioRecording(
                                type: 'phrase',
                                dialogContext: dialogContext,
                                setDialogState: setDialogState,
                              ),
                              onPick: () async {
                                try {
                                  final path = await _pickAndStoreAudio();
                                  if (path != null) setDialogState(() => _selectedPhraseAudioPath = path);
                                } catch (error) {
                                  debugPrint('Gagal memilih audio kalimat: $error');
                                  if (dialogContext.mounted) {
                                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                                      const SnackBar(content: Text('Audio kalimat gagal dipilih.')),
                                    );
                                  }
                                }
                              },
                              onRemove: () => setDialogState(() => _selectedPhraseAudioPath = ''),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFFAF7),
                        border: Border(top: BorderSide(color: Color(0xFFF0E1E5))),
                        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 50,
                              child: OutlinedButton(
                                onPressed: isSaving ? null : () => Navigator.pop(dialogContext),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF8A6C70),
                                  side: const BorderSide(color: Color(0xFFE8D7DB)),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                ),
                                child: const Text('Batal', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w900)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: SizedBox(
                              height: 50,
                              child: ElevatedButton.icon(
                                onPressed: (isSaving || _activeItemRecordingType != null)
                                    ? null
                                    : () async {
                                        if (!formKey.currentState!.validate()) return;
                                        setDialogState(() => isSaving = true);
                                        try {
                                          final name = _nameController.text.trim();
                                          final emoji = _emojiController.text.trim();
                                          if (isEditing) {
                                            await AppDatabase.updateItem(
                                              id: item['id'] as int,
                                              name: name,
                                              emoji: emoji,
                                              categoryId: selectedId,
                                              imagePath: _selectedImagePath ?? '',
                                              audioPath: _selectedAudioPath ?? '',
                                              phraseAudioPath: _selectedPhraseAudioPath ?? '',
                                            );
                                          } else {
                                            await AppDatabase.insertItem(
                                              categoryId: selectedId,
                                              name: name,
                                              emoji: emoji,
                                              imagePath: _selectedImagePath,
                                              audioPath: _selectedAudioPath,
                                              phraseAudioPath: _selectedPhraseAudioPath,
                                            );
                                          }

                                          if (!mounted || !dialogContext.mounted) return;
                                          _hasChanges = true;
                                          _selectedCategoryId = selectedId;
                                          Navigator.pop(dialogContext);
                                          await _loadData();
                                          if (!mounted) return;
                                          showAppNotice(
                                            context,
                                            title: 'Berhasil!',
                                            message: isEditing ? 'Item berhasil diubah.' : 'Item berhasil ditambahkan.',
                                            icon: Icons.check_circle_rounded,
                                          );
                                        } catch (error) {
                                          debugPrint('Gagal menyimpan item: $error');
                                          if (!mounted || !dialogContext.mounted) return;
                                          setDialogState(() => isSaving = false);
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Gagal menyimpan item. Periksa kembali lalu coba lagi.')),
                                          );
                                        }
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFE879A5),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                ),
                                icon: isSaving
                                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                    : const Icon(Icons.save_rounded),
                                label: Text(
                                  isSaving ? 'Menyimpan...' : 'Simpan Item',
                                  style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w900),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    // Jika dialog ditutup saat merekam (misalnya tombol Batal), buang rekaman
    // yang belum diselesaikan agar mikrofon tidak terus aktif di latar belakang.
    final activeRecorder = _activeItemAudioRecorder;
    final pendingPath = _activeItemRecordingPath;
    if (activeRecorder != null) {
      try {
        await activeRecorder.cancel();
      } catch (error) {
        debugPrint('Gagal membatalkan rekaman sementara: $error');
      }
      try {
        await activeRecorder.dispose();
      } catch (_) {}
      if (pendingPath != null) {
        try {
          final pendingFile = File(pendingPath);
          if (await pendingFile.exists()) await pendingFile.delete();
        } catch (_) {}
      }
    }
    _activeItemAudioRecorder = null;
    _activeItemRecordingType = null;
    _activeItemRecordingPath = null;
  }

  Future<void> _deleteItem(Map<String, dynamic> item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus item?'),
        content: Text('Item "${item['name']}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
  'Batal',
  style: TextStyle(
    fontFamily: 'Nunito',
    fontWeight: FontWeight.bold,
  ),
),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await AppDatabase.deleteItem(item['id'] as int);

      _hasChanges = true;
      await _loadData();

      if (!mounted) return;

      showAppNotice(
        context,
        title: 'Item dihapus',
        message: 'Item berhasil dihapus.',
        icon: Icons.check_circle_rounded,
      );
    } catch (error) {
      debugPrint('Gagal menghapus item: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus item.')),
      );
    }
  }

  List<Map<String, String>> _recommendedItemsForCategory(String categoryName) {
    final name = categoryName.trim().toLowerCase();
    if (name == 'makan' || name == 'makanan') {
      return const [
        {'name': 'Nasi', 'emoji': '🍚'},
        {'name': 'Roti', 'emoji': '🍞'},
        {'name': 'Bubur', 'emoji': '🥣'},
        {'name': 'Pisang', 'emoji': '🍌'},
        {'name': 'Mie Goreng', 'emoji': '🍜'},
        {'name': 'Mie Kuah', 'emoji': '🍲'},
        {'name': 'Ayam Goreng', 'emoji': '🍗'},
        {'name': 'Coklat', 'emoji': '🍫'},
        {'name': 'Nasi Goreng', 'emoji': '🍛'},
        {'name': 'Pentol', 'emoji': '🍡'},
      ];
    }
    if (name == 'minum' || name == 'minuman') {
      return const [
        {'name': 'Air putih', 'emoji': '💧'},
        {'name': 'Susu', 'emoji': '🥛'},
        {'name': 'Jus', 'emoji': '🧃'},
        {'name': 'Teh', 'emoji': '🫖'},
        {'name': 'Susu Coklat', 'emoji': '🥛'},
        {'name': 'Pop Ice', 'emoji': '🧋'},
      ];
    }
    if (name == 'mandi') {
      return const [
        {'name': 'Sabun', 'emoji': '🧼'},
        {'name': 'Sampo', 'emoji': '🧴'},
        {'name': 'Sikat gigi', 'emoji': '🪥'},
        {'name': 'Mandi', 'emoji': '🛁'},
      ];
    }
    if (name == 'toilet') {
      return const [
        {'name': 'Buang air', 'emoji': '🚽'},
        {'name': 'Tisu', 'emoji': '🧻'},
        {'name': 'Cuci tangan', 'emoji': '🧼'},
        {'name': 'Bilas', 'emoji': '🚿'},
        {'name': 'Kencing', 'emoji': '🚽'},
        {'name': 'BAB', 'emoji': '🚽'},
      ];
    }
    if (name == 'bermain') {
      return const [
        {'name': 'Bola', 'emoji': '⚽'},
        {'name': 'Boneka', 'emoji': '🧸'},
        {'name': 'Puzzle', 'emoji': '🧩'},
        {'name': 'Balok', 'emoji': '🧱'},
      ];
    }
    if (name == 'belanja') {
      return const [
        {'name': 'Biskuit', 'emoji': '🍪'},
        {'name': 'Minuman', 'emoji': '🧃'},
        {'name': 'Permen', 'emoji': '🍬'},
        {'name': 'Belanja', 'emoji': '🛍️'},
      ];
    }
    if (name == 'sakit') {
      return const [
        {'name': 'Kepala sakit', 'emoji': '🤕'},
        {'name': 'Demam', 'emoji': '🤒'},
        {'name': 'Mual', 'emoji': '🤢'},
        {'name': 'Luka', 'emoji': '🩹'},
      ];
    }
    if (name == 'belajar') {
      return const [
        {'name': 'Buku', 'emoji': '📚'},
        {'name': 'Pensil', 'emoji': '✏️'},
        {'name': 'Buku tulis', 'emoji': '📒'},
        {'name': 'Menggambar', 'emoji': '🎨'},
      ];
    }
    return const [];
  }

  Map<String, dynamic>? _existingSuggestedItem(int categoryId, String name) {
    for (final item in _items) {
      final itemCategoryId = item['category_id'];
      final itemName = (item['name'] as String? ?? '').trim().toLowerCase();
      if (itemCategoryId == categoryId && itemName == name.trim().toLowerCase()) {
        return item;
      }
    }
    return null;
  }

  Future<void> _addSuggestedItem({
    required int categoryId,
    required String name,
    required String emoji,
  }) async {
    if (_existingSuggestedItem(categoryId, name) != null) return;
    try {
      await AppDatabase.insertItem(
        categoryId: categoryId,
        name: name,
        emoji: emoji,
        imagePath: null,
        audioPath: null,
        phraseAudioPath: null,
      );
      _hasChanges = true;
      await _loadData();
      if (!mounted) return;
      showAppNotice(
        context,
        title: 'Item ditambahkan',
        message: '$name sekarang tersedia di kategori.',
        icon: Icons.check_circle_rounded,
      );
    } catch (error) {
      debugPrint('Gagal menambahkan item saran: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Item belum berhasil ditambahkan. Coba lagi.')),
      );
    }
  }

  IconData _categoryIconForName(String name) {
    final normalized = name.toLowerCase();
    if (normalized.contains('makan')) return Icons.restaurant_rounded;
    if (normalized.contains('minum')) return Icons.local_drink_rounded;
    if (normalized.contains('toilet')) return Icons.wc_rounded;
    if (normalized.contains('mandi')) return Icons.shower_rounded;
    if (normalized.contains('main') || normalized.contains('bermain')) return Icons.toys_rounded;
    if (normalized.contains('belanja')) return Icons.shopping_bag_rounded;
    return Icons.category_rounded;
  }

  Widget _itemThumbnail(Map<String, dynamic> item, {double size = 48}) {
    final imagePath = item['image_path'] as String?;
    final emoji = item['emoji'] as String? ?? '📦';
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0E5),
        borderRadius: BorderRadius.circular(15),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: imagePath != null && imagePath.trim().isNotEmpty
          ? Image.file(
              File(imagePath),
              fit: BoxFit.cover,
              width: size,
              height: size,
              errorBuilder: (_, __, ___) => Text(emoji, style: TextStyle(fontSize: size * .48)),
            )
          : Text(emoji, style: TextStyle(fontSize: size * .48)),
    );
  }

  Widget _statusChip({required String label, required bool added}) {
    final color = added ? const Color(0xFF4B8A62) : const Color(0xFFB77A47);
    final bg = added ? const Color(0xFFE9F5E9) : const Color(0xFFFFF0DD);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(30)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(added ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded, size: 13, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontFamily: 'Nunito', fontSize: 10.5, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFFFFF8F2);
    const ink = Color(0xFF553B3D);
    const muted = Color(0xFF967B7A);
    const pink = Color(0xFFE879A5);
    const palePink = Color(0xFFFFE6EF);
    const border = Color(0xFFF2DFDA);

    final selectedCategory = _selectedCategoryId == null
        ? null
        : _categories.cast<Map<String, dynamic>?>().firstWhere(
            (category) => category?['id'] == _selectedCategoryId,
            orElse: () => null,
          );
    final categoryItems = selectedCategory == null
        ? <Map<String, dynamic>>[]
        : _items.where((item) => item['category_id'] == selectedCategory['id']).toList();
    final suggestions = selectedCategory == null
        ? <Map<String, String>>[]
        : _recommendedItemsForCategory(selectedCategory['name'] as String? ?? '');
    final addedSuggestedCount = selectedCategory == null
        ? 0
        : suggestions.where((entry) => _existingSuggestedItem(
            selectedCategory['id'] as int, entry['name']!,
          ) != null).length;
    final missingSuggestedCount = suggestions.length - addedSuggestedCount;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: Text(
          selectedCategory == null ? 'Kelola Item' : selectedCategory['name'] as String,
          style: const TextStyle(fontFamily: 'Baloo2', fontWeight: FontWeight.bold, color: ink),
        ),
        backgroundColor: background,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: selectedCategory == null ? 'Kembali' : 'Pilih kategori lain',
          icon: Icon(selectedCategory == null ? Icons.arrow_back_rounded : Icons.arrow_back_rounded),
          onPressed: () {
            if (selectedCategory != null) {
              setState(() => _selectedCategoryId = null);
            } else {
              Navigator.pop(context, _hasChanges);
            }
          },
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: pink))
          : _categories.isEmpty
              ? _manageEmptyState(
                  icon: Icons.category_rounded,
                  title: 'Kategori belum tersedia',
                  message: 'Tambahkan kategori terlebih dahulu sebelum membuat item.',
                )
              : selectedCategory == null
                  ? _buildCategoryChooser(
                      categories: _categories,
                      itemCountFor: (id) => _items.where((item) => item['category_id'] == id).length,
                      suggestedFor: (name) => _recommendedItemsForCategory(name).length,
                      missingFor: (id, name) {
                        final list = _recommendedItemsForCategory(name);
                        return list.where((entry) => _existingSuggestedItem(id, entry['name']!) == null).length;
                      },
                      onSelect: (category) => setState(() => _selectedCategoryId = category['id'] as int),
                    )
                  : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFFE7EF), Color(0xFFFFF0E5)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: const Color(0xFFF8D4E1)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(16),
                                        child: _categoryPhotoPath(selectedCategory['icon'] as String?) != null
                                            ? Image.file(
                                                File(_categoryPhotoPath(selectedCategory['icon'] as String?)!),
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) => Icon(_categoryIconForName(selectedCategory['name'] as String), color: pink, size: 27),
                                              )
                                            : Icon(_categoryIconForName(selectedCategory['name'] as String), color: pink, size: 27),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(selectedCategory['name'] as String, style: const TextStyle(fontFamily: 'Baloo2', fontSize: 21, fontWeight: FontWeight.bold, color: ink)),
                                          const SizedBox(height: 3),
                                          Text('${categoryItems.length} item sudah ditambahkan', style: const TextStyle(fontFamily: 'Nunito', fontSize: 12, fontWeight: FontWeight.w700, color: muted)),
                                        ],
                                      ),
                                    ),
                                    IconButton.filledTonal(
                                      tooltip: 'Tambah item lain',
                                      onPressed: () => _showItemDialog(),
                                      style: IconButton.styleFrom(backgroundColor: Colors.white, foregroundColor: pink),
                                      icon: const Icon(Icons.add_rounded),
                                    ),
                                  ],
                                ),
                                if (suggestions.isNotEmpty) ...[
                                  const SizedBox(height: 15),
                                  Row(
                                    children: [
                                      Expanded(child: _summaryPill(Icons.check_circle_rounded, '$addedSuggestedCount sudah ada', const Color(0xFF4B8A62), const Color(0xFFE9F5E9))),
                                      const SizedBox(width: 8),
                                      Expanded(child: _summaryPill(Icons.add_circle_outline_rounded, '$missingSuggestedCount belum ada', const Color(0xFFB77A47), const Color(0xFFFFF0DD))),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(18, 0, 18, 110),
                            children: [
                              if (suggestions.isNotEmpty) ...[
                                const Padding(
                                  padding: EdgeInsets.fromLTRB(2, 4, 2, 10),
                                  child: Text('Daftar item yang disarankan', style: TextStyle(fontFamily: 'Baloo2', fontSize: 17, fontWeight: FontWeight.bold, color: ink)),
                                ),
                                ...suggestions.map((suggestion) {
                                  final name = suggestion['name']!;
                                  final existing = _existingSuggestedItem(selectedCategory['id'] as int, name);
                                  final added = existing != null;
                                  final previewItem = existing ?? <String, dynamic>{'name': name, 'emoji': suggestion['emoji'], 'image_path': null};
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 9),
                                    padding: const EdgeInsets.all(11),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(19),
                                      border: Border.all(color: added ? const Color(0xFFDCEBDD) : border),
                                      boxShadow: [BoxShadow(color: const Color(0xFF8D5B5F).withValues(alpha: .035), blurRadius: 10, offset: const Offset(0, 3))],
                                    ),
                                    child: Row(
                                      children: [
                                        _itemThumbnail(previewItem, size: 48),
                                        const SizedBox(width: 11),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Nunito', fontSize: 14.5, fontWeight: FontWeight.w900, color: ink)),
                                              const SizedBox(height: 5),
                                              _statusChip(label: added ? 'Sudah ditambahkan' : 'Belum ditambahkan', added: added),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        if (added) ...[
                                          IconButton(
                                            tooltip: 'Ubah item',
                                            onPressed: () => _showItemDialog(item: existing),
                                            icon: const Icon(Icons.edit_rounded, color: Color(0xFFB84D7C)),
                                            style: IconButton.styleFrom(backgroundColor: palePink),
                                          ),
                                          IconButton(
                                            tooltip: 'Hapus item',
                                            onPressed: () => _deleteItem(existing),
                                            icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFB65D54)),
                                            style: IconButton.styleFrom(backgroundColor: const Color(0xFFFFECE8)),
                                          ),
                                        ] else
                                          FilledButton.icon(
                                            onPressed: () => _addSuggestedItem(
                                              categoryId: selectedCategory['id'] as int,
                                              name: name,
                                              emoji: suggestion['emoji']!,
                                            ),
                                            style: FilledButton.styleFrom(backgroundColor: pink, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10)),
                                            icon: const Icon(Icons.add_rounded, size: 17),
                                            label: const Text('Tambah', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w900, fontSize: 12)),
                                          ),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                              if (categoryItems.any((item) => !_recommendedItemsForCategory(selectedCategory['name'] as String).any((suggestion) => suggestion['name']!.toLowerCase() == (item['name'] as String).toLowerCase()))) ...[
                                Padding(
                                  padding: EdgeInsets.fromLTRB(2, suggestions.isEmpty ? 4 : 16, 2, 10),
                                  child: Text(suggestions.isEmpty ? 'Item di kategori ini' : 'Item lainnya', style: const TextStyle(fontFamily: 'Baloo2', fontSize: 17, fontWeight: FontWeight.bold, color: ink)),
                                ),
                                ...categoryItems.where((item) => !_recommendedItemsForCategory(selectedCategory['name'] as String).any((suggestion) => suggestion['name']!.toLowerCase() == (item['name'] as String).toLowerCase())).map((item) {
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 9),
                                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(19), border: Border.all(color: border)),
                                    child: ListTile(
                                      contentPadding: const EdgeInsets.fromLTRB(11, 6, 5, 6),
                                      leading: _itemThumbnail(item, size: 48),
                                      title: Text(item['name'] as String, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w900, color: ink)),
                                      subtitle: const Text('Item tambahan', style: TextStyle(fontFamily: 'Nunito', fontSize: 11, color: muted)),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(tooltip: 'Ubah item', onPressed: () => _showItemDialog(item: item), icon: const Icon(Icons.edit_rounded, color: Color(0xFFB84D7C))),
                                          IconButton(tooltip: 'Hapus item', onPressed: () => _deleteItem(item), icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFB65D54))),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ],
                              if (categoryItems.isEmpty && suggestions.isEmpty)
                                Container(
                                  margin: const EdgeInsets.only(top: 8),
                                  padding: const EdgeInsets.all(22),
                                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: border)),
                                  child: Column(
                                    children: [
                                      Container(width: 68, height: 68, decoration: const BoxDecoration(color: Color(0xFFFFE6EF), shape: BoxShape.circle), child: const Icon(Icons.inventory_2_outlined, color: pink, size: 32)),
                                      const SizedBox(height: 12),
                                      const Text('Belum ada item di sini', style: TextStyle(fontFamily: 'Baloo2', fontSize: 17, fontWeight: FontWeight.bold, color: ink)),
                                      const SizedBox(height: 5),
                                      const Text('Tambahkan item agar lebih mudah ditemukan saat digunakan.', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Nunito', fontSize: 12.5, height: 1.4, color: muted)),
                                      const SizedBox(height: 14),
                                      FilledButton.icon(onPressed: () => _showItemDialog(), style: FilledButton.styleFrom(backgroundColor: pink, foregroundColor: Colors.white), icon: const Icon(Icons.add_rounded), label: const Text('Tambah item')),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
      floatingActionButton: selectedCategory == null || _isLoading || _categories.isEmpty
          ? null
          : FloatingActionButton.extended(
              backgroundColor: pink,
              foregroundColor: Colors.white,
              elevation: 4,
              onPressed: () => _showItemDialog(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah Item Lain', style: TextStyle(fontFamily: 'Baloo2', fontWeight: FontWeight.bold)),
            ),
    );
  }

  Widget _buildCategoryChooser({
    required List<Map<String, dynamic>> categories,
    required int Function(int id) itemCountFor,
    required int Function(String name) suggestedFor,
    required int Function(int id, String name) missingFor,
    required void Function(Map<String, dynamic> category) onSelect,
  }) {
    const ink = Color(0xFF553B3D);
    const muted = Color(0xFF967B7A);
    const pink = Color(0xFFE879A5);
    const border = Color(0xFFF2DFDA);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 15),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFFE7EF), Color(0xFFFFF0E5)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: const Color(0xFFF8D4E1)),
            ),
            child: Row(
              children: [
                Container(width: 56, height: 56, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)), child: const Icon(Icons.widgets_rounded, color: pink, size: 29)),
                const SizedBox(width: 13),
                const Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Pilih kategori', style: TextStyle(fontFamily: 'Baloo2', fontSize: 22, fontWeight: FontWeight.bold, color: ink)),
                    SizedBox(height: 4),
                    Text('Ketuk kategori untuk melihat item yang sudah ada dan yang belum ditambahkan.', style: TextStyle(fontFamily: 'Nunito', fontSize: 12.5, height: 1.35, color: muted)),
                  ]),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: Row(children: [
            const Expanded(child: Text('Kategori kamu', style: TextStyle(fontFamily: 'Baloo2', fontSize: 18, fontWeight: FontWeight.bold, color: ink))),
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: const Color(0xFFFFE6EF), borderRadius: BorderRadius.circular(30)), child: Text('${categories.length} kategori', style: const TextStyle(fontFamily: 'Nunito', fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFFB84D7C)))),
          ]),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(height: 11),
            itemBuilder: (context, index) {
              final category = categories[index];
              final id = category['id'] as int;
              final name = category['name'] as String? ?? 'Kategori';
              final currentCount = itemCountFor(id);
              final suggestedCount = suggestedFor(name);
              final missingCount = missingFor(id, name);
              final iconValue = category['icon'] as String?;
              final photoPath = _categoryPhotoPath(iconValue);
              return Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(23),
                child: InkWell(
                  borderRadius: BorderRadius.circular(23),
                  onTap: () => onSelect(category),
                  child: Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(23), border: Border.all(color: border), boxShadow: [BoxShadow(color: const Color(0xFF8D5B5F).withValues(alpha: .035), blurRadius: 11, offset: const Offset(0, 4))]),
                    child: Row(
                      children: [
                        Container(
                          width: 62,
                          height: 62,
                          decoration: BoxDecoration(color: index.isEven ? const Color(0xFFFFE6EF) : const Color(0xFFFFF0D9), borderRadius: BorderRadius.circular(18)),
                          clipBehavior: Clip.antiAlias,
                          child: photoPath != null
                              ? Image.file(File(photoPath), fit: BoxFit.cover, errorBuilder: (_, __, ___) => Icon(_categoryIconForName(name), color: pink, size: 30))
                              : Icon(_categoryIconForName(name), color: pink, size: 30),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Nunito', fontSize: 16, fontWeight: FontWeight.w900, color: ink)),
                            const SizedBox(height: 5),
                            Text('$currentCount item ditambahkan', style: const TextStyle(fontFamily: 'Nunito', fontSize: 11.5, fontWeight: FontWeight.w700, color: muted)),
                            const SizedBox(height: 7),
                            Wrap(spacing: 6, runSpacing: 5, children: [
                              _statusChip(label: currentCount == 0 ? 'Belum ada item' : '$currentCount item ada', added: currentCount > 0),
                              if (suggestedCount > 0) _statusChip(label: '$missingCount belum ada', added: missingCount == 0),
                            ]),
                          ]),
                        ),
                        const SizedBox(width: 5),
                        const Icon(Icons.chevron_right_rounded, color: muted, size: 27),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _summaryPill(IconData icon, String label, Color foreground, Color background) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(14)),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 14, color: foreground),
        const SizedBox(width: 5),
        Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Nunito', fontSize: 10.5, fontWeight: FontWeight.w900, color: foreground))),
      ]),
    );
  }

  Widget _manageInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: const Color(0xFFB84D7C)),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Color(0xFF553B3D),
            ),
          ),
        ],
      ),
    );
  }

  Widget _manageEmptyState({required IconData icon, required String title, required String message}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 94,
              height: 94,
              decoration: const BoxDecoration(
                color: Color(0xFFFFE6EF),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 43, color: const Color(0xFFE879A5)),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Baloo2',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF553B3D),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 13,
                height: 1.4,
                color: Color(0xFF967B7A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

