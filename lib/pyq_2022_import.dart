
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const Color importNavy = Color(0xFF172B4D);

class Pyq2022ImportPage extends StatefulWidget {
  const Pyq2022ImportPage({super.key});

  @override
  State<Pyq2022ImportPage> createState() => _Pyq2022ImportPageState();
}

class _Pyq2022ImportPageState extends State<Pyq2022ImportPage> {
  final controller = TextEditingController(text: '[]');

  bool busy = false;
  String result = '';

  final db = FirebaseFirestore.instance;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  String makeId(Map<String, dynamic> q) {
    final raw = [
      q['year'],
      q['board'],
      q['classNo'],
      q['subject'],
      q['setCode'],
      q['paperQuestionNo'],
    ].join('_');

    return raw.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
  }

  Future<void> importQuestions() async {
    if (busy) return;

    List<dynamic> items;

    try {
      final decoded = jsonDecode(controller.text);

      if (decoded is! List) {
        throw const FormatException(
          'JSON की शुरुआत [ और अंत ] से होना चाहिए।',
        );
      }

      items = decoded;

      if (items.isEmpty) {
        throw const FormatException(
          'अभी कोई प्रश्न नहीं है। पहले प्रश्नों का डेटा डालें।',
        );
      }

      for (int i = 0; i < items.length; i++) {
        final q = Map<String, dynamic>.from(items[i] as Map);

        for (final field in [
          'board',
          'classNo',
          'exam',
          'subject',
          'chapter',
          'type',
          'question',
          'answer',
          'year',
          'setCode',
          'paperQuestionNo',
        ]) {
          if ((q[field] ?? '').toString().trim().isEmpty) {
            throw FormatException(
              'प्रश्न ${i + 1}: $field खाली है।',
            );
          }
        }

        if (!['MCQ', 'Short', 'Long'].contains(q['type'])) {
          throw FormatException(
            'प्रश्न ${i + 1}: Type MCQ, Short या Long होना चाहिए।',
          );
        }

        if (q['type'] == 'MCQ') {
          final options = q['options'];

          if (options is! List || options.length != 4) {
            throw FormatException(
              'प्रश्न ${i + 1}: MCQ के चार विकल्प जरूरी हैं।',
            );
          }

          final index = q['correctIndex'];

          if (index is! int || index < 0 || index > 3) {
            throw FormatException(
              'प्रश्न ${i + 1}: सही विकल्प 0 से 3 के बीच दें।',
            );
          }
        }
      }
    } catch (e) {
      setState(() => result = 'डेटा जाँच में गलती: $e');
      return;
    }

    setState(() {
      busy = true;
      result = 'प्रश्न सेव हो रहे हैं...';
    });

    try {
      int saved = 0;

      // Firestore batch की सीमा से बचने के लिए 400 के समूह।
      for (int start = 0; start < items.length; start += 400) {
        final batch = db.batch();
        final end = (start + 400 < items.length)
            ? start + 400
            : items.length;

        for (int i = start; i < end; i++) {
          final q = Map<String, dynamic>.from(items[i] as Map);

          final id = makeId(q);
          final ref = db.collection('questions').doc(id);

          final data = <String, dynamic>{
            ...q,
            'options': q['options'] ?? <String>[],
            'correctIndex': q['correctIndex'],
            'sourceUrl': q['sourceUrl'] ?? '',
            'solution': q['solution'] ?? '',
            'createdAt': FieldValue.serverTimestamp(),
            'importedAt': FieldValue.serverTimestamp(),
            'importedBy': 'admin',
          };

          batch.set(ref, data, SetOptions(merge: true));
        }

        await batch.commit();
        saved += end - start;
      }

      if (mounted) {
        setState(() {
          result = 'सफलता! $saved प्रश्न Firestore में सेव हो गए।';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => result = 'Import नहीं हुआ: $e');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('2022 Maths Bulk Import'),
        backgroundColor: importNavy,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'UP Board Class 10 Maths – 2022',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: importNavy,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'सातों सेट का प्रश्न डेटा JSON सूची के रूप में यहाँ पेस्ट करें। '
            'हर प्रश्न में setCode और paperQuestionNo अलग रखें।',
          ),
          const SizedBox(height: 14),
          TextField(
            controller: controller,
            minLines: 12,
            maxLines: 24,
            keyboardType: TextInputType.multiline,
            decoration: const InputDecoration(
              labelText: 'Questions JSON',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: importNavy,
              padding: const EdgeInsets.all(15),
            ),
            onPressed: busy ? null : importQuestions,
            icon: const Icon(Icons.cloud_upload),
            label: Text(
              busy ? 'Import हो रहा है...' : 'सभी प्रश्न Firestore में सेव करें',
            ),
          ),
          const SizedBox(height: 14),
          if (busy) const LinearProgressIndicator(),
          if (result.isNotEmpty)
            SelectableText(
              result,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: importNavy,
              ),
            ),
          const SizedBox(height: 16),
          const Text(
            'ध्यान दें: एक ही setCode और paperQuestionNo दोबारा देने पर '
            'उसी रिकॉर्ड में डेटा अपडेट होगा।',
            style: TextStyle(color: Colors.red),
          ),
        ],
      ),
    );
  }
}
