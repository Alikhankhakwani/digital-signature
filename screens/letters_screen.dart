import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/letter.dart'; // Make sure this model exists

class LettersScreen extends StatefulWidget {
  final String token;

  const LettersScreen({required this.token, super.key});

  @override
  State<LettersScreen> createState() => _LettersScreenState();
}

class _LettersScreenState extends State<LettersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Initialize all futures immediately with empty list → prevents LateInitializationError
  late Future<List<Letter>> _signedFuture = Future.value([]);
  late Future<List<Letter>> _pendingFuture = Future.value([]);
  late Future<List<Letter>> _notSignedFuture = Future.value([]);

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 3, vsync: this);

    // Load data for the initial tab (Signed - index 0)
    _loadDataForCurrentTab();

    // Reload data when user switches tabs
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        _loadDataForCurrentTab();
      }
    });
  }

  void _loadDataForCurrentTab() {
    final index = _tabController.index;

    // Update the corresponding future and trigger rebuild
    setState(() {
      switch (index) {
        case 0:
          _signedFuture = ApiService().fetchLetters(
            widget.token,
            status: 'signed',
          );
          break;
        case 1:
          _pendingFuture = ApiService().fetchLetters(
            widget.token,
            status: 'pending',
          );
          break;
        case 2:
          _notSignedFuture = ApiService().fetchLetters(
            widget.token,
            status: 'not_signed',
          );
          break;
      }
    });
  }

  Future<void> _refreshCurrentTab() async {
    _loadDataForCurrentTab();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Letters'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Signed'),
            Tab(text: 'Pending'),
            Tab(text: 'Not Signed'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Signed tab
          RefreshIndicator(
            onRefresh: _refreshCurrentTab,
            child: FutureBuilder<List<Letter>>(
              future: _signedFuture,
              builder: (context, snapshot) => _buildTabContent(snapshot),
            ),
          ),

          // Pending tab
          RefreshIndicator(
            onRefresh: _refreshCurrentTab,
            child: FutureBuilder<List<Letter>>(
              future: _pendingFuture,
              builder: (context, snapshot) => _buildTabContent(snapshot),
            ),
          ),

          // Not Signed tab
          RefreshIndicator(
            onRefresh: _refreshCurrentTab,
            child: FutureBuilder<List<Letter>>(
              future: _notSignedFuture,
              builder: (context, snapshot) => _buildTabContent(snapshot),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent(AsyncSnapshot<List<Letter>> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }

    if (snapshot.hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'Error loading letters\n${snapshot.error}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red),
          ),
        ),
      );
    }

    final letters = snapshot.data ?? [];

    if (letters.isEmpty) {
      return const Center(child: Text('No letters found in this category'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: letters.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (context, index) {
        final letter = letters[index];
        return ListTile(
          leading: _getStatusIcon(letter.status),
          title: Text(letter.subject ?? 'No subject'),
          subtitle: Text(
            letter.body?.substring(0, letter.body!.length.clamp(0, 100)) ?? '',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Text(
            letter.date ?? '',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          onTap: () {
            // TODO: Open letter detail / preview
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Tapped: ${letter.subject}')),
            );
          },
        );
      },
    );
  }

  Widget? _getStatusIcon(String? status) {
    switch (status?.toLowerCase()) {
      case 'signed':
        return const Icon(Icons.check_circle, color: Colors.green);
      case 'pending':
        return const Icon(Icons.hourglass_bottom, color: Colors.orange);
      case 'not_signed':
        return const Icon(Icons.cancel, color: Colors.red);
      default:
        return null;
    }
  }
}
