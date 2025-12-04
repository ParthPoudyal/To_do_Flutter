import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'services/hive_service.dart';
import 'pages/alltask.dart';
import 'pages/completedtask.dart';    
import 'pages/createtask.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await HiveService.initHive();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 36, 38, 38), 
          primary: const Color.fromARGB(255, 36, 38, 38),   
          secondary: const Color(0xFFFFEFC3),
          surface: const Color.fromARGB(255, 255, 255, 255),    
        ),
        fontFamily: GoogleFonts.titilliumWeb().fontFamily,
        useMaterial3: true,
      ),
      home: const HomePage(title: 'Karya')
    );
  }
}

class HomePage extends StatefulWidget {
  
  const HomePage({super.key, required this.title});
  final String title;
  
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Center(
          child: Text(
            widget.title,
            style: TextStyle(
              color: Theme.of(context).colorScheme.surface,
              fontWeight: FontWeight.w300,
              fontSize: 40,
              fontFamily: GoogleFonts.zeyada().fontFamily,
            ),
          )
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      
      // CHANGE THIS SECTION:
      body: _selectedIndex == 0 
        ? AllTaskPage(onSwitchToCreateTask: () => _onItemTapped(2)) // ADD callback
        : _selectedIndex == 1 
          ? const CompletedTaskPage()
          : const CreateTaskPage(),
    
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'All Tasks'),
          BottomNavigationBarItem(icon: Icon(Icons.check_circle), label: 'Completed'),
          BottomNavigationBarItem(icon: Icon(Icons.add), label: 'Create Task'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFFFFEFC3),
        unselectedItemColor: const Color.fromARGB(39, 255, 255, 255),
        backgroundColor: Theme.of(context).colorScheme.primary,
        onTap: _onItemTapped,
      ),
    );
  }
}

