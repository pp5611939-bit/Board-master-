import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const Color navy = Color(0xFF142B4D);
const Color gold = Color(0xFFFFC247);
const Color cream = Color(0xFFFFF8EA);

const String firebaseApiKey = 'PASTE_YOUR_FIREBASE_API_KEY';

const FirebaseOptions firebaseOptions = FirebaseOptions(
  apiKey: firebaseApiKey,
  appId: '1:508538900074:android:901ad6360bb2e364f54413',
  messagingSenderId: '508538900074',
  projectId: 'board-master-12ef9',
  storageBucket: 'board-master-12ef9.firebasestorage.app',
);

const Set<String> adminEmails = {
  'dhoopcart521@gmail.com',
  'pp5611939@gmail.com',
};

bool get isAdmin {
  final email = FirebaseAuth.instance.currentUser?.email?.toLowerCase();
  return email != null && adminEmails.contains(email);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);
  runApp(const BoardMasterApp());
}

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
        colorScheme: ColorScheme.fromSeed(seedColor: navy),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.data == null) return const LoginScreen();
        return const HomeScreen();
      },
    );
  }
}

// ---------------- LOGIN / SIGN UP ----------------

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();

  bool signup = false;
  bool loading = false;
  bool hidePassword = true;

  Future<void> submit() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      showMessage('Email aur password bhariye');
      return;
    }
    if (signup && password.length < 6) {
      showMessage('Password kam se kam 6 characters ka hona chahiye');
      return;
    }

    setState(() => loading = true);
    try {
      if (signup) {
        final credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        await credential.user?.updateDisplayName(
          nameController.text.trim(),
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      }
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? 'Login mein dikkat aayi');
    } catch (e) {
      showMessage('Error: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    const Icon(Icons.school, size: 65, color: navy),
                    const SizedBox(height: 10),
                    const Text(
                      'BOARD MASTER',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: navy,
                      ),
                    ),
                    const Text('Study • Practice • Succeed'),
                    const SizedBox(height: 25),
                    Text(
                      signup ? 'Create Account' : 'Welcome Back',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (signup)
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Student Name',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    if (signup) const SizedBox(height: 12),
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: passwordController,
                      obscureText: hidePassword,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() => hidePassword = !hidePassword);
                          },
                          icon: Icon(
                            hidePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: navy,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(15),
                        ),
                        onPressed: loading ? null : submit,
                        child: loading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : Text(signup ? 'SIGN UP' : 'LOGIN'),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => signup = !signup),
                      child: Text(
                        signup
                            ? 'Already have an account? Login'
                            : 'New student? Create Account',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- HOME SCREEN ----------------

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String board = 'UP Board';
  String studentClass = '10';
  String exam = 'Board Exam';
  String subject = 'All Subjects';
  String chapter = 'All Chapters';
  String type = 'All';

  final boards = [
    'UP Board',
    'CBSE',
    'ICSE',
    'Bihar Board',
    'Rajasthan Board',
    'MP Board',
    'Maharashtra Board',
    'Other Board',
  ];

  final subjects = [
    'All Subjects',
    'Hindi',
    'English',
    'Mathematics',
    'Science',
    'Social Science',
    'Physics',
    'Chemistry',
    'Biology',
    'History',
    'Geography',
    'Political Science',
    'Economics',
    'Sanskrit',
  ];

  final chapters = [
    'All Chapters',
    'Chapter 1',
    'Chapter 2',
    'Chapter 3',
    'Chapter 4',
    'Chapter 5',
    'Chapter 6',
    'Chapter 7',
    'Chapter 8',
    'Chapter 9',
    'Chapter 10',
    'Chapter 11',
    'Chapter 12',
    'Chapter 13',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BOARD MASTER'),
        actions: [
          if (isAdmin)
            IconButton(
              tooltip: 'Admin Panel',
              icon: const Icon(Icons.admin_panel_settings),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminScreen(),
                  ),
                );
              },
            ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'अपनी परीक्षा की तैयारी शुरू करें',
                  style: TextStyle(
                    color: gold,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Chapter-wise Questions • MCQ • Short • Long',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          buildDropdown('Board', board, boards, (v) {
            setState(() => board = v);
          }),
          buildDropdown('Class', studentClass, ['10', '12'], (v) {
            setState(() => studentClass = v);
          }),
          buildDropdown(
            'Exam',
            exam,
            ['Board Exam', 'Half Yearly', 'Pre Board', 'Other'],
            (v) => setState(() => exam = v),
          ),
          buildDropdown('Subject', subject, subjects, (v) {
            setState(() => subject = v);
          }),
          buildDropdown('Chapter', chapter, chapters, (v) {
            setState(() => chapter = v);
          }),
          const SizedBox(height: 10),
          const Text(
            'Question Type',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Wrap(
            spacing: 7,
            children: ['All', 'MCQ', 'Short', 'Long'].map((item) {
              return ChoiceChip(
                label: Text(item),
                selected: type == item,
                onSelected: (_) => setState(() => type = item),
              );
            }).toList(),
          ),
          const SizedBox(height: 15),
          const Text(
            'Questions',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 8),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('questions')
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Text('Database error: ${snapshot.error}');
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snapshot.data!.docs.where((doc) {
                final q = doc.data();
                return q['board'] == board &&
                    q['class'] == studentClass &&
                    q['exam'] == exam &&
                    (subject == 'All Subjects' ||
                        q['subject'] == subject) &&
                    (chapter == 'All Chapters' ||
                        q['chapter'] == chapter) &&
                    (type == 'All' || q['type'] == type);
              }).toList();

              if (docs.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(18),
                    child: Text(
                      'Abhi is selection ke liye question available nahi hai.',
                    ),
                  ),
                );
              }

              return Column(
                children: docs.map((doc) {
                  return QuestionCard(data: doc.data());
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 25),
          Text(
            'Logged in: ${FirebaseAuth.instance.currentUser?.email ?? ''}',
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget buildDropdown(
    String label,
    String value,
    List<String> options,
    ValueChanged<String> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DropdownButtonFormField<String>(
        value: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: const OutlineInputBorder(),
        ),
        items: options.map((item) {
          return DropdownMenuItem(value: item, child: Text(item));
        }).toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }
}

// ---------------- QUESTION CARD ----------------

class QuestionCard extends StatefulWidget {
  final Map<String, dynamic> data;

  const QuestionCard({super.key, required this.data});

  @override
  State<QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<QuestionCard> {
  int? selectedOption;
  bool showAnswer = false;

  @override
  Widget build(BuildContext context) {
    final q = widget.data;
    final questionType = q['type'] ?? 'Short';
    final options = List<String>.from(q['options'] ?? []);
    final correct = (q['correctOption'] as num?)?.toInt();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${q['subject'] ?? ''} • ${q['chapter'] ?? ''} • ${q['type'] ?? ''}',
              style: const TextStyle(
                color: navy,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              q['question'] ?? '',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (questionType == 'MCQ') ...[
              const SizedBox(height: 10),
              ...List.generate(options.length, (i) {
                final isSelected = selectedOption == i;
                final answered = selectedOption != null;
                final isCorrect = correct == i;

                Color? tileColor;
                if (answered && isCorrect) {
                  tileColor = Colors.green.shade100;
                } else if (isSelected && !isCorrect) {
                  tileColor = Colors.red.shade100;
                }

                return Card(
                  color: tileColor,
                  child: RadioListTile<int>(
                    value: i,
                    groupValue: selectedOption,
                    onChanged: answered
                        ? null
                        : (v) => setState(() => selectedOption = v),
                    title: Text(options[i]),
                  ),
                );
              }),
              if (selectedOption != null) ...[
                const SizedBox(height: 8),
                Text(
                  selectedOption == correct
                      ? 'सही जवाब!'
                      : 'गलत जवाब। सही उत्तर: ${correct != null && correct >= 0 && correct < options.length ? options[correct] : q['answer'] ?? ''}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: selectedOption == correct ? Colors.green : Colors.red,
                  ),
                ),
                if ((q['solution'] ?? '').toString().isNotEmpty)
                  Text('समाधान: ${q['solution']}'),
                TextButton(
                  onPressed: () => setState(() => selectedOption = null),
                  child: const Text('फिर से प्रयास करें'),
                ),
              ],
            ] else ...[
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () => setState(() => showAnswer = !showAnswer),
                child: Text(showAnswer ? 'उत्तर छिपाएँ' : 'उत्तर देखें'),
              ),
              if (showAnswer)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    q['answer'] ?? 'उत्तर उपलब्ध नहीं है',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
            ],
            const Divider(),
            Text(
              'Year: ${q['year'] ?? 'Not specified'}',
              style: const TextStyle(color: Colors.black54),
            ),
            if ((q['sourceUrl'] ?? '').toString().isNotEmpty)
              SelectableText(
                'Source: ${q['sourceUrl']}',
                style: const TextStyle(color: Colors.blue, fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------- ADMIN PANEL ----------------

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!isAdmin) {
      return const Scaffold(
        body: Center(child: Text('Admin access denied')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Panel')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const QuestionForm()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Question'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('questions')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('Abhi koi question add nahi hua'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final q = doc.data();

              return Card(
                child: ListTile(
                  title: Text(q['question'] ?? ''),
                  subtitle: Text(
                    '${q['board']} • Class ${q['class']} • ${q['subject']} • ${q['chapter']}',
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (choice) async {
                      if (choice == 'edit') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => QuestionForm(
                              docId: doc.id,
                              existing: q,
                            ),
                          ),
                        );
                      } else if (choice == 'delete') {
                        await doc.reference.delete();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Question deleted')),
                          );
                        }
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ---------------- ADD / EDIT QUESTION ----------------

class QuestionForm extends StatefulWidget {
  final String? docId;
  final Map<String, dynamic>? existing;

  const QuestionForm({super.key, this.docId, this.existing});

  @override
  State<QuestionForm> createState() => _QuestionFormState();
}

class _QuestionFormState extends State<QuestionForm> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController board;
  late final TextEditingController exam;
  late final TextEditingController subject;
  late final TextEditingController chapter;
  late final TextEditingController question;
  late final TextEditingController option1;
  late final TextEditingController option2;
  late final TextEditingController option3;
  late final TextEditingController option4;
  late final TextEditingController answer;
  late final TextEditingController solution;
  late final TextEditingController year;
  late final TextEditingController sourceUrl;

  String studentClass = '10';
  String type = 'MCQ';
  int correctOption = 0;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final q = widget.existing ?? {};

    board = TextEditingController(text: q['board'] ?? 'UP Board');
    exam = TextEditingController(text: q['exam'] ?? 'Board Exam');
    subject = TextEditingController(text: q['subject'] ?? '');
    chapter = TextEditingController(text: q['chapter'] ?? '');
    question = TextEditingController(text: q['question'] ?? '');

    final opts = List<String>.from(q['options'] ?? []);
    option1 = TextEditingController(text: opts.isNotEmpty ? opts[0] : '');
    option2 = TextEditingController(text: opts.length > 1 ? opts[1] : '');
    option3 = TextEditingController(text: opts.length > 2 ? opts[2] : '');
    option4 = TextEditingController(text: opts.length > 3 ? opts[3] : '');

    answer = TextEditingController(text: q['answer'] ?? '');
    solution = TextEditingController(text: q['solution'] ?? '');
    year = TextEditingController(text: q['year']?.toString() ?? '');
    sourceUrl = TextEditingController(text: q['sourceUrl'] ?? '');

    studentClass = q['class'] ?? '10';
    type = q['type'] ?? 'MCQ';
    correctOption = (q['correctOption'] as num?)?.toInt() ?? 0;
  }

  @override
  void dispose() {
    for (final c in [
      board, exam, subject, chapter, question,
      option1, option2, option3, option4,
      answer, solution, year, sourceUrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget field(String label, TextEditingController controller,
      {int lines = 1, bool required = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: lines,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: required
            ? (v) => v == null || v.trim().isEmpty ? 'Required' : null
            : null,
      ),
    );
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => saving = true);

    try {
      final data = <String, dynamic>{
        'board': board.text.trim(),
        'class': studentClass,
        'exam': exam.text.trim(),
        'subject': subject.text.trim(),
        'chapter': chapter.text.trim(),
        'type': type,
        'question': question.text.trim(),
        'options': type == 'MCQ'
            ? [
                option1.text.trim(),
                option2.text.trim(),
                option3.text.trim(),
                option4.text.trim(),
              ]
            : [],
        'correctOption': type == 'MCQ' ? correctOption : null,
        'answer': answer.text.trim(),
        'solution': solution.text.trim(),
        'year': year.text.trim(),
        'sourceUrl': sourceUrl.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final collection = FirebaseFirestore.instance.collection('questions');

      if (widget.docId == null) {
        data['createdAt'] = FieldValue.serverTimestamp();
        data['createdBy'] = FirebaseAuth.instance.currentUser?.email;
        await collection.add(data);
      } else {
        await collection.doc(widget.docId).update(data);
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.docId == null ? 'Add Question' : 'Edit Question'),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            field('Board', board),
            DropdownButtonFormField<String>(
              value: studentClass,
              decoration: const InputDecoration(
                labelText: 'Class',
                border: OutlineInputBorder(),
              ),
              items: ['10', '12'].map((v) {
                return DropdownMenuItem(value: v, child: Text('Class $v'));
              }).toList(),
              onChanged: (v) {
                if (v != null) setState(() => studentClass = v);
              },
            ),
            const SizedBox(height: 12),
            field('Exam', exam),
            field('Subject', subject),
            field('Chapter', chapter),
            DropdownButtonFormField<String>(
              value: type,
              decoration: const InputDecoration(
                labelText: 'Question Type',
                border: OutlineInputBorder(),
              ),
              items: ['MCQ', 'Short', 'Long'].map((v) {
                return DropdownMenuItem(value: v, child: Text(v));
              }).toList(),
              onChanged: (v) {
                if (v != null) setState(() => type = v);
              },
            ),
            const SizedBox(height: 12),
            field('Question', question, lines: 3),
            if (type == 'MCQ') ...[
              field('Option A', option1),
              field('Option B', option2),
              field('Option C', option3),
              field('Option D', option4),
              DropdownButtonFormField<int>(
                value: correctOption,
                decoration: const InputDecoration(
                  labelText: 'Correct Option',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 0, child: Text('A')),
                  DropdownMenuItem(value: 1, child: Text('B')),
                  DropdownMenuItem(value: 2, child: Text('C')),
                  DropdownMenuItem(value: 3, child: Text('D')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => correctOption = v);
                },
              ),
              const SizedBox(height: 12),
            ],
            field('Answer', answer, lines: 4),
            field('Solution / Explanation', solution, lines: 3,
                required: false),
            field('Year', year, required: false),
            field('Official Source URL', sourceUrl, required: false),
            const SizedBox(height: 10),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: navy,
                  foregroundColor: Colors.white,
                ),
                onPressed: saving ? null : save,
                child: saving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('SAVE QUESTION'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
