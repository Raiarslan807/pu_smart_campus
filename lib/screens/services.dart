import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'academics.dart';
import 'ai.dart';
import 'extras.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const modules = {
  'announcements': 'Notices', 'assignments': 'Assignments', 'events': 'Events & Calendar',
  'complaints': 'Campus Voice', 'lost_found': 'Lost & Found',
  'submissions': 'Assignment submissions', 'study_materials': 'PDF Library',
  'academic_calendar': 'Academic Calendar', 'faculty': 'Faculty',
  'departments': 'Departments', 'subjects': 'Subjects',
  'campus_contacts': 'Contacts', 'faqs': 'FAQs',
};
const statuses = {
  'submissions': ['Submitted', 'Reviewed'],
  'complaints': ['Submitted', 'Under Review', 'In Progress', 'Resolved', 'Rejected'],
  'lost_found': ['Pending', 'Approved', 'Rejected', 'Closed'],
};

class ServicesList extends StatelessWidget {
  const ServicesList({this.admin = false, super.key});
  final bool admin;
  @override
  Widget build(BuildContext context) {
    if (Firebase.apps.isEmpty || FirebaseAuth.instance.currentUser == null) {
      return const Center(child: Text('Sign in to use campus services.'));
    }
    return Column(mainAxisSize: MainAxisSize.min, children: [
      for (final e in <String, Widget>{
        if (admin) 'Mark attendance': const MarkAttendance(),
        if (admin) 'Edit timetable': const TimetableEditor(),
        if (!admin) 'My attendance': const MyAttendance(),
        if (!admin) 'AI Study Hub': const StudyHub(),
        if (!admin) 'My profile': const Profile(),
      }.entries)
        Card(
          child: ListTile(
            title: Text(e.key),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => e.value)),
          ),
        ),
      for (final m in modules.entries)
        Card(
          child: ListTile(
            title: Text(m.value),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => Board(m.key, admin))),
          ),
        ),
    ]);
  }
}

class Board extends StatefulWidget {
  const Board(this.col, this.admin, {super.key});
  final String col;
  final bool admin;
  @override
  State<Board> createState() => _BoardState();
}

class _BoardState extends State<Board> {
  final uid = FirebaseAuth.instance.currentUser!.uid;
  late final ref = FirebaseFirestore.instance.collection(widget.col);
  late final items = query().snapshots();
  late final flow = statuses[widget.col];

  Query<Map<String, dynamic>> query() {
    if (widget.admin || flow == null) return ref;
    if (widget.col != 'lost_found') return ref.where('owner', isEqualTo: uid);
    return ref.where(Filter.or(
        Filter('owner', isEqualTo: uid), Filter('status', isEqualTo: 'Approved')));
  }

  String search = '';
  Set<String> read = {};
  SharedPreferences? prefs;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      setState(() {
        prefs = p;
        read = (p.getStringList('read') ?? []).toSet();
      });
    });
  }

  Future<void> open(String key, String link) async {
    setState(() => read.add(key));
    await prefs?.setStringList('read', read.toList());
    if (link.startsWith('http')) await launchUrl(Uri.parse(link));
  }

  Future<void> edit([DocumentSnapshot<Map<String, dynamic>>? doc]) async {
    final fields = {
      for (final k in ['title', 'details', 'date', 'link'])
        k: TextEditingController(text: doc?.data()?[k] as String?)
    };
    var anon = false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: Text(modules[widget.col]!),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              for (final f in fields.entries)
                TextField(
                  controller: f.value,
                  decoration: InputDecoration(
                      labelText: f.key == 'date' ? 'Date / place' : f.key),
                ),
              if (widget.col == 'complaints')
                CheckboxListTile(
                  title: const Text('Anonymous (you cannot track it later)'),
                  value: anon,
                  onChanged: (v) => set(() => anon = v!),
                ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Save')),
          ],
        ),
      ),
    );
    if (ok != true || !mounted || fields['title']!.text.trim().isEmpty) return;
    final target = doc?.reference ?? ref.doc();
    await save(() => target.set({
          for (final f in fields.entries) f.key: f.value.text.trim(),
          if (doc == null && flow != null) 'status': flow!.first,
          if (doc == null && !anon) 'owner': uid,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true)));
  }

  Future<void> save(Future<void> Function() action) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      messenger.showSnackBar(const SnackBar(content: Text('Saved')));
    } on FirebaseException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message ?? e.code)));
    }
  }

  Future<void> remove(DocumentReference doc) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(title: const Text('Delete this item?'), actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
      ]),
    );
    if (ok == true && mounted) await save(doc.delete);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(modules[widget.col]!)),
        floatingActionButton: widget.admin == (flow == null)
            ? FloatingActionButton(tooltip: 'Add', onPressed: edit, child: const Icon(Icons.add))
            : null,
        body: StreamBuilder(
          stream: items,
          builder: (context, s) {
            if (s.hasError) return const Center(child: Text('Could not load.'));
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            return ListView(padding: const EdgeInsets.all(12), children: [
              TextField(
                decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search'),
                onChanged: (v) => setState(() => search = v.toLowerCase()),
              ),
              if (widget.col == 'events')
                const Card(
                  child: ListTile(
                    title: Text('TECHNOVA 2K26 (completed)'),
                    subtitle: Text('Department of IT · Ghamkol Marque, Gujar Khan\nFriday 18 December 2026, 9:30 AM – 2:00 PM\nIT ka scene on hy!'),
                  ),
                ),
              if (s.data!.docs.isEmpty) const Text('Nothing here yet.'),
              for (final d in s.data!.docs.where((d) =>
                  '${d.data()['title']} ${d.data()['details']}'.toLowerCase().contains(search)))
                Card(
                  child: ListTile(
                    title: Text('${d.data()['title']}',
                        style: widget.col == 'announcements' && !widget.admin && !read.contains('${d.id}${d.data()['date']}')
                            ? const TextStyle(fontWeight: FontWeight.bold)
                            : null),
                    subtitle: Text([
                      d.data()['details'],
                      d.data()['date'] ?? '',
                      d.data()['link'] ?? '',
                      if (flow != null) 'Status: ${d.data()['status']}',
                      if (widget.col == 'complaints') 'ID: ${d.id}',
                    ].join('\n')),
                    onTap: widget.admin && flow == null
                        ? () => edit(d)
                        : () => open('${d.id}${d.data()['date']}', '${d.data()['link'] ?? ''}'),
                    trailing: !widget.admin
                        ? null
                        : flow == null
                            ? IconButton(
                                tooltip: 'Delete',
                                icon: const Icon(Icons.delete),
                                onPressed: () => remove(d.reference))
                            : PopupMenuButton<String>(
                                onSelected: (v) => save(() => d.reference.update({'status': v})),
                                itemBuilder: (_) => flow!
                                    .map((v) => PopupMenuItem(value: v, child: Text(v)))
                                    .toList(),
                              ),
                  ),
                ),
            ]);
          },
        ),
      );
}
