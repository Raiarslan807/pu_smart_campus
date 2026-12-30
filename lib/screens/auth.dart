import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../data.dart';
import 'admin.dart';
import 'extras.dart';

typedef Shell = Widget Function(int, ValueChanged<int>, VoidCallback?);
const loading = Scaffold(body: Center(child: CircularProgressIndicator()));

class AuthGate extends StatefulWidget {
  const AuthGate(this.sem, this.onSem, this.shell, {super.key});
  final int sem;
  final ValueChanged<int> onSem;
  final Shell shell;
  @override
  State<AuthGate> createState() => _GateState();
}

class _GateState extends State<AuthGate> {
  final users = FirebaseAuth.instance.authStateChanges();
  bool guest = false;

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
      stream: users,
      builder: (context, auth) {
        if (auth.connectionState == ConnectionState.waiting) return loading;
        final user = auth.data;
        if (user != null) {
          return RoleGate(user.uid, widget.sem, widget.shell, key: ValueKey(user.uid));
        }
        return guest
            ? widget.shell(widget.sem, widget.onSem, () => setState(() => guest = false))
            : LoginScreen(() => setState(() => guest = true));
      });
}

class RoleGate extends StatefulWidget {
  const RoleGate(this.uid, this.sem, this.shell, {super.key});
  final String uid;
  final int sem;
  final Shell shell;
  @override
  State<RoleGate> createState() => _RoleState();
}

class _RoleState extends State<RoleGate> {
  late final ref = FirebaseFirestore.instance.doc('users/${widget.uid}');
  late final profile = ref.snapshots();
  late final tables = FirebaseFirestore.instance.collection('timetables').snapshots();

  @override
  Widget build(BuildContext context) => StreamBuilder(
      stream: tables,
      builder: (_, t) {
        // Admin edits replace the built-in PDF timetable.
        for (final d in t.data?.docs ?? const []) {
          timetable[int.parse(d.id)] = List<String>.from(d['classes']);
        }
        return StreamBuilder(
      stream: profile,
      builder: (context, s) {
        void logout() => FirebaseAuth.instance.signOut();
        if (s.hasError) {
          return Scaffold(body: Center(child: TextButton(
              onPressed: logout, child: const Text('Could not load profile. Sign out'))));
        }
        final doc = s.data;
        if (doc == null) return loading;
        final data = doc.data();
        if (data?['role'] == 'admin') return AdminScreen(logout);
        if (data?['role'] == 'teacher') return TeacherScreen(logout);
        final law = data?['department'] == 'Law';
        return widget.shell(
            law ? 0 : (data?['semester'] ?? widget.sem) as int,
            (v) => ref.set({'semester': v, if (!doc.exists) 'role': 'student'},
                SetOptions(merge: true)),
            logout);
      });
      });
}

class LoginScreen extends StatefulWidget {
  const LoginScreen(this.onGuest, {super.key});
  final VoidCallback onGuest;
  @override
  State<LoginScreen> createState() => _LoginState();
}

class _LoginState extends State<LoginScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  bool register = false, busy = false;
  String dept = 'IT';
  int sem = 1;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> run(Future<void> Function() action) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => busy = true);
    try {
      await action();
    } on FirebaseException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message ?? e.code)));
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> submit() => run(() async {
        final auth = FirebaseAuth.instance;
        final mail = email.text.trim();
        if (!register) {
          await auth.signInWithEmailAndPassword(email: mail, password: password.text);
          return;
        }
        if (name.text.trim().isEmpty) {
          throw FirebaseAuthException(code: 'name', message: 'Enter your name.');
        }
        final data = {
          'name': name.text.trim(), 'email': mail, 'department': dept,
          'semester': sem, 'role': 'student',
        };
        final c = await auth.createUserWithEmailAndPassword(email: mail, password: password.text);
        await FirebaseFirestore.instance.doc('users/${c.user!.uid}').set(data);
      });

  Future<void> reset() => run(() async {
        final messenger = ScaffoldMessenger.of(context);
        await FirebaseAuth.instance.sendPasswordResetEmail(email: email.text.trim());
        messenger.showSnackBar(const SnackBar(
            content: Text('If that account exists, a reset link has been sent.')));
      });

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.all(24), children: [
            Image.asset('assets/logo.png', height: 120),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('UNIVERSITY OF THE PUNJAB\nPOTHOHAR CAMPUS, GUJAR KHAN',
                  textAlign: TextAlign.center),
            ),
            if (register) ...[
              TextField(controller: name, decoration: const InputDecoration(labelText: 'Full name')),
              DropdownButtonFormField<String>(
                value: dept,
                decoration: const InputDecoration(labelText: 'Department'),
                items: const [
                  DropdownMenuItem(value: 'IT', child: Text('Information Technology')),
                  DropdownMenuItem(value: 'Law', child: Text('Law')),
                ],
                onChanged: (v) => setState(() => dept = v!),
              ),
              if (dept == 'IT')
                DropdownButtonFormField<int>(
                  value: sem,
                  decoration: const InputDecoration(labelText: 'Semester'),
                  items: [1, 3, 5, 6]
                      .map((s) => DropdownMenuItem(value: s, child: Text('Semester $s')))
                      .toList(),
                  onChanged: (v) => sem = v!,
                ),
            ],
            TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email')),
            TextField(
                controller: password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password')),
            const SizedBox(height: 16),
            FilledButton(
                onPressed: busy ? null : submit,
                child: Text(register ? 'Create account' : 'Sign in')),
            TextButton(
                onPressed: () => setState(() => register = !register),
                child: Text(register ? 'I have an account' : 'Register as a student')),
            if (!register)
              TextButton(onPressed: busy ? null : reset, child: const Text('Forgot password?')),
            TextButton(onPressed: widget.onGuest, child: const Text('Continue as guest (offline)')),
          ]),
        ),
      );
}
