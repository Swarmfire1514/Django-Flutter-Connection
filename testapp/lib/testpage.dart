import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class Item {
  final int id;
  final String name;

  Item({required this.id, required this.name});

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(id: json['id'], name: json['name']);
  }
}

class ItemList extends StatefulWidget {
  const ItemList({super.key});

  @override
  State<ItemList> createState() => __ItemListState();
}

class __ItemListState extends State<ItemList> {
  List<Item> items = [];
  bool isLoading = false;

  String baseUrl = dotenv.env['baseUrl'] ?? '';

  // Fetch items from backend
  Future<void> fetchItems() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/"));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        setState(() {
          items = data.map((json) => Item.fromJson(json)).toList();
        });
      } else {
        throw Exception("Failed to load items");
      }
    } catch (e) {
      print("Error fetching items: $e");
    }
  }

  // Add new item
  Future<void> addItem(String name) async {
    final response = await http.post(
      Uri.parse("$baseUrl/addData/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"name": name}),
    );

    if (response.statusCode == 200) {
      fetchItems();
    } else {
      throw Exception("Failed to add item.");
    }
  }

  // Delete item
  Future<void> deleteItem(int id) async {
    final response = await http.post(
      Uri.parse("$baseUrl/delData/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"id": id}),
    );

    if (response.statusCode == 200) {
      fetchItems();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to delete item")));
    }
  }

  // Edit item
  Future<void> editItem(int id, String newName) async {
    final response = await http.post(
      Uri.parse("$baseUrl/editData/$id/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"name": newName}),
    );

    if (response.statusCode == 200) {
      fetchItems();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to edit item")));
    }
  }

  // Show dialog to add new item
  void _showAddItemDialog() {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text("Add Item"),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(hintText: "Enter item name"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  addItem(controller.text);
                }
                Navigator.pop(context);
              },
              child: Text("Add"),
            ),
          ],
        );
      },
    );
  }

  // Show dialog to edit existing item
  void _showEditItemDialog(Item item) {
    final TextEditingController controller = TextEditingController(
      text: item.name,
    );

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text("Edit Item"),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(hintText: "Enter new name"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  editItem(item.id, controller.text);
                }
                Navigator.pop(context);
              },
              child: Text("Save"),
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    fetchItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Items"),
        actions: [IconButton(onPressed: fetchItems, icon: Icon(Icons.refresh))],
      ),
      body: RefreshIndicator(
        onRefresh: fetchItems,
        child: ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return ListTile(
              title: Text(item.name),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _showEditItemDialog(item),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () => deleteItem(item.id),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddItemDialog,
        child: Icon(Icons.add),
      ),
    );
  }
}
