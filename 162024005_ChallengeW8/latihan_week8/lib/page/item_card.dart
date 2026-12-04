import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ItemCard extends StatelessWidget {
  final String desc_task;
  final String date_create;
  final String due_date;
  final String priority;
  final String documentId;

  const ItemCard(
    this.desc_task,
    this.date_create,
    this.due_date,
    this.priority,
    this.documentId, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    CollectionReference mahasiswa = firestore.collection('todo');

    // Menggunakan MediaQuery untuk responsivitas ukuran
    double screenWidth = MediaQuery.of(context).size.width;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFF6F35A5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Kolom kiri untuk menampilkan deskripsi dan informasi tugas
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Membatasi panjang teks dengan media query agar tidak terlalu panjang
                SizedBox(
                  width: screenWidth * 0.5,
                  child: Text(
                    desc_task,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
                Text(
                  "Date Create: $date_create",
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  "Due Date: $due_date",
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  "Priority: $priority",
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
          // Row untuk tombol Edit dan Delete, agar tombol berada di samping
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Tombol Edit
              SizedBox(
                height: 40,
                width: screenWidth * 0.12,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(
                      0xFF6F35A5,
                    ), // Diperbaiki dari 'primary'
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Center(
                    child: Icon(Icons.edit, color: Colors.white, size: 20),
                  ),
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      'update_mhs',
                      arguments: {
                        'desc_task': desc_task,
                        'date_create': date_create,
                        'due_date': due_date,
                        'priority': priority,
                        'documentId': documentId,
                      },
                    );
                  },
                ),
              ),
              const SizedBox(width: 8), // Jarak antar tombol
              // Tombol Delete
              SizedBox(
                height: 40,
                width: screenWidth * 0.12,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(
                      0xFF6F35A5,
                    ), // Diperbaiki dari 'primary'
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Center(
                    child: Icon(Icons.delete, color: Colors.white, size: 20),
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          title: const Text("Warning"),
                          content: const Text("Remove this data?"),
                          actions: <Widget>[
                            TextButton(
                              child: const Text('CANCEL'),
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                            ),
                            TextButton(
                              child: const Text('REMOVE'),
                              onPressed: () {
                                mahasiswa.doc(documentId).delete();
                                Navigator.of(context).pop();
                              },
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
