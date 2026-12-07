import 'package:flutter/material.dart';

void main() => runApp(const BoardMasterApp());

const Color navy = Color(0xFF172B4D);
const Color gold = Color(0xFFFFC857);
const Color cream = Color(0xFFFFF8EA);
const Color ink = Color(0xFF202735);
const Color muted = Color(0xFF687386);

class BoardMasterApp extends StatelessWidget {
  const BoardMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Board Master',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: navy),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

const List<String> boards = [
  'UP Board', 'CBSE', 'ICSE', 'Bihar Board',
  'Rajasthan Board', 'MP Board', 'Maharashtra Board'
];

const List<String> subjects = [
  'Hindi', 'English', 'Mathematics', 'Science', 'Social Science', 'Sanskrit'
];

// UP Board Class 10 Science syllabus chapters.
// Questions will be added only after checking authentic papers/sources.
const Map<String, List<String>> verifiedChapters = {
  'UP Board|10|Science': [
    'Chemical Reactions and Equations',
    'Acids, Bases and Salts',
    'Metals and Non-metals',
    'Carbon and its Compounds',
    'Life Processes',
    'Control and Coordination',
    'How do Organisms Reproduce?',
    'Heredity',
    'Light – Reflection and Refraction',
    'The Human Eye and the Colourful World',
    'Electricity',
    'Magnetic Effects of Electric Current',
    'Our Environment',
  ],
};

class Question {
  final String type; // MCQ, Short, Long
  final String question;
  final List<String> options;
  final int? correctIndex;
  final String answer;
  final String? solution;
  final int? year;
  final String? sourceUrl;

  const Question({
    required this.type,
    required this.question,
    required this.answer,
    this.options = const [],
    this.correctIndex,
    this.solution,
    this.year,
    this.sourceUrl,
  });
}

// Add questions here only after verifying the original paper/source.
// The empty bank is intentional: no fabricated/demo questions are shown.
const Map<String, List<Question>> questionBank = {};

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedBoard = 'UP Board';
  int selectedClass = 10;
  String selectedSubject = 'Science';

  String get syllabusKey => '$selectedBoard|$selectedClass|$selectedSubject';
  List<String> get chapters => verifiedChapters[syllabusKey] ?? [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Board Master',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(
              child: Text('STUDY SMART',
                  style: TextStyle(
                    color: gold,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  )),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('तैयारी आज, सफलता कल!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    )),
                SizedBox(height: 8),
                Text(
                  'अपना बोर्ड, कक्षा और विषय चुनें। हर अध्याय के सवाल और जवाब यहाँ मिलेंगे।',
                  style: TextStyle(color: Colors.white70, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeading('अपना बोर्ड चुनें'),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: selectedBoard,
            isExpanded: true,
            decoration: inputDecoration('Board'),
            items: boards
                .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => selectedBoard = value);
            },
          ),
          const SizedBox(height: 20),
          const SectionHeading('अपनी कक्षा चुनें'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ClassButton(
                  label: 'कक्षा 10',
                  selected: selectedClass == 10,
                  onTap: () => setState(() => selectedClass = 10),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ClassButton(
                  label: 'कक्षा 12',
                  selected: selectedClass == 12,
                  onTap: () => setState(() => selectedClass = 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const SectionHeading('विषय चुनें'),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: subjects.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.15,
            ),
            itemBuilder: (context, index) {
              final subject = subjects[index];
              final selected = subject == selectedSubject;
              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => setState(() => selectedSubject = subject),
                child: Container(
                  decoration: BoxDecoration(
                    color: selected ? navy : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected ? navy : const Color(0xFFE4E7EC),
                    ),
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        subject,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: selected ? Colors.white : ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 22),
          const SectionHeading('अध्याय'),
          const SizedBox(height: 8),
          if (chapters.isEmpty)
            const EmptyContentCard(
              title: 'इस विषय की सामग्री तैयार हो रही है',
              message:
                  'इस बोर्ड, कक्षा और विषय के verified chapters/questions अभी नहीं जोड़े गए हैं। नकली PYQ नहीं दिखाए जाएँगे।',
            )
          else
            ...chapters.asMap().entries.map((entry) {
              final chapter = entry.value;
              return Card(
                color: Colors.white,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFFFE7AE),
                    foregroundColor: navy,
                    child: Text('${entry.key + 1}'),
                  ),
                  title: Text(chapter,
                      style: const TextStyle(
                          color: ink, fontWeight: FontWeight.w600)),
                  subtitle: const Text('MCQ • Short • Long'),
                  trailing: const Icon(Icons.chevron_right, color: navy),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChapterQuestionScreen(
                        board: selectedBoard,
                        classNumber: selectedClass,
                        subject: selectedSubject,
                        chapter: chapter,
                      ),
                    ),
                  ),
                ),
              );
            }),
          const SizedBox(height: 12),
          const Text(
            'अभी UP Board कक्षा 10 Science के 13 syllabus chapters जोड़े गए हैं। असली PYQ स्रोत जाँचने के बाद ही प्रश्न जोड़े जाएँगे।',
            style: TextStyle(color: muted, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class ChapterQuestionScreen extends StatefulWidget {
  final String board;
  final int classNumber;
  final String subject;
  final String chapter;

  const ChapterQuestionScreen({
    super.key,
    required this.board,
    required this.classNumber,
    required this.subject,
    required this.chapter,
  });

  @override
  State<ChapterQuestionScreen> createState() => _ChapterQuestionScreenState();
}

class _ChapterQuestionScreenState extends State<ChapterQuestionScreen> {
  String selectedFilter = 'All';

  String get questionKey =>
      '${widget.board}|${widget.classNumber}|${widget.subject}|${widget.chapter}';

  List<Question> get allQuestions => questionBank[questionKey] ?? [];

  List<Question> get visibleQuestions => selectedFilter == 'All'
      ? allQuestions
      : allQuestions.where((q) => q.type == selectedFilter).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.chapter,
            maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            color: Colors.white,
            child: Text(
              '${widget.board} • कक्षा ${widget.classNumber} • ${widget.subject}',
              style: const TextStyle(
                  color: muted, fontWeight: FontWeight.w600),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'All', label: Text('All')),
                ButtonSegment(value: 'MCQ', label: Text('MCQ')),
                ButtonSegment(value: 'Short', label: Text('Short')),
                ButtonSegment(value: 'Long', label: Text('Long')),
              ],
              selected: {selectedFilter},
              showSelectedIcon: false,
              onSelectionChanged: (values) =>
                  setState(() => selectedFilter = values.first),
            ),
          ),
          Expanded(
            child: visibleQuestions.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: EmptyContentCard(
                        title: 'अभी verified सवाल उपलब्ध नहीं हैं',
                        message:
                            'इस अध्याय के इस प्रकार के सवाल अभी question bank में नहीं जोड़े गए हैं। असली बोर्ड पेपर/विश्वसनीय स्रोत से जाँचने के बाद ही सवाल दिखेंगे।',
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: visibleQuestions.length,
                    itemBuilder: (context, index) => QuestionCard(
                      question: visibleQuestions[index],
                      number: index + 1,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class QuestionCard extends StatefulWidget {
  final Question question;
  final int number;

  const QuestionCard({super.key, required this.question, required this.number});

  @override
  State<QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<QuestionCard> {
  int? selectedOption;
  bool showAnswer = false;

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final isMcq = q.type == 'MCQ';
    final answered = selectedOption != null;
    final correct = answered && selectedOption == q.correctIndex;

    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('प्रश्न ${widget.number}',
                    style: const TextStyle(
                        color: navy, fontWeight: FontWeight.bold)),
                const Spacer(),
                Chip(
                  label: Text(q.type),
                  backgroundColor: const Color(0xFFFFE7AE),
                ),
              ],
            ),
            Text(q.question,
                style: const TextStyle(
                    color: ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.4)),
            if (q.year != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('वर्ष: ${q.year}',
                    style: const TextStyle(color: muted, fontSize: 12)),
              ),
            if (isMcq) ...[
              const SizedBox(height: 10),
              ...List.generate(q.options.length, (index) {
                return RadioListTile<int>(
                  value: index,
                  groupValue: selectedOption,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(q.options[index]),
                  onChanged: answered
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => selectedOption = value);
                          }
                        },
                );
              }),
              if (answered) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: correct
                        ? const Color(0xFFE7F6EC)
                        : const Color(0xFFFFE9E7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    correct ? 'सही जवाब! बहुत अच्छे।' : 'गलत जवाब।',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: correct
                          ? const Color(0xFF176B37)
                          : const Color(0xFFB3261E),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text('सही उत्तर: ${q.answer}',
                    style: const TextStyle(
                        color: navy, fontWeight: FontWeight.bold)),
                if (q.solution != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('हल: ${q.solution}',
                        style: const TextStyle(color: ink, height: 1.4)),
                  ),
              ],
            ] else ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => setState(() => showAnswer = !showAnswer),
                icon: Icon(showAnswer
                    ? Icons.visibility_off
                    : Icons.visibility),
                label: Text(showAnswer ? 'उत्तर छिपाएँ' : 'उत्तर देखें'),
              ),
              if (showAnswer) ...[
                const Text('सही उत्तर:',
                    style: TextStyle(
                        color: navy, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(q.answer,
                    style: const TextStyle(color: ink, height: 1.5)),
              ],
            ],
            if (q.sourceUrl != null)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('स्रोत: verified paper/source',
                    style: TextStyle(color: muted, fontSize: 11)),
              ),
          ],
        ),
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  final String title;
  const SectionHeading(this.title, {super.key});

  @override
  Widget build(BuildContext context) => Text(
        title,
        style: const TextStyle(
            color: navy, fontSize: 17, fontWeight: FontWeight.bold),
      );
}

class ClassButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const ClassButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: selected ? navy : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: selected ? navy : const Color(0xFFE4E7EC)),
        ),
        child: Center(
          child: Text(label,
              style: TextStyle(
                  color: selected ? Colors.white : ink,
                  fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}

class EmptyContentCard extends StatelessWidget {
  final String title;
  final String message;
  const EmptyContentCard({
    super.key,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE4E7EC)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.menu_book_outlined, size: 36, color: navy),
          const SizedBox(height: 10),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: navy, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted, height: 1.45)),
        ],
      ),
    );
  }
}

InputDecoration inputDecoration(String label) => InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE4E7EC)),
      ),
    );
