import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TawseelApp());
}

class TawseelApp extends StatelessWidget {
  const TawseelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'توصيل',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'YE'),
      supportedLocales: const [Locale('ar', 'YE'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD84315),
          primary: const Color(0xFFD84315),
          secondary: const Color(0xFF212121),
          surface: const Color(0xFFFAFAFA),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          backgroundColor: Color(0xFFD84315),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class FoodItem {
  final String id;
  String name;
  String category;
  String description;
  double price;

  FoodItem({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'description': description,
        'price': price,
      };

  factory FoodItem.fromJson(Map<String, dynamic> json) => FoodItem(
        id: json['id'],
        name: json['name'],
        category: json['category'],
        description: json['description'] ?? '',
        price: (json['price'] as num).toDouble(),
      );
}

class Driver {
  final String id;
  String name;
  String phone;

  Driver({required this.id, required this.name, required this.phone});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'phone': phone};

  factory Driver.fromJson(Map<String, dynamic> json) =>
      Driver(id: json['id'], name: json['name'], phone: json['phone']);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const String adminCode = '773331';
  static const String whatsappNumber = '967773332124';
  static const String instagramUrl =
      'https://www.instagram.com/sjn5t?gwpx=OTA0N2N1c250dGU3';

  static const List<String> _yemenCities = [
    'صنعاء',
    'عدن',
    'تعز',
    'إب',
    'الحديدة',
    'المكلا',
    'ذمار',
    'عمران',
    'مأرب',
    'سيئون',
    'صعدة',
    'حجة',
    'البيضاء',
    'الضالع',
    'لحج',
    'أبين',
    'شبوة',
    'المحويت',
    'ريمة',
    'الجوف',
    'المهرة',
  ];

  List<FoodItem> _foods = [];
  List<Driver> _drivers = [];
  final Map<String, int> _cart = {};
  String _selectedCategory = 'الكل';
  String _selectedCity = 'صنعاء';
  String _searchQuery = '';
  bool _loading = true;
  double _deliveryFee = 500;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final foodsJson = prefs.getString('foods_data');
    final driversJson = prefs.getString('drivers_data');
    final fee = prefs.getDouble('delivery_fee');
    final city = prefs.getString('selected_city');

    if (fee != null) {
      _deliveryFee = fee;
    }
    if (city != null && _yemenCities.contains(city)) {
      _selectedCity = city;
    }

    if (foodsJson != null) {
      final List list = jsonDecode(foodsJson);
      _foods = list.map((e) => FoodItem.fromJson(e)).toList();
    } else {
      _foods = [
        FoodItem(
          id: '1',
          name: 'برجر لحم كلاسيك',
          category: 'برجر',
          description: 'قطعة لحم مشوية مع جبنة شيدر وصوص خاص',
          price: 2500,
        ),
        FoodItem(
          id: '2',
          name: 'شاورما عربي دجاج',
          category: 'شاورما',
          description: 'وجبة شاورما مع بطاطس وثومية ومخلل',
          price: 2000,
        ),
        FoodItem(
          id: '3',
          name: 'بيتزا مارجريتا',
          category: 'بيتزا',
          description: 'عجينة إيطالية مع صلصة طماطم وجبنة موزاريلا',
          price: 3500,
        ),
        FoodItem(
          id: '4',
          name: 'عصير مانجو طازج',
          category: 'مشروبات',
          description: 'عصير طبيعي بارد ومنعش',
          price: 800,
        ),
      ];
      await _saveFoods();
    }

    if (driversJson != null) {
      final List list = jsonDecode(driversJson);
      _drivers = list.map((e) => Driver.fromJson(e)).toList();
    }

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  Future<void> _saveFoods() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'foods_data',
      jsonEncode(_foods.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _saveDrivers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'drivers_data',
      jsonEncode(_drivers.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _saveDeliveryFee(double fee) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('delivery_fee', fee);
  }

  Future<void> _saveCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_city', city);
  }

  Future<void> _launchExternal(String url) async {
    final uri = Uri.parse(url);
    try {
      final launched =
          await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر فتح الرابط على هذا الجهاز')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تأكد من توفر التطبيق أو الاتصال بالإنترنت')),
        );
      }
    }
  }

  List<String> get _categories {
    final cats = _foods.map((e) => e.category).toSet().toList();
    return ['الكل', ...cats];
  }

  List<FoodItem> get _filteredFoods {
    return _foods.where((f) {
      final matchesCat =
          _selectedCategory == 'الكل' || f.category == _selectedCategory;
      final matchesSearch = _searchQuery.trim().isEmpty ||
          f.name.contains(_searchQuery.trim()) ||
          f.description.contains(_searchQuery.trim());
      return matchesCat && matchesSearch;
    }).toList();
  }

  int get _cartCount => _cart.values.fold(0, (a, b) => a + b);

  double get _cartSubtotal {
    double total = 0;
    _cart.forEach((id, qty) {
      final item = _foods.where((f) => f.id == id).firstOrNull;
      if (item != null) total += item.price * qty;
    });
    return total;
  }

  void _addToCart(String id) {
    setState(() {
      _cart[id] = (_cart[id] ?? 0) + 1;
    });
  }

  void _removeFromCart(String id) {
    setState(() {
      final current = _cart[id] ?? 0;
      if (current <= 1) {
        _cart.remove(id);
      } else {
        _cart[id] = current - 1;
      }
    });
  }

  void _openCartSheet() {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    String orderCity = _selectedCity;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final total = _cartSubtotal + (_cart.isEmpty ? 0 : _deliveryFee);
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'سلة الطلبات',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const Divider(),
                    if (_cart.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Text('السلة فارغة حالياً',
                            textAlign: TextAlign.center),
                      )
                    else ...[
                      ..._cart.entries.map((entry) {
                        final item =
                            _foods.where((f) => f.id == entry.key).firstOrNull;
                        if (item == null) return const SizedBox.shrink();
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(item.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle:
                              Text('${(item.price * entry.value).toStringAsFixed(0)} ريال يمني'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: () {
                                  _removeFromCart(item.id);
                                  setSheetState(() {});
                                },
                              ),
                              Text('${entry.value}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                onPressed: () {
                                  _addToCart(item.id);
                                  setSheetState(() {});
                                },
                              ),
                            ],
                          ),
                        );
                      }),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('المجموع الفرعي:'),
                          Text('${_cartSubtotal.toStringAsFixed(0)} ر.ي'),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('رسوم التوصيل:'),
                          Text('${_deliveryFee.toStringAsFixed(0)} ر.ي'),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('الإجمالي:',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('${total.toStringAsFixed(0)} ر.ي',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Color(0xFFD84315))),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: orderCity,
                        decoration: const InputDecoration(
                          labelText: 'المحافظة / المدينة (اليمن)',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: _yemenCities
                            .map((c) =>
                                DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            orderCity = val;
                            _selectedCity = val;
                            _saveCity(val);
                            setSheetState(() {});
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'اسمك',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'رقم الجوال اليمني',
                          hintText: '7xxxxxxxx',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: addressCtrl,
                        decoration: const InputDecoration(
                          labelText: 'الحي / الشارع / أقرب معلم',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF25D366),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: const Icon(Icons.send),
                        label: const Text('إرسال الطلب عبر واتساب'),
                        onPressed: () {
                          final buffer = StringBuffer();
                          buffer.writeln('طلب جديد من تطبيق توصيل (اليمن):');
                          buffer.writeln('المدينة: $orderCity');
                          _cart.forEach((id, qty) {
                            final item =
                                _foods.where((f) => f.id == id).firstOrNull;
                            if (item != null) {
                              buffer.writeln(
                                  '- ${item.name} × $qty = ${(item.price * qty).toStringAsFixed(0)} ر.ي');
                            }
                          });
                          buffer.writeln(
                              'رسوم التوصيل: ${_deliveryFee.toStringAsFixed(0)} ر.ي');
                          buffer.writeln(
                              'الإجمالي: ${total.toStringAsFixed(0)} ر.ي');
                          if (nameCtrl.text.trim().isNotEmpty) {
                            buffer.writeln('الاسم: ${nameCtrl.text.trim()}');
                          }
                          if (phoneCtrl.text.trim().isNotEmpty) {
                            buffer.writeln('الجوال: ${phoneCtrl.text.trim()}');
                          }
                          if (addressCtrl.text.trim().isNotEmpty) {
                            buffer
                                .writeln('العنوان: ${addressCtrl.text.trim()}');
                          }
                          final encoded = Uri.encodeComponent(buffer.toString());
                          _launchExternal(
                              'https://wa.me/$whatsappNumber?text=$encoded');
                        },
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _askAdminPin() {
    final pinCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('دخول لوحة التحكم'),
        content: TextField(
          controller: pinCtrl,
          keyboardType: TextInputType.number,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'أدخل رمز التحكم',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (pinCtrl.text.trim() == adminCode) {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AdminPanelScreen(
                      foods: _foods,
                      drivers: _drivers,
                      deliveryFee: _deliveryFee,
                      onChanged: (foods, drivers, fee) async {
                        setState(() {
                          _foods = foods;
                          _drivers = drivers;
                          _deliveryFee = fee;
                        });
                        await _saveFoods();
                        await _saveDrivers();
                        await _saveDeliveryFee(fee);
                      },
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('رمز التحكم غير صحيح')),
                );
              }
            },
            child: const Text('دخول'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            const Text('توصيل',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
            Text('اليمن • $_selectedCity',
                style: const TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'لوحة التحكم',
            icon: const Icon(Icons.admin_panel_settings),
            onPressed: _askAdminPin,
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                tooltip: 'السلة',
                icon: const Icon(Icons.shopping_cart),
                onPressed: _openCartSheet,
              ),
              if (_cartCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.amber,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$_cartCount',
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'ابحث عن وجبة...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 46,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final cat = _categories[i];
                      final selected = cat == _selectedCategory;
                      return ChoiceChip(
                        label: Text(cat),
                        selected: selected,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = cat),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: _filteredFoods.isEmpty
                      ? const Center(child: Text('لا توجد أصناف مطابقة'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: _filteredFoods.length,
                          itemBuilder: (_, i) {
                            final item = _filteredFoods[i];
                            final qty = _cart[item.id] ?? 0;
                            return Card(
                              elevation: 2,
                              margin: const EdgeInsets.only(bottom: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 56,
                                      height: 56,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFE0B2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(Icons.fastfood,
                                          color: Color(0xFFD84315), size: 30),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.name,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          if (item.description.isNotEmpty)
                                            Text(
                                              item.description,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[700],
                                              ),
                                            ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${item.price.toStringAsFixed(0)} ر.ي',
                                            style: const TextStyle(
                                              color: Color(0xFFD84315),
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    qty == 0
                                        ? FilledButton(
                                            onPressed: () =>
                                                _addToCart(item.id),
                                            child: const Text('إضافة'),
                                          )
                                        : Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                icon: const Icon(Icons
                                                    .remove_circle_outline),
                                                onPressed: () =>
                                                    _removeFromCart(item.id),
                                              ),
                                              Text('$qty',
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold)),
                                              IconButton(
                                                icon: const Icon(
                                                    Icons.add_circle_outline),
                                                onPressed: () =>
                                                    _addToCart(item.id),
                                              ),
                                            ],
                                          ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 6,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF25D366),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          icon: const Icon(Icons.chat),
                          label: const Text('واتساب'),
                          onPressed: () =>
                              _launchExternal('https://wa.me/$whatsappNumber'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFC13584),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('انستا'),
                          onPressed: () => _launchExternal(instagramUrl),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class AdminPanelScreen extends StatefulWidget {
  final List<FoodItem> foods;
  final List<Driver> drivers;
  final double deliveryFee;
  final Future<void> Function(
      List<FoodItem> foods, List<Driver> drivers, double fee) onChanged;

  const AdminPanelScreen({
    super.key,
    required this.foods,
    required this.drivers,
    required this.deliveryFee,
    required this.onChanged,
  });

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late List<FoodItem> _foods;
  late List<Driver> _drivers;
  late double _deliveryFee;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _foods = List.from(widget.foods);
    _drivers = List.from(widget.drivers);
    _deliveryFee = widget.deliveryFee;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _sync() async {
    setState(() {});
    await widget.onChanged(_foods, _drivers, _deliveryFee);
  }

  void _showFoodDialog({FoodItem? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final catCtrl = TextEditingController(text: existing?.category ?? 'وجبات');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final priceCtrl = TextEditingController(
      text: existing != null ? existing.price.toStringAsFixed(0) : '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'إضافة صنف جديد' : 'تعديل الصنف'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'اسم الوجبة'),
              ),
              TextField(
                controller: catCtrl,
                decoration: const InputDecoration(labelText: 'القسم'),
              ),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'الوصف (اختياري)'),
              ),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'السعر بالريال اليمني'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              final price = double.tryParse(priceCtrl.text.trim());
              if (name.isEmpty || price == null || price < 0) return;

              if (existing == null) {
                _foods.add(FoodItem(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: name,
                  category:
                      catCtrl.text.trim().isEmpty ? 'عام' : catCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  price: price,
                ));
              } else {
                existing.name = name;
                existing.category =
                    catCtrl.text.trim().isEmpty ? 'عام' : catCtrl.text.trim();
                existing.description = descCtrl.text.trim();
                existing.price = price;
              }
              await _sync();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _showDriverDialog({Driver? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'إضافة موصّل' : 'تعديل الموصّل'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'اسم الموصّل'),
            ),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'رقم الجوال اليمني'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              final phone = phoneCtrl.text.trim();
              if (name.isEmpty || phone.isEmpty) return;

              if (existing == null) {
                _drivers.add(Driver(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: name,
                  phone: phone,
                ));
              } else {
                existing.name = name;
                existing.phone = phone;
              }
              await _sync();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _showDeliveryFeeDialog() {
    final feeCtrl =
        TextEditingController(text: _deliveryFee.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تعديل رسوم التوصيل'),
        content: TextField(
          controller: feeCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'الرسوم بالريال اليمني'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              final val = double.tryParse(feeCtrl.text.trim());
              if (val != null && val >= 0) {
                _deliveryFee = val;
                await _sync();
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة تحكم المالك'),
        actions: [
          IconButton(
            tooltip: 'رسوم التوصيل',
            icon: const Icon(Icons.delivery_dining),
            onPressed: _showDeliveryFeeDialog,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.amber,
          tabs: const [
            Tab(icon: Icon(Icons.restaurant_menu), text: 'الأطعمة والأسعار'),
            Tab(icon: Icon(Icons.motorcycle), text: 'الموصّلون'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_tabController.index == 0) {
            _showFoodDialog();
          } else {
            _showDriverDialog();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('إضافة'),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _foods.isEmpty
              ? const Center(child: Text('لا توجد وجبات، اضغط إضافة'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _foods.length,
                  itemBuilder: (_, i) {
                    final item = _foods[i];
                    return Card(
                      child: ListTile(
                        title: Text(item.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                            '${item.category} • ${item.price.toStringAsFixed(0)} ر.ي'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showFoodDialog(existing: item),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                _foods.removeAt(i);
                                await _sync();
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
          _drivers.isEmpty
              ? const Center(child: Text('لا يوجد موصّلون، اضغط إضافة'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _drivers.length,
                  itemBuilder: (_, i) {
                    final d = _drivers[i];
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.person)),
                        title: Text(d.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(d.phone),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.call, color: Colors.green),
                              onPressed: () async {
                                final uri = Uri.parse('tel:${d.phone}');
                                await launchUrl(uri);
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showDriverDialog(existing: d),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                _drivers.removeAt(i);
                                await _sync();
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }
}
