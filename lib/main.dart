import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'theme/app_theme.dart';
import 'screens/welcome_screen.dart';
import 'screens/main_shell.dart';

const supabaseUrl = 'https://fxfodxmvjdtxppgpaqsz.supabase.co';
const supabaseAnonKey = 'sb_publishable_rHpW39mwfFzxbVIy7F4Riw_TsQwlZnS';

String? startupError;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  } catch (e) {
    startupError = e.toString();
  }
  runApp(const ComeWorkApp());
}

SupabaseClient get supabase => Supabase.instance.client;

class ComeWorkApp extends StatelessWidget {
  const ComeWorkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ComeWork',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: startupError != null
          ? StartupErrorScreen(message: startupError!)
          : const AuthGate(),
    );
  }
}

class StartupErrorScreen extends StatelessWidget {
  final String message;
  const StartupErrorScreen({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ComeWork could not start',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                SelectableText(message, style: const TextStyle(color: Colors.red)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      initialData: AuthState(AuthChangeEvent.initialSession, supabase.auth.currentSession),
      builder: (context, snapshot) {
        final session = snapshot.data?.session ?? supabase.auth.currentSession;
        if (session != null) {
          return const MainShell();
        }
        return const WelcomeScreen();
      },
    );
  }
}
