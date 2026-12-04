import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'add_todo.dart';
import 'item_card.dart';

class DataMhs extends StatefulWidget {
  const DataMhs({super.key});

  @override
  State<DataMhs> createState() => _DataMhsState();
}

class _DataMhsState extends State<DataMhs> {
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _todoStream;

  @override
  void initState() {
    super.initState();
    _todoStream = FirebaseFirestore.instance.collection('todo').snapshots();
  }

  String _readValue(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value == null) return '-';
    if (value is Timestamp) {
      final date = value.toDate();
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    }
    return value.toString();
  }

  Future<void> _openAddTodo() async {
    final isSaved = await Navigator.pushNamed<bool>(context, 'add_todo');
    if (!mounted) return;
    if (isSaved == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('To-Do berhasil disimpan ke Firebase.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('ToDoList', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF6F35A5),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: _openAddTodo,
          ),
        ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _todoStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 48),
                    const SizedBox(height: 12),
                    const Text('Gagal memuat data To-Do.'),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => setState(() {}),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF6F35A5)),
            );
          }

          final documents = snapshot.data?.docs ?? [];
          if (documents.isEmpty) {
            return const Center(child: Text('Belum ada To-Do.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 90),
            itemCount: documents.length,
            itemBuilder: (context, index) {
              final document = documents[index];
              final data = document.data();
              return ItemCard(
                descTask: _readValue(data, 'desc_task'),
                dateCreate: _readValue(data, 'date_create'),
                dueDate: _readValue(data, 'due_date'),
                priority: _readValue(data, 'priority'),
                documentId: document.id,
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6F35A5),
        foregroundColor: Colors.white,
        onPressed: _openAddTodo,
        child: const Icon(Icons.add),
      ),
    );
  }
}
