import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../domain/entities/plant_entity.dart';
import '../../../species/domain/entities/species_entity.dart';
import '../../../species/presentation/bloc/species_bloc.dart';
import '../../../species/presentation/bloc/species_event.dart';
import '../../../species/presentation/bloc/species_state.dart';
import '../bloc/plant_bloc.dart';
import '../bloc/plant_event.dart';
import '../bloc/plant_state.dart';
import '../../../../injection_container.dart';

const _primaryGreen = Color(0xFF2E7D32);
const _surfaceLight = Color(0xFFF5F7FA);
const _textDark = Color(0xFF1A1A2E);
const _textMuted = Color(0xFF8E99A4);

class AddEditPlantPage extends StatefulWidget {
  final Plant? plant;
  final int? plantId;

  const AddEditPlantPage({super.key, this.plant, this.plantId});

  @override
  State<AddEditPlantPage> createState() => _AddEditPlantPageState();
}

class _AddEditPlantPageState extends State<AddEditPlantPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _plantNameController;
  late TextEditingController _locationController;
  late TextEditingController _imageUrlController;
  late TextEditingController _notesController;
  DateTime? _acquiredDate;
  Species? _selectedSpecies;
  bool _formSynced = false;
  bool get _isEditing => widget.plant != null || widget.plantId != null;

  ImageProvider? _getImageProvider(String? url) {
    if (url == null || url.trim().isEmpty) return null;
    final trimmed = url.trim();
    if (trimmed.startsWith('data:image/') && trimmed.contains(';base64,')) {
      try {
        final base64String = trimmed.split(';base64,').last;
        return MemoryImage(base64Decode(base64String));
      } catch (_) {
        return null;
      }
    }
    return NetworkImage(trimmed);
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(20),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Chọn ảnh cho cây',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _ImageSourceOption(
                      icon: Icons.photo_library_rounded,
                      label: 'Thư viện',
                      color: const Color(0xFF1976D2),
                      onTap: () => Navigator.pop(ctx, ImageSource.gallery),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _ImageSourceOption(
                      icon: Icons.camera_alt_rounded,
                      label: 'Máy ảnh',
                      color: const Color(0xFF43A047),
                      onTap: () => Navigator.pop(ctx, ImageSource.camera),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );

    if (source == null) return;

    try {
      final XFile? file = await picker.pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );
      if (file != null) {
        final bytes = await file.readAsBytes();
        final extension = file.path.split('.').last.toLowerCase();
        final format = extension == 'png' ? 'png' : 'jpeg';
        final base64String =
            'data:image/$format;base64,${base64Encode(bytes)}';
        setState(() {
          _imageUrlController.text = base64String;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text('Không thể chọn ảnh: $e')),
              ],
            ),
            backgroundColor: const Color(0xFFE53935),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _plantNameController = TextEditingController(text: widget.plant?.plantName ?? '');
    _locationController = TextEditingController(text: widget.plant?.location ?? '');
    _imageUrlController = TextEditingController(text: widget.plant?.imageUrl ?? '');
    _notesController = TextEditingController(text: widget.plant?.notes ?? '');
    _acquiredDate = widget.plant?.acquiredDate;

    if (widget.plant == null && widget.plantId != null) {
      context.read<PlantBloc>().add(GetPlantByIdEvent(widget.plantId!));
    }
  }

  @override
  void dispose() {
    _plantNameController.dispose();
    _locationController.dispose();
    _imageUrlController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SpeciesBloc>()..add(const GetAllSpeciesEvent()),
      child: BlocListener<SpeciesBloc, SpeciesState>(
        listener: (context, speciesState) {
          // Khi speciesList ve (dang edit) ma PlantBloc listener da chay truoc do
          // voi list rong, can sync _selectedSpecies lan nua.
          _syncSelectedSpecies(context);
        },
        child: BlocConsumer<PlantBloc, PlantState>(
        listener: (context, state) {
          if (state.status == PlantStatus.created) {
            context.go('/plants');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.white, size: 20),
                    SizedBox(width: 10),
                    Text('Thêm cây thành công!'),
                  ],
                ),
                backgroundColor: _primaryGreen,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            );
          } else if (state.status == PlantStatus.updated) {
            context.pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.white, size: 20),
                    SizedBox(width: 10),
                    Text('Cập nhật cây thành công!'),
                  ],
                ),
                backgroundColor: _primaryGreen,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            );
          } else if (state.status == PlantStatus.error &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.white, size: 20),
                    const SizedBox(width: 10),
                    Expanded(child: Text(state.errorMessage!)),
                  ],
                ),
                backgroundColor: const Color(0xFFE53935),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            );
          }

          if (state.selectedPlant != null &&
              widget.plant == null &&
              !_formSynced) {
            _plantNameController.text = state.selectedPlant!.plantName;
            _locationController.text = state.selectedPlant!.location ?? '';
            _imageUrlController.text = state.selectedPlant!.imageUrl ?? '';
            _notesController.text = state.selectedPlant!.notes ?? '';
            _acquiredDate = state.selectedPlant!.acquiredDate;
            _formSynced = true;
          }

          _syncSelectedSpecies(context);
        },
        builder: (context, state) {
          final isLoading = state.status == PlantStatus.creating ||
              state.status == PlantStatus.updating;

          return Scaffold(
            backgroundColor: _surfaceLight,
            appBar: AppBar(
              backgroundColor: const Color(0xFF43A047),
              foregroundColor: Colors.white,
              elevation: 0,
              title: Text(
                _isEditing ? 'Sửa cây' : 'Thêm cây mới',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              flexibleSpace: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF43A047), Color(0xFF2E7D32)],
                  ),
                ),
              ),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildImagePreview(),
                    const SizedBox(height: 20),
                    _buildImageUrlField(),
                    const SizedBox(height: 20),
                    _buildSectionTitle('1', 'Thông tin cây'),
                    const SizedBox(height: 10),
                    _buildPlantNameField(),
                    const SizedBox(height: 16),
                    _buildSectionTitle('2', 'Loài cây'),
                    const SizedBox(height: 10),
                    _buildSpeciesDropdown(context),
                    const SizedBox(height: 20),
                    _buildSectionTitle('3', 'Thông tin bổ sung'),
                    const SizedBox(height: 10),
                    _ModernTextField(
                      controller: _locationController,
                      label: 'Vị trí',
                      hint: 'VD: Phòng khách, Ban công',
                      icon: Icons.location_on_outlined,
                    ),
                    const SizedBox(height: 16),
                    _buildDateField(),
                    const SizedBox(height: 16),
                    _ModernTextField(
                      controller: _notesController,
                      label: 'Ghi chú',
                      hint: 'Thêm ghi chú về cây...',
                      icon: Icons.note_outlined,
                      maxLines: 4,
                      validator: (v) {
                        if (v != null && v.length > 500) {
                          return 'Ghi chú không được vượt quá 500 ký tự';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),
                    _ModernSubmitButton(
                      label: _isEditing ? 'Cập nhật cây' : 'Thêm cây mới',
                      icon: _isEditing ? Icons.check_rounded : Icons.add_rounded,
                      isLoading: isLoading,
                      onPressed: isLoading ? null : () => _onSubmit(context),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      ),
    );
  }

  Widget _buildSectionTitle(String number, String title) {
    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF43A047), Color(0xFF2E7D32)],
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: _textDark,
          ),
        ),
      ],
    );
  }

  Widget _buildImagePreview() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: _imageUrlController.text.isNotEmpty
            ? _buildNetworkOrMemoryImage(_imageUrlController.text)
            : _buildImagePlaceholder(),
      ),
    );
  }

  Widget _buildNetworkOrMemoryImage(String url) {
    final provider = _getImageProvider(url);
    if (provider == null) return _buildImagePlaceholder();
    return Image(
      image: provider,
      fit: BoxFit.cover,
      width: double.infinity,
      errorBuilder: (ctx, e, st) => _buildImagePlaceholder(),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFE8F5E9),
            const Color(0xFFC8E6C9),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF43A047).withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child:
                const Icon(Icons.eco_rounded, size: 40, color: _primaryGreen),
          ),
          const SizedBox(height: 12),
          const Text(
            'Hoặc chọn ảnh từ thư viện / chụp ảnh',
            style: TextStyle(
                fontSize: 13, color: _textMuted, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildImageUrlField() {
    final hasImage = _imageUrlController.text.isNotEmpty;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _pickImage,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.photo_library_rounded,
                          color: _primaryGreen, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        hasImage ? 'Đổi ảnh' : 'Chọn ảnh',
                        style: const TextStyle(
                          color: _primaryGreen,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (hasImage) ...[
            const SizedBox(width: 10),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  _imageUrlController.clear();
                  setState(() {});
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.delete_outline_rounded,
                          color: Color(0xFFE53935), size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'Xóa ảnh',
                        style: TextStyle(
                          color: Color(0xFFE53935),
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPlantNameField() {
    return _ModernTextField(
      controller: _plantNameController,
      label: 'Tên cây',
      hint: 'VD: Cây phòng khách, Monstera của mẹ',
      icon: Icons.eco_outlined,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Vui lòng nhập tên cây';
        }
        return null;
      },
    );
  }

  Widget _buildSpeciesDropdown(BuildContext context) {
    return BlocBuilder<SpeciesBloc, SpeciesState>(
      builder: (context, speciesState) {
        if (speciesState.isLoading) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final speciesList = speciesState.speciesList;
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: DropdownButtonFormField<Species>(
            value: _selectedSpecies,
            decoration: InputDecoration(
              prefixIcon: Container(
                padding: const EdgeInsets.all(12),
                child: const Icon(Icons.grass_outlined, color: _primaryGreen),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: _primaryGreen, width: 1.5),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
            hint: const Text('Chọn loài cây'),
            items: speciesList.map((species) {
              return DropdownMenuItem<Species>(
                value: species,
                child: Text(species.name),
              );
            }).toList(),
            onChanged: (species) => setState(() => _selectedSpecies = species),
          ),
        );
      },
    );
  }

  Widget _buildDateField() {
    return GestureDetector(
      onTap: () => _selectDate(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.calendar_today_outlined,
                  color: Color(0xFF1976D2), size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ngày nhận cây',
                    style: TextStyle(fontSize: 11, color: _textMuted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _acquiredDate != null
                        ? '${_acquiredDate!.day}/${_acquiredDate!.month}/${_acquiredDate!.year}'
                        : 'Chọn ngày',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _acquiredDate != null ? _textDark : _textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (_acquiredDate != null)
              GestureDetector(
                onTap: () => setState(() => _acquiredDate = null),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.close, size: 16, color: _textMuted),
                ),
              )
            else
              const Icon(Icons.arrow_forward_ios,
                  size: 16, color: _textMuted),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext ctx) async {
    final picked = await showDatePicker(
      context: ctx,
      initialDate: _acquiredDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _primaryGreen,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: _textDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _acquiredDate = picked);
    }
  }

  void _onSubmit(BuildContext ctx) {
    if (_formKey.currentState!.validate()) {
      final location = _locationController.text.trim().isEmpty
          ? null
          : _locationController.text.trim();
      final imageUrl = _imageUrlController.text.trim().isEmpty
          ? null
          : _imageUrlController.text.trim();
      final notes = _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim();

      if (_isEditing) {
        final plantId = widget.plant?.id ?? widget.plantId!;
        ctx.read<PlantBloc>().add(UpdatePlantEvent(
              plantId: plantId,
              plantName: _plantNameController.text.trim(),
              speciesId: _selectedSpecies!.id,
              location: location,
              imageUrl: imageUrl,
              acquiredDate: _acquiredDate,
              notes: notes,
            ));
      } else {
        ctx.read<PlantBloc>().add(CreatePlantEvent(
              plantName: _plantNameController.text.trim(),
              speciesId: _selectedSpecies!.id,
              location: location,
              imageUrl: imageUrl,
              acquiredDate: _acquiredDate,
              notes: notes,
            ));
      }
    }
  }

  // Tu dong chon species neu dang edit. Duoc goi tu ca PlantBloc va SpeciesBloc listener
  // de cover ca truong hop speciesList ve sau khi selectedPlant da co.
  void _syncSelectedSpecies(BuildContext context) {
    if (!_isEditing) return;
    if (_selectedSpecies != null) return;

    final plant = context.read<PlantBloc>().state.selectedPlant;
    if (plant?.speciesId == null) return;

    final speciesList = context.read<SpeciesBloc>().state.speciesList;
    if (speciesList.isEmpty) return;

    final match =
        speciesList.where((s) => s.id == plant!.speciesId).firstOrNull;
    if (match != null) {
      setState(() => _selectedSpecies = match);
    }
  }
}

class _ModernTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final int maxLines;
  final String? Function(String?)? validator;

  const _ModernTextField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        textCapitalization: TextCapitalization.sentences,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Container(
            padding: const EdgeInsets.all(12),
            child: Icon(icon, color: _primaryGreen, size: 22),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: _primaryGreen, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFE53935), width: 1.5),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }
}

class _ModernSubmitButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isLoading;
  final VoidCallback? onPressed;

  const _ModernSubmitButton({
    required this.label,
    required this.icon,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  State<_ModernSubmitButton> createState() => _ModernSubmitButtonState();
}

class _ModernSubmitButtonState extends State<_ModernSubmitButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        transform: Matrix4.diagonal3Values(
          _isPressed ? 0.97 : 1.0,
          _isPressed ? 0.97 : 1.0,
          1.0,
        ),
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF43A047), Color(0xFF2E7D32)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2E7D32)
                  .withValues(alpha: _isPressed ? 0.3 : 0.4),
              blurRadius: _isPressed ? 6 : 12,
              offset: Offset(0, _isPressed ? 3 : 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onPressed,
            borderRadius: BorderRadius.circular(16),
            child: Center(
              child: widget.isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(widget.icon, color: Colors.white, size: 22),
                        const SizedBox(width: 10),
                        Text(
                          widget.label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ImageSourceOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ImageSourceOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
