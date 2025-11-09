import 'package:flutter/material.dart';
import '../models/service_model.dart';
import 'service_management_screen.dart'; // contains ServiceModel - remove if you have a shared model

class EditServiceScreen extends StatefulWidget {
  final ServiceModel? service;
  const EditServiceScreen({super.key, this.service});

  @override
  State<EditServiceScreen> createState() => _EditServiceScreenState();
}

class _EditServiceScreenState extends State<EditServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameC;
  late TextEditingController _descC;

  @override
  void initState() {
    super.initState();
    _nameC = TextEditingController(text: widget.service?.name ?? '');
    _descC = TextEditingController(text: widget.service?.description ?? '');
  }

  @override
  void dispose() {
    _nameC.dispose();
    _descC.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final svc = ServiceModel(
      id: widget.service?.id ?? 'svc${DateTime.now().microsecondsSinceEpoch}',
      name: _nameC.text.trim(),
      description: _descC.text.trim(),
    );
    Navigator.pop(context, svc);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.service != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Service' : 'Add Service')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(controller: _nameC, decoration: const InputDecoration(labelText: 'Name'), validator: (v) => v==null||v.isEmpty ? 'Required' : null),
            const SizedBox(height: 12),
            TextFormField(controller: _descC, decoration: const InputDecoration(labelText: 'Description')),
            const Spacer(),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              onPressed: _save,
              child: const Text('Save'),
            )
          ]),
        ),
      ),
    );
  }
}
