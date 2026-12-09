import 'package:flutter/material.dart';

abstract class ItemsRepository {
  Future<List<String>> fetchItems();
}

class FakeItemsRepository implements ItemsRepository {
  bool failNext = true;

  @override
  Future<List<String>> fetchItems() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (failNext) {
      failNext = false;
      throw Exception('No connection');
    }
    return List.generate(20, (i) => 'Item ${i + 1}');
  }
}

void main() {
  runApp(App(repository: FakeItemsRepository()));
}

class App extends StatelessWidget {
  const App({super.key, required this.repository});

  final FakeItemsRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
      home: ItemsScreen(repository: repository),
    );
  }
}

class ItemsScreen extends StatefulWidget {
  const ItemsScreen({super.key, required this.repository});

  final FakeItemsRepository repository;

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen> {
  late Future<List<String>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.repository.fetchItems();
  }

  void _load() {
    setState(() {
      _future = widget.repository.fetchItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Items'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (_) {
              widget.repository.failNext = true;
              _load();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'fail', child: Text('Fail next load')),
            ],
          ),
        ],
      ),
      body: FutureBuilder<List<String>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${snapshot.error}', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _load,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          final items = snapshot.data ?? const <String>[];
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (_, i) => ListTile(title: Text(items[i])),
          );
        },
      ),
    );
  }
}
