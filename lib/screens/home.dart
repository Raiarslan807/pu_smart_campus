import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../data.dart';
import '../ui.dart';
import 'academics.dart';
import 'ai.dart';
import 'assistant.dart';
import 'campus.dart';
import 'services.dart';
import 'timetable.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen(this.sem, {super.key});
  final int sem;
  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> {
  late final Timer timer =
      Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  @override
  void initState() {
    super.initState();
    timer;
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  String nextClass() {
    final now = DateTime.now();
    final time = '${'${now.hour}'.padLeft(2, '0')}:${'${now.minute}'.padLeft(2, '0')}';
    for (var i = 0; i < 8; i++) {
      final day = (now.weekday - 1 + i) % 7 + 1;
      for (final c in classesOn(widget.sem, day)) {
        if (i > 0 || c[1].compareTo(time) > 0) {
          return '${c[3].replaceAll('*', '')}\n${days[day - 1]} at ${c[1]}';
        }
      }
    }
    return 'No classes';
  }

  void go(String title, Widget page, {bool login = false, bool wrap = false}) {
    if (login && (Firebase.apps.isEmpty || FirebaseAuth.instance.currentUser == null)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please sign in first.')));
      return;
    }
    Navigator.push(context, MaterialPageRoute(
        builder: (_) => wrap ? Scaffold(appBar: AppBar(title: Text(title)), body: page) : page));
  }

  Widget tile(int i, String title, IconData icon, VoidCallback onTap) => fadeIn(
        i,
        Pressable(
          onTap: onTap,
          child: Card(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: brandGradient,
                  boxShadow: [BoxShadow(color: Color(0x66145A3A), blurRadius: 14, offset: Offset(0, 6))],
                ),
                child: Icon(icon, color: Colors.white, size: 26),
              ),
              const SizedBox(height: 8),
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            ]),
          ),
        ),
      );

  Widget hero() {
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning' : hour < 17 ? 'Good afternoon' : 'Good evening';
    return Container(
      height: 240,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: gold, width: 1.5),
        boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 24, offset: Offset(0, 12))],
      ),
      child: Stack(fit: StackFit.expand, children: [
        Image.asset('assets/campus.jpg', fit: BoxFit.cover),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x11000000), Color(0xF20B2E1E)],
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: Row(children: [
            Image.asset('assets/logo.png', width: 52),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(greeting, style: const TextStyle(color: gold, fontSize: 20, fontWeight: FontWeight.w800)),
                const Text('UNIVERSITY OF THE PUNJAB\nPOTHOHAR CAMPUS, GUJAR KHAN',
                    style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = classesOn(widget.sem, DateTime.now().weekday);
    final heading = Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800);
    Widget board(String col) => Board(col, false);
    final items = <(String, IconData, VoidCallback)>[
      ('Timetable', Icons.calendar_month, () => go('Timetable', TimetableScreen(widget.sem), wrap: true)),
      ('AI Assistant', Icons.smart_toy, () => go('AI Assistant', const AssistantScreen(), wrap: true)),
      ('Study Hub', Icons.auto_stories, () => go('', const StudyHub(), login: true)),
      ('Attendance', Icons.fact_check, () => go('', const MyAttendance(), login: true)),
      ('Assignments', Icons.assignment, () => go('', board('assignments'), login: true)),
      ('Notices', Icons.campaign, () => go('', board('announcements'), login: true)),
      ('Events', Icons.celebration, () => go('', board('events'), login: true)),
      ('PDF Library', Icons.picture_as_pdf, () => go('', board('study_materials'), login: true)),
      ('Lost & Found', Icons.travel_explore, () => go('', board('lost_found'), login: true)),
      ('Campus Voice', Icons.record_voice_over, () => go('', board('complaints'), login: true)),
      ('Faculty', Icons.groups, () => go('', board('faculty'), login: true)),
      ('Contacts', Icons.emergency, () => go('Contacts', CampusScreen(widget.sem), wrap: true)),
    ];
    return ListView(padding: const EdgeInsets.all(16), children: [
      fadeIn(0, hero()),
      const SizedBox(height: 16),
      fadeIn(
        1,
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(gradient: brandGradient, borderRadius: BorderRadius.circular(24)),
          child: Row(children: [
            const Icon(Icons.schedule, color: Colors.white, size: 36),
            const SizedBox(width: 14),
            Expanded(
              child: Text('NEXT CLASS\n${nextClass()}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, height: 1.5)),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 18),
      Text('Quick access', style: heading),
      GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        childAspectRatio: .85,
        children: [
          for (var i = 0; i < items.length; i++) tile(i, items[i].$1, items[i].$2, items[i].$3),
        ],
      ),
      const SizedBox(height: 12),
      Text("Today's classes", style: heading),
      if (today.isEmpty)
        const Card(child: ListTile(leading: Icon(Icons.weekend), title: Text('No classes today.'))),
      ...today.map(classCard),
    ]);
  }
}
