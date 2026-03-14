import 'dart:async';
import 'dart:ffi';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

void main() async {
  runApp(const MyApp());
}

// Class Model
class SchoolClass {
  final int id;
  final String className;
  final Future startTime;
  final Future endTime;

  const SchoolClass({required this.id, required this.className, required this.startTime, required this.endTime});


  // Convert to a Map to use in DB.
  Map<String, Object?> toMap() {
    return {'id': id, 'className': className, 'startTime': startTime, 'endTime': endTime};
  }

  // Docs suggest this to make printing easier.
  @override
  String toString() {
    return 'Class{id: $id, className: $className, startTime: $startTime, endTime: $endTime}';
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'School Time',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'School Time'),
    );
  }
}

//
// Add a Class Screen
//

class SecondScreen extends StatefulWidget {
  const SecondScreen({super.key, required this.title});

  final String title;

  @override
  State<SecondScreen> createState() => _SecondScreenState();
}

class _SecondScreenState extends State<SecondScreen> {
  String classNameF = ''; // Global Class Name
  Future? startTimeF = null;
  Future? endTimeF = null;
  bool _isConfirmDisabled = true; // Can the user save the class?

  Future<Database>? classDB;

  void openDB() async {
      WidgetsFlutterBinding.ensureInitialized();

    classDB = openDatabase(
      p.join(await getDatabasesPath(), 'class_database.db'),
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE classes(id INTEGER PRIMARY KEY, className TEXT, startTime FUTURE, endTime FUTURE)' // might have to re-think class types here :(
        );
      },
      version: 1,
    );
  }


  // This function can be called from anywhere.
  Future<void> addClass(SchoolClass currentClass) async {

    final db = await classDB;

    await db?.insert(
      'class',
      currentClass.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace, // if conflict, replace!
    );
  }

  // This function is called from the add button and will pass a class.
  void _createClass(Future sT, Future eT) async {
    var createdClass = SchoolClass(id: 0, className: classNameF, startTime: sT, endTime: eT);
    await addClass(createdClass);
  }

  void _openTimePick(Int timeType) {
    Future<TimeOfDay?> selectedTime = showTimePicker(
      initialTime: TimeOfDay.now(),
      context: context,
    );
  }

  void _confirmUserAddClass() {
    showDialog(context: context, builder: (BuildContext context) => AlertDialog(
      title: const Text('Look Good?'),
      content: Text(
        '''You're going to add:
        $classNameF'''
        ),
      actions: <Widget>[
        FilledButton.tonal(
          onPressed: () => Navigator.pop(context, 'Cancel'), 
          child: const Text('No!')),
        FilledButton(
          onPressed: _createClass,
          child: const Text('Yes!')
        )
      ]
    ));
  }

  void _updateClassPreview(String className, String? classTimes) {
    setState(() {
      classNameF = className;
      if (className != null) {
        _isConfirmDisabled = false;
      }
      if (className == '') {
        _isConfirmDisabled = true;
      }
    });
  }

  

  @override
  Widget build(BuildContext build) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add a Class')),
      body: Center(
        child: Column(
          mainAxisAlignment: .center,
          spacing: 25,
          children: [
            Text(
              "You're going to add:",
              style: Theme.of(context).textTheme.labelLarge
            ),
            Text(
              classNameF,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            SizedBox(
              width: 300,
              child: TextField(
              onChanged: (String value) async {
                _updateClassPreview(value,  null);
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Class Name',
              ),
            )
            ),
            Row(
              mainAxisAlignment: .center,
              spacing: 15,
              children: [
                FilledButton.tonal(onPressed: () => _openTimePick(0)), child: const Text('Pick Start Time')),
                FilledButton.tonal(onPressed: _openTimePick, child: const Text('Pick End Time')),
            ],
            ),

            FilledButton(
              onPressed: _isConfirmDisabled? null : _confirmUserAddClass, 
              child: const Text('Add'),
              ),
          ]
        )
      )
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  void _openClassNav() {
    // setState(() {
      // This call to setState tells the Flutter framework that something has
      // changed in this State, which causes it to rerun the build method below
      // so that the display can reflect the updated values. If we changed
      // _counter without calling setState(), then the build method would not be
      // called again, and so nothing would appear to happen.
      // _counter++;
    // });

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => const SecondScreen(title: 'Add a Class'),
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold(
      appBar: AppBar(
        // TRY THIS: Try changing the color here to a specific color (to
        // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
        // change color while the other colors stay the same.
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // Here we take the value from the MyHomePage object that was created by
        // the App.build method, and use it to set our appbar title.
        title: Text(widget.title),
      ),
      body: Center(
        // Center is a layout widget. It takes a single child and positions it
        // in the middle of the parent.
        child: ListView(
          // Column is also a layout widget. It takes a list of children and
          // arranges them vertically. By default, it sizes itself to fit its
          // children horizontally, and tries to be as tall as its parent.
          //
          // Column has various properties to control how it sizes itself and
          // how it positions its children. Here we use mainAxisAlignment to
          // center the children vertically; the main axis here is the vertical
          // axis because Columns are vertical (the cross axis would be
          // horizontal).
          //
          // TRY THIS: Invoke "debug painting" (choose the "Toggle Debug Paint"
          // action in the IDE, or press "p" in the console), to see the
          // wireframe for each widget.
          padding: EdgeInsetsGeometry.all(15),
          children: [
            Text(
              'Welcome!',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            RichText(
              text: TextSpan(
                text: "First, try ",
                style: Theme.of(context).textTheme.bodyLarge,
                children: const <TextSpan>[
                  TextSpan(text: 'adding', style: TextStyle(fontWeight: FontWeight.bold)),
                  TextSpan(text: ' a class!'),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openClassNav,
        isExtended: true,
        child: const Icon(Icons.add),
      ),
    );
  }
}

