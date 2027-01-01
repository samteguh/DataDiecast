import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/colors.dart';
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
  bool _isLoading = false;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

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

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) {
      setState(() {
        _selectedImage = picked;
      });
    }
  }

  Future<void> _handleAdd() async {
    final manufacturer = _manufacturerController.text.trim();
    final modelName = _modelNameController.text.trim();
    final scale = _scaleController.text.trim();

    if (manufacturer.isEmpty || modelName.isEmpty || scale.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Manufacturer, Model name, dan Scale wajib diisi'),
        ),
      );
      return;
    }

    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sesi login habis, silakan login ulang')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? fotoUrl;

      // Upload foto jika user memilih gambar
      if (_selectedImage != null) {
        final bytes = await _selectedImage!.readAsBytes();
        final ext = _selectedImage!.path.split('.').last.toLowerCase();
        final path = '${user.id}/${DateTime.now().millisecondsSinceEpoch}.$ext';

        await Supabase.instance.client.storage
            .from('diecast-images')
            .uploadBinary(path, bytes);

        fotoUrl = Supabase.instance.client.storage
            .from('diecast-images')
            .getPublicUrl(path);
      }

      // Insert data ke tabel diecasts
      await Supabase.instance.client.from('diecasts').insert({
        'user_id': user.id,
        'manufacturer': manufacturer,
        'model_name': modelName,
        'scale': scale,
        'quantity': _quantity,
        'foto_url': fotoUrl,
      });

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => HomePage(username: widget.username),
          ),
          (route) => false,
        );
      }
    } on StorageException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal upload foto: ${e.message}')),
        );
      }
    } on PostgrestException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan data: ${e.message}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Terjadi kesalahan: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _manufacturerController.dispose();
    _modelNameController.dispose();
    _scaleController.dispose();
    super.dispose();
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
                        // Bagian pilih foto
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 90,
                              child: Text(
                                'Add image',
                                style: TextStyle(color: Colors.white, fontSize: 13),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: _isLoading ? null : _pickImage,
                                child: Container(
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: Colors.transparent,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: AppColors.secondary,
                                      width: 1,
                                    ),
                                  ),
                                  child: _selectedImage == null
                                      ? const Center(
                                          child: Text(
                                            'Choose image (optional)',
                                            style: TextStyle(
                                              color: AppColors.secondary,
                                              fontSize: 12,
                                            ),
                                          ),
                                        )
                                      : ClipRRect(
                                          borderRadius: BorderRadius.circular(19),
                                          child: kIsWeb
                                              ? Image.network(
                                                  _selectedImage!.path,
                                                  fit: BoxFit.cover,
                                                  width: double.infinity,
                                                )
                                              : Image.file(
                                                  File(_selectedImage!.path),
                                                  fit: BoxFit.cover,
                                                  width: double.infinity,
                                                ),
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
                                      onTap: _isLoading
                                          ? null
                                          : () {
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
                                      onTap: _isLoading
                                          ? null
                                          : () {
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
                                    side: const BorderSide(
                                      color: AppColors.secondary,
                                      width: 1.5,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  onPressed: _isLoading
                                      ? null
                                      : () => Navigator.pop(context),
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
                                  onPressed: _isLoading ? null : _handleAdd,
                                  child: _isLoading
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.black,
                                          ),
                                        )
                                      : const Text(
                                          'Add',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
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
              enabled: !_isLoading,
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