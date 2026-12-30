
import 'dart:async';
import 'package:flutter/material.dart';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final TextEditingController input = TextEditingController();
  final ScrollController scrollController = ScrollController();

  final List<(bool, String)> messages = [
    (
    false,
    'Assalam-o-Alaikum! I am your PU Pothohar Campus Assistant.\n\n'
        'You can ask me about campus information, departments, faculty, '
        'semester subjects and basic IT concepts.'
    )
  ];

  bool busy = false;

  @override
  void dispose() {
    input.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String offlineAnswer(String question) {
    final q = question.toLowerCase().trim();

    // Greetings
    if (RegExp(r'^(hi|hello|hey|salam|assalam)').hasMatch(q)) {
      return 'Hello! Welcome to PU Pothohar Campus.\n'
          'Ask me about campus, departments, faculty or studies.';
    }

    // Campus information
    if (q.contains('campus') &&
        (q.contains('where') ||
            q.contains('location') ||
            q.contains('address'))) {
      return 'University of the Punjab, Pothohar Campus, Gujar Khan.';
    }

    if (q.contains('university website') ||
        q.contains('official website') ||
        q.contains('pu website')) {
      return 'Official University of the Punjab Website:\nhttps://pu.edu.pk';
    }

    // Administration
    if (q.contains('estate officer')) {
      return 'Estate Officer: Mian Faisal Rasheed\n'
          'Contact: 0322-8000950';
    }

    if (q.contains('coordinator')) {
      return 'Program Coordinator: Mr. Hamid Mumtaz.';
    }

    if (q.contains('head of it') ||
        q.contains('it head') ||
        q.contains('head of department of it') ||
        q.contains('hod it')) {
      return 'Head of Department of IT:\nDr. Muhammad Tausif Irshad.';
    }

    if (q.contains('campus incharge') ||
        q.contains('campus director') ||
        q.contains('director') ||
        q.contains('incharge')) {
      return 'Campus Incharge:\nDr. Muhammad Tausif Irshad\n'
          'Email: director.pupc@pu.edu.pk';
    }

    if (q.contains('law') && q.contains('head')) {
      return 'Head of Law Department:\nMr. Mudeel Abidi.';
    }

    // Faculty
    if (q.contains('faculty') ||
        q.contains('teachers') ||
        q.contains('it teachers')) {
      return 'IT Department Faculty:\n\n'
          '• Mr. Uzair\n'
          '• Ms. Seher\n'
          '• Mr. Faheem\n'
          '• Mr. Ali Raza Shaheen\n'
          '• Dr. Hafiz Muhammad Faisal\n'
          '• Mr. Sohail Akhtar\n'
          '• Dr. Muhammad Tausif Irshad\n'
          '• Mr. Hamid Mumtaz';
    }

    // Semester subjects
    final semesters = {
      '1': [
        'GE-160 Applications of ICT',
        'GE-160-L ICT Lab',
        'GE-169 Applied Physics',
        'CC-110 Digital Logic Design',
        'CC-110-L DLD Lab',
        'GE-163 Islamic Studies',
        'GE-168 Ideology and Constitution of Pakistan',
        'GE-190 Functional English',
        'MD-001 Math Deficiency - I',
        'HQ-001 Quran Translation - I',
      ],
      '3': [
        'CC-211 Object Oriented Programming',
        'CC-211-L OOP Lab',
        'CC-210 Computer Organization and Assembly Language',
        'CC-215 Database Systems',
        'CC-215-L Database Lab',
        'CC-212 Software Engineering',
        'GE-162 Calculus and Analytical Geometry',
        'HQ-003 Quran Translation - III',
      ],
      '5': [
        'CC-310 Artificial Intelligence',
        'CC-313 Analysis of Algorithms',
        'DI-322 Web Technologies',
        'DI-328 Parallel and Distributed Computing',
        'MS-252 Linear Algebra',
        'GE-262 Professional Practices',
        'HQ-005 Quran Translation - V',
      ],
      '6': [
        'EI-330 Software Project Management',
        'EI-333 Mobile Application Development',
        'EI-335 Machine Learning',
        'EI-425 Software Quality Engineering',
        'EI-331 Software Construction and Development',
        'GE-362 Entrepreneurship',
        'HQ-006 Quran Translation - VI',
      ],
    };

    final semesterMatch = RegExp(
      r'sem(?:ester)?\s*(1|3|5|6)|\b(1|3|5|6)(?:st|rd|th)?\s*semester',
    ).firstMatch(q);

    if (semesterMatch != null) {
      final semester =
          semesterMatch.group(1) ?? semesterMatch.group(2)!;

      return 'BSIT Semester $semester Subjects:\n\n'
          '${semesters[semester]!.map((s) => '• $s').join('\n')}';
    }

    // Academic concepts
    if (q.contains('artificial intelligence') ||
        q == 'what is ai' ||
        q.contains('define ai')) {
      return 'Artificial Intelligence (AI) is a branch of computer science '
          'that enables machines to perform tasks that normally require '
          'human intelligence, such as learning, reasoning and problem-solving.';
    }

    if (q.contains('machine learning')) {
      return 'Machine Learning is a branch of Artificial Intelligence '
          'in which computers learn patterns from data and use them '
          'to make predictions or decisions.';
    }

    if (q.contains('flutter')) {
      return 'Flutter is an open-source UI framework developed by Google. '
          'It is used to build Android, iOS, web and desktop applications '
          'using the Dart programming language.';
    }

    if (q.contains('programming')) {
      return 'Programming is the process of writing instructions that '
          'tell a computer how to perform specific tasks.';
    }

    if (q.contains('database')) {
      return 'A database is an organized collection of data. '
          'It allows users and applications to store, manage and retrieve information. '
          'Examples include MySQL, PostgreSQL and Firebase Firestore.';
    }

    if (q.contains('software engineering')) {
      return 'Software Engineering is the systematic approach to designing, '
          'developing, testing and maintaining software applications.';
    }

    if (q.contains('thank')) {
      return 'You are welcome! Ask me another question about campus or studies.';
    }

    // Default response
    return 'I am currently running in Offline Mode.\n\n'
        'I can help you with:\n\n'
        '• Pothohar Campus information\n'
        '• IT and Law departments\n'
        '• Faculty and campus contacts\n'
        '• BSIT semester subjects\n'
        '• Basic IT and programming concepts\n\n'
        'This question is not available in my offline knowledge yet.';
  }

  Future<void> ask(String question) async {
    final q = question.trim();

    if (busy || q.isEmpty) return;

    setState(() {
      busy = true;
      messages.add((true, q));
    });

    input.clear();
    scrollToBottom();

    await Future.delayed(const Duration(milliseconds: 300));

    if (!mounted) return;

    setState(() {
      messages.add((false, offlineAnswer(q)));
      busy = false;
    });

    scrollToBottom();
  }

  Widget messageBubble(bool isUser, String message) {
    return Align(
      alignment:
      isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 310),
        margin: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 6,
        ),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isUser
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: SelectableText(
          message,
          style: TextStyle(
            color: isUser
                ? Colors.white
                : Theme.of(context).colorScheme.onSurface,
            height: 1.45,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Campus AI Assistant',
              style: TextStyle(fontSize: 17),
            ),
            Text(
              'Campus Assistant',
              style: TextStyle(fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Clear chat',
            icon: const Icon(Icons.delete_outline),
            onPressed: busy
                ? null
                : () {
              setState(() {
                messages.clear();
                messages.add((
                false,
                'Chat cleared. Ask me about PU Pothohar Campus!'
                ));
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];
                return messageBubble(message.$1, message.$2);
              },
            ),
          ),

          if (busy)
            const Padding(
              padding: EdgeInsets.all(10),
              child: Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  Text('Preparing response...'),
                ],
              ),
            ),

          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: input,
                      textInputAction: TextInputAction.send,
                      onSubmitted: ask,
                      decoration: InputDecoration(
                        hintText: 'Ask something...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: busy ? null : () => ask(input.text),
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
