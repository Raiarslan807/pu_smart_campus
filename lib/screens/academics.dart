import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../data.dart';

FirebaseFirestore get db => FirebaseFirestore.instance;
const wait = Center(child: CircularProgressIndicator());
const failed = Center(child: Text('Could not load.'));

Future<void> save(BuildContext context, Future<void> write) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await write;
  } on FirebaseException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message ?? e.code)));
  }
}

Widget semesterPicker(int sem, ValueChanged<int> onChanged) => DropdownButton<int>(
      value: sem,
      items: [1, 3, 5, 6]
          .map((n) => DropdownMenuItem(value: n, child: Text('Semester $n')))
          .toList(),
      onChanged: (v) => onChanged(v!),
    );

String summary(Iterable<Map<String, dynamic>> records) {
  int n(String s) => records.where((r) => r['status'] == s).length;
  final total = records.length;
  final percent = total == 0 ? 0 : (n('Present') * 100 / total).round();
  return '$percent% · Total $total · Present ${n('Present')} · Absent ${n('Absent')} · Leave ${n('Leave')}';
}

class MyAttendance extends StatefulWidget {
  const MyAttendance({super.key});
  @override
  State<MyAttendance> createState() => _MyState();
}

class _MyState extends State<MyAttendance> {
  late final records = db
      .collection('attendance')
      .where('student', isEqualTo: FirebaseAuth.instance.currentUser!.uid)
      .snapshots();
  String month = '';

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('My attendance')),
        body: StreamBuilder(
          stream: records,
          builder: (context, s) {
            if (s.hasError) return failed;
            if (!s.hasData) return wait;
            final all = s.data!.docs.map((d) => d.data()).toList()
              ..sort((a, b) => '${b['date']}'.compareTo('${a['date']}'));
            final months = {'', ...all.map((r) => '${r['date']}'.substring(0, 7)), month};
            final shown = all.where((r) => '${r['date']}'.startsWith(month)).toList();
            return ListView(padding: const EdgeInsets.all(12), children: [
              DropdownButton<String>(
                value: month,
                items: months
                    .map((m) => DropdownMenuItem(value: m, child: Text(m.isEmpty ? 'All months' : m)))
                    .toList(),
                onChanged: (v) => setState(() => month = v!),
              ),
              Card(child: ListTile(title: const Text('Overall'), subtitle: Text(summary(shown)))),
              for (final subject in shown.map((r) => r['subject']).toSet())
                Card(
                  child: ExpansionTile(
                    title: Text('$subject'),
                    subtitle: Text(summary(shown.where((r) => r['subject'] == subject))),
                    children: [
                      for (final r in shown.where((r) => r['subject'] == subject))
                        ListTile(title: Text('${r['date']}'), trailing: Text('${r['status']}')),
                    ],
                  ),
                ),
            ]);
          },
        ),
      );
}

class MarkAttendance extends StatefulWidget {
  const MarkAttendance({super.key});
  @override
  State<MarkAttendance> createState() => _MarkState();
}

class _MarkState extends State<MarkAttendance> {
  int sem = 5;
  String? subject;
  DateTime day = DateTime.now();
  late final students =
      db.collection('users').where('role', isEqualTo: 'student').snapshots();

  @override
  Widget build(BuildContext context) {
    final names = timetable[sem]!.map((e) => e.split('|')[3].replaceAll('*', '')).toSet().toList();
    if (names.isEmpty) names.add('General');
    final chosen = names.contains(subject) ? subject! : names.first;
    final date = day.toIso8601String().substring(0, 10);
    return Scaffold(
      appBar: AppBar(title: const Text('Mark attendance')),
      body: Column(children: [
        Wrap(spacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
          semesterPicker(sem, (v) => setState(() => sem = v)),
          DropdownButton<String>(
            value: chosen,
            items: names.map((n) => DropdownMenuItem(value: n, child: Text(n))).toList(),
            onChanged: (v) => setState(() => subject = v),
          ),
          OutlinedButton(
            onPressed: () async {
              final picked = await showDatePicker(
                  context: context, initialDate: day, firstDate: DateTime(2026), lastDate: DateTime.now());
              if (picked != null && mounted) setState(() => day = picked);
            },
            child: Text(date),
          ),
        ]),
        Expanded(
          child: StreamBuilder(
            stream: students,
            builder: (context, s) => StreamBuilder(
              key: ValueKey(date),
              stream: db.collection('attendance').where('date', isEqualTo: date).snapshots(),
              builder: (context, r) {
                if (s.hasError || r.hasError) return failed;
                if (!s.hasData || !r.hasData) return wait;
                final marked = {for (final d in r.data!.docs) d.id: d.data()['status'] as String};
                final list = s.data!.docs
                    .where((d) => d.data()['semester'] == sem && d.data()['department'] != 'Law')
                    .toList();
                if (list.isEmpty) return const Center(child: Text('No students in this semester.'));
                return ListView(children: [
                  for (final student in list)
                    Builder(builder: (context) {
                      // One document per student, date and subject prevents duplicates.
                      final id = '${student.id}_${date}_${chosen.replaceAll('/', '-')}';
                      return ListTile(
                        title: Text('${student.data()['name']}'),
                        subtitle: SegmentedButton<String>(
                          emptySelectionAllowed: true,
                          segments: ['Present', 'Absent', 'Leave']
                              .map((m) => ButtonSegment(value: m, label: Text(m)))
                              .toList(),
                          selected: <String>{if (marked[id] != null) marked[id]!},
                          onSelectionChanged: (v) {
                            if (v.isEmpty) return;
                            save(context, db.doc('attendance/$id').set({
                              'student': student.id, 'subject': chosen,
                              'date': date, 'status': v.first,
                            }));
                          },
                        ),
                      );
                    }),
                ]);
              },
            ),
          ),
        ),
      ]),
    );
  }
}

class TimetableEditor extends StatefulWidget {
  const TimetableEditor({super.key});
  @override
  State<TimetableEditor> createState() => _EditorState();
}

class _EditorState extends State<TimetableEditor> {
  int sem = 5;

  Future<void> edit(List<String> list, [int? i]) async {
    final old = i == null ? ['1', '08:30', '10:00', '', ''] : list[i].split('|');
    var weekday = int.parse(old[0]);
    final fields = [for (final v in old.sublist(1)) TextEditingController(text: v)];
    const labels = ['Start (HH:mm)', 'End (HH:mm)', 'Subject', 'Teacher'];
    final action = await showDialog<String>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButton<int>(
                value: weekday,
                items: [
                  for (var d = 1; d <= 5; d++) DropdownMenuItem(value: d, child: Text(days[d - 1]))
                ],
                onChanged: (v) => set(() => weekday = v!),
              ),
              for (var n = 0; n < 4; n++)
                TextField(controller: fields[n], decoration: InputDecoration(labelText: labels[n])),
            ]),
          ),
          actions: [
            if (i != null)
              TextButton(onPressed: () => Navigator.pop(c, 'delete'), child: const Text('Delete class')),
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(c, 'save'), child: const Text('Save')),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    if (action == 'delete') {
      list.removeAt(i!);
    } else {
      final v = [for (final f in fields) f.text.trim().replaceAll('|', '/')];
      final time = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');
      if (!time.hasMatch(v[0]) || !time.hasMatch(v[1]) || v[0].compareTo(v[1]) >= 0 || v[2].isEmpty) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Not saved. Check the times and subject.')));
        return;
      }
      final row = ['$weekday', ...v].join('|');
      if (i == null) {
        list.add(row);
      } else {
        list[i] = row;
      }
    }
    final batch = db.batch()
      ..set(db.doc('timetables/$sem'), {'classes': list})
      ..set(db.doc('announcements/timetable_$sem'), {
        'title': 'Timetable updated: Semester $sem',
        'details': 'Please check your timetable.',
        'date': DateTime.now().toIso8601String().substring(0, 10),
      });
    await save(context, batch.commit());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Edit timetable'),
          actions: [semesterPicker(sem, (v) => setState(() => sem = v))],
        ),
        body: StreamBuilder(
          key: ValueKey(sem),
          stream: db.doc('timetables/$sem').snapshots(),
          builder: (context, s) {
            if (s.hasError) return failed;
            if (!s.hasData) return wait;
            final list = List<String>.from(s.data!.data()?['classes'] ?? timetable[sem]!);
            return ListView(padding: const EdgeInsets.all(12), children: [
              FilledButton(onPressed: () => edit(list), child: const Text('Add class')),
              for (var i = 0; i < list.length; i++)
                Builder(builder: (context) {
                  final c = list[i].split('|');
                  return Card(
                    child: ListTile(
                      title: Text(c[3]),
                      subtitle: Text('${days[int.parse(c[0]) - 1]} ${c[1]}-${c[2]} · ${c[4]}'),
                      onTap: () => edit(list, i),
                    ),
                  );
                }),
            ]);
          },
        ),
      );
}
