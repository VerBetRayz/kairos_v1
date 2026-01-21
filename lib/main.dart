import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kairosv1/config/app_theme.dart';
import 'package:kairosv1/config/supabase_config.dart';
//import 'package:kairosv1/models/voice_control.dart';
import 'package:kairosv1/providers/auth_provider.dart';
import 'package:kairosv1/providers/barcode_provider.dart';
import 'package:kairosv1/providers/producto_provider.dart';
import 'package:kairosv1/providers/ventas_provider.dart';
import 'package:kairosv1/screens/login_screen.dart';
import 'package:kairosv1/screens/main_screen.dart';
import 'package:kairosv1/services/auth_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
void main () async { 
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar Supabase
  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    anonKey: SupabaseConfig.supabaseAnonKey,
  );
  
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    // cargarVoz();
    // _lifeCycleListener = AppLifecycleListener(
    //   onPause: () => stopVoz(), //App en segundo plano
    //   onResume: () => cargarVoz(), //AP vuelve
    // );
  }
  @override
  void dispose() {
    // _lifeCycleListener?.dispose(); // Eliminar el listener al cerrar la app
    // stopVoz();
    super.dispose();
  }
  // void cargarVoz() async {
  //   await _voiceControl.loadModel();
  //   await _voiceControl.loadRecognizer();
  //   await _voiceControl.startListening();
  //   await _voiceControl.loadSpeaker();
  // }
  // void stopVoz() async {
  //   await _voiceControl.stopListening();
  // }
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(),),
        ChangeNotifierProvider(create: (_) => ProductoProvider(),),
        ChangeNotifierProvider(create: (_) => BarcodeProvider(),),
        ChangeNotifierProvider(create: (_) => VentasProvider(),),
      ],
      child: ScreenUtilInit(
        designSize: const Size(540, 960),
        child: MaterialApp(
          navigatorKey: navigatorKey,
          title: 'ASVentas',
          debugShowCheckedModeBanner: false,
          theme: AppTheme(selectedColor: 14).theme(),
          home: AuthChecker(),
        ),
      ),
    );
  }
}

// Widget para verificar si hay sesión activa
class AuthChecker extends StatefulWidget {
  const AuthChecker({super.key});

  @override
  State<AuthChecker> createState() => _AuthCheckerState();
}

class _AuthCheckerState extends State<AuthChecker> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    try {
      final session = await AuthService.getCurrentSession();
      if (session != null) {
        authProvider.setUserSession(session);
      }
    } catch (e) {
      print('Error verificando sesión: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.isAuthenticated) {
          return MainMenu();
        } else {
          return LoginScreen();
        }
      },
    );
  }
}