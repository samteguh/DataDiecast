import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../utils/app_state.dart';
import '../widgets/dock_component.dart';
import 'add_new_diecast_page.dart';
import 'edit_diecast_page.dart';
import 'profile_page.dart';

class DiecastItem {
  final String manufacturer;
  final String modelName;
  final String scale;
  final int quantity;

  DiecastItem({
    required this.manufacturer,
    required this.modelName,
    required this.scale,
    required this.quantity,
  });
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

  List<DiecastItem> get _items => AppState.itemsNotifier.value;

  @override
  void initState() {
    super.initState();
    _currentUsername = widget.username;
    AppState.itemsNotifier.addListener(_onItemsChanged);
  }

  void _onItemsChanged() {
    if (!mounted) return;
    // Pastikan filter masih valid setelah data berubah
    if (_selectedFilterManufacturer != null &&
        _selectedFilterManufacturer!.isNotEmpty &&
        !_manufacturerList.contains(_selectedFilterManufacturer)) {
      _selectedFilterManufacturer = null;
    }
    if (_selectedFilterScale != null &&
        _selectedFilterScale!.isNotEmpty &&
        !_scaleList.contains(_selectedFilterScale)) {
      _selectedFilterScale = null;
    }
    setState(() {});
  }

  @override
  void dispose() {
    AppState.itemsNotifier.removeListener(_onItemsChanged);
    super.dispose();
  }

  Future<void> _goToAddDiecast() async {
    // AddNewDiecastPage sekarang menyimpan ke AppState dan langsung ke HomePage
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddNewDiecastPage(username: _currentUsername),
      ),
    );
  }

  Future<void> _goToEditDiecast(int index) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => EditDiecastPage(
          item: _items[index],
          index: index,
          username: _currentUsername,
        ),
      ),
    );
    if (result != null) {
      if (result['action'] == 'save') {
        AppState.updateItem(index, result['item'] as DiecastItem);
      } else if (result['action'] == 'delete') {
        AppState.deleteItem(index);
      }
    }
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
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20.0),
              child: Center(
                child: Text(
                  'DataDiecast',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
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
              child: filtered.isEmpty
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
                  : ListView.builder(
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
                              Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  color: AppColors.secondary,
                                  borderRadius: BorderRadius.circular(12),
                                ),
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
        },
        onTapAdd: _goToAddDiecast,
        onTapProfile: _goToProfile,
      ),
    );
  }
}