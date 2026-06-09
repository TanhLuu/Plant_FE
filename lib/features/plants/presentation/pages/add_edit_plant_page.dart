import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/plant_entity.dart';
import '../../../species/domain/entities/species_entity.dart';
import '../../../species/presentation/bloc/species_bloc.dart';
import '../../../species/presentation/bloc/species_event.dart';
import '../../../species/presentation/bloc/species_state.dart';
import '../bloc/plant_bloc.dart';
import '../bloc/plant_event.dart';
import '../bloc/plant_state.dart';
import '../../../../injection_container.dart';

class AddEditPlantPage extends StatefulWidget {
  final Plant? plant;
  final int? plantId;

  const AddEditPlantPage({super.key, this.plant, this.plantId});

  @override
  State<AddEditPlantPage> createState() => _AddEditPlantPageState();
}

class _AddEditPlantPageState extends State<AddEditPlantPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _locationController;
  late TextEditingController _imageUrlController;
  late TextEditingController _notesController;

  DateTime? _acquiredDate;
  Species? _selectedSpecies;
  bool get _isEditing => widget.plant != null || widget.plantId != null;

  @override
  void initState() {
    super.initState();
    _locationController = TextEditingController(text: widget.plant?.location ?? '');
    _imageUrlController = TextEditingController(text: widget.plant?.imageUrl ?? '');
    _notesController = TextEditingController(text: widget.plant?.notes ?? '');
    _acquiredDate = widget.plant?.acquiredDate;

    if (widget.plant == null && widget.plantId != null) {
      context.read<PlantBloc>().add(GetPlantByIdEvent(widget.plantId!));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isEditing && widget.plant?.speciesId != null && _selectedSpecies == null) {
      final speciesState = context.read<SpeciesBloc>().state;
      if (speciesState.speciesList.isNotEmpty) {
        final matchingSpecies = speciesState.speciesList.where(
          (s) => s.id == widget.plant!.speciesId,
        ).firstOrNull;
        if (matchingSpecies != null) {
          setState(() {
            _selectedSpecies = matchingSpecies;
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _locationController.dispose();
    _imageUrlController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SpeciesBloc>()..add(const GetAllSpeciesEvent()),
      child: BlocConsumer<PlantBloc, PlantState>(
        listener: (context, state) {
          if (state.status == PlantStatus.created) {
            context.go('/plants');
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Thêm cây thành công!'),
                backgroundColor: Colors.green,
              ),
            );
          } else if (state.status == PlantStatus.updated) {
            context.pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Cập nhật cây thành công!'),
                backgroundColor: Colors.green,
              ),
            );
          } else if (state.status == PlantStatus.error && state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Colors.red,
              ),
            );
          }

          if (state.selectedPlant != null &&
              widget.plant == null &&
              _selectedSpecies == null) {
            _locationController.text = state.selectedPlant!.location ?? '';
            _imageUrlController.text = state.selectedPlant!.imageUrl ?? '';
            _notesController.text = state.selectedPlant!.notes ?? '';
            _acquiredDate = state.selectedPlant!.acquiredDate;
          }

          if (_isEditing && state.selectedPlant != null) {
            final plant = state.selectedPlant!;
            if (plant.speciesId != null && _selectedSpecies == null) {
              final speciesState = context.read<SpeciesBloc>().state;
              final matchingSpecies = speciesState.speciesList.where(
                (s) => s.id == plant.speciesId,
              ).firstOrNull;
              if (matchingSpecies != null) {
                setState(() {
                  _selectedSpecies = matchingSpecies;
                });
              }
            }
          }
        },
        builder: (context, state) {
          final isLoading = state.status == PlantStatus.creating ||
              state.status == PlantStatus.updating;

          return Scaffold(
            appBar: AppBar(
              title: Text(_isEditing ? 'Sửa cây' : 'Thêm cây mới'),
              centerTitle: true,
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildImagePreview(),
                    const SizedBox(height: 16),
                    _buildImageUrlField(),
                    const SizedBox(height: 16),
                    _buildSpeciesDropdown(context),
                    const SizedBox(height: 16),
                    _buildLocationField(),
                    const SizedBox(height: 16),
                    _buildAcquiredDateField(),
                    const SizedBox(height: 16),
                    _buildNotesField(),
                    const SizedBox(height: 32),
                    _buildSubmitButton(isLoading),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSpeciesDropdown(BuildContext context) {
    return BlocBuilder<SpeciesBloc, SpeciesState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final speciesList = state.speciesList;

        return DropdownButtonFormField<Species>(
          value: _selectedSpecies,
          decoration: InputDecoration(
            labelText: 'Loài cây *',
            prefixIcon: const Icon(Icons.category),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          hint: const Text('Chọn loài cây'),
          items: speciesList.map((species) {
            return DropdownMenuItem<Species>(
              value: species,
              child: Text(species.name),
            );
          }).toList(),
          onChanged: (species) {
            setState(() {
              _selectedSpecies = species;
            });
          },
          validator: (value) {
            if (value == null) {
              return 'Vui lòng chọn loài cây';
            }
            return null;
          },
        );
      },
    );
  }

  Widget _buildImagePreview() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: _imageUrlController.text.isNotEmpty
          ? ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                _imageUrlController.text,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (_, __, ___) => _buildImagePlaceholder(),
              ),
            )
          : _buildImagePlaceholder(),
    );
  }

  Widget _buildImagePlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.image_outlined,
          size: 64,
          color: Colors.grey[400],
        ),
        const SizedBox(height: 8),
        Text(
          'Nhập URL hình ảnh bên dưới',
          style: TextStyle(color: Colors.grey[500]),
        ),
      ],
    );
  }

  Widget _buildImageUrlField() {
    return TextFormField(
      controller: _imageUrlController,
      decoration: InputDecoration(
        labelText: 'URL Hình ảnh',
        hintText: 'https://example.com/plant.jpg',
        prefixIcon: const Icon(Icons.image),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        suffixIcon: IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            _imageUrlController.clear();
            setState(() {});
          },
        ),
      ),
      keyboardType: TextInputType.url,
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildLocationField() {
    return TextFormField(
      controller: _locationController,
      decoration: InputDecoration(
        labelText: 'Vị trí',
        hintText: 'Ví dụ: Phòng khách, Ban công',
        prefixIcon: const Icon(Icons.location_on),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      textCapitalization: TextCapitalization.sentences,
      validator: (value) {
        if (value != null && value.length > 100) {
          return 'Vị trí không được vượt quá 100 ký tự';
        }
        return null;
      },
    );
  }

  Widget _buildAcquiredDateField() {
    return InkWell(
      onTap: () => _selectDate(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Ngày nhận cây',
          prefixIcon: const Icon(Icons.calendar_today),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          suffixIcon: _acquiredDate != null
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(() => _acquiredDate = null),
                )
              : null,
        ),
        child: Text(
          _acquiredDate != null
              ? '${_acquiredDate!.day}/${_acquiredDate!.month}/${_acquiredDate!.year}'
              : 'Chọn ngày',
          style: TextStyle(
            color: _acquiredDate != null ? Colors.black : Colors.grey[500],
          ),
        ),
      ),
    );
  }

  Widget _buildNotesField() {
    return TextFormField(
      controller: _notesController,
      decoration: InputDecoration(
        labelText: 'Ghi chú',
        hintText: 'Thêm ghi chú về cây...',
        prefixIcon: const Icon(Icons.note),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        alignLabelWithHint: true,
      ),
      maxLines: 4,
      textCapitalization: TextCapitalization.sentences,
      validator: (value) {
        if (value != null && value.length > 500) {
          return 'Ghi chú không được vượt quá 500 ký tự';
        }
        return null;
      },
    );
  }

  Widget _buildSubmitButton(bool isLoading) {
    return SizedBox(
      height: 50,
      child: ElevatedButton(
        onPressed: isLoading ? null : _onSubmit,
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                _isEditing ? 'Cập nhật' : 'Thêm cây',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _acquiredDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _acquiredDate = picked);
    }
  }

  void _onSubmit() {
    if (_formKey.currentState!.validate()) {
      if (_selectedSpecies == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Vui lòng chọn loài cây'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final location =
          _locationController.text.trim().isEmpty ? null : _locationController.text.trim();
      final imageUrl =
          _imageUrlController.text.trim().isEmpty ? null : _imageUrlController.text.trim();
      final notes =
          _notesController.text.trim().isEmpty ? null : _notesController.text.trim();

      if (_isEditing) {
        final plantId = widget.plant?.id ?? widget.plantId!;
        context.read<PlantBloc>().add(UpdatePlantEvent(
              plantId: plantId,
              plantName: _selectedSpecies!.name,
              speciesId: _selectedSpecies!.id,
              location: location,
              imageUrl: imageUrl,
              acquiredDate: _acquiredDate,
              notes: notes,
            ));
      } else {
        context.read<PlantBloc>().add(CreatePlantEvent(
              plantName: _selectedSpecies!.name,
              speciesId: _selectedSpecies!.id,
              location: location,
              imageUrl: imageUrl,
              acquiredDate: _acquiredDate,
              notes: notes,
            ));
      }
    }
  }
}
