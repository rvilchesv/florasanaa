import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'db/database_helper.dart';
import 'models/models.dart';
import 'screens/plant_id_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    // Inicializa la base de datos al arrancar
    await DatabaseHelper.instance.database;
  } catch (e) {
    debugPrint('Error inicializando base de datos: $e');
  }
  runApp(const FloraSanaApp());
}

// ─── APP PRINCIPAL ────────────────────────────────────────────────────────────

class FloraSanaApp extends StatelessWidget {
  const FloraSanaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FloraSana',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2D5A27),
          primary: const Color(0xFF2D5A27),
          secondary: const Color(0xFF52B788),
          surface: Colors.white,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF2D5A27),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2D5A27),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFC8E6C9)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFC8E6C9)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2D5A27), width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      // Siempre inicia en SplashScreen
      home: const SplashScreen(),
    );
  }
}

// ─── SPLASH SCREEN ────────────────────────────────────────────────────────────

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.black,
      statusBarIconBrightness: Brightness.light,
    ));

    // Ocultar la barra de navegación (botones de atrás, inicio, apps) al iniciar
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _fadeIn = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.6, curve: Curves.easeIn)),
    );

    _scaleAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.7, curve: Curves.easeOutBack)),
    );

    _controller.forward();

    // Navegar después de 3 segundos
    Future.delayed(const Duration(seconds: 3), () async {
      if (!mounted) return;
      
      try {
        final profile = await DatabaseHelper.instance.getUserProfile();
        if (!mounted) return;
        
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
            profile != null ? HomeScreen(profile: profile) : const LoginScreen(),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 600),
          ),
        );
      } catch (e) {
        debugPrint('Error al cargar perfil: $e');
        // Si hay error, al menos intentamos ir al login
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1B4332), // Cambio de negro a verde bosque
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (_, __) => FadeTransition(
            opacity: _fadeIn,
            child: ScaleTransition(
              scale: _scaleAnim,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Splash image (splashscreen.png)
                  Image.asset(
                    'assets/images/splashscreen.png',
                    width: MediaQuery.of(context).size.width * 0.85,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Column(
                      children: [
                        const Text('🌿', style: TextStyle(fontSize: 80)),
                        const SizedBox(height: 16),
                        Text(
                          'FloraSana',
                          style: TextStyle(
                            color: Colors.green.shade300,
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  // Loading indicator
                  SizedBox(
                    width: 140,
                    child: LinearProgressIndicator(
                      backgroundColor: Colors.white12,
                      color: Colors.green.shade400,
                      minHeight: 2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Medicina natural de Chile',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 12,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── PANTALLA LOGIN ───────────────────────────────────────────────────────────

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameController = TextEditingController();
  final Set<String> _selectedConditions = {};
  List<ChronicCondition> _conditions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadConditions();
  }

  Future<void> _loadConditions() async {
    try {
      final conditions = await DatabaseHelper.instance.getAllConditions();
      if (mounted) {
        setState(() {
          _conditions = conditions;
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint('Error cargando condiciones: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _continue() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor ingresa tu nombre')),
      );
      return;
    }
    
    try {
      final profile = UserProfile(
        name: _nameController.text.trim(),
        chronicConditions: _selectedConditions.join(','),
      );
      await DatabaseHelper.instance.saveUserProfile(profile);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen(profile: profile)),
      );
    } catch (e) {
      debugPrint('Error al iniciar sesión: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar perfil: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F7F0),
      body: Column(
        children: [
          // Header con logo
          Container(
            width: double.infinity,
            color: const Color(0xFF1B4332), // Verde bosque profundo
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                child: Column(
                  children: [
                    // Logo (logo.png)
                    Image.asset(
                      'assets/images/logo.png',
                      height: 180, // Enorme en el login también
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Column(
                        children: [
                          Text('🌿', style: TextStyle(fontSize: 40)),
                          Text('FloraSana',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Medicina natural con plantas',
                      style: TextStyle(
                        color: Colors.green.shade300,
                        fontSize: 13,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Formulario
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('¿Cómo te llamas?',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2D5A27))),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      hintText: 'Escribe tu nombre',
                      prefixIcon: Icon(Icons.person_outline, color: Color(0xFF2D5A27)),
                    ),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 28),
                  const Text('¿Tienes alguna condición crónica?',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2D5A27))),
                  const SizedBox(height: 6),
                  const Text(
                    'Selecciona las que apliquen para recibir advertencias personalizadas',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _conditions.map((c) {
                      final sel = _selectedConditions.contains(c.name);
                      return FilterChip(
                        label: Text(c.name, style: const TextStyle(fontSize: 12)),
                        selected: sel,
                        onSelected: (val) => setState(() {
                          if (val) {
                            _selectedConditions.add(c.name);
                          } else {
                            _selectedConditions.remove(c.name);
                          }
                        }),
                        selectedColor: const Color(0xFF2D5A27),
                        checkmarkColor: Colors.white,
                        labelStyle: TextStyle(
                            color: sel ? Colors.white : const Color(0xFF2D5A27),
                            fontWeight: FontWeight.w500),
                        backgroundColor: const Color(0xFFE8F5E9),
                        side: const BorderSide(color: Color(0xFFA5D6A7)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20)),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _continue,
                      child: const Text('Comenzar  →', style: TextStyle(fontSize: 16)),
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

// ─── PANTALLA INICIO ──────────────────────────────────────────────────────────

class HomeScreen extends StatelessWidget {
  final UserProfile profile;
  const HomeScreen({super.key, required this.profile});

  String _getTip() {
    final conds = profile.conditionList;
    if (conds.any((c) => c.contains('Diabetes'))) return '🌿 Para la diabetes: considera el Boldo, Llareta o Pata de vaca';
    if (conds.any((c) => c.contains('Hipertensión'))) return '🌺 Para la presión: el Olivo y la Cachanlagua son muy conocidos';
    if (conds.any((c) => c.contains('Insomnio'))) return '💜 Para dormir: Valeriana, Tilo o Lavanda son excelentes aliados';
    if (conds.any((c) => c.contains('Gastritis'))) return '🌼 Para gastritis: Manzanilla, Llantén y Matico ayudan a calmar';
    if (conds.any((c) => c.contains('Artritis'))) return '🌿 Para el reumatismo: Abedul, Bardana y Ortiga son usados tradicionalmente';
    return '🌱 103 plantas del listado oficial del Ministerio de Salud de Chile';
  }

  @override
  Widget build(BuildContext context) {
    const Color headerColor = Color(0xFF1B4332); // Verde bosque profundo (no negro)
    
    return Scaffold(
      backgroundColor: const Color(0xFFF0F7F0),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: headerColor,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 10), // Menos padding para más espacio
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/logo.png',
                          height: 150, // ¡TAMAÑO EXTRA GRANDE!
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) =>
                            const Text('🌿', style: TextStyle(fontSize: 60)),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.logout, color: Colors.white54, size: 28),
                          onPressed: () => Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => const LoginScreen())),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Hola, ${profile.name} 👋',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    if (profile.conditionList.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        children: profile.conditionList
                            .map((c) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                              color: Colors.white12,
                              borderRadius: BorderRadius.circular(10)),
                          child: Text(c,
                              style: const TextStyle(color: Colors.white70, fontSize: 10)),
                        ))
                            .toList(),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white12)),
                      child: Text(_getTip(),
                          style: const TextStyle(color: Colors.white, fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('¿Qué deseas hacer?',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B4332))),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: _MenuCard(
                            emoji: '🩺',
                            title: 'Buscar tratamiento',
                            subtitle: 'Selecciona tus síntomas y recibe recomendaciones de plantas',
                            color: const Color(0xFFE8F5E9),
                            onTap: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => SymptomsScreen(profile: profile))),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Expanded(
                          child: _MenuCard(
                            emoji: '📸',
                            title: 'Identificar planta',
                            subtitle: 'Usa tu cámara para saber qué planta tienes',
                            color: const Color(0xFFF3E5F5),
                            onTap: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => PlantIdScreen(profile: profile))),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Expanded(
                          child: _MenuCard(
                            emoji: '📚',
                            title: 'Catálogo de plantas',
                            subtitle: '103 plantas del listado oficial MinSal Chile',
                            color: const Color(0xFFE3F2FD),
                            onTap: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => const CatalogScreen())),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Fuente: Ministerio de Salud de Chile · Res. Nº 548/2009',
                      style: TextStyle(fontSize: 10, color: Colors.grey.shade400),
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

class _MenuCard extends StatelessWidget {
  final String emoji, title, subtitle;
  final Color color;
  final VoidCallback onTap;
  const _MenuCard({required this.emoji, required this.title, required this.subtitle, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE0E0E0), width: 0.5),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52, height: 52,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
                child: Center(child: Text(emoji, style: const TextStyle(fontSize: 26))),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1B4332))),
                    const SizedBox(height: 4),
                    Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── PANTALLA SÍNTOMAS ────────────────────────────────────────────────────────

class SymptomsScreen extends StatefulWidget {
  final UserProfile profile;
  const SymptomsScreen({super.key, required this.profile});

  @override
  State<SymptomsScreen> createState() => _SymptomsScreenState();
}

class _SymptomsScreenState extends State<SymptomsScreen> {
  final Set<String> _selectedSymptoms = {};
  String _selectedCategory = 'Generales';
  Map<String, List<String>> _symptomsMap = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    DatabaseHelper.instance.getSymptomsGrouped().then((m) {
      if (mounted) setState(() { _symptomsMap = m; _loading = false; });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final categories = _symptomsMap.keys.toList();
    final currentSymptoms = _symptomsMap[_selectedCategory] ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFF0F7F0),
      appBar: AppBar(title: const Text('¿Cómo te sientes hoy?'), leading: const BackButton()),
      body: Column(
        children: [
          Container(
            color: const Color(0xFF2D5A27),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: categories.map((cat) {
                  final sel = cat == _selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedCategory = cat),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: sel ? Colors.white : Colors.white24,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(cat,
                            style: TextStyle(
                              color: sel ? const Color(0xFF2D5A27) : Colors.white,
                              fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                              fontSize: 13,
                            )),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_selectedCategory,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1B4332))),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: currentSymptoms.map((symptom) {
                      final sel = _selectedSymptoms.contains(symptom);
                      return FilterChip(
                        label: Text(symptom),
                        selected: sel,
                        onSelected: (val) => setState(() {
                          if (val) {
                            _selectedSymptoms.add(symptom);
                          } else {
                            _selectedSymptoms.remove(symptom);
                          }
                        }),
                        selectedColor: const Color(0xFF2D5A27),
                        checkmarkColor: Colors.white,
                        labelStyle: TextStyle(color: sel ? Colors.white : const Color(0xFF2D5A27), fontWeight: FontWeight.w500),
                        backgroundColor: const Color(0xFFE8F5E9),
                        side: const BorderSide(color: Color(0xFFA5D6A7)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      );
                    }).toList(),
                  ),
                  if (_selectedSymptoms.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFA5D6A7))),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline, color: Color(0xFF2D5A27), size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${_selectedSymptoms.length} síntoma(s): ${_selectedSymptoms.join(', ')}',
                              style: const TextStyle(fontSize: 12, color: Color(0xFF2D5A27)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selectedSymptoms.isEmpty
                    ? null
                    : () async {
                  final navigator = Navigator.of(context);
                  final recs = await DatabaseHelper.instance.getPlantsBySymptoms(_selectedSymptoms.toList());
                  if (!mounted) return;
                  navigator.push(MaterialPageRoute(
                    builder: (_) => ResultScreen(
                        symptoms: _selectedSymptoms.toList(),
                        recommendations: recs,
                        profile: widget.profile),
                  ));
                },
                child: Text(
                  _selectedSymptoms.isEmpty ? 'Selecciona síntomas primero' : 'Ver recomendaciones  →',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── PANTALLA RESULTADO ───────────────────────────────────────────────────────

class ResultScreen extends StatelessWidget {
  final List<String> symptoms;
  final List<Plant> recommendations;
  final UserProfile profile;

  const ResultScreen({super.key, required this.symptoms, required this.recommendations, required this.profile});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F7F0),
      appBar: AppBar(title: const Text('Recomendaciones'), leading: const BackButton()),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Síntomas seleccionados
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFC8E6C9))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Síntomas reportados',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2D5A27))),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6, runSpacing: 6,
                    children: symptoms.map((s) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFA5D6A7))),
                      child: Text(s, style: const TextStyle(fontSize: 12, color: Color(0xFF2D5A27))),
                    )).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (recommendations.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Text('No encontramos plantas para esos síntomas en el catálogo.',
                      textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                ),
              )
            else ...[
              Text('${recommendations.length} planta(s) recomendadas',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B4332))),
              const SizedBox(height: 14),
              ...recommendations.take(10).map((plant) {
                final matchCount = plant.symptomList.where((s) => symptoms.contains(s)).length;
                final hasWarning = plant.avoidList.any((c) => profile.conditionList.contains(c)) ||
                    profile.conditionList.any((cond) =>
                        plant.avoidWith.toLowerCase().contains(cond.toLowerCase().split(' ').first));
                return GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => PlantDetailScreen(plant: plant))),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: hasWarning ? Colors.orange.shade300 : const Color(0xFFC8E6C9)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(plant.emoji, style: const TextStyle(fontSize: 28)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(plant.name,
                                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1B4332))),
                                    Text(plant.scientificName,
                                        style: const TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic)),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                    color: const Color(0xFF2D5A27), borderRadius: BorderRadius.circular(12)),
                                child: Text('$matchCount ✓',
                                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                          if (hasWarning) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                  color: Colors.orange.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.orange.shade200)),
                              child: Row(
                                children: [
                                  Icon(Icons.warning_amber, color: Colors.orange.shade700, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text('Precaución con tu condición. ${plant.precautions.split('.').first}.',
                                        style: TextStyle(fontSize: 11, color: Colors.orange.shade800)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Text(plant.uses.length > 200 ? '${plant.uses.substring(0, 200)}...' : plant.uses,
                              style: const TextStyle(fontSize: 13, color: Colors.black87)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6, runSpacing: 4,
                            children: plant.symptomList
                                .where((s) => symptoms.contains(s))
                                .map((s) => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                  color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(8)),
                              child: Text('✓ $s',
                                  style: const TextStyle(fontSize: 11, color: Color(0xFF2D5A27))),
                            ))
                                .toList(),
                          ),
                          const SizedBox(height: 8),
                          Text('Toca para ver preparación y detalles →',
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
            Container(
              margin: const EdgeInsets.only(top: 8, bottom: 20),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade200)),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: Colors.orange, size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Información basada en el libro oficial del Ministerio de Salud de Chile. Consulta a un profesional antes de iniciar cualquier tratamiento.',
                      style: TextStyle(fontSize: 12, color: Colors.brown),
                    ),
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

// ─── PANTALLA CATÁLOGO ────────────────────────────────────────────────────────

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  List<Plant> _plants = [];
  List<Plant> _filtered = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    DatabaseHelper.instance.getAllPlants().then((plants) {
      if (mounted) setState(() { _plants = plants; _filtered = plants; _loading = false; });
    });
  }

  void _onSearch(String q) {
    setState(() {
      _filtered = q.isEmpty
          ? _plants
          : _plants.where((p) =>
      p.name.toLowerCase().contains(q.toLowerCase()) ||
          p.category.toLowerCase().contains(q.toLowerCase()) ||
          p.scientificName.toLowerCase().contains(q.toLowerCase()) ||
          p.uses.toLowerCase().contains(q.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F7F0),
      appBar: AppBar(title: Text('Catálogo (${_filtered.length} plantas)')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: _onSearch,
              decoration: const InputDecoration(
                hintText: 'Buscar planta, síntoma o propiedad...',
                prefixIcon: Icon(Icons.search, color: Color(0xFF2D5A27)),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.82),
              itemCount: _filtered.length,
              itemBuilder: (_, i) => _PlantTile(plant: _filtered[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlantTile extends StatelessWidget {
  final Plant plant;
  const _PlantTile({required this.plant});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlantDetailScreen(plant: plant))),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFC8E6C9), width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 88,
              decoration: const BoxDecoration(
                  color: Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
              child: Center(child: Text(plant.emoji, style: const TextStyle(fontSize: 42))),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(plant.name,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1B4332)),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 3),
                  Text(plant.category,
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                      maxLines: 2),
                  if (plant.isLocalBool) ...[
                    const SizedBox(height: 5),
                    const Row(
                      children: [
                        Icon(Icons.location_on, size: 11, color: Color(0xFF2D5A27)),
                        SizedBox(width: 2),
                        Text('Local', style: TextStyle(fontSize: 10, color: Color(0xFF2D5A27), fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── DETALLE DE PLANTA ────────────────────────────────────────────────────────

class PlantDetailScreen extends StatelessWidget {
  final Plant plant;
  const PlantDetailScreen({super.key, required this.plant});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F7F0),
      appBar: AppBar(title: Text(plant.name), leading: const BackButton()),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              height: 160,
              width: double.infinity,
              color: const Color(0xFFE8F5E9),
              child: Center(child: Text(plant.emoji, style: const TextStyle(fontSize: 72))),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(plant.name,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1B4332))),
                  const SizedBox(height: 2),
                  Text(plant.scientificName,
                      style: const TextStyle(color: Colors.grey, fontSize: 14, fontStyle: FontStyle.italic)),
                  const SizedBox(height: 4),
                  Text(plant.category, style: const TextStyle(color: Color(0xFF2D5A27), fontSize: 13)),
                  const SizedBox(height: 16),
                  _Section(title: 'Usos medicinales', content: plant.uses),
                  const SizedBox(height: 14),
                  _Section(title: '🫖 Preparación', content: plant.preparation),
                  if (plant.dosage.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _Section(title: '💊 Dosificación', content: plant.dosage),
                  ],
                  const SizedBox(height: 14),
                  const Text('Efectos terapéuticos',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1B4332))),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFC8E6C9))),
                    child: Wrap(
                      spacing: 8, runSpacing: 6,
                      children: plant.symptomList
                          .where((s) => s.isNotEmpty)
                          .map((s) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFA5D6A7))),
                        child: Text(s, style: const TextStyle(fontSize: 12, color: Color(0xFF2D5A27))),
                      ))
                          .toList(),
                    ),
                  ),
                  if (plant.precautions.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.orange.shade200)),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.warning_amber, color: Colors.orange.shade700, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Precauciones',
                                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange.shade800)),
                                const SizedBox(height: 4),
                                Text(plant.precautions,
                                    style: TextStyle(fontSize: 13, color: Colors.orange.shade800)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (plant.isLocalBool) ...[
                    const SizedBox(height: 14),
                    _Section(title: '📍 Dónde encontrarla', content: plant.locality),
                  ],
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10)),
                    child: const Row(
                      children: [
                        Icon(Icons.menu_book, size: 16, color: Colors.grey),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Fuente: Ministerio de Salud de Chile\n"Medicamentos Herbarios Tradicionales" · Res. Nº 548/2009',
                            style: TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title, content;
  const _Section({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1B4332))),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFC8E6C9))),
          child: Text(content, style: const TextStyle(fontSize: 13, height: 1.5)),
        ),
      ],
    );
  }
}

// ─── PLANTAS LOCALES ──────────────────────────────────────────────────────────

class LocalPlantsScreen extends StatefulWidget {
  const LocalPlantsScreen({super.key});

  @override
  State<LocalPlantsScreen> createState() => _LocalPlantsScreenState();
}

class _LocalPlantsScreenState extends State<LocalPlantsScreen> {
  List<Plant> _localPlants = [];
  List<Plant> _otherPlants = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await DatabaseHelper.instance.getAllPlants();
    if (mounted) {
      setState(() {
        _localPlants = all.where((p) => p.isLocalBool).toList();
        _otherPlants = all.where((p) => !p.isLocalBool).toList();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F7F0),
      appBar: AppBar(title: const Text('Plantas locales')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFA5D6A7))),
              child: const Row(
                children: [
                  Text('📍', style: TextStyle(fontSize: 22)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Plantas nativas de Chile o de fácil acceso en mercados, ferias libres y tiendas naturistas.',
                      style: TextStyle(fontSize: 13, color: Color(0xFF1B4332)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('✅ Nativas o fáciles de conseguir (${_localPlants.length})',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1B4332))),
            const SizedBox(height: 12),
            ..._localPlants.map((p) => _LocalRow(plant: p)),
            const SizedBox(height: 24),
            Text('🏪 En tiendas naturistas (${_otherPlants.length})',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1B4332))),
            const SizedBox(height: 12),
            ..._otherPlants.map((p) => _LocalRow(plant: p)),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _LocalRow extends StatelessWidget {
  final Plant plant;
  const _LocalRow({required this.plant});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlantDetailScreen(plant: plant))),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFC8E6C9), width: 0.5)),
        child: Row(
          children: [
            Text(plant.emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(plant.name,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1B4332))),
                  const SizedBox(height: 2),
                  Text(plant.scientificName,
                      style: const TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic)),
                  const SizedBox(height: 2),
                  Text(plant.locality, style: const TextStyle(fontSize: 11, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}