import 'package:flutter/material.dart';

// A simple data model for a sign language dictionary entry.
class SignEntry {
  final String name;
  final String imagePath;
  final String category;

  const SignEntry({
    required this.name,
    required this.imagePath,
    required this.category,
  });
}

// The main widget for the dictionary screen.
class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key});

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  // A static list of all dictionary entries.
  // In a real app, this data would come from a database or API.
  static final List<SignEntry> _allEntries = [
    SignEntry(
        name: 'A',
        imagePath: 'assets/images/signs/A.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'B',
        imagePath: 'assets/images/signs/B.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'C',
        imagePath: 'assets/images/signs/C.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'D',
        imagePath: 'assets/images/signs/D.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'E',
        imagePath: 'assets/images/signs/E.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'F',
        imagePath: 'assets/images/signs/F.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'G',
        imagePath: 'assets/images/signs/G.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'H',
        imagePath: 'assets/images/signs/H.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'I',
        imagePath: 'assets/images/signs/I.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'J',
        imagePath: 'assets/images/signs/J.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'K',
        imagePath: 'assets/images/signs/K.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'L',
        imagePath: 'assets/images/signs/L.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'M',
        imagePath: 'assets/images/signs/M.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'N',
        imagePath: 'assets/images/signs/N.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'O',
        imagePath: 'assets/images/signs/O.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'P',
        imagePath: 'assets/images/signs/P.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'Q',
        imagePath: 'assets/images/signs/Q.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'R',
        imagePath: 'assets/images/signs/R.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'S',
        imagePath: 'assets/images/signs/S.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'T',
        imagePath: 'assets/images/signs/T.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'U',
        imagePath: 'assets/images/signs/U.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'V',
        imagePath: 'assets/images/signs/V.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'W',
        imagePath: 'assets/images/signs/W.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'X',
        imagePath: 'assets/images/signs/X.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'Y',
        imagePath: 'assets/images/signs/Y.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'Z',
        imagePath: 'assets/images/signs/Z.png',
        category: 'Alphabet'),
    SignEntry(
        name: 'ONE',
        imagePath: 'assets/images/signs/1.png',
        category: 'Numbers'),
    SignEntry(
        name: 'TWO',
        imagePath: 'assets/images/signs/2.png',
        category: 'Numbers'),
    SignEntry(
        name: 'THREE',
        imagePath: 'assets/images/signs/3.png',
        category: 'Numbers'),
    SignEntry(
        name: 'FOUR',
        imagePath: 'assets/images/signs/4.png',
        category: 'Numbers'),
    SignEntry(
        name: 'FIVE',
        imagePath: 'assets/images/signs/5.png',
        category: 'Numbers'),
    SignEntry(
        name: 'SIX',
        imagePath: 'assets/images/signs/6.png',
        category: 'Numbers'),
    SignEntry(
        name: 'SEVEN',
        imagePath: 'assets/images/signs/7.png',
        category: 'Numbers'),
    SignEntry(
        name: 'EIGHT',
        imagePath: 'assets/images/signs/8.png',
        category: 'Numbers'),
    SignEntry(
        name: 'NINE',
        imagePath: 'assets/images/signs/9.png',
        category: 'Numbers'),
    SignEntry(
        name: 'TEN',
        imagePath: 'assets/images/signs/10.png',
        category: 'Numbers'),
  ];

  // The list of entries currently being displayed (after filtering).
  List<SignEntry> _filteredEntries = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Initially, show all entries.
    _filteredEntries = _allEntries;
    _searchController.addListener(_filterEntries);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterEntries);
    _searchController.dispose();
    super.dispose();
  }

  // This method filters the list based on the search query.
  void _filterEntries() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredEntries = _allEntries;
      } else {
        _filteredEntries = _allEntries.where((entry) {
          final nameMatches = entry.name.toLowerCase().contains(query);
          final categoryMatches = entry.category.toLowerCase().contains(query);
          return nameMatches || categoryMatches;
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FSL Dictionary'),
      ),
      body: Column(
        children: [
          // The search bar.
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search for a sign (e.g., "Hello" or "Alphabet")',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
            ),
          ),
          // The list of dictionary entries.
          Expanded(
            child: ListView.builder(
              itemCount: _filteredEntries.length,
              itemBuilder: (context, index) {
                final entry = _filteredEntries[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 6.0),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12.0),
                    leading: Image.asset(
                      entry.imagePath,
                      width: 50,
                      height: 50,
                      // A fallback in case the image doesn't load
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.image_not_supported, size: 50);
                      },
                    ),
                    title: Text(
                      entry.name,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(entry.category),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
