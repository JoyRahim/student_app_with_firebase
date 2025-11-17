import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final List<Student> _studentList = [];
  bool _inProgress = false;

  @override
  void initState() {
    super.initState();
    //_getAllStudents();
  }

  Future<void> _getAllStudents() async {
    _inProgress = true;
    setState(() {});
    _studentList.clear();
    final snapshots = await FirebaseFirestore.instance.collection('students').get();
    for (QueryDocumentSnapshot<Map<String, dynamic>> doc in snapshots.docs) {
      _studentList.add(Student(id: doc.id, name: doc.get('name'), rollNumber: doc.get('rollNumber'), course: doc.get('course')));
    }
    _inProgress = false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Theme.of(context).colorScheme.inversePrimary, title: Text(widget.title)),
      body: Center(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('students').snapshots(),
          builder: (context, snapshots) {
            if (snapshots.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
            if (snapshots.hasError) {
              return Center(child: Text(snapshots.error.toString()));
            }
            if (!snapshots.hasData) {
              return Center(child: Text('No data found'));
            }

            final studentList = snapshots.data!.docs;
            return ListView.builder(
              itemCount: studentList.length,
              itemBuilder: (context, index) {
                final student = studentList[index];
                return ListTile(
                  leading: CircleAvatar(backgroundColor: Colors.grey, radius: 20),
                  title: Text(student['name']),
                  subtitle: Text('Course: ${student['course']}'),
                  trailing: Text(student['rollNumber'].toString()),
                );
              },
            );
          },
        ),
      ),
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () {},
      //   tooltip: 'Add',
      //   child: const Icon(Icons.add),
      // ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}

class Student {
  final String id;
  final String name;
  final int rollNumber;
  final String course;

  Student({required this.id, required this.name, required this.rollNumber, required this.course});
}
