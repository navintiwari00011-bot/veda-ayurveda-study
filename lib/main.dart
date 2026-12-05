import 'package:flutter/material.dart';

void main() {
  runApp(const VedaAyurvedaStudyApp());
}

class VedaAyurvedaStudyApp extends StatelessWidget {
  const VedaAyurvedaStudyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Veda Ayurveda Study',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E6F40)),
        useMaterial3: true,
      ),
      home: const HomeDashboardPage(),
    );
  }
}

class HomeDashboardPage extends StatelessWidget {
  const HomeDashboardPage({super.key});

  static const List> subjects = [
    {
      'title': 'Padartha Vijnana & Ayurveda Itihasa',
      'chapters': ['Dravya, Guna, Karma', 'Samanya & Vishesha', 'Ayurveda Itihasa'],
    },
    {
      'title': 'Sanskrit & Maulik Siddhanta',
      'chapters': ['Subanta & Tinanta', 'Ashtanga Hridaya Sutrasthana', 'Tridosha & Panchamahabhuta'],
    },
    {
      'title': 'Charaka Samhita (Purvardha & Uttarardha)',
      'chapters': ['Sutrasthana Adhyayas', 'Nidana & Vimana', 'Chikitsa Sthana'],
    },
    {
      'title': 'Sushruta & Vagbhata Samhita',
      'chapters': ['Shalya & Shalakya Basics', 'Ashtanga Sangraha & Hridaya', 'Important Sutras'],
    },
    {
      'title': 'Kayachikitsa, Panchakarma & Rasashastra',
      'chapters': ['Kayachikitsa Vyadhi', 'Purva, Pradhan & Paschat Karma', 'Rasashastra & Bhaishajya Kalpana'],
    },
    {
      'title': 'Research Methodology & AYUSH Updates',
      'chapters': ['Biostatistics & Study Design', 'NCISM / AIAPGET Updates', 'PYQs & Mock Practice'],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Veda Ayurveda Study'),
        backgroundColor: const Color(0xFF2E6F40),
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: subjects.length,
        itemBuilder: (context, index) {
          final item = subjects[index];
          final List<String> chapters = List<String>.from(item['chapters']);
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ExpansionTile(
              title: Text(
                item['title'] as String,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              children: chapters
                  .map(
                    (chapter) => ListTile(
                      dense: true,
                      leading: const Icon(Icons.menu_book_outlined, size: 18),
                      title: Text(chapter),
                    ),
                  )
                  .toList(),
            ),
          );
        },
      ),
    );
  }
}
