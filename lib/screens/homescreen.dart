import 'package:flutter/material.dart';
import 'package:flutter_application_2_02_12/model/note.dart';
import 'package:realm/realm.dart';
import 'package:intl/intl.dart';

class Homescreen extends StatefulWidget {
  const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  final titleCtrl = TextEditingController();
  final contentCtrl = TextEditingController();

  late Realm realm;
  late RealmResults<Note> notes;

  @override
  void initState() {
    super.initState();
    final config = Configuration.local([Note.schema]);
    realm = Realm(config);
    notes = realm.all<Note>();
  }

  void addNote() {
    if (titleCtrl.text.isEmpty || contentCtrl.text.isEmpty) return;

    realm.write(() {
      realm.add(
        Note(
          titleCtrl.text,
          contentCtrl.text,
          DateTime.now(),
        ),
      );
    });

    titleCtrl.clear();
    contentCtrl.clear();
    setState(() {});
  }

  void editNote(Note note) {
    if (titleCtrl.text.isEmpty || contentCtrl.text.isEmpty) return;

    realm.write(() {
      note.title = titleCtrl.text;
      note.content = contentCtrl.text;
      note.date = DateTime.now();
    });

    titleCtrl.clear();
    contentCtrl.clear();
    setState(() {});
  }

  void deleteNote(Note note) {
    realm.write(() {
      realm.delete(note);
    });
    setState(() {});
  }

  @override
  void dispose() {
    titleCtrl.dispose();
    contentCtrl.dispose();
    realm.close();
    super.dispose();
  }

  void showAddDialog() {
    titleCtrl.clear();
    contentCtrl.clear();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text("Add Note"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  labelText: "Title",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 15),
              TextField(
                controller: contentCtrl,
                decoration: InputDecoration(
                  labelText: "Content",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      addNote();
                      Navigator.pop(context);
                    },
                    child: Text("ADD"),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text("CANCEL"),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void showEditDialog(Note note) {
    titleCtrl.text = note.title;
    contentCtrl.text = note.content;

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text("Edit Note"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  labelText: "Title",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 15),
              TextField(
                controller: contentCtrl,
                decoration: InputDecoration(
                  labelText: "Content",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      editNote(note);
                      Navigator.pop(context);
                    },
                    child: Text("SAVE"),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text("CANCEL"),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Notes',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.deepPurpleAccent,
        actions: [
          IconButton(
            onPressed: showAddDialog,
            icon: Icon(Icons.add, color: Colors.white, size: 30),
          ),
        ],
      ),
      body: SafeArea(
        child: notes.isEmpty
            ? Center(
                child: Text(
                  "No notes yet",
                  style: TextStyle(fontSize: 16),
                ),
              )
            : ListView.builder(
                itemCount: notes.length,
                itemBuilder: (context, index) {
                  final note = notes[index];

                  return Dismissible(
                    key: ValueKey(index),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: EdgeInsets.only(right: 20),
                      color: Colors.red,
                      child: Icon(Icons.delete, color: Colors.white),
                    ),
                    onDismissed: (direction) {
                      deleteNote(note);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Note deleted")),
                      );
                    },
                    child: Card(
                      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        onTap: () => showEditDialog(note), // EDIT on tap
                        title: Text(note.title),
                        subtitle: Text(note.content),
                        trailing: Text(
                          DateFormat('MM/dd/yyyy').format(note.date),
                          textAlign: TextAlign.right,
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
