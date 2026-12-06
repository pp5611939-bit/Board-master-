
import 'package:flutter/material.dart';

void main() {
  runApp(const BoardMasterApp());
}

const navy = Color(0xFF142B4D);
const gold = Color(0xFFFFC247);
const cream = Color(0xFFFFF8EC);

class BoardMasterApp extends StatelessWidget {
  const BoardMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Board Master',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: navy,
          primary: navy,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class Question {
  final String type;
  final String question;
  final List<String> options;
  final int correct;
  final String answer;

  const Question({
    required this.type,
    required this.question,
    this.options = const [],
    this.correct = 0,
    required this.answer,
  });
}

final Map<String, List<String>> boards = {
  'UP Board': ['Hindi', 'English', 'Maths', 'Science',
    'Social Science', 'Sanskrit'],
  'CBSE': ['Hindi', 'English', 'Maths', 'Science',
    'Social Science'],
  'ICSE': ['English', 'Hindi', 'Maths', 'Science',
    'History', 'Geography'],
  'Bihar Board': ['Hindi', 'English', 'Maths',
    'Science', 'Social Science'],
  'Rajasthan Board': ['Hindi', 'English', 'Maths',
    'Science', 'Social Science'],
  'MP Board': ['Hindi', 'English', 'Maths',
    'Science', 'Social Science'],
  'Maharashtra Board': ['Hindi', 'English', 'Maths',
    'Science', 'Social Science'],
};

final Map<String, List<String>> chapters = {
  'Hindi': [
    'गद्य खंड',
    'पद्य खंड',
    'व्याकरण',
    'लेखन कौशल',
  ],
  'English': [
    'Reading',
    'Writing',
    'Grammar',
    'Literature',
  ],
  'Maths': [
    'Real Numbers',
    'Polynomials',
    'Pair of Linear Equations',
    'Quadratic Equations',
    'Arithmetic Progressions',
    'Triangles',
    'Coordinate Geometry',
    'Trigonometry',
  ],
  'Science': [
    'Chemical Reactions and Equations',
    'Acids, Bases and Salts',
    'Metals and Non-metals',
    'Carbon and its Compounds',
    'Life Processes',
    'Control and Coordination',
  ],
  'Social Science': [
    'History',
    'Geography',
    'Political Science',
    'Economics',
  ],
  'Sanskrit': [
    'गद्य',
    'पद्य',
    'व्याकरण',
    'अनुवाद',
  ],
};

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedBoard = 'UP Board';
  String selectedClass = 'Class 10';
  String language = 'Hindi';

  void openPage(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'BOARD MASTER',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: () {
              setState(() {
                language =
                    language == 'Hindi' ? 'English' : 'Hindi';
              });
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'पढ़ाई का नया साथी!',
                  style: TextStyle(
                    color: gold,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Previous Year Questions और Revision',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Class 10th & 12th | All Boards',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          const Text(
            'Select Your Board',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 8),

          DropdownButtonFormField<String>(
            value: selectedBoard,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
            ),
            items: boards.keys.map((board) {
              return DropdownMenuItem(
                value: board,
                child: Text(board),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedBoard = value!;
              });
            },
          ),

          const SizedBox(height: 20),
          const Text(
            'Select Class',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 10),

          Row(
            children: ['Class 10', 'Class 12'].map((c) {
              final selected = selectedClass == c;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          selected ? navy : Colors.white,
                      foregroundColor:
                          selected ? Colors.white : navy,
                      padding: const EdgeInsets.all(16),
                    ),
                    onPressed: () {
                      setState(() => selectedClass = c);
                    },
                    child: Text(c),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 22),
          const Text(
            'Choose Your Subjects',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 12),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: boards[selectedBoard]!.map((subject) {
              return InkWell(
                borderRadius: BorderRadius.circular(15),
                onTap: () {
                  openPage(ChapterScreen(
                    board: selectedBoard,
                    className: selectedClass,
                    subject: subject,
                  ));
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: gold,
                      width: 1.3,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.menu_book,
                        color: navy,
                        size: 30,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        subject,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: navy,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: gold.withOpacity(0.25),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Previous Year Questions',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  '2021 से आगे उपलब्ध प्रश्नों का अभ्यास करें।',
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const BottomNavigationBar(
        selectedItemColor: navy,
        unselectedItemColor: Colors.grey,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}

class ChapterScreen extends StatelessWidget {
  final String board;
  final String className;
  final String subject;

  const ChapterScreen({
    super.key,
    required this.board,
    required this.className,
    required this.subject,
  });

  @override
  Widget build(BuildContext context) {
    final list = chapters[subject] ??
        ['Chapter 1', 'Chapter 2', 'Chapter 3'];

    return Scaffold(
      appBar: AppBar(title: Text(subject)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '$board | $className',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 15),
          ...list.asMap().entries.map((entry) {
            return Card(
              color: Colors.white,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: gold.withOpacity(0.3),
                  child: Text('${entry.key + 1}'),
                ),
                title: Text(entry.value),
                subtitle: const Text('MCQ • Short • Long'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuestionScreen(
                        subject: subject,
                        chapter: entry.value,
                      ),
                    ),
                  );
                },
              ),
            );
          }),
        ],
      ),
    );
  }
}

class QuestionScreen extends StatelessWidget {
  final String subject;
  final String chapter;

  const QuestionScreen({
    super.key,
    required this.subject,
    required this.chapter,
  });

  static const questions = [
    Question(
      type: 'MCQ',
      question: 'भारत का संविधान कब लागू हुआ?',
      options: [
        '15 अगस्त 1947',
        '26 जनवरी 1950',
        '26 नवंबर 1949',
        '2 अक्टूबर 1950',
      ],
      correct: 1,
      answer: 'सही उत्तर: 26 जनवरी 1950\n'
          'हल: भारतीय संविधान 26 जनवरी 1950 को लागू हुआ।',
    ),
    Question(
      type: 'Short Answer',
      question: 'प्रकाश संश्लेषण क्या है?',
      answer: 'हरे पौधों द्वारा सूर्य के प्रकाश की उपस्थिति '
          'में भोजन बनाने की प्रक्रिया को प्रकाश संश्लेषण कहते हैं।',
    ),
    Question(
      type: 'Long Answer',
      question: 'जल संरक्षण के प्रमुख उपाय लिखिए।',
      answer: '1. वर्षा जल संचयन करना।\n'
          '2. जल का अनावश्यक उपयोग रोकना।\n'
          '3. नदियों और तालाबों को स्वच्छ रखना।\n'
          '4. वृक्षारोपण करना।',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Questions')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '$subject - $chapter',
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 15),
          ...questions.map((q) {
            return QuestionCard(question: q);
          }),
        ],
      ),
    );
  }
}

class QuestionCard extends StatefulWidget {
  final Question question;

  const QuestionCard({super.key, required this.question});

  @override
  State<QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<QuestionCard> {
  int? selected;
  bool showAnswer = false;

  @override
  Widget build(BuildContext context) {
    final q = widget.question;

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 18),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Chip(
              label: Text(q.type),
              backgroundColor: gold.withOpacity(0.3),
            ),
            Text(
              q.question,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            if (q.type == 'MCQ')
              ...q.options.asMap().entries.map((entry) {
                final index = entry.key;
                return RadioListTile<int>(
                  value: index,
                  groupValue: selected,
                  title: Text(entry.value),
                  onChanged: showAnswer
                      ? null
                      : (value) {
                          setState(() {
                            selected = value;
                            showAnswer = true;
                          });
                        },
                );
              }),

            if (q.type != 'MCQ')
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    showAnswer = !showAnswer;
                  });
                },
                child: Text(
                  showAnswer ? 'Hide Answer' : 'Show Answer',
                ),
              ),

            if (showAnswer) ...[
              const Divider(),
              Text(
                q.type == 'MCQ'
                    ? 'सही विकल्प: ${q.options[q.correct]}'
                    : 'सही उत्तर:',
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(q.answer),
            ],
          ],
        ),
      ),
    );
  }
}
