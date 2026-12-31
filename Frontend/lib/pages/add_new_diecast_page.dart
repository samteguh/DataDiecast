import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../utils/app_state.dart';
import '../widgets/dock_component.dart';
import 'home_page.dart';
import 'profile_page.dart';

class AddNewDiecastPage extends StatefulWidget {
  final String username;
  const AddNewDiecastPage({super.key, this.username = 'username'});

  @override
  State<AddNewDiecastPage> createState() => _AddNewDiecastPageState();
}

class _AddNewDiecastPageState extends State<AddNewDiecastPage> {
  final TextEditingController _manufacturerController = TextEditingController();
  final TextEditingController _modelNameController = TextEditingController();
  final TextEditingController _scaleController = TextEditingController();
  int _quantity = 1;

  Future<void> _goToProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfilePage(
          initialUsername: widget.username,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header dengan tombol back
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back_ios,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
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
                  const SizedBox(width: 20),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28.0),
                  child: Container(
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Add New Diecast',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 24),
                        _buildRowInput(
                          label: 'Manufacturer',
                          controller: _manufacturerController,
                        ),
                        const SizedBox(height: 14),
                        _buildRowInput(
                          label: 'Model name',
                          controller: _modelNameController,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            const SizedBox(
                              width: 90,
                              child: Text(
                                'Add image',
                                style: TextStyle(color: Colors.white, fontSize: 13),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.transparent,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppColors.secondary, width: 1),
                                ),
                                child: const Center(
                                  child: Text(
                                    'Coming soon',
                                    style: TextStyle(color: AppColors.secondary, fontSize: 12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _buildRowInput(
                          label: 'Scale',
                          controller: _scaleController,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            const SizedBox(
                              width: 90,
                              child: Text(
                                'Quantity',
                                style: TextStyle(color: Colors.white, fontSize: 13),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                height: 40,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: AppColors.secondary,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        if (_quantity > 1) {
                                          setState(() {
                                            _quantity--;
                                          });
                                        }
                                      },
                                      child: Icon(
                                        Icons.remove_circle_outline,
                                        color: _quantity > 1
                                            ? Colors.black87
                                            : Colors.black26,
                                        size: 20,
                                      ),
                                    ),
                                    Text(
                                      '$_quantity',
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _quantity++;
                                        });
                                      },
                                      child: const Icon(
                                        Icons.add_circle_outline,
                                        color: Colors.black87,
                                        size: 20,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 30),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 40,
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    side: const BorderSide(color: AppColors.secondary, width: 1.5),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text(
                                    'Cancel',
                                    style: TextStyle(fontSize: 14),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: SizedBox(
                                height: 40,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.secondary,
                                    foregroundColor: Colors.black,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    elevation: 0,
                                  ),
                                  onPressed: () {
                                    final manufacturer = _manufacturerController.text.trim();
                                    final modelName = _modelNameController.text.trim();
                                    final scale = _scaleController.text.trim();

                                    final newItem = DiecastItem(
                                      manufacturer: manufacturer.isEmpty ? 'Unknown' : manufacturer,
                                      modelName: modelName.isEmpty ? 'Diecast' : modelName,
                                      scale: scale.isEmpty ? '1:64' : scale,
                                      quantity: _quantity,
                                    );

                                    AppState.addItem(newItem);

                                    Navigator.pushAndRemoveUntil(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => HomePage(username: widget.username),
                                      ),
                                      (route) => false,
                                    );
                                  },
                                  child: const Text(
                                    'Add',
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: DockComponent(
        variant: 1, // Tengah aktif
        onTapHome: () {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => HomePage(username: widget.username),
            ),
            (route) => false,
          );
        },
        onTapAdd: () {
          // Sudah di halaman Add
        },
        onTapProfile: _goToProfile,
      ),
    );
  }

  Widget _buildRowInput({
    required String label,
    required TextEditingController controller,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ),
        Expanded(
          child: SizedBox(
            height: 40,
            child: TextField(
              controller: controller,
              style: const TextStyle(color: Colors.black, fontSize: 14),
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.secondary,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}