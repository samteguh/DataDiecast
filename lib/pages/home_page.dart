import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/colors.dart';
import '../widgets/dock_component.dart';
import 'add_new_diecast_page.dart';
import 'edit_diecast_page.dart';
import 'profile_page.dart';

class DiecastItem {
  final int id; // ID dari database Supabase
  final String manufacturer;
  final String modelName;
  final String scale;
  final int quantity;
  final String? fotoUrl;

  DiecastItem({
    required this.id,
    required this.manufacturer,
    required this.modelName,
    required this.scale,
    required this.quantity,
    this.fotoUrl,
  });

  factory DiecastItem.fromMap(Map<String, dynamic> map) {
    return DiecastItem(
      id: map['id'] as int,
      manufacturer: map['manufacturer'] ?? '',
      modelName: map['model_name'] ?? '',
      scale: map['scale'] ?? '',
      quantity: (map['quantity'] ?? 1) as int,
      fotoUrl: map['foto_url'] as String?,
    );
  }
}

class HomePage extends StatefulWidget {
  final String username;
  const HomePage({super.key, this.username = 'username'});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _selectedFilterManufacturer;
  String? _selectedFilterScale;
  late String _currentUsername;

  List<DiecastItem> _items = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _currentUsername = widget.username;
    _fetchDiecasts();
  }

  Future<void> _fetchDiecasts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await Supabase.instance.client
          .from('diecasts')
          .select()
          .order('created_at', ascending: false);

      final fetchedItems = (data as List)
          .map((row) => DiecastItem.fromMap(row as Map<String, dynamic>))
          .toList();

      if (mounted) {
        setState(() {
          _items = fetchedItems;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Gagal mengambil data: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _goToAddDiecast() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddNewDiecastPage(username: _currentUsername),
      ),
    );
    // Setelah kembali dari halaman tambah, refresh data dari database
    _fetchDiecasts();
  }

  Future<void> _goToEditDiecast(int index) async {
    final item = _items[index];
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditDiecastPage(
          item: item,
          index: index,
          username: _currentUsername,
        ),
      ),
    );
    // Setelah kembali dari halaman edit/delete, refresh data dari database
    _fetchDiecasts();
  }

  Future<void> _goToProfile() async {
    final updatedUsername = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => ProfilePage(
          initialUsername: _currentUsername,
        ),
      ),
    );
    if (updatedUsername != null && updatedUsername.isNotEmpty) {
      setState(() {
        _currentUsername = updatedUsername;
      });
    }
  }

  List<String> get _manufacturerList {
    final set = <String>{};
    for (final item in _items) {
      if (item.manufacturer.isNotEmpty) set.add(item.manufacturer);
    }
    return set.toList();
  }

  List<String> get _scaleList {
    final set = <String>{};
    for (final item in _items) {
      if (item.scale.isNotEmpty) set.add(item.scale);
    }
    return set.toList();
  }

  List<DiecastItem> get _filteredItems {
    return _items.where((item) {
      final matchManufacturer = _selectedFilterManufacturer == null ||
          _selectedFilterManufacturer!.isEmpty ||
          item.manufacturer == _selectedFilterManufacturer;
      final matchScale = _selectedFilterScale == null ||
          _selectedFilterScale!.isEmpty ||
          item.scale == _selectedFilterScale;
      return matchManufacturer && matchScale;
    }).toList();
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final validManufacturer =
                _manufacturerList.contains(_selectedFilterManufacturer)
                    ? _selectedFilterManufacturer
                    : '';
            final validScale = _scaleList.contains(_selectedFilterScale)
                ? _selectedFilterScale
                : '';

            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Filter by',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Manufacturer',
                    style: TextStyle(color: AppColors.secondary, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: validManufacturer,
                    dropdownColor: AppColors.surface,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: '',
                        child: Text('All', style: TextStyle(color: Colors.white)),
                      ),
                      ..._manufacturerList.map((m) => DropdownMenuItem(
                            value: m,
                            child: Text(m, style: const TextStyle(color: Colors.white)),
                          )),
                    ],
                    onChanged: (val) {
                      setModalState(() {
                        _selectedFilterManufacturer = val;
                      });
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Scale',
                    style: TextStyle(color: AppColors.secondary, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: validScale,
                    dropdownColor: AppColors.surface,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: '',
                        child: Text('All', style: TextStyle(color: Colors.white)),
                      ),
                      ..._scaleList.map((s) => DropdownMenuItem(
                            value: s,
                            child: Text(s, style: const TextStyle(color: Colors.white)),
                          )),
                    ],
                    onChanged: (val) {
                      setModalState(() {
                        _selectedFilterScale = val;
                      });
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Apply Filter'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;
    final isInventoryEmpty = _items.isEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header disamakan dengan halaman Add/Edit/Profile
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Row(
                children: [
                  const SizedBox(width: 20), // penyeimbang kiri (pengganti tombol back)
                  const Expanded(
                    child: Center(
                      child: Text(
                        'DataDiecast',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20), // penyeimbang kanan
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: GestureDetector(
                onTap: _showFilterBottomSheet,
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedFilterManufacturer != null &&
                                _selectedFilterManufacturer!.isNotEmpty
                            ? '$_selectedFilterManufacturer${_selectedFilterScale != null && _selectedFilterScale!.isNotEmpty ? ' - $_selectedFilterScale' : ''}'
                            : 'Filter by',
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                      ),
                      const Icon(Icons.arrow_drop_down, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                      ? Center(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: Colors.redAccent),
                          ),
                        )
                      : filtered.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    isInventoryEmpty
                                        ? 'Your inventory is empty'
                                        : 'No diecast matches the filter',
                                    style: const TextStyle(
                                      color: AppColors.secondary,
                                      fontSize: 16,
                                    ),
                                  ),
                                  if (isInventoryEmpty) ...[
                                    const SizedBox(height: 8),
                                    TextButton(
                                      onPressed: _goToAddDiecast,
                                      child: const Text(
                                        'Add new diecast?',
                                        style: TextStyle(
                                          color: AppColors.secondary,
                                          fontSize: 14,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _fetchDiecasts,
                              child: ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                                itemCount: filtered.length,
                                itemBuilder: (context, index) {
                                  final item = filtered[index];
                                  final originalIndex = _items.indexOf(item);
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Thumbnail foto diecast
                                        Container(
                                          width: 70,
                                          height: 70,
                                          decoration: BoxDecoration(
                                            color: AppColors.secondary,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: item.fotoUrl != null &&
                                                  item.fotoUrl!.isNotEmpty
                                              ? ClipRRect(
                                                  borderRadius: BorderRadius.circular(12),
                                                  child: Image.network(
                                                    item.fotoUrl!,
                                                    fit: BoxFit.cover,
                                                    width: 70,
                                                    height: 70,
                                                    errorBuilder: (_, __, ___) =>
                                                        const Icon(
                                                      Icons.broken_image,
                                                      color: Colors.black54,
                                                    ),
                                                  ),
                                                )
                                              : null,
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${item.manufacturer} ${item.modelName}',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Scale: ${item.scale}',
                                                style: const TextStyle(
                                                  color: AppColors.secondary,
                                                  fontSize: 12,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                'Quantity: ${item.quantity}',
                                                style: const TextStyle(
                                                  color: AppColors.secondary,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () => _goToEditDiecast(originalIndex),
                                          child: const Icon(
                                            Icons.edit_outlined,
                                            color: AppColors.secondary,
                                            size: 18,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: DockComponent(
        variant: 0,
        onTapHome: () {
          setState(() {
            _selectedFilterManufacturer = null;
            _selectedFilterScale = null;
          });
          _fetchDiecasts();
        },
        onTapAdd: _goToAddDiecast,
        onTapProfile: _goToProfile,
      ),
    );
  }
}