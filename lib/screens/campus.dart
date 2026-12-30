import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data.dart';

class CampusScreen extends StatelessWidget {
  const CampusScreen(this.sem, {super.key});
  final int sem;

  Widget contact(String title, String detail, String uri, IconData icon) => Card(
        child: ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(detail),
          onTap: () => launchUrl(Uri.parse(uri)),
        ),
      );

  Widget section(String title, String body) => Card(
        child: ExpansionTile(title: Text(title), children: [
          Padding(padding: const EdgeInsets.all(16), child: Text(body)),
        ]),
      );

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(12), children: [
        contact('Campus Incharge: Dr. Muhammad Tausif Irshad', 'director.pupc@pu.edu.pk',
            'mailto:director.pupc@pu.edu.pk', Icons.email),
        contact('Estate Officer: Mian Faisal Rasheed', '0322-8000950', 'tel:03228000950', Icons.phone),
        contact('University website', 'pu.edu.pk', 'https://pu.edu.pk', Icons.language),
        section('Information Technology',
            'Head: Dr. Muhammad Tausif Irshad\nCoordinator: Mr. Hamid Mumtaz\nFaculty: Mr. Uzair, Ms. Seher, Mr. Faheem, Mr. Ali Raza Shaheen, Dr. Hafiz Muhammad Faisal, Mr. Sohail Akhtar'),
        section('Law', 'Head: Mr. Mudeel Abidi\nFaculty: Mr. Uzair'),
        section(sem == 0 ? 'Law subjects' : 'Semester $sem subjects', subjects[sem] ?? 'No Law subjects supplied yet.'),
      ]);
}
