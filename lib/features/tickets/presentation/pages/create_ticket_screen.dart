import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/usecases/create_ticket_usecase.dart';
import '../../domain/usecases/upload_file_usecase.dart';
import '../../data/repositories/supabase_ticket_repository.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

/// Model internal untuk file yang dipilih user (belum diupload)
class _PickedFile {
  final String name;
  final Uint8List bytes;
  final bool isImage;

  _PickedFile({required this.name, required this.bytes, required this.isImage});
}

class CreateTicketScreen extends StatefulWidget {
  final CreateTicketUseCase createTicketUseCase;
  final UploadFileUseCase uploadFileUseCase;

  CreateTicketScreen({
    super.key,
    CreateTicketUseCase? createTicketUseCase,
    UploadFileUseCase? uploadFileUseCase,
  })  : createTicketUseCase = createTicketUseCase ?? CreateTicketUseCase(SupabaseTicketRepository()),
        uploadFileUseCase = uploadFileUseCase ?? UploadFileUseCase(SupabaseTicketRepository());

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _category = 'general';
  String _priority = 'medium';
  bool _isSubmitting = false;

  /// File yang dipilih user (belum diupload)
  final List<_PickedFile> _pickedFiles = [];

  final _categories = const [
    {'value': 'network', 'label': 'Jaringan', 'icon': Icons.wifi_outlined},
    {'value': 'hardware', 'label': 'Perangkat Keras', 'icon': Icons.computer_outlined},
    {'value': 'software', 'label': 'Perangkat Lunak', 'icon': Icons.apps_rounded},
    {'value': 'account', 'label': 'Akun', 'icon': Icons.key_outlined},
    {'value': 'general', 'label': 'Umum', 'icon': Icons.help_outline_rounded},
  ];

  final _priorities = const [
    {'value': 'low', 'label': 'Rendah'},
    {'value': 'medium', 'label': 'Sedang'},
    {'value': 'high', 'label': 'Tinggi'},
    {'value': 'critical', 'label': 'Kritis'},
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  // ── Picker Methods ──

  Future<void> _pickFromGallery() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _pickedFiles.add(_PickedFile(name: image.name, bytes: bytes, isImage: true));
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat mengakses galeri. Periksa izin aplikasi di pengaturan.')),
        );
      }
    }
  }

  Future<void> _pickFromCamera() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _pickedFiles.add(_PickedFile(name: image.name, bytes: bytes, isImage: true));
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat mengakses kamera. Periksa izin kamera di pengaturan.')),
        );
      }
    }
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      withData: true,
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'png', 'jpg', 'jpeg', 'gif', 'webp'],
    );
    if (result != null && result.files.isNotEmpty) {
      final file = result.files.first;
      if (file.bytes != null) {
        final ext = file.extension?.toLowerCase() ?? '';
        final isImage = ['png', 'jpg', 'jpeg', 'gif', 'webp'].contains(ext);
        setState(() {
          _pickedFiles.add(_PickedFile(name: file.name, bytes: file.bytes!, isImage: isImage));
        });
      }
    }
  }

  // ── Submit ──

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final user = context.read<AuthBloc>().currentUser;

    // Upload semua file ke Supabase Storage
    final List<String> attachmentUrls = [];
    for (final file in _pickedFiles) {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final safeName = file.name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
      final path = 'tickets/${timestamp}_$safeName';

      final url = await widget.uploadFileUseCase.call(
        bucket: 'ticket-attachments',
        path: path,
        fileBytes: file.bytes,
      );

      if (url != null) {
        attachmentUrls.add(url);
      }
    }

    // Buat tiket di SupabaseService
    await widget.createTicketUseCase.call(
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _category,
      priority: _priority,
      reporterId: user?.id ?? '',
      reporterName: user?.fullName ?? 'User',
      attachmentUrls: attachmentUrls,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tiket berhasil dibuat! 🎉'),
          backgroundColor: AppColors.resolved,
        ),
      );
      context.pop(true); // return true agar list bisa refresh
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Tiket Baru'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              AppTextField(
                controller: _titleCtrl,
                label: 'Judul Tiket',
                hint: 'Jelaskan masalah secara singkat',
                prefixIcon: Icons.title_rounded,
                validator: (v) => Validators.required(v, 'Judul'),
              ).animate().fadeIn(duration: 300.ms),
              const SizedBox(height: 20),

              // Category Selector
              Text(
                'Kategori',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((cat) {
                  final isSelected = _category == cat['value'];
                  return ChoiceChip(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          cat['icon'] as IconData,
                          size: 16,
                          color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                        ),
                        const SizedBox(width: 6),
                        Text(cat['label'] as String),
                      ],
                    ),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                      fontSize: 12,
                    ),
                    onSelected: (_) => setState(() => _category = cat['value'] as String),
                  );
                }).toList(),
              ).animate().fadeIn(delay: 100.ms),
              const SizedBox(height: 20),

              // Priority Selector
              Text(
                'Prioritas',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: _priorities.map((p) {
                  final isSelected = _priority == p['value'];
                  final color = AppColors.getPriorityColor(p['value'] as String);
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _priority = p['value'] as String),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? color.withValues(alpha: 0.2) : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? color : theme.colorScheme.outline.withValues(alpha: 0.2),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            p['label'] as String,
                            style: TextStyle(
                              color: isSelected ? color : theme.colorScheme.onSurface.withValues(alpha: 0.6),
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ).animate().fadeIn(delay: 200.ms),
              const SizedBox(height: 20),

              // Description
              AppTextField(
                controller: _descCtrl,
                label: 'Deskripsi Masalah',
                hint: 'Jelaskan masalah secara detail...',
                maxLines: 5,
                validator: (v) => Validators.required(v, 'Deskripsi'),
              ).animate().fadeIn(delay: 300.ms),
              const SizedBox(height: 20),

              // Attachments
              Text(
                'Lampiran (Opsional)',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _AttachmentButton(
                    icon: Icons.photo_library_outlined,
                    label: 'Galeri',
                    onTap: _pickFromGallery,
                  ),
                  const SizedBox(width: 10),
                  _AttachmentButton(
                    icon: Icons.camera_alt_outlined,
                    label: 'Kamera',
                    onTap: _pickFromCamera,
                  ),
                  const SizedBox(width: 10),
                  _AttachmentButton(
                    icon: Icons.attach_file_rounded,
                    label: 'File',
                    onTap: _pickFile,
                  ),
                ],
              ).animate().fadeIn(delay: 400.ms),

              // Preview lampiran yang dipilih
              if (_pickedFiles.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _pickedFiles.asMap().entries.map((entry) {
                    final file = entry.value;
                    return Stack(
                      children: [
                        // Preview
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: file.isImage
                              ? Image.memory(
                                  file.bytes,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.insert_drive_file_outlined,
                                        size: 28,
                                        color: theme.colorScheme.primary,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        file.name.length > 10
                                            ? '${file.name.substring(0, 10)}…'
                                            : file.name,
                                        style: TextStyle(
                                          fontSize: 8,
                                          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                        // Tombol hapus
                        Positioned(
                          top: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () => setState(() => _pickedFiles.removeAt(entry.key)),
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                color: AppColors.critical,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close, size: 14, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ],

              const SizedBox(height: 32),

              // Submit Button
              AppGradientButton(
                label: _isSubmitting && _pickedFiles.isNotEmpty
                    ? 'Mengupload & Mengirim...'
                    : 'Kirim Tiket',
                icon: Icons.send_rounded,
                isLoading: _isSubmitting,
                onPressed: _submit,
              ).animate().fadeIn(delay: 500.ms),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttachmentButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _AttachmentButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primary, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
