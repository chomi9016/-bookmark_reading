import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/library_store.dart';
import 'book_detail_screen.dart';
import 'book_form_screen.dart';
import 'library_tab.dart';
import 'quotes_tab.dart';
import 'stats_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  Future<void> _addBook() async {
    final saved = await Navigator.of(context).push<int>(
      MaterialPageRoute(builder: (_) => const BookFormScreen()),
    );
    if (saved != null && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => BookDetailScreen(bookId: saved)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LibraryStore>();

    Widget body;
    if (!store.loaded) {
      body = const Center(child: CircularProgressIndicator());
    } else if (store.error != null) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(store.error!, textAlign: TextAlign.center),
        ),
      );
    } else {
      body = IndexedStack(
        index: _index,
        children: const [LibraryTab(), QuotesTab(), StatsTab()],
      );
    }

    return Scaffold(
      body: SafeArea(child: body),
      floatingActionButton: _index == 0 && store.loaded
          ? FloatingActionButton(
              onPressed: _addBook,
              tooltip: '책 추가',
              child: const Icon(Icons.add_rounded),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: '서재',
          ),
          NavigationDestination(
            icon: Icon(Icons.format_quote_outlined),
            selectedIcon: Icon(Icons.format_quote_rounded),
            label: '문장',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: '기록',
          ),
        ],
      ),
    );
  }
}
