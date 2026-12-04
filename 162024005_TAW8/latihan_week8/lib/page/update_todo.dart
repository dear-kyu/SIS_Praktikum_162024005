import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class UpdateTodoScreen extends StatefulWidget {
  const UpdateTodoScreen({
    super.key,
    required this.documentId,
    required this.descTask,
    required this.dateCreate,
    required this.dueDate,
    required this.priority,
  });

  final String documentId;
  final String descTask;
  final String dateCreate;
  final String dueDate;
  final String priority;

  @override
  State<UpdateTodoScreen> createState() => _UpdateTodoScreenState();
}

class _UpdateTodoScreenState extends State<UpdateTodoScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _descController;
  late DateTime _dateCreate;
  late DateTime _dueDate;
  late String _priority;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _descController = TextEditingController(text: widget.descTask);
    _dateCreate = _parseDate(widget.dateCreate);
    _dueDate = _parseDate(widget.dueDate);
    _priority = ['High', 'Medium', 'Low'].contains(widget.priority)
        ? widget.priority
        : 'Medium';
  }

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  DateTime _parseDate(String value) => DateTime.tryParse(value) ?? DateTime.now();

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Future<void> _pickDate({required bool isDueDate}) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: isDueDate ? _dueDate : _dateCreate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (selectedDate == null || !mounted) return;
    setState(() {
      if (isDueDate) {
        _dueDate = selectedDate;
      } else {
        _dateCreate = selectedDate;
      }
    });
  }

  Widget _dateField({
    required String label,
    required DateTime value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_month, color: Color(0xFF6F35A5)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF9674C3)),
          ),
        ),
        child: Text(_formatDate(value)),
      ),
    );
  }

  Future<void> _updateTodo() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isUpdating = true);

    try {
      await FirebaseFirestore.instance
          .collection('todo')
          .doc(widget.documentId)
          .update({
            'desc_task': _descController.text.trim(),
            'date_create': _formatDate(_dateCreate),
            'due_date': _formatDate(_dueDate),
            'priority': _priority,
          });

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui To-Do: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Update ToDo', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF6F35A5),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _descController,
                decoration: InputDecoration(
                  labelText: 'Task Description',
                  prefixIcon: const Icon(Icons.edit_note, color: Color(0xFF6F35A5)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF9674C3)),
                  ),
                ),
                maxLines: 2,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Deskripsi To-Do wajib diisi.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _dateField(
                label: 'Date Create',
                value: _dateCreate,
                onTap: () => _pickDate(isDueDate: false),
              ),
              const SizedBox(height: 16),
              _dateField(
                label: 'Due Date',
                value: _dueDate,
                onTap: () => _pickDate(isDueDate: true),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _priority,
                decoration: InputDecoration(
                  labelText: 'Priority',
                  prefixIcon: const Icon(Icons.flag, color: Color(0xFF6F35A5)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF9674C3)),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'High', child: Text('High')),
                  DropdownMenuItem(value: 'Medium', child: Text('Medium')),
                  DropdownMenuItem(value: 'Low', child: Text('Low')),
                ],
                onChanged: _isUpdating
                    ? null
                    : (value) {
                        if (value != null) setState(() => _priority = value);
                      },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isUpdating ? null : _updateTodo,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6F35A5),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: _isUpdating
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Update ToDo'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
