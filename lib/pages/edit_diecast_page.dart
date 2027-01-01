import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/colors.dart';
import '../widgets/dock_component.dart';
import 'home_page.dart';
import 'profile_page.dart';

class EditDiecastPage extends StatefulWidget {
  final DiecastItem item;
  final int index;
  final String username;

  const EditDiecastPage({
    super.key,
    required this.item,
    required this.index,
    this.username = 'username',
  });

  @override
  State<EditDiecastPage> createState() => _EditDiecastPageState();
}

class _EditDiecastPageState extends State<EditDiecastPage> {
  late TextEditingController _manufacturerController;
  late TextEditingController _modelNameController;
  late TextEditingController _scaleController;
  late int _quantity;
  XFile? _selectedImage;
  bool _isLoading = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _manufacturerController = TextEditingController(text: widget.item.manufacturer);
    _modelNameController = TextEditingController(text: widget.item.modelName);
    _scaleController = TextEditingController(text: widget.item.scale);
    _quantity = widget.item.quantity;
  }

  @override
  void dispose() {
    _manufacturerController.dispose();
    _modelNameController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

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

  Future<bool> _showConfirmDialog({
    required String title,
    required String message,
    required String confirmText,
    required Color confirmColor,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            message,
            style: const TextStyle(color: AppColors.secondary, fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.secondary),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: confirmColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(confirmText),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  Future<void> _handleUpdate() async {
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

    final confirm = await _showConfirmDialog(
      title: 'Save Changes',
      message: 'Are you sure you want to save the changes?',
      confirmText: 'Save',
      confirmColor: AppColors.primary,
    );
    if (!confirm) return;

    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sesi login habis, silakan login ulang')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? fotoUrl = widget.item.fotoUrl;

      // Jika user memilih foto baru, upload dan hapus foto lama (jika ada)
      if (_selectedImage != null) {
        // Hapus foto lama dari storage jika ada
        if (widget.item.fotoUrl != null && widget.item.fotoUrl!.isNotEmpty) {
          try {
            final oldPath = _extractStoragePath(widget.item.fotoUrl!);
            if (oldPath != null) {
              await Supabase.instance.client.storage
                  .from('diecast-images')
                  .remove([oldPath]);
            }
          } catch (_) {
            // Abaikan jika gagal hapus foto lama
          }
        }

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

      await Supabase.instance.client.from('diecasts').update({
        'manufacturer': manufacturer,
        'model_name': modelName,
        'scale': scale,
        'quantity': _quantity,
        'foto_url': fotoUrl,
      }).eq('id', widget.item.id);

      if (mounted) {
        Navigator.pop(context, true);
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

  Future<void> _handleDelete() async {
    final confirm = await _showConfirmDialog(
      title: 'Delete Diecast',
      message: 'Are you sure you want to delete this diecast?',
      confirmText: 'Delete',
      confirmColor: AppColors.primary,
    );
    if (!confirm) return;

    setState(() => _isLoading = true);

    try {
      // Hapus foto dari storage jika ada
      if (widget.item.fotoUrl != null && widget.item.fotoUrl!.isNotEmpty) {
        try {
          final oldPath = _extractStoragePath(widget.item.fotoUrl!);
          if (oldPath != null) {
            await Supabase.instance.client.storage
                .from('diecast-images')
                .remove([oldPath]);
          }
        } catch (_) {
          // Abaikan jika gagal hapus foto
        }
      }

      await Supabase.instance.client
          .from('diecasts')
          .delete()
          .eq('id', widget.item.id);

      if (mounted) {
        Navigator.pop(context, true);
      }
    } on PostgrestException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus data: ${e.message}')),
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

  /// Mengambil path file di dalam bucket dari public URL Supabase
  /// Contoh URL: https://xxx.supabase.co/storage/v1/object/public/diecast-images/userId/file.jpg
  String? _extractStoragePath(String publicUrl) {
    final marker = '/diecast-images/';
    final index = publicUrl.indexOf(marker);
    if (index == -1) return null;
    return publicUrl.substring(index + marker.length);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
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
                          'Edit Diecast',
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
                        // Bagian Foto (tampilkan foto lama jika ada, atau foto baru yang dipilih)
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
                                  child: _selectedImage != null
                                      ? ClipRRect(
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
                                        )
                                      : (widget.item.fotoUrl != null &&
                                              widget.item.fotoUrl!.isNotEmpty)
                                          ? ClipRRect(
                                              borderRadius: BorderRadius.circular(19),
                                              child: Image.network(
                                                widget.item.fotoUrl!,
                                                fit: BoxFit.cover,
                                                width: double.infinity,
                                              ),
                                            )
                                          : const Center(
                                              child: Text(
                                                'Choose image (optional)',
                                                style: TextStyle(
                                                  color: AppColors.secondary,
                                                  fontSize: 12,
                                                ),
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
                                  onPressed: _isLoading ? null : _handleUpdate,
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
                                          'Save',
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
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 40,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              elevation: 0,
                            ),
                            onPressed: _isLoading ? null : _handleDelete,
                            child: const Text(
                              'Delete',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                            ),
                          ),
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
        variant: 0,
        onTapHome: () {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => HomePage(username: widget.username),
            ),
            (route) => false,
          );
        },
        onTapAdd: () => Navigator.pop(context),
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