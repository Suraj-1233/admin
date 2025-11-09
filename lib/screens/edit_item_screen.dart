import 'package:flutter/material.dart';
import '../models/item_model.dart';
import 'service_management_screen.dart'; // contains ItemModel - remove if you have a shared model

class EditItemScreen extends StatefulWidget {
  final ItemModel? item;
  const EditItemScreen({super.key, this.item});

  @override
  State<EditItemScreen> createState() => _EditItemScreenState();
}

class _EditItemScreenState extends State<EditItemScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameC;
  late TextEditingController _descC;

  @override
  void initState() {
    super.initState();
    _nameC = TextEditingController(text: widget.item?.name ?? '');
    _descC = TextEditingController(text: widget.item?.description ?? '');
  }

  @override
  void dispose() {
    _nameC.dispose();
    _descC.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final it = ItemModel(
      id: widget.item?.id ?? 'it${DateTime.now().microsecondsSinceEpoch}',
      name: _nameC.text.trim(),
      description: _descC.text.trim(),
    );
    Navigator.pop(context, it);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.item != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Item' : 'Add Item')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(controller: _nameC, decoration: const InputDecoration(labelText: 'Name'), validator: (v) => v==null||v.isEmpty ? 'Required' : null),
            const SizedBox(height: 12),
            TextFormField(controller: _descC, decoration: const InputDecoration(labelText: 'Description')),
            const Spacer(),
            ElevatedButton(style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)), onPressed: _save, child: const Text('Save'))
          ]),
        ),
      ),
    );
  }
}
