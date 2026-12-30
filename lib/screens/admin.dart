import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'services.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen(this.logout, {super.key});
  final VoidCallback logout;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Admin dashboard'), actions: [
          IconButton(
            tooltip: 'Load DEMO data',
            icon: const Icon(Icons.dataset),
            onPressed: () {
              final db = FirebaseFirestore.instance;
              for (final col in ['announcements', 'assignments', 'events', 'academic_calendar', 'study_materials', 'faqs']) {
                db.doc('$col/demo').set({
                  'title': 'DEMO ${modules[col]} item',
                  'details': 'Sample record, not official.',
                  'date': 'DEMO date',
                });
              }
              for (final f in [
                'Dr. Muhammad Tausif Irshad|Head of IT, Campus Incharge', 'Mr. Hamid Mumtaz|IT Program Coordinator',
                'Mr. Mudeel Abidi|Head of Law', 'Mr. Uzair|IT and Law', 'Ms. Seher|IT', 'Mr. Faheem|IT',
                'Mr. Ali Raza Shaheen|IT', 'Dr. Hafiz Muhammad Faisal|IT', 'Mr. Sohail Akhtar|IT',
              ]) {
                final p = f.split('|');
                db.doc('faculty/${p[0]}').set({'title': p[0], 'details': p[1]});
              }
            },
          ),
          IconButton(tooltip: 'Sign out', icon: const Icon(Icons.logout), onPressed: logout),
        ]),
        body: StreamBuilder(
          stream: FirebaseFirestore.instance
              .collection('users')
              .where('role', isEqualTo: 'student')
              .snapshots(),
          builder: (context, s) {
            if (s.hasError) return const Center(child: Text('Could not load students.'));
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            final docs = s.data!.docs;
            int count(String d) => docs.where((x) => x.data()['department'] == d).length;
            return ListView(padding: const EdgeInsets.all(12), children: [
              const ServicesList(admin: true),
              Wrap(spacing: 8, children: [
                Chip(label: Text('Students: ${docs.length}')),
                Chip(label: Text('IT: ${count('IT')}')),
                Chip(label: Text('Law: ${count('Law')}')),
              ]),
              if (docs.isEmpty) const Text('No students have registered yet.'),
              for (final d in docs)
                Card(
                  child: ListTile(
                    title: Text('${d.data()['name'] ?? 'Unnamed'}'),
                    subtitle: Text(d.data()['department'] == 'Law'
                        ? '${d.data()['email']} · Law'
                        : '${d.data()['email'] ?? ''} · Semester ${d.data()['semester']}'),
                    trailing: d.data()['department'] == 'Law'
                        ? null
                        : PopupMenuButton<int>(
                            tooltip: 'Change semester',
                            onSelected: (v) => d.reference.update({'semester': v}),
                            itemBuilder: (_) => [1, 3, 5, 6]
                                .map((n) => PopupMenuItem(value: n, child: Text('Semester $n')))
                                .toList(),
                          ),
                  ),
                ),
            ]);
          },
        ),
      );
}
