import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://emipindxdoruvfqvecpr.supabase.co',
    anonKey: 'sb_publishable_y7eo2YhoCUsx3nJh-KtfCw_8XYQuQ_3',
  );
  runApp(const VedaApp());
}

class VedaApp extends StatelessWidget {
  const VedaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Veda Ayurveda Study',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF164B3F)),
          scaffoldBackgroundColor: const Color(0xFFF6F8F5),
        ),
        home: const AuthGate(),
      );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session =
            snapshot.data?.session ?? Supabase.instance.client.auth.currentSession;
        if (session != null) return const DashboardPage();
        return const LoginPage();
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _err;

  Future<void> _signIn() async {
    setState(() {
      _loading = true;
      _err = null;
    });
    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: _email.text.trim(),
        password: _password.text.trim(),
      );
    } on AuthException catch (e) {
      setState(() => _err = e.message);
    } catch (_) {
      setState(() => _err = 'Login failed. Try Guest mode.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
