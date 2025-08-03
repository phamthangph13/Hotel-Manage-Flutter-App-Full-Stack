import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../config/app_theme.dart';
import '../../../config/constants.dart';
import '../../../controllers/hotel_provider.dart';
import '../../../models/room.dart';

class AddRoomScreen extends StatefulWidget {
  const AddRoomScreen({super.key});

  @override
  State<AddRoomScreen> createState() => _AddRoomScreenState();
}

class _AddRoomScreenState extends State<AddRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final _roomNumberController = TextEditingController();
  final _priceController = TextEditingController();
  final _capacityController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _floorController = TextEditingController();
  
  RoomType _selectedRoomType = RoomType.standard;
  RoomStatus _selectedRoomStatus = RoomStatus.available;
  bool _isLoading = false;
  
  final List<String> _amenities = [];
  final _amenityController = TextEditingController();

  @override
  void dispose() {
    _roomNumberController.dispose();
    _priceController.dispose();
    _capacityController.dispose();
    _descriptionController.dispose();
    _floorController.dispose();
    _amenityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thêm phòng mới'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveRoom,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    'Lưu',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.spacingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBasicInfoSection(),
              const SizedBox(height: AppConstants.spacingL),
              _buildRoomDetailsSection(),
              const SizedBox(height: AppConstants.spacingL),
              _buildAmenitiesSection(),
              const SizedBox(height: AppConstants.spacingXL),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thông tin cơ bản',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.spacingM),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _roomNumberController,
                    decoration: const InputDecoration(
                      labelText: 'Số phòng *',
                      hintText: 'VD: 101, A201',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập số phòng';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: AppConstants.spacingM),
                Expanded(
                  child: TextFormField(
                    controller: _floorController,
                    decoration: const InputDecoration(
                      labelText: 'Tầng',
                      hintText: 'VD: 1, 2, 3',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingM),
            DropdownButtonFormField<RoomType>(
              value: _selectedRoomType,
              decoration: const InputDecoration(
                labelText: 'Loại phòng *',
                border: OutlineInputBorder(),
              ),
              items: RoomType.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(type.displayName),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedRoomType = value;
                  });
                }
              },
            ),
            const SizedBox(height: AppConstants.spacingM),
            DropdownButtonFormField<RoomStatus>(
              value: _selectedRoomStatus,
              decoration: const InputDecoration(
                labelText: 'Trạng thái *',
                border: OutlineInputBorder(),
              ),
              items: RoomStatus.values.map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Text(status.displayName),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedRoomStatus = value;
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomDetailsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chi tiết phòng',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.spacingM),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _priceController,
                    decoration: const InputDecoration(
                      labelText: 'Giá phòng/đêm (VND) *',
                      hintText: '500000',
                      border: OutlineInputBorder(),
                      suffixText: 'VND',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập giá phòng';
                      }
                      final price = double.tryParse(value);
                      if (price == null || price < 0) {
                        return 'Giá phòng không hợp lệ';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: AppConstants.spacingM),
                Expanded(
                  child: TextFormField(
                    controller: _capacityController,
                    decoration: const InputDecoration(
                      labelText: 'Sức chứa *',
                      hintText: '2',
                      border: OutlineInputBorder(),
                      suffixText: 'người',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập sức chứa';
                      }
                      final capacity = int.tryParse(value);
                      if (capacity == null || capacity < 1 || capacity > AppConstants.maxRoomCapacity) {
                        return 'Sức chứa từ 1-${AppConstants.maxRoomCapacity} người';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingM),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Mô tả',
                hintText: 'Mô tả chi tiết về phòng...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              maxLength: AppConstants.maxDescriptionLength,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmenitiesSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tiện nghi',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.spacingM),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _amenityController,
                    decoration: const InputDecoration(
                      labelText: 'Thêm tiện nghi',
                      hintText: 'VD: WiFi, TV, Điều hòa',
                      border: OutlineInputBorder(),
                    ),
                    onFieldSubmitted: _addAmenity,
                  ),
                ),
                const SizedBox(width: AppConstants.spacingS),
                IconButton(
                  onPressed: () => _addAmenity(_amenityController.text),
                  icon: const Icon(Icons.add),
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingM),
            if (_amenities.isNotEmpty) ...[
              Wrap(
                spacing: AppConstants.spacingS,
                runSpacing: AppConstants.spacingS,
                children: _amenities.map((amenity) {
                  return Chip(
                    label: Text(amenity),
                    deleteIcon: const Icon(Icons.close, size: 18),
                    onDeleted: () => _removeAmenity(amenity),
                  );
                }).toList(),
              ),
            ] else
              Text(
                'Chưa có tiện nghi nào được thêm',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _addAmenity(String amenity) {
    final trimmedAmenity = amenity.trim();
    if (trimmedAmenity.isNotEmpty && !_amenities.contains(trimmedAmenity)) {
      setState(() {
        _amenities.add(trimmedAmenity);
        _amenityController.clear();
      });
    }
  }

  void _removeAmenity(String amenity) {
    setState(() {
      _amenities.remove(amenity);
    });
  }

  Future<void> _saveRoom() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final roomData = {
        'roomNumber': _roomNumberController.text.trim(),
        'type': _selectedRoomType.toString().split('.').last,
        'status': _selectedRoomStatus.toString().split('.').last,
        'pricePerNight': double.parse(_priceController.text),
        'capacity': int.parse(_capacityController.text),
        'amenities': List.from(_amenities),
        'description': _descriptionController.text.trim(),
        'floor': _floorController.text.trim().isNotEmpty 
            ? int.tryParse(_floorController.text.trim()) 
            : null,
      };

      final provider = Provider.of<HotelProvider>(context, listen: false);
      await provider.createRoom(roomData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppConstants.createSuccess),
            backgroundColor: AppTheme.successColor,
          ),
        );
        context.pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi khi tạo phòng: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}