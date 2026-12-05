import 'package:flutter/material.dart';
import 'mcq_bank.dart';
import 'mcq_model.dart';

class McqPracticePage extends StatefulWidget {
  const McqPracticePage({super.key});
  @override
  State<McqPracticePage> createState() => _McqPracticePageState();
}

class _McqPracticePageState extends State<McqPracticePage> {
  int index = 0;
  int? selected;
  bool submitted = false;
  int correct = 0;
  bool showHindi = true;

  McqQuestion get q => demoMcqs[index];

  void answer(int value) {
    if (submitted) return;
    setState(() => selected = value);
  }

  void check() {
    if (selected == null) return;
    setState(() {
      submitted = true;
      if (selected == q.correctIndex) correct++;
    });
  }

  void next() {
    if (index + 1 >= demoMcqs.length) {
      showDialog(context: context, builder: (_) => AlertDialog(
        title: const Text('Practice complete'),
        content: Text('Your demo score: $correct / ${demoMcqs.length}\\nयह केवल starter demo set का परिणाम है।'),
        actions: [TextButton(onPressed: () { Navigator.pop(context); setState(() { index = 0; selected = null; submitted = false; correct = 0; }); }, child: const Text('Restart'))],
      ));
      return;
    }
    setState(() { index++; selected = null; submitted = false; });
  }

  @override
  Widget build(BuildContext context) {
    final options = showHindi ? q.optionsHi : q.optionsEn;
    final correctLabel = showHindi ? 'सही उत्तर' : 'Correct answer';
    return Scaffold(
      appBar: AppBar(title: const Text('MCQ Practice'), actions: [
        TextButton(onPressed: () => setState(() => showHindi = !showHindi), child: Text(showHindi ? 'हिंदी' : 'English', style: const TextStyle(color: Colors.white))),
      ], backgroundColor: const Color(0xFF164B3F), foregroundColor: Colors.white),
      body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: ListView(padding: const EdgeInsets.all(18), children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Samhita • Ayurveda fundamentals', style: TextStyle(fontWeight: FontWeight.bold)),
          Text('${index + 1} / ${demoMcqs.length}', style: const TextStyle(color: Colors.black54)),
        ]),
        const SizedBox(height: 10),
        ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: (index + 1) / demoMcqs.length, minHeight: 7, color: const Color(0xFF28715D))),
        const SizedBox(height: 18),
        Card(elevation: 0, color: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: Color(0xFFE5EAE5))), child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const Chip(label: Text('AIAPGET')), const SizedBox(width: 8), Chip(label: Text(q.difficulty))]),
          const SizedBox(height: 10),
          Text(showHindi ? q.questionHi : q.questionEn, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, height: 1.4)),
          const SizedBox(height: 18),
          ...List.generate(options.length, (i) {
            final isCorrect = i == q.correctIndex;
            final isChosen = selected == i;
            Color? bg;
            if (submitted && isCorrect) bg = const Color(0xFFE2F3E8);
            else if (submitted && isChosen && !isCorrect) bg = const Color(0xFFFFE8E5);
            else if (isChosen) bg = const Color(0xFFEAF3EE);
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: submitted && isCorrect ? Colors.green : isChosen ? const Color(0xFF28715D) : const Color(0xFFE1E6E1))),
              child: RadioListTile<int>(
                value: i, groupValue: selected, onChanged: submitted ? null : (v) => answer(v!),
                title: Text('${String.fromCharCode(65+i)}. ${options[i]}'),
                activeColor: const Color(0xFF164B3F),
              ),
            );
          }),
          if (submitted) ...[
            const SizedBox(height: 8),
            Text(correctLabel, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF164B3F))),
            Text('${String.fromCharCode(65+q.correctIndex)}. ${showHindi ? q.optionsHi[q.correctIndex] : q.optionsEn[q.correctIndex]}', style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFFF1F6F2), borderRadius: BorderRadius.circular(12)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Detailed explanation', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(showHindi ? q.explanationHi : q.explanationEn, style: const TextStyle(height: 1.45)),
              if (q.sourceNote != null) ...[const SizedBox(height: 8), Text('Study note: ${q.sourceNote}', style: const TextStyle(fontSize: 11, color: Colors.black54))],
            ])),
          ],
        ]))),
        const SizedBox(height: 8),
        if (!submitted) FilledButton(onPressed: selected == null ? null : check, child: const Text('Check answer / उत्तर जाँचें'))
        else FilledButton(onPressed: next, child: Text(index + 1 == demoMcqs.length ? 'Finish practice' : 'Next question')),
        const SizedBox(height: 14),
        const Text('Demo content: this starter currently contains 5 reviewed sample questions. The module is designed for 50 questions per chapter; the complete chapter-wise question bank must be authored, academically reviewed and imported before launch.', style: TextStyle(fontSize: 12, color: Colors.black54, height: 1.4)),
      ]))),
    );
  }
}
