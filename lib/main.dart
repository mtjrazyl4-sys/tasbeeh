import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const TasbeehApp());
}

class TasbeehApp extends StatelessWidget {
  const TasbeehApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'عداد التسبيح asd',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF03150A),
        textTheme: GoogleFonts.cairoTextTheme(ThemeData.dark().textTheme),
      ),
      home: const TasbeehHome(),
    );
  }
}

class TasbeehHome extends StatefulWidget {
  const TasbeehHome({super.key});

  @override
  State<TasbeehHome> createState() => _TasbeehHomeState();
}

class _TasbeehHomeState extends State<TasbeehHome> {
  int count = 0;
  int totalCount = 0;
  int todayCount = 0;
  String selectedDhikr = "سبحان الله";
  bool vibrationEnabled = true;
  bool isPaused = false;

  final List<String> adhkar = [
    "سبحان الله",
    "الحمد لله",
    "الله أكبر",
    "أستغفر الله العظيم",
    "لا إله إلا الله",
    "اللهم صل وسلم على نبينا محمد",
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      count = prefs.getInt('count') ?? 0;
      totalCount = prefs.getInt('totalCount') ?? 0;
      todayCount = prefs.getInt('todayCount') ?? 0;
      selectedDhikr = prefs.getString('selectedDhikr') ?? "سبحان الله";
      vibrationEnabled = prefs.getBool('vibrationEnabled') ?? true;
    });
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('count', count);
    await prefs.setInt('totalCount', totalCount);
    await prefs.setInt('todayCount', todayCount);
    await prefs.setString('selectedDhikr', selectedDhikr);
    await prefs.setBool('vibrationEnabled', vibrationEnabled);
  }

  void _increment() async {
    if (isPaused) return;
    setState(() {
      count++;
      totalCount++;
      todayCount++;
    });
    if (vibrationEnabled) {
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(duration: 50);
      }
    }
    _saveData();
  }

  void _reset() async {
    setState(() => count = 0);
    _saveData();
  }

  void _openSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF041F0B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        side: BorderSide(color: Color(0xFFD4AF37), width: 1.5),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "الإعدادات",
                    style: TextStyle(color: Color(0xFFD4AF37), fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const Divider(color: Color(0xFF1F5B2C)),
                  SwitchListTile(
                    title: const Text("الاهتزاز عند التسبيح", style: TextStyle(color: Colors.white)),
                    secondary: const Icon(Icons.vibration, color: Color(0xFFD4AF37)),
                    activeColor: const Color(0xFF2ECC40),
                    value: vibrationEnabled,
                    onChanged: (val) {
                      setState(() => vibrationEnabled = val);
                      setModalState(() {});
                      _saveData();
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.delete_forever, color: Colors.redAccent),
                    title: const Text("مسح جميع الإحصائيات", style: TextStyle(color: Colors.white)),
                    subtitle: const Text("سيتم تصفير العداد والإجمالي واليومي", style: TextStyle(color: Colors.white54, fontSize: 12)),
                    onTap: () async {
                      setState(() {
                        count = 0;
                        totalCount = 0;
                        todayCount = 0;
                      });
                      _saveData();
                      Navigator.pop(context);
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(content: Text("تم مسح الإحصائيات بنجاح"), backgroundColor: Color(0xFF0F7B22)),
                      );
                    },
                  ),
                  const ListTile(
                    leading: Icon(Icons.info_outline, color: Color(0xFFD4AF37)),
                    title: Text("عن التطبيق", style: TextStyle(color: Colors.white)),
                    subtitle: Text("عداد التسبيح asd - الإصدار 1.0.0\nيعمل بدون إنترنت", style: TextStyle(color: Colors.white54, fontSize: 12)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.3),
            radius: 1.2,
            colors: [
              Color(0xFF0A3D1A),
              Color(0xFF03150A),
              Color(0xFF000000),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _goldIconButton(Icons.settings, _openSettings),
                      _goldIconButton(Icons.bar_chart, () {}),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A2A12),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: const Color(0xFFD4AF37), width: 1.5),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedDhikr,
                        dropdownColor: const Color(0xFF0A2A12),
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFFD4AF37), size: 28),
                        isExpanded: true,
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => selectedDhikr = value);
                            _saveData();
                          }
                        },
                        items: adhkar.map((dhikr) => DropdownMenuItem(
                          value: dhikr,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Text(dhikr),
                          ),
                        )).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: _increment,
                    child: Container(
                      width: 240,
                      height: 240,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const RadialGradient(
                          colors: [
                            Color(0xFF1B8A2E),
                            Color(0xFF0B4A14),
                            Color(0xFF06280A),
                          ],
                          stops: [0.2, 0.7, 1.0],
                        ),
                        border: Border.all(color: const Color(0xFFD4AF37), width: 6),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF2ECC40).withOpacity(0.5),
                            blurRadius: 40,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Icon(Icons.grass, color: Color(0x442ECC40), size: 200),
                          Text(
                            '$count',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 80,
                              fontWeight: FontWeight.bold,
                              shadows: [Shadow(color: Colors.black, blurRadius: 10)],
                            ),
                          ),
                          const Positioned(
                            bottom: 18,
                            child: Icon(Icons.circle_outlined, color: Color(0xFFD4AF37), size: 36),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _actionButton(Icons.refresh, "تصفير", _reset),
                      _actionButton(Icons.pause, "إيقاف", () {
                        setState(() => isPaused = !isPaused);
                      }),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF041F0B),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF1F5B2C), width: 1),
                    ),
                    child: Column(
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.menu_book, color: Color(0xFFD4AF37), size: 22),
                            SizedBox(width: 8),
                            Text("الأذكار المتاحة", style: TextStyle(color: Color(0xFFD4AF37), fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: adhkar.map((dhikr) {
                            final isSelected = selectedDhikr == dhikr;
                            return GestureDetector(
                              onTap: () {
                                setState(() => selectedDhikr = dhikr);
                                _saveData();
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSelected ? const Color(0xFF0F7B22) : const Color(0xFF0A2A12),
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(color: isSelected ? const Color(0xFF2ECC40) : const Color(0xFFD4AF37), width: 1),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (isSelected) const Icon(Icons.check_circle, color: Color(0xFF2ECC40), size: 18),
                                    if (isSelected) const SizedBox(width: 6),
                                    Text(dhikr, style: TextStyle(color: isSelected ? Colors.white : Colors.white70, fontSize: 13)),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _statCard(Icons.star, "إجمالي التسبيحات", "$totalCount", const Color(0xFFD4AF37)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _statCard(Icons.calendar_today, "تسبيحات اليوم", "$todayCount", const Color(0xFF2ECC40)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _goldIconButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF0A2A12),
          border: Border.all(color: const Color(0xFFD4AF37), width: 1.5),
        ),
        child: Icon(icon, color: const Color(0xFFD4AF37), size: 24),
      ),
    );
  }

  Widget _actionButton(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 6),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF0A2A12),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFFD4AF37), width: 1.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: const Color(0xFFD4AF37), size: 22),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(color: Colors.white, fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0A2A12),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.6), width: 1),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 6),
              Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
