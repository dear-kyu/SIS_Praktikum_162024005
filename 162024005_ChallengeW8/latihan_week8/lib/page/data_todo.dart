import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:latihan_week8/page/item_card.dart';

class DataMhs extends StatefulWidget {
  const DataMhs({super.key});

  @override
  State<DataMhs> createState() => _DataMhsState();
}

class _DataMhsState extends State<DataMhs> {
  late Stream<QuerySnapshot<Map<String, dynamic>>> _todoStream;

  @override
  void initState() {
    super.initState();
    _loadTodo();
  }

  // Mengambil data dari koleksi todo Firestore
  void _loadTodo() {
    _todoStream = FirebaseFirestore.instance.collection('todo').snapshots();
  }

  // Mengubah data Firestore menjadi String
  String _getValue(Map<String, dynamic> data, String key) {
    final value = data[key];

    if (value == null) {
      return 'N/A';
    }

    if (value is Timestamp) {
      return value.toDate().toLocal().toString().split('.').first;
    }

    return value.toString();
  }

  // Tampilan ketika terjadi error
  Widget _errorView(Object error) {
    debugPrint('Firestore Error: $error');

    String errorMessage = error.toString();

    if (error is FirebaseException) {
      errorMessage =
          'Kode Error: ${error.code}\n\n'
          '${error.message ?? 'Tidak ada keterangan error.'}';
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 55),
            const SizedBox(height: 16),
            const Text(
              'Gagal Memuat Data',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _loadTodo();
                });
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6F35A5),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Tampilan ketika data masih dimuat
  Widget _loadingView() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Color(0xFF6F35A5)),
          SizedBox(height: 16),
          Text(
            'Memuat data To-Do...',
            style: TextStyle(color: Color(0xFF6F35A5), fontSize: 14),
          ),
        ],
      ),
    );
  }

  // Tampilan ketika koleksi masih kosong
  Widget _emptyView() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 60, color: Colors.grey),
          SizedBox(height: 12),
          Text(
            'Belum ada data To-Do',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text('To-Do-List', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF6F35A5),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              setState(() {
                _loadTodo();
              });
            },
          ),
        ],
      ),

      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _todoStream,
        builder: (context, snapshot) {
          // 1. Jika terjadi error
          if (snapshot.hasError) {
            return _errorView(snapshot.error!);
          }

          // 2. Jika masih mengambil data
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _loadingView();
          }

          // 3. Mengambil dokumen dari Firestore
          final documents = snapshot.data?.docs ?? [];

          // 4. Jika belum ada data
          if (documents.isEmpty) {
            return _emptyView();
          }

          // 5. Jika data berhasil ditemukan
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            itemCount: documents.length,
            itemBuilder: (context, index) {
              final document = documents[index];
              final data = document.data();

              return ItemCard(
                _getValue(data, 'desc_task'),
                _getValue(data, 'date_create'),
                _getValue(data, 'due_date'),
                _getValue(data, 'priority'),
                document.id,
              );
            },
          );
        },
      ),
    );
  }
}
