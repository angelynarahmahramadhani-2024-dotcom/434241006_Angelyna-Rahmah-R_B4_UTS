import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class CreateTicketScreen extends StatefulWidget {
  const CreateTicketScreen({super.key});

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
  final List<String> _attachments = [];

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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final user = context.read<AuthBloc>().currentUser;

    // Buat tiket di SupabaseService
    await SupabaseService.createTicket(
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _category,
      priority: _priority,
      reporterId: user?.id ?? 'usr-003',
      reporterName: user?.fullName ?? 'User',
      attachmentUrls: _attachments,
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
                    onTap: () {
                      setState(() => _attachments.add('image_${_attachments.length + 1}.jpg'));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Gambar ditambahkan (demo)')),
                      );
                    },
                  ),
                  const SizedBox(width: 10),
                  _AttachmentButton(
                    icon: Icons.camera_alt_outlined,
                    label: 'Kamera',
                    onTap: () {
                      setState(() => _attachments.add('camera_${_attachments.length + 1}.jpg'));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Foto ditambahkan (demo)')),
                      );
                    },
                  ),
                  const SizedBox(width: 10),
                  _AttachmentButton(
                    icon: Icons.attach_file_rounded,
                    label: 'File',
                    onTap: () {
                      setState(() => _attachments.add('file_${_attachments.length + 1}.pdf'));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('File ditambahkan (demo)')),
                      );
                    },
                  ),
                ],
              ).animate().fadeIn(delay: 400.ms),

              if (_attachments.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _attachments.asMap().entries.map((entry) {
                    return Chip(
                      label: Text(entry.value, style: const TextStyle(fontSize: 11)),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () {
                        setState(() => _attachments.removeAt(entry.key));
                      },
                    );
                  }).toList(),
                ),
              ],

              const SizedBox(height: 32),

              // Submit Button
              AppGradientButton(
                label: 'Kirim Tiket',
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
