import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_pages.dart';
import 'subject_catalog.dart';
import 'mcq_practice_page.dart';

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

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final selected = <String>{};
  final primarySubjects = const [
    'Samhita',
    'Rachana Sharir',
    'Kriya Sharir',
    'Dravyaguna',
    'Rasashastra',
    'Roga Nidana',
    'Kayachikitsa',
    'Shalya Tantra',
    'Shalakya Tantra',
    'Prasuti Tantra & Stri Roga',
    'Kaumarbhritya',
    'Panchakarma',
    'Agad Tantra',
    'Swasthavritta',
  ];
  final recommended = const [
    'Padartha Vijnana & Ayurveda Itihasa',
    'Sanskrit',
    'Maulik Siddhanta & Ashtanga Hridaya',
    'Research Methodology & Medical Statistics',
    'Updates on AYUSH',
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 760;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF164B3F),
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            CircleAvatar(
              backgroundColor: Color(0xFFE8D5A5),
              child: Text(
                'V',
                style: TextStyle(
                  color: Color(0xFF164B3F),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'VEDA',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
                Text(
                  'AYURVEDA STUDY',
                  style: TextStyle(fontSize: 10, letterSpacing: 1.2),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AccountPage()),
            ),
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: 'Account / Admin',
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none)),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1050),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF164B3F), Color(0xFF28715D)],
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AIAPGET • AYURVEDA',
                      style: TextStyle(
                        color: Color(0xFFE8D5A5),
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Your preparation, one focused step at a time.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        height: 1.15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Explore subjects, revise chapters and build exam confidence.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Study tools',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: wide ? 4 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: wide ? 2.0 : 1.55,
                children: [
                  _ToolTile(
                    'MCQ Practice',
                    Icons.quiz_outlined,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const McqPracticePage()),
                    ),
                  ),
                  _ToolTile('Mock Tests', Icons.timer_outlined),
                  _ToolTile('Video Lectures', Icons.play_circle_outline),
                  _ToolTile('Previous Papers', Icons.description_outlined),
                  _ToolTile('Study Notes', Icons.library_books_outlined),
                  _ToolTile('My Progress', Icons.insights_outlined),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Your selected subjects',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text(
                'Tap a subject to view its chapter outline.',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 10),
              ...primarySubjects.map(
                (s) => _SubjectTile(
                  title: s,
                  chapters: subjectCatalog[s] ?? const [],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Additional AIAPGET areas',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text(
                'Recommended additions to cover the broader published subject list.',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 10),
              ...recommended.map(
                (s) => _SubjectTile(
                  title: s,
                  chapters: subjectCatalog[s] ?? const [],
                  recommended: true,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Chapter outline is a study-organising draft, not a replacement for the latest official NCISM curriculum or NTA bulletin.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            label: 'Study',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            label: 'Tests',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _SubjectTile extends StatelessWidget {
  final String title;
  final List<String> chapters;
  final bool recommended;
  const _SubjectTile({
    required this.title,
    required this.chapters,
    this.recommended = false,
  });
  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    color: Colors.white,
    margin: const EdgeInsets.only(bottom: 8),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: Color(0xFFE5EAE5)),
    ),
    child: ExpansionTile(
      leading: Icon(
        recommended ? Icons.add_circle_outline : Icons.menu_book_outlined,
        color: const Color(0xFF28715D),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(
        '${chapters.length} study units${recommended ? ' • recommended' : ''}',
        style: const TextStyle(fontSize: 12),
      ),
      children: chapters
          .asMap()
          .entries
          .map(
            (e) => ListTile(
              dense: true,
              leading: CircleAvatar(
                radius: 13,
                backgroundColor: const Color(0xFFEAF3EE),
                child: Text(
                  '${e.key + 1}',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF164B3F)),
                ),
              ),
              title: Text(e.value, style: const TextStyle(fontSize: 13)),
              trailing: const Icon(
                Icons.chevron_right,
                size: 18,
                color: Colors.black38,
              ),
              onTap: () {},
            ),
          )
          .toList(),
    ),
  );
}

class _ToolTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback? onTap;
  const _ToolTile(this.title, this.icon, {this.onTap});
  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
      side: const BorderSide(color: Color(0xFFE5EAE5)),
    ),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF28715D), size: 25),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ],
        ),
      ),
    ),
  );
}
