import 'package:flutter/material.dart';
import 'contact.dart';
import 'contact_form_screen.dart';
import 'database_helper.dart';

void main() {
  runApp(const ContactManagementApp());
}

class ContactManagementApp extends StatelessWidget {
  const ContactManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Contact Manager',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5B5BD6)),
        scaffoldBackgroundColor: const Color(0xFFF8F9FC),
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Contact> _contacts = [];
  String _searchText = '';
  bool _showFavoritesOnly = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    final contacts = await DatabaseHelper.instance.getContacts();

    if (!mounted) return;
    setState(() {
      _contacts = contacts;
      _isLoading = false;
    });
  }

  List<Contact> get _visibleContacts {
    return _contacts.where((contact) {
      final matchesName =
          contact.name.toLowerCase().contains(_searchText.toLowerCase());
      final matchesFavorite =
          !_showFavoritesOnly || contact.isFavorite == 1;

      return matchesName && matchesFavorite;
    }).toList();
  }

  Future<void> _openContactForm({Contact? contact}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ContactFormScreen(contact: contact),
      ),
    );

    if (result == true) {
      _loadContacts();
    }
  }

  Future<void> _deleteContact(Contact contact) async {
    await DatabaseHelper.instance.deleteContact(contact.id!);
    _loadContacts();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${contact.name} deleted')),
    );
  }

  Future<void> _toggleFavorite(Contact contact) async {
    await DatabaseHelper.instance.changeFavorite(contact);
    _loadContacts();
  }

  void _confirmDelete(Contact contact) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Contact?'),
          content: Text('Do you want to delete ${contact.name}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _deleteContact(contact);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  Color _avatarColor(String name) {
    final colors = [
      const Color(0xFFE7E9FF),
      const Color(0xFFFFE9E2),
      const Color(0xFFE1F5EC),
      const Color(0xFFFFF2D9),
      const Color(0xFFF1E5FA),
    ];

    return colors[name.isEmpty ? 0 : name.codeUnitAt(0) % colors.length];
  }

  Widget _contactCard(Contact contact) {
    final firstLetter =
        contact.name.isEmpty ? '?' : contact.name[0].toUpperCase();

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFEEF0F5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: _avatarColor(contact.name),
              child: Text(
                firstLetter,
                style: const TextStyle(
                  color: Color(0xFF34365A),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF20243A),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    contact.phone,
                    style: const TextStyle(
                      color: Color(0xFF777B8B),
                      fontSize: 13,
                    ),
                  ),
                  if (contact.email.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      contact.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF999CAB),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: Color(0xFF777B8B)),
              onSelected: (value) {
                if (value == 'edit') {
                  _openContactForm(contact: contact);
                } else if (value == 'delete') {
                  _confirmDelete(contact);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
            IconButton(
              tooltip: 'Favorite',
              onPressed: () => _toggleFavorite(contact),
              icon: Icon(
                contact.isFavorite == 1
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: contact.isFavorite == 1
                    ? Colors.pink
                    : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleContacts = _visibleContacts;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FC),
        title: const Text(
          'My Contacts',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF20243A),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Show favorites only',
            onPressed: () {
              setState(() {
                _showFavoritesOnly = !_showFavoritesOnly;
              });
            },
            icon: Icon(
              _showFavoritesOnly ? Icons.favorite : Icons.favorite_border,
              color: const Color(0xFF5B5BD6),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _showFavoritesOnly
                        ? 'Your favorite people'
                        : 'Keep everyone in one place',
                    style: const TextStyle(
                      color: Color(0xFF777B8B),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    onChanged: (value) {
                      setState(() {
                        _searchText = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search by name...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 15),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(color: Color(0xFFEEF0F5)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(color: Color(0xFFEEF0F5)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _showFavoritesOnly ? 'Favorites' : 'All Contacts',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF20243A),
                        ),
                      ),
                      Text(
                        '${visibleContacts.length} contacts',
                        style: const TextStyle(
                          color: Color(0xFF888B9A),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : visibleContacts.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.people_outline,
                                size: 60,
                                color: Color(0xFFB8BBC8),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _showFavoritesOnly
                                    ? 'No favorite contacts yet'
                                    : 'No contacts found',
                                style: const TextStyle(
                                  color: Color(0xFF777B8B),
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
                          itemCount: visibleContacts.length,
                          itemBuilder: (context, index) {
                            return _contactCard(visibleContacts[index]);
                          },
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openContactForm(),
        backgroundColor: const Color(0xFF5B5BD6),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Contact'),
      ),
    );
  }
}
