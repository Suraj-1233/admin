import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/service_management_provider.dart';
import '../models/service_model.dart';
import '../models/item_model.dart';
import '../models/pricing_model.dart';
import 'edit_service_screen.dart';
import 'edit_item_screen.dart';
import 'edit_price_screen.dart';

class ServiceManagementScreen extends StatefulWidget {
  const ServiceManagementScreen({super.key});

  @override
  State<ServiceManagementScreen> createState() => _ServiceManagementScreenState();
}

class _ServiceManagementScreenState extends State<ServiceManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      Provider.of<ServiceManagementProvider>(context, listen: false).loadAll();
      _loaded = true;
    }
  }

  Future<void> _addService() async {
    final provider = Provider.of<ServiceManagementProvider>(context, listen: false);
    final res = await Navigator.push<ServiceModel?>(context, MaterialPageRoute(builder: (_) => EditServiceScreen()));
    if (res != null) {
      final ok = await provider.addService(res);
      if (!ok) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to add service')));
    }
  }

  Future<void> _editService(ServiceModel s) async {
    final provider = Provider.of<ServiceManagementProvider>(context, listen: false);
    final res = await Navigator.push<ServiceModel?>(context, MaterialPageRoute(builder: (_) => EditServiceScreen(service: s)));
    if (res != null) {
      final ok = await provider.updateService(res);
      if (!ok) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to update service')));
    }
  }

  Future<void> _deleteService(String id) async {
    final provider = Provider.of<ServiceManagementProvider>(context, listen: false);
    final ok = await provider.deleteService(id);
    if (!ok) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to delete service')));
  }

  // Items & Pricing functions similar — using provider
  Future<void> _addItem() async {
    final provider = Provider.of<ServiceManagementProvider>(context, listen: false);
    final res = await Navigator.push<ItemModel?>(context, MaterialPageRoute(builder: (_) => EditItemScreen()));
    if (res != null) {
      final ok = await provider.addItem(res);
      if (!ok) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to add item')));
    }
  }

  Future<void> _editItem(ItemModel it) async {
    final provider = Provider.of<ServiceManagementProvider>(context, listen: false);
    final res = await Navigator.push<ItemModel?>(context, MaterialPageRoute(builder: (_) => EditItemScreen(item: it)));
    if (res != null) {
      final ok = await provider.updateItem(res);
      if (!ok) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to update item')));
    }
  }

  Future<void> _deleteItem(String id) async {
    final provider = Provider.of<ServiceManagementProvider>(context, listen: false);
    final ok = await provider.deleteItem(id);
    if (!ok) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to delete item')));
  }

  Future<void> _addPrice() async {
    final provider = Provider.of<ServiceManagementProvider>(context, listen: false);
    final res = await Navigator.push<PricingModel?>(context, MaterialPageRoute(builder: (_) => EditPriceScreen(services: provider.services, items: provider.items)));
    if (res != null) {
      final ok = await provider.addPricing(res);
      if (!ok) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to add price')));
    }
  }

  Future<void> _editPrice(PricingModel p) async {
    final provider = Provider.of<ServiceManagementProvider>(context, listen: false);
    final res = await Navigator.push<PricingModel?>(context, MaterialPageRoute(builder: (_) => EditPriceScreen(services: provider.services, items: provider.items, price: p)));
    if (res != null) {
      final ok = await provider.updatePricing(res.id, res);
      if (!ok) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to update price')));
    }
  }

  Future<void> _deletePrice(String id) async {
    final provider = Provider.of<ServiceManagementProvider>(context, listen: false);
    final ok = await provider.deletePricing(id);
    if (!ok) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to delete price')));
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ServiceManagementProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Management'),
        bottom: TabBar(controller: _tabController, tabs: const [Tab(text: 'Services'), Tab(text: 'Items'), Tab(text: 'Pricing')]),
      ),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
        controller: _tabController,
        children: [
          // Services list
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              Align(alignment: Alignment.centerRight, child: ElevatedButton.icon(icon: const Icon(Icons.add), label: const Text('Add Service'), onPressed: _addService)),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: provider.services.length,
                  itemBuilder: (c, i) {
                    final s = provider.services[i];
                    return Card(
                      child: ListTile(
                        title: Text(s.name),
                        subtitle: Text(s.description),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(icon: const Icon(Icons.edit), onPressed: () => _editService(s)),
                          IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteService(s.id)),
                        ]),
                      ),
                    );
                  },
                ),
              )
            ]),
          ),

          // Items list
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              Align(alignment: Alignment.centerRight, child: ElevatedButton.icon(icon: const Icon(Icons.add), label: const Text('Add Item'), onPressed: _addItem)),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: provider.items.length,
                  itemBuilder: (c, i) {
                    final it = provider.items[i];
                    return Card(
                      child: ListTile(
                        title: Text(it.name),
                        subtitle: Text(it.description),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(icon: const Icon(Icons.edit), onPressed: () => _editItem(it)),
                          IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteItem(it.id)),
                        ]),
                      ),
                    );
                  },
                ),
              )
            ]),
          ),

          // Pricing list
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              Align(alignment: Alignment.centerRight, child: ElevatedButton.icon(icon: const Icon(Icons.add), label: const Text('Add Price'), onPressed: _addPrice)),
              const SizedBox(height: 12),
              Expanded(
                child: provider.pricing.isEmpty
                    ? const Center(child: Text('No pricing yet'))
                    : ListView.builder(
                  itemCount: provider.pricing.length,
                  itemBuilder: (c, i) {
                    final p = provider.pricing[i];
                    final sName = provider.services.firstWhere((s) => s.id == p.serviceId, orElse: () => ServiceModel(id: '', name: 'Unknown', description: '')).name;
                    final iName = provider.items.firstWhere((it) => it.id == p.itemId, orElse: () => ItemModel(id: '', name: 'Unknown', description: '')).name;
                    return Card(
                      child: ListTile(
                        title: Text('$sName • $iName'),
                        subtitle: Text('Price: ₹${p.price.toStringAsFixed(2)}'),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(icon: const Icon(Icons.edit), onPressed: () => _editPrice(p)),
                          IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deletePrice(p.id)),
                        ]),
                      ),
                    );
                  },
                ),
              )
            ]),
          ),
        ],
      ),
    );
  }
}
