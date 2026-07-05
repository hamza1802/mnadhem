import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/category_provider.dart';
import 'providers/transaction_provider.dart';
import 'screens/categories_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/main_layout.dart';
import 'screens/reports_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/add_transaction_dialog.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
      ],
      child: const MnadhemApp(),
    ),
  );
}

class MnadhemApp extends StatelessWidget {
  const MnadhemApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'mnadhem',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const MainNavigationShell(),
    );
  }
}

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().loadCategories();
      context.read<TransactionProvider>().loadTransactions();
    });
  }

  void _showAddTransactionDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => const AddTransactionDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentIndex: _currentIndex,
      onTabSelected: (index) {
        setState(() {
          _currentIndex = index;
        });
      },
      child: _buildScreen(_currentIndex),
    );
  }

  Widget _buildScreen(int index) {
    switch (index) {
      case 0:
        return DashboardScreen(
          key: const ValueKey('dashboard'),
          onAddTransactionPressed: _showAddTransactionDialog,
        );
      case 1:
        return const CategoriesScreen(key: ValueKey('categories'));
      case 2:
        return const ReportsScreen(key: ValueKey('reports'));
      default:
        return DashboardScreen(
          key: const ValueKey('dashboard'),
          onAddTransactionPressed: _showAddTransactionDialog,
        );
    }
  }
}
