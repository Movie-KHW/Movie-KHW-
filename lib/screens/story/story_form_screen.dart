// ===== IMPORT LIBRARY =====
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/story_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/story_provider.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_theme.dart';
import '../../utils/view_state.dart';

// ===== FORMULIR TAMBAH & EDIT CERITA =====
class StoryFormScreen extends StatefulWidget {
  final StoryModel? storyToEdit;

  const StoryFormScreen({super.key, this.storyToEdit});

  @override
  State<StoryFormScreen> createState() => _StoryFormScreenState();
}

class _StoryFormScreenState extends State<StoryFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late final TextEditingController _locationController;

  String _selectedCategory = 'Pengalaman Pribadi';

  final List<String> _categoryOptions = [
    'Pengalaman Pribadi',
    'Legenda Urban',
    'Tempat Angker',
    'Misteri',
    'Mitos Daerah',
    'Lainnya',
  ];

  bool get isEditMode => widget.storyToEdit != null;

  @override
  void initState() {
    super.initState();
    final story = widget.storyToEdit;
    _titleController = TextEditingController(text: story?.title ?? '');
    _contentController = TextEditingController(text: story?.content ?? '');
    _locationController = TextEditingController(text: story?.location ?? '');

    if (story != null && _categoryOptions.contains(story.category)) {
      _selectedCategory = story.category;
    } else if (story != null) {
      _selectedCategory = 'Lainnya';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  // ===== VALIDASI FORMULIR =====
  String? _validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Judul cerita tidak boleh kosong';
    }
    if (value.trim().length < 5) {
      return 'Judul minimal 5 karakter';
    }
    if (value.trim().length > 100) {
      return 'Judul maksimal 100 karakter';
    }
    return null;
  }

  String? _validateContent(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Isi cerita tidak boleh kosong';
    }
    if (value.trim().length < 20) {
      return 'Isi cerita terlalu singkat (minimal 20 karakter)';
    }
    return null;
  }

  // ===== MENYIMPAN CERITA =====
  Future<void> _handleSubmit() async {
    // 1. Validasi formulir input
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final storyProvider = Provider.of<StoryProvider>(context, listen: false);

    final currentUser = auth.userModel;
    final firebaseUser = auth.firebaseUser;

    if (firebaseUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sesi telah berakhir. Silakan login kembali.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final authorId = firebaseUser.uid;
    final authorName =
        currentUser?.displayName ?? firebaseUser.displayName ?? 'Pengguna KHW';
    final existingStory = widget.storyToEdit;
    if (existingStory != null && !existingStory.isPending) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cerita yang sudah ditinjau admin tidak dapat diedit.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    bool success;

    if (isEditMode) {
      // ===== MEMPERBARUI CERITA =====
      final existingStory = widget.storyToEdit!;
      success = await storyProvider.updateStory(
        storyId: existingStory.id,
        authorId: authorId,
        title: _titleController.text,
        content: _contentController.text,
        category: _selectedCategory,
        location: _locationController.text,
      );
    } else {
      // ===== MENAMBAHKAN CERITA =====
      success = await storyProvider.createStory(
        title: _titleController.text,
        content: _contentController.text,
        category: _selectedCategory,
        location: _locationController.text,
        authorId: authorId,
        authorName: authorName,
      );
    }

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            storyProvider.actionSuccessMessage ??
                (isEditMode
                    ? 'Perubahan cerita berhasil disimpan.'
                    : 'Cerita berhasil dikirim! Menunggu moderasi.'),
          ),
          backgroundColor: AppColors.success,
          duration: const Duration(seconds: 3),
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            storyProvider.actionErrorMessage ??
                'Gagal menyimpan cerita. Coba lagi.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  // ===== MEMBANGUN TAMPILAN =====
  @override
  Widget build(BuildContext context) {
    final existingStory = widget.storyToEdit;
    if (existingStory != null && !existingStory.isPending) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Cerita Sudah Ditinjau'),
          backgroundColor: AppColors.background,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: AppTheme.luxuryCard(radius: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock_outline_rounded,
                      color: AppColors.warning,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Cerita yang sudah disetujui atau ditolak admin tidak dapat diedit.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Kembali'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          isEditMode ? 'Edit Cerita' : 'Tulis Cerita Horor',
        ),
        backgroundColor: AppColors.background,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Banner Informasi Moderasi
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.28),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.accent,
                      size: 20,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Cerita baru maupun yang diedit otomatis berstatus "pending" dan akan diperiksa admin sebelum tayang.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: AppTheme.luxuryCard(radius: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Judul Cerita
                    _buildFieldLabel('Judul Cerita Horor'),
                    TextFormField(
                      controller: _titleController,
                      validator: _validateTitle,
                      maxLength: 100,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                      ),
                      decoration: const InputDecoration(
                        hintText:
                            'Misal: Misteri Malam Jumat di Asrama Lama',
                        fillColor: AppColors.background,
                        counterStyle: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                        prefixIcon: Icon(
                          Icons.title_rounded,
                          color: AppColors.accent,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 2. Kategori Cerita
                    _buildFieldLabel('Kategori Cerita'),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCategory,
                      items: _categoryOptions.map((cat) {
                        return DropdownMenuItem(
                          value: cat,
                          child: Text(
                            cat,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedCategory = val);
                        }
                      },
                      dropdownColor: AppColors.surfaceElevated,
                      decoration: const InputDecoration(
                        fillColor: AppColors.background,
                        prefixIcon: Icon(
                          Icons.category_rounded,
                          color: AppColors.accent,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 3. Lokasi Kejadian (Opsional)
                    _buildFieldLabel('Lokasi Kejadian (Opsional)'),
                    TextFormField(
                      controller: _locationController,
                      maxLength: 60,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Misal: Alas Roban, Jawa Tengah',
                        fillColor: AppColors.background,
                        counterStyle: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                        prefixIcon: Icon(
                          Icons.location_on_outlined,
                          color: AppColors.accent,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 4. Isi Cerita Horor
                    _buildFieldLabel('Isi Kisah Horor'),
                    TextFormField(
                      controller: _contentController,
                      validator: _validateContent,
                      maxLines: 12,
                      minLines: 6,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        height: 1.65,
                      ),
                      decoration: const InputDecoration(
                        hintText:
                            'Tuliskan pengalaman mistis Anda secara rinci dan jelas...',
                        fillColor: AppColors.background,
                        alignLabelWithHint: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Tombol Kirim atau Simpan
              SizedBox(
                width: double.infinity,
                child: Consumer<StoryProvider>(
                  builder: (context, storyProvider, _) {
                    final isLoading =
                        storyProvider.actionState == ViewState.loading;
                    return LuxuryGradientButton(
                      onPressed: isLoading ? null : _handleSubmit,
                      icon: isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Icon(
                              isEditMode
                                  ? Icons.save_rounded
                                  : Icons.send_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                      label: Text(
                        isLoading
                            ? 'Menyimpan cerita...'
                            : isEditMode
                                ? 'Simpan Perubahan'
                                : 'Kirim Cerita ke Admin',
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
