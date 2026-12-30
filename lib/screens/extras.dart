import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'academics.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});
  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final user = FirebaseAuth.instance.currentUser!;
  late final ref = db.doc('users/${user.uid}');
  late final data = ref.get();
  final name = TextEditingController();

  @override
  void initState() {
    super.initState();
    data.then((d) => name.text = '${d.data()?['name'] ?? ''}', onError: (_) => '');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('My profile')),
        body: FutureBuilder(
          future: data,
          builder: (context, s) {
            if (s.hasError) return failed;
            if (!s.hasData) return wait;
            final d = s.data!.data() ?? {};
            return ListView(padding: const EdgeInsets.all(16), children: [
              TextField(controller: name, decoration: const InputDecoration(labelText: 'Name')),
              ListTile(title: Text('${user.email}')),
              ListTile(title: Text('Department: ${d['department'] ?? '-'}')),
              ListTile(title: Text('Semester: ${d['department'] == 'Law' ? '-' : d['semester'] ?? '-'}')),
              FilledButton(
                  onPressed: () => save(context, ref.update({'name': name.text.trim()})),
                  child: const Text('Save name')),
            ]);
          },
        ),
      );
}

class TeacherScreen extends StatelessWidget {
  const TeacherScreen(this.logout, {super.key});
  final VoidCallback logout;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Teacher'), actions: [
          IconButton(tooltip: 'Sign out', icon: const Icon(Icons.logout), onPressed: logout),
        ]),
        body: Center(
          child: FilledButton(
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const MarkAttendance())),
            child: const Text('Mark attendance'),
          ),
        ),
      );
}
