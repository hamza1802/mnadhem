import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../providers/category_provider.dart';
import '../theme/color_tokens.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  bool _isIncome = false;
  Category? _editingCategory;
  
  // Minimalist choice of colors
  final List<Color> _availableColors = [
    const Color(0xFF475569), // Slate
    const Color(0xFFDC2626), // Red
    const Color(0xFFD97706), // Amber
    const Color(0xFF059669), // Emerald
    const Color(0xFF2563EB), // Blue
    const Color(0xFF7C3AED), // Purple
    const Color(0xFFDB2777), // Pink
  ];
  late Color _selectedColor;

  // Minimalist standard Icons
  final List<IconData> _availableIcons = [
    Icons.shopping_bag_outlined,
    Icons.restaurant_outlined,
    Icons.home_outlined,
    Icons.directions_car_outlined,
    Icons.movie_outlined,
    Icons.work_outline,
    Icons.wallet_outlined,
    Icons.card_giftcard_outlined,
  ];
  late IconData _selectedIcon;

  @override
  void initState() {
    super.initState();
    _selectedColor = _availableColors.first;
    _selectedIcon = _availableIcons.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _resetForm() {
    setState(() {
      _editingCategory = null;
      _nameController.clear();
      _isIncome = false;
      _selectedColor = _availableColors.first;
      _selectedIcon = _availableIcons.first;
    });
  }

  void _editCategory(Category cat) {
    setState(() {
      _editingCategory = cat;
      _nameController.text = cat.name;
      _isIncome = cat.isIncome;
      // Re-link exact reference if exists, otherwise create new
      _selectedColor = Color(cat.colorVal);
      _selectedIcon = _availableIcons.firstWhere(
        (i) => i.codePoint == cat.iconCode, 
        orElse: () => IconData(cat.iconCode, fontFamily: 'MaterialIcons')
      );
    });
  }

  Future<void> _confirmDelete(BuildContext context, CategoryProvider provider, Category cat) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category?'),
        content: Text('Are you sure you want to delete "${cat.name}"? This will also delete ALL transactions in this category.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: ColorTokens.expense, foregroundColor: Colors.white),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      provider.removeCategory(cat.id!);
      if (_editingCategory?.id == cat.id) {
        _resetForm();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final catProvider = context.watch<CategoryProvider>();

    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Categories', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text('Manage your transaction groups', style: theme.textTheme.bodyMedium),
          const SizedBox(height: 40),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category list
                Expanded(
                  flex: 3,
                  child: Container(
                    decoration: BoxDecoration(
                      color: ColorTokens.surface,
                      border: Border.all(color: ColorTokens.border, width: 1),
                      borderRadius: const BorderRadius.all(Radius.circular(6)),
                    ),
                    padding: const EdgeInsets.all(24),
                    child: catProvider.isLoading
                        ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                        : ListView.separated(
                            itemCount: catProvider.categories.length,
                            separatorBuilder: (context, index) => const Divider(),
                            itemBuilder: (context, index) {
                              final cat = catProvider.categories[index];
                              return ListTile(
                                onTap: () => _editCategory(cat),
                                leading: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: Color(cat.colorVal).withOpacity(0.1),
                                    borderRadius: const BorderRadius.all(Radius.circular(8)),
                                  ),
                                  child: Center(
                                    child: Icon(
                                      IconData(cat.iconCode, fontFamily: 'MaterialIcons'),
                                      size: 18,
                                      color: Color(cat.colorVal),
                                    ),
                                  ),
                                ),
                                title: Text(
                                  cat.name,
                                  style: theme.textTheme.titleMedium?.copyWith(fontSize: 14),
                                ),
                                subtitle: Text(
                                  cat.isIncome ? 'Income' : 'Expense',
                                  style: theme.textTheme.bodyMedium,
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline, size: 18),
                                  onPressed: () => _confirmDelete(context, catProvider, cat),
                                ),
                              );
                            },
                          ),
                  ),
                ),
                const SizedBox(width: 40),
                // Add category form
                Expanded(
                  flex: 2,
                  child: Container(
                    decoration: BoxDecoration(
                      color: ColorTokens.surface,
                      border: Border.all(color: ColorTokens.border, width: 1),
                      borderRadius: const BorderRadius.all(Radius.circular(6)),
                    ),
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(_editingCategory != null ? 'Edit Category' : 'Add Category', style: theme.textTheme.titleMedium),
                              if (_editingCategory != null)
                                TextButton(
                                  onPressed: _resetForm,
                                  child: const Text('Cancel Edit'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          // Name input
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Name',
                              border: OutlineInputBorder(),
                            ),
                            validator: (val) => val == null || val.trim().isEmpty ? 'Enter name' : null,
                          ),
                          const SizedBox(height: 16),
                          // Type choice
                          Row(
                            children: [
                              Expanded(
                                child: ChoiceChip(
                                  label: const Text('Expense'),
                                  selected: !_isIncome,
                                  onSelected: (selected) => setState(() => _isIncome = false),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ChoiceChip(
                                  label: const Text('Income'),
                                  selected: _isIncome,
                                  onSelected: (selected) => setState(() => _isIncome = true),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          // Color Selector
                          Text('Color', style: theme.textTheme.bodyMedium),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _availableColors.map((color) {
                              final isSel = _selectedColor == color;
                              return GestureDetector(
                                onTap: () => setState(() => _selectedColor = color),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                    border: isSel ? Border.all(color: ColorTokens.textMain, width: 2) : null,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 24),
                          // Icon Selector
                          Text('Icon', style: theme.textTheme.bodyMedium),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _availableIcons.map((icon) {
                              final isSel = _selectedIcon == icon;
                              return GestureDetector(
                                onTap: () => setState(() => _selectedIcon = icon),
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: isSel ? ColorTokens.textMain : ColorTokens.border,
                                      width: isSel ? 2 : 1,
                                    ),
                                    borderRadius: const BorderRadius.all(Radius.circular(4)),
                                  ),
                                  child: Icon(icon, size: 16),
                                ),
                              );
                            }).toList(),
                          ),
                          const Spacer(),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () {
                                if (_formKey.currentState!.validate()) {
                                  final cat = Category(
                                    id: _editingCategory?.id,
                                    name: _nameController.text.trim(),
                                    iconCode: _selectedIcon.codePoint,
                                    colorVal: _selectedColor.value,
                                    isIncome: _isIncome,
                                  );
                                  if (_editingCategory != null) {
                                    catProvider.updateCategory(cat);
                                    _resetForm();
                                  } else {
                                    catProvider.addCategory(cat);
                                    _resetForm();
                                  }
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: ColorTokens.primary),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                              child: Text(_editingCategory != null ? 'Update Category' : 'Save Category'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
