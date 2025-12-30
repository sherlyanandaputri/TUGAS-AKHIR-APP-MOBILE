import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';
import 'category_form_screen.dart';

class ManageCategoriesScreen extends StatelessWidget {
  const ManageCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Income dan Expense
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            "Manage Categories",
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          ),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Income"),
              Tab(text: "Expense"),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                // Navigasi ke Form Tambah Kategori
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CategoryFormScreen()),
                );
              },
            ),
          ],
        ),
        body: TabBarView(
          children: [
            // Memanggil fungsi helper (static)
            _buildCategoryList(context, 'income'),
            _buildCategoryList(context, 'expense'),
          ],
        ),
      ),
    );
  }

  // --- PERBAIKAN: Fungsi helper ini diubah menjadi STATIC ---
  static Widget _buildCategoryList(BuildContext context, String type) {
    return Consumer<CategoryProvider>(
      builder: (context, provider, child) {
        final list = type == 'income'
            ? provider.incomeCategories
            : provider.expenseCategories;

        if (list.isEmpty) {
          return Center(
            child: Text(
              "No $type categories found. Add one!",
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          itemCount: list.length,
          itemBuilder: (context, index) {
            final category = list[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: ListTile(
                leading: Icon(
                  type == 'income' ? Icons.arrow_downward : Icons.arrow_upward,
                  color: type == 'income' ? Colors.green : Colors.red,
                ),
                title: Text(category.name),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Tombol Edit
                    IconButton(
                      icon: const Icon(Icons.edit, size: 20),
                      onPressed: () {
                        // Navigasi ke Form Edit Kategori
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                CategoryFormScreen(category: category),
                          ),
                        );
                      },
                    ),
                    // Tombol Delete
                    IconButton(
                      icon: const Icon(
                        Icons.delete,
                        size: 20,
                        color: Colors.red,
                      ),
                      onPressed: () => provider.deleteCategory(category.id),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
