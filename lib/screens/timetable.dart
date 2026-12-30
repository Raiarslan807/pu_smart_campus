import 'package:flutter/material.dart';
import '../data.dart';
import '../ui.dart';

Widget classCard(List<String> c) {
  final teacher = c[4] == 'Not listed in PDF' ? '' : c[4];
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        Container(
          width: 72,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(gradient: brandGradient, borderRadius: BorderRadius.circular(16)),
          child: Text('${c[1]}\n${c[2]}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c[3].replaceAll('*', ''),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            if (teacher.isNotEmpty) Text(teacher),
          ]),
        ),
      ]),
    ),
  );
}

class TimetableScreen extends StatelessWidget {
  const TimetableScreen(this.sem, {super.key});
  final int sem;
  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().weekday;
    return ListView(padding: const EdgeInsets.all(14), children: [
      for (var d = 1; d <= 5; d++)
        fadeIn(
          d,
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              margin: const EdgeInsets.only(top: 14, bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                gradient: d == today ? const LinearGradient(colors: [gold, Color(0xFFF1D77A)]) : brandGradient,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(d == today ? '${days[d - 1]} · Today' : days[d - 1],
                  style: TextStyle(color: d == today ? ink : Colors.white, fontWeight: FontWeight.w800)),
            ),
            ...classesOn(sem, d).map(classCard),
          ]),
        ),
    ]);
  }
}
