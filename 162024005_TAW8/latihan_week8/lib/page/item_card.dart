import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ItemCard extends StatefulWidget {
  const ItemCard({
    super.key,
    required this.descTask,
    required this.dateCreate,
    required this.dueDate,
    required this.priority,
    required this.documentId,
  });

  final String descTask;
  final String dateCreate;
  final String dueDate;
  final String priority;
  final String documentId;

  @override
  State<ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends State<ItemCard> {
  bool _isDeleting = false;

  Future<void> _openUpdatePage() async {
    final isUpdated = await Navigator.pushNamed<bool>(
      context,
      'update_todo',
      arguments: {
        'desc_task': widget.descTask,
        'date_create': widget.dateCreate,
        'due_date': widget.dueDate,
        'priority': widget.priority,
        'documentId': widget.documentId,
      },
    );

    if (!mounted) return;
    if (isUpdated == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('To-Do berhasil diperbarui.')),
      );
    }
  }

  Future<void> _deleteTodo() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Warning'),
        content: const Text('Remove this data?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('REMOVE'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _isDeleting = true);

    try {
      await FirebaseFirestore.instance
          .collection('todo')
          .doc(widget.documentId)
          .delete();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('To-Do berhasil dihapus.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus To-Do: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFF6F35A5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.descTask,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text('Date Create: ${widget.dateCreate}'),
                Text('Due Date: ${widget.dueDate}'),
                Text('Priority: ${widget.priority}'),
              ],
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 38,
            height: 40,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6F35A5),
                foregroundColor: Colors.white,
                padding: EdgeInsets.zero,
              ),
              onPressed: _isDeleting ? null : _openUpdatePage,
              child: const Icon(Icons.edit, size: 18),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 38,
            height: 40,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6F35A5),
                foregroundColor: Colors.white,
                padding: EdgeInsets.zero,
              ),
              onPressed: _isDeleting ? null : _deleteTodo,
              child: _isDeleting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.delete, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}
