import 'package:flutter/material.dart';
import 'menu_item.dart';
import 'api_service.dart';
import 'detail_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});
  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final ApiService _apiService = ApiService();
  List<MenuItem> _menuItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchMenuItems();
  }
  
  // Simplified Snackbar Utility
  void _showSnackbar(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
      duration: const Duration(seconds: 2),
    ));
  }

  // --- CRUD FUNCTIONS ---

  Future<void> fetchMenuItems() async {
    setState(() => _isLoading = true);
    final items = await _apiService.fetchMenuItems();
    if (!mounted) return;
    setState(() {
      _menuItems = items;
      _isLoading = false;
    });
    // Concise ternary operator for feedback
    _showSnackbar(_menuItems.isNotEmpty ? 'Menu loaded successfully.' : 'Could not load menu items.', isError: _menuItems.isEmpty);
  }

  Future<void> saveMenuItem(MenuItem item, bool isUpdate) async {
    final success = await _apiService.saveMenuItem(item, isUpdate);
    if (success) {
      _showSnackbar('Item ${isUpdate ? 'updated' : 'added'} successfully!');
      fetchMenuItems(); 
      if (mounted) Navigator.of(context).pop(); 
    } else {
      _showSnackbar('Failed to save item.', isError: true);
    }
  }

  Future<void> deleteMenuItem(int id) async {
    final success = await _apiService.deleteMenuItem(id);
    _showSnackbar(success ? 'Item deleted.' : 'Failed to delete item.', isError: !success);
    if (success) fetchMenuItems();
  }

  // --- UI COMPONENTS ---

  // Extracted TextField builder for conciseness
  Widget _buildTextField(TextEditingController controller, String label, {TextInputType type = TextInputType.text}) => TextField(
    controller: controller, 
    decoration: InputDecoration(labelText: label), 
    keyboardType: type,
  );

  void _showFormDialog({MenuItem? item}) {
    final isUpdate = item != null;
    final nameCtrl = TextEditingController(text: item?.name ?? '');
    final descCtrl = TextEditingController(text: item?.description ?? '');
    final priceCtrl = TextEditingController(text: item?.price.toString() ?? '');
    final urlCtrl = TextEditingController(text: item?.imageUrl ?? ''); 

    showDialog(context: context, builder: (ctx) => AlertDialog(
        title: Text(isUpdate ? 'Edit Dish' : 'Add New Dish'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          _buildTextField(nameCtrl, 'Name'),
          _buildTextField(descCtrl, 'Description'),
          _buildTextField(priceCtrl, 'Price (\$)'),
          _buildTextField(urlCtrl, 'Image URL'),
        ].expand((w) => [w, const SizedBox(height: 10)]).toList()..removeLast())), // Concise spacing
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: isUpdate ? Colors.blue.shade600 : Colors.deepOrange),
            onPressed: () => saveMenuItem(MenuItem(
              id: item?.id,
              name: nameCtrl.text,
              description: descCtrl.text,
              price: double.tryParse(priceCtrl.text) ?? 0.0,
              imageUrl: urlCtrl.text.isEmpty ? 'https://placehold.co/100' : urlCtrl.text, 
            ), isUpdate),
            child: Text(isUpdate ? 'Update' : 'Add', style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
        title: const Text('Restaurant Menu', style: TextStyle(color: Colors.white)),
        backgroundColor: Theme.of(context).primaryColor,
        actions: [
          IconButton(onPressed: fetchMenuItems, icon: const Icon(Icons.refresh, color: Colors.white))
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showFormDialog(),
        label: const Text('Add Dish'),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      // Concise body using conditional expressions
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.deepOrange))
          : _menuItems.isEmpty
            ? const Center(child: Text('No items found. Tap "+" to add a dish!', style: TextStyle(fontSize: 16, color: Colors.grey)))
            : ListView.builder(
              itemCount: _menuItems.length,
              itemBuilder: (_, index) => _buildMenuItemCard(_menuItems[index]),
            ),
    );

  Widget _buildMenuItemCard(MenuItem item) {
    final theme = Theme.of(context);
    const actionsSize = 20.0;
    
    // Extracted Action Row for conciseness
    Widget actionButton(IconData icon, Color color, String tooltip, VoidCallback onPressed) => IconButton(
      icon: Icon(icon, color: color, size: actionsSize), 
      onPressed: onPressed, 
      tooltip: tooltip,
    );

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell( 
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(item: item))),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. LEFT SIDE: Image
              ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: Image.network(
                  item.imageUrl,
                  width: 100, height: 100, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 100, height: 100, color: Colors.grey.shade300,
                    child: const Center(child: Icon(Icons.broken_image, size: 40, color: Colors.grey)),
                  ),
                ),
              ),
              const SizedBox(width: 15),

              // 2. RIGHT SIDE: Text and Actions
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title and Price Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text(item.name, style: theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
                        Text('\$${item.price.toStringAsFixed(2)}', style: theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w900, color: theme.colorScheme.primary)),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Description
                    Text(item.description, style: theme.textTheme.bodySmall!.copyWith(color: Colors.grey.shade600), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 8),

                    // Action Buttons (Edit/Delete)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        actionButton(Icons.edit, Colors.blue, 'Edit Item', () => _showFormDialog(item: item)),
                        actionButton(Icons.delete, Colors.red, 'Delete Item', () => deleteMenuItem(item.id!)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}