import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'ui.dart';
import 'screens/auth.dart';
import 'screens/services.dart';
import 'screens/home.dart';
import 'screens/timetable.dart';
import 'screens/assistant.dart';
import 'screens/campus.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var online = false;
  if (DefaultFirebaseOptions.currentPlatform.projectId != 'REPLACE') {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      online = true;
    } catch (e) {
      debugPrint('Firebase: $e');
    }
  }
  runApp(App(await SharedPreferences.getInstance(), online));
}

class App extends StatefulWidget {
  const App(this.prefs, this.online, {super.key});
  final bool online;
  final SharedPreferences prefs;
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late bool dark = widget.prefs.getBool('dark') ?? false;
  late int sem = widget.prefs.getInt('sem') ?? 5;
  int tab = 0;

  ThemeData theme(Brightness b) => premiumTheme(b);

  void setSem(int v) {
    widget.prefs.setInt('sem', v);
    setState(() => sem = v);
  }

  Widget shell(int sem, ValueChanged<int> onSem, VoidCallback? logout) => Scaffold(
          appBar: AppBar(
            title: const Text('PU Smart Campus'),
            actions: [
              if (sem != 0)
              DropdownButton<int>(
                value: sem,
                underline: const SizedBox(),
                items: [1, 3, 5, 6]
                    .map((s) => DropdownMenuItem(value: s, child: Text('Sem $s')))
                    .toList(),
                onChanged: (v) => onSem(v!),
              ),
              IconButton(
                tooltip: 'Theme',
                icon: Icon(dark ? Icons.light_mode : Icons.dark_mode),
                onPressed: () {
                  widget.prefs.setBool('dark', !dark);
                  setState(() => dark = !dark);
                },
              ),
              if (logout != null)
                IconButton(tooltip: 'Sign out', icon: const Icon(Icons.logout), onPressed: logout),
            ],
          ),
          body: [
            HomeScreen(sem),
            TimetableScreen(sem),
            const AssistantScreen(),
            CampusScreen(sem),
            const ServicesList(),
          ][tab],
          bottomNavigationBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (i) => setState(() => tab = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
              NavigationDestination(icon: Icon(Icons.calendar_month), label: 'Timetable'),
              NavigationDestination(icon: Icon(Icons.chat), label: 'Assistant'),
              NavigationDestination(icon: Icon(Icons.school), label: 'Campus'),
              NavigationDestination(icon: Icon(Icons.apps), label: 'Services'),
            ],
          ),
        );

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'PU Smart Campus',
        debugShowCheckedModeBanner: false,
        theme: theme(Brightness.light),
        darkTheme: theme(Brightness.dark),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        home: widget.online ? AuthGate(sem, setSem, shell) : shell(sem, setSem, null),
      );
}
