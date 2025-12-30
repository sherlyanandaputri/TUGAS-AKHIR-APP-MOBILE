import 'package:flutter/material.dart';
import '../models/category_model.dart';

class CategoryProvider with ChangeNotifier {
  // DATA DUMMY KATEGORI
  final List<CategoryModel> _categories = [
    CategoryModel(id: 1, name: "Salary", type: "income"),
    CategoryModel(id: 2, name: "Food", type: "expense"),
    CategoryModel(id: 3, name: "Transport", type: "expense"),
    CategoryModel(id: 4, name: "Gifts", type: "income"),
  ];

  List<CategoryModel> get categories => _categories;
  List<CategoryModel> get incomeCategories =>
      _categories.where((c) => c.type == 'income').toList();
  List<CategoryModel> get expenseCategories =>
      _categories.where((c) => c.type == 'expense').toList();

  // CRUD Dummy
  void addCategory(CategoryModel category) {
    final newId = DateTime.now().millisecondsSinceEpoch;
    _categories.add(
      CategoryModel(id: newId, name: category.name, type: category.type),
    );
    notifyListeners();
  }

  void updateCategory(CategoryModel category) {
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index != -1) {
      _categories[index] = category;
      notifyListeners();
    }
  }

  void deleteCategory(int id) {
    _categories.removeWhere((c) => c.id == id);
    notifyListeners();
  }
}
