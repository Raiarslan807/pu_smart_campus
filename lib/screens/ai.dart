
import 'package:flutter/material.dart';
import '../data.dart';

// --------------------------------------------------
// OFFLINE CAMPUS CONTEXT
// --------------------------------------------------

Future<String> campusContext() async {
  return '''
University of the Punjab, Pothohar Campus, Gujar Khan.

Head of IT and Campus Incharge:
Dr. Muhammad Tausif Irshad.

Email: director.pupc@pu.edu.pk

Program Coordinator:
Mr. Hamid Mumtaz.

Head of Law:
Mr. Mudeel Abidi.

Estate Officer:
Mian Faisal Rasheed.
Contact: 0322-8000950.

Departments:
Information Technology and Law.

Campus complaints:
Services > Campus Voice.

Official Website:
https://pu.edu.pk
''';
}

// --------------------------------------------------
// OFFLINE TEXT PROCESSING
// --------------------------------------------------

String offline(String tool, String text) {
  final cleaned = text.trim();

  if (cleaned.isEmpty) {
    return 'Please enter a topic or paste your study notes first.';
  }

  final sentences = cleaned
      .split(RegExp(r'(?<=[.!?])\s+|\n'))
      .map((s) => s.trim())
      .where((s) => s.length > 5)
      .toList();

  if (tool == 'Summarize') {
    if (sentences.isEmpty) return cleaned;

    return 'OFFLINE SUMMARY\n\n'
        '${sentences.take(5).map((s) => '• $s').join('\n\n')}';
  }

  if (tool == 'Important points') {
    if (sentences.isEmpty) return cleaned;

    return 'IMPORTANT POINTS\n\n'
        '${sentences.take(10).map((s) => '• $s').join('\n\n')}';
  }

  if (tool == 'Explain') {
    return 'CONCEPT EXPLANATION\n\n'
        'Topic / Material:\n$cleaned\n\n'
        'Simple Explanation:\n'
        'The above material describes the selected topic. '
        'Read each statement carefully and identify its main idea.\n\n'
        'Study Tip:\n'
        '• Understand the main concept.\n'
        '• Identify important terms.\n'
        '• Write a short example.\n'
        '• Revise the concept in your own words.\n\n'
        'Note: This is an offline explanation based on your provided material.';
  }

  if (tool == 'Study plan') {
    final topics = sentences.isEmpty ? [cleaned] : sentences;

    return 'YOUR 7-DAY STUDY PLAN\n\n'
        'Day 1: Introduction and basic concepts\n'
        '${topics[0]}\n\n'
        'Day 2: Understand the main topics\n'
        '${topics[topics.length > 1 ? 1 : 0]}\n\n'
        'Day 3: Study definitions and terminology\n'
        '${topics[topics.length > 2 ? 2 : 0]}\n\n'
        'Day 4: Review remaining material\n'
        '${topics[topics.length > 3 ? 3 : 0]}\n\n'
        'Day 5: Practice questions and examples\n\n'
        'Day 6: Revise difficult concepts\n\n'
        'Day 7: Complete revision and self-assessment.';
  }

  return 'Offline mode is active.';
}

// --------------------------------------------------
// OFFLINE MCQ GENERATOR
// --------------------------------------------------

List<Map<String, dynamic>> generateOfflineQuiz(
    String subject,
    String material,
    ) {
  final sentences = material
      .split(RegExp(r'(?<=[.!?])\s+|\n'))
      .map((s) => s.trim())
      .where((s) => s.length > 10)
      .toList();

  final questions = <Map<String, dynamic>>[];

  final concepts = [
    {
      'q': 'What is the selected subject?',
      'options': [
        subject,
        'Physical Education',
        'Fine Arts',
        'Political Science',
      ],
      'answer': 0,
      'why': 'The selected subject is $subject.',
    },
    {
      'q': 'Which is the best way to prepare this subject?',
      'options': [
        'Understand concepts and practise',
        'Avoid revision',
        'Skip important topics',
        'Study without understanding',
      ],
      'answer': 0,
      'why': 'Conceptual understanding and practice improve learning.',
    },
    {
      'q': 'What should a student do before an examination?',
      'options': [
        'Revise important concepts',
        'Ignore the syllabus',
        'Avoid practice',
        'Skip preparation',
      ],
      'answer': 0,
      'why': 'Revision helps students remember important concepts.',
    },
    {
      'q': 'What is the purpose of practice questions?',
      'options': [
        'Test understanding',
        'Waste study time',
        'Avoid learning',
        'Replace all lectures',
      ],
      'answer': 0,
      'why': 'Practice questions help assess understanding.',
    },
    {
      'q': 'Which approach is useful for learning difficult topics?',
      'options': [
        'Break them into smaller concepts',
        'Memorize without understanding',
        'Ignore the difficult topics',
        'Avoid asking questions',
      ],
      'answer': 0,
      'why': 'Breaking a difficult topic into smaller parts makes it easier.',
    },
  ];

  for (var i = 0; i < 5; i++) {
    questions.add(Map<String, dynamic>.from(concepts[i]));
  }

  // Create additional questions from provided notes.
  if (sentences.length >= 2) {
    questions.clear();

    for (var i = 0; i < 5; i++) {
      final correct = sentences[i % sentences.length];

      final distractor1 = sentences[
      (i + 1) % sentences.length
      ];

      final distractor2 = sentences[
      (i + 2) % sentences.length
      ];

      final distractor3 = sentences[
      (i + 3) % sentences.length
      ];

      final options = <String>[
        correct,
        distractor1,
        distractor2,
        distractor3,
      ];

      questions.add({
        'q': 'DEMO QUESTION ${i + 1}: Which statement matches your study notes?',
        'options': options,
        'answer': 0,
        'why': 'This statement is taken from your provided material.',
      });
    }
  }

  return questions;
}

// --------------------------------------------------
// STUDY HUB
// --------------------------------------------------

class StudyHub extends StatefulWidget {
  const StudyHub({super.key});

  @override
  State<StudyHub> createState() => _HubState();
}

class _HubState extends State<StudyHub> {
  static const tasks = {
    'Summarize': 'Summarize these notes.',
    'Important points': 'List the important points.',
    'Explain': 'Explain this concept simply.',
    'Study plan': 'Make a 7-day study plan.',
    'MCQ quiz': 'Generate an MCQ quiz.',
  };

  final TextEditingController input = TextEditingController();

  int sem = 5;

  String? subject;

  String tool = 'Summarize';

  String out = '';

  bool busy = false;

  Future<void> run(String chosen) async {
    if (busy) return;

    final material = input.text.trim();

    if (material.isEmpty) {
      setState(() {
        out = 'Please type a topic or paste your notes first.';
      });
      return;
    }

    setState(() {
      busy = true;
      out = '';
    });

    try {
      await Future.delayed(const Duration(milliseconds: 400));

      if (!mounted) return;

      if (tool == 'MCQ quiz') {
        final quiz = generateOfflineQuiz(chosen, material);

        setState(() {
          busy = false;
        });

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => Quiz(quiz),
          ),
        );

        return;
      }

      final result = offline(tool, material);

      setState(() {
        out = result;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        out = 'Unable to process material: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = subjects[sem]!.split('\n');

    final chosen = list.contains(subject)
        ? subject!
        : list.first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Study Hub'),
        actions: [
          IconButton(
            tooltip: 'Clear',
            icon: const Icon(Icons.delete_outline),
            onPressed: busy
                ? null
                : () {
              input.clear();
              setState(() {
                out = '';
              });
            },
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: ListTile(
              leading: Icon(Icons.offline_bolt),
              title: Text('Offline Study Mode'),
              subtitle: Text(
                'Study tools work without internet or Gemini API.',
              ),
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'Select Semester',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 6),

          DropdownButtonFormField<int>(
            value: sem,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
            ),
            items: [1, 3, 5, 6]
                .map(
                  (n) => DropdownMenuItem(
                value: n,
                child: Text('Semester $n'),
              ),
            )
                .toList(),
            onChanged: busy
                ? null
                : (v) {
              if (v == null) return;

              setState(() {
                sem = v;
                subject = null;
                out = '';
              });
            },
          ),

          const SizedBox(height: 16),

          const Text(
            'Select Subject',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 6),

          DropdownButtonFormField<String>(
            value: chosen,
            isExpanded: true,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
            ),
            items: list
                .map(
                  (n) => DropdownMenuItem(
                value: n,
                child: Text(n),
              ),
            )
                .toList(),
            onChanged: busy
                ? null
                : (v) {
              setState(() {
                subject = v;
                out = '';
              });
            },
          ),

          const SizedBox(height: 20),

          const Text(
            'Choose Study Tool',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final task in tasks.keys)
                ChoiceChip(
                  label: Text(task),
                  selected: task == tool,
                  onSelected: busy
                      ? null
                      : (_) {
                    setState(() {
                      tool = task;
                      out = '';
                    });
                  },
                ),
            ],
          ),

          const SizedBox(height: 16),

          TextField(
            controller: input,
            minLines: 5,
            maxLines: 12,
            decoration: const InputDecoration(
              hintText:
              'Paste your notes or type a topic here...',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
          ),

          const SizedBox(height: 14),

          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: busy
                  ? null
                  : () => run(chosen),
              icon: const Icon(Icons.auto_awesome),
              label: Text(
                busy ? 'Processing...' : 'Generate',
              ),
            ),
          ),

          if (busy) ...[
            const SizedBox(height: 14),
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            const Text(
              'Processing your study material...',
              textAlign: TextAlign.center,
            ),
          ],

          if (out.isNotEmpty) ...[
            const SizedBox(height: 20),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SelectableText(
                  out,
                  style: const TextStyle(height: 1.6),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// --------------------------------------------------
// QUIZ SCREEN
// --------------------------------------------------

class Quiz extends StatefulWidget {
  const Quiz(
      this.questions, {
        super.key,
      });

  final List<Map<String, dynamic>> questions;

  @override
  State<Quiz> createState() => _QuizState();
}

class _QuizState extends State<Quiz> {
  final Map<int, int> picked = {};

  bool done = false;

  @override
  Widget build(BuildContext context) {
    final questions = widget.questions;

    final score = [
      for (var i = 0; i < questions.length; i++)
        if (picked[i] == questions[i]['answer']) i,
    ].length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          done
              ? 'Score: $score / ${questions.length}'
              : 'Offline MCQ Quiz',
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (!done)
            Card(
              child: ListTile(
                leading: const Icon(Icons.quiz),
                title: Text(
                  '${questions.length} Questions',
                ),
                subtitle: Text(
                  '${picked.length} answered',
                ),
              ),
            ),

          for (var i = 0; i < questions.length; i++)
            Card(
              margin: const EdgeInsets.symmetric(vertical: 7),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      title: Text(
                        'Q${i + 1}. ${questions[i]['q']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    for (var o = 0;
                    o < (questions[i]['options'] as List).length;
                    o++)
                      RadioListTile<int>(
                        value: o,
                        groupValue: picked[i],
                        title: Text(
                          '${questions[i]['options'][o]}',
                        ),
                        onChanged: done
                            ? null
                            : (value) {
                          if (value == null) return;

                          setState(() {
                            picked[i] = value;
                          });
                        },
                      ),

                    if (done)
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              picked[i] == questions[i]['answer']
                                  ? 'Correct Answer'
                                  : 'Incorrect Answer',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: picked[i] ==
                                    questions[i]['answer']
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              'Correct option: '
                                  '${questions[i]['options'][questions[i]['answer']]}',
                            ),

                            const SizedBox(height: 5),

                            Text(
                              'Explanation: ${questions[i]['why']}',
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 12),

          if (!done)
            FilledButton(
              onPressed: picked.length != questions.length
                  ? null
                  : () {
                setState(() {
                  done = true;
                });
              },
              child: const Text('Submit Quiz'),
            ),

          if (done) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Icon(
                      Icons.emoji_events,
                      size: 42,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your Score: $score / ${questions.length}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Percentage: '
                          '${(score / questions.length * 100).toStringAsFixed(1)}%',
                    ),
                  ],
                ),
              ),
            ),

            FilledButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Back to Study Hub'),
            ),
          ],
        ],
      ),
    );
  }
}
