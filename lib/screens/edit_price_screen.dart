import 'package:flutter/material.dart';
import '../models/item_model.dart';
import '../models/service_model.dart';
import '../models/pricing_model.dart'; // ✅ your real model

class EditPriceScreen extends StatefulWidget {
  final List<ServiceModel> services;
  final List<ItemModel> items;
  final PricingModel? price; // ✅ fixed here

  const EditPriceScreen({
    super.key,
    required this.services,
    required this.items,
    this.price,
  });

  @override
  State<EditPriceScreen> createState() => _EditPriceScreenState();
}

class _EditPriceScreenState extends State<EditPriceScreen> {
  String? _serviceId;
  String? _itemId;
  final TextEditingController _priceC = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    if (widget.price != null) {
      _serviceId = widget.price!.serviceId;
      _itemId = widget.price!.itemId;
      _priceC.text = widget.price!.price.toString();
    } else {
      if (widget.services.isNotEmpty) _serviceId = widget.services.first.id;
      if (widget.items.isNotEmpty) _itemId = widget.items.first.id;
    }
  }

  @override
  void dispose() {
    _priceC.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final p = PricingModel(
      id: widget.price?.id ?? 'p${DateTime.now().microsecondsSinceEpoch}',
      serviceId: _serviceId!,
      itemId: _itemId!,
      price: double.tryParse(_priceC.text.trim()) ?? 0.0,
    );

    Navigator.pop(context, p);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.price != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Price' : 'Add Price')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                value: _serviceId,
                decoration: const InputDecoration(labelText: 'Service'),
                items: widget.services
                    .map((s) => DropdownMenuItem(
                    value: s.id, child: Text(s.name)))
                    .toList(),
                onChanged: (v) => setState(() => _serviceId = v),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _itemId,
                decoration: const InputDecoration(labelText: 'Item'),
                items: widget.items
                    .map((i) =>
                    DropdownMenuItem(value: i.id, child: Text(i.name)))
                    .toList(),
                onChanged: (v) => setState(() => _itemId = v),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priceC,
                decoration: const InputDecoration(labelText: 'Price (₹)'),
                keyboardType: TextInputType.number,
                validator: (v) =>
                v == null || v.isEmpty ? 'Required' : null,
              ),
              const Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: _save,
                child: const Text('Save'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
