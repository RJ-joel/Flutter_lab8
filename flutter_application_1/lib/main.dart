import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    title: "Library Book Search System",
    home: BookSearchScreen(),
  ));
}

class BookSearchScreen extends StatefulWidget {
  const BookSearchScreen({super.key});

  @override
  State<BookSearchScreen> createState() => _BookSearchScreenState();
}

class _BookSearchScreenState extends State<BookSearchScreen> {
  final TextEditingController _titleController = TextEditingController();
  String _statusMessage = "";
  Map<String, dynamic>? _bookData;

  Future<void> _searchBook() async {
    final title = _titleController.text.trim();

    if (title.isEmpty) {
      setState(() {
        _statusMessage = "Please enter a book title.";
        _bookData = null;
      });
      return;
    }

    final querySnapshot = await FirebaseFirestore.instance
        .collection('books')
        .where('title', isEqualTo: title)
        .get();

    if (querySnapshot.docs.isEmpty) {
      setState(() {
        _statusMessage = "Book not found";
        _bookData = null;
      });
    } else {
      final book = querySnapshot.docs.first.data();
      setState(() {
        _statusMessage = "";
        _bookData = book;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Library Book Search System"),
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: "Enter Book Title",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _searchBook,
              child: const Text("Search"),
            ),
            const SizedBox(height: 20),
            if (_statusMessage.isNotEmpty)
              Text(
                _statusMessage,
                style: const TextStyle(color: Colors.red, fontSize: 16),
              ),
            if (_bookData != null) ...[
              SizedBox(
                width: double.infinity,
                child: Card(
                  margin: const EdgeInsets.only(top: 20),
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Title: ${_bookData!['title']}",
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        Text("Author: ${_bookData!['author']}"),
                        Text("Copies Available: ${_bookData!['copies']}"),
                        if ((_bookData!['copies'] ?? 0) == 0)
                          const Text(
                            "Not Available – All Copies Issued",
                            style:
                                TextStyle(color: Colors.red, fontSize: 16),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
