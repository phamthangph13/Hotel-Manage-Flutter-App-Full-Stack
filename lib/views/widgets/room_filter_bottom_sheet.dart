import 'package:flutter/material.dart';
import '../../config/constants.dart';
import '../../models/room.dart';

class RoomFilterBottomSheet extends StatefulWidget {
  final RoomStatus? selectedStatus;
  final RoomType? selectedType;
  final int? selectedFloor;
  final Function(RoomStatus?, RoomType?, int?) onApplyFilters;

  const RoomFilterBottomSheet({
    super.key,
    this.selectedStatus,
    this.selectedType,
    this.selectedFloor,
    required this.onApplyFilters,
  });

  @override
  State<RoomFilterBottomSheet> createState() => _RoomFilterBottomSheetState();
}

class _RoomFilterBottomSheetState extends State<RoomFilterBottomSheet> {
  RoomStatus? _selectedStatus;
  RoomType? _selectedType;
  int? _selectedFloor;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.selectedStatus;
    _selectedType = widget.selectedType;
    _selectedFloor = widget.selectedFloor;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: AppConstants.spacingL,
        right: AppConstants.spacingL,
        top: AppConstants.spacingL,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppConstants.spacingL,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: AppConstants.spacingL),
          _buildStatusFilter(),
          const SizedBox(height: AppConstants.spacingL),
          _buildTypeFilter(),
          const SizedBox(height: AppConstants.spacingL),
          _buildFloorFilter(),
          const SizedBox(height: AppConstants.spacingXL),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Lọc phòng',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }

  Widget _buildStatusFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Trạng thái phòng',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppConstants.spacingM),
        Wrap(
          spacing: AppConstants.spacingS,
          runSpacing: AppConstants.spacingS,
          children: [
            _buildFilterChip(
              label: 'Tất cả',
              isSelected: _selectedStatus == null,
              onTap: () {
                setState(() {
                  _selectedStatus = null;
                });
              },
            ),
            ...RoomStatus.values.map((status) {
              return _buildFilterChip(
                label: status.displayName,
                isSelected: _selectedStatus == status,
                onTap: () {
                  setState(() {
                    _selectedStatus = status;
                  });
                },
              );
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildTypeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Loại phòng',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppConstants.spacingM),
        Wrap(
          spacing: AppConstants.spacingS,
          runSpacing: AppConstants.spacingS,
          children: [
            _buildFilterChip(
              label: 'Tất cả',
              isSelected: _selectedType == null,
              onTap: () {
                setState(() {
                  _selectedType = null;
                });
              },
            ),
            ...RoomType.values.map((type) {
              return _buildFilterChip(
                label: type.displayName,
                isSelected: _selectedType == type,
                onTap: () {
                  setState(() {
                    _selectedType = type;
                  });
                },
              );
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildFloorFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tầng',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppConstants.spacingM),
        Wrap(
          spacing: AppConstants.spacingS,
          runSpacing: AppConstants.spacingS,
          children: [
            _buildFilterChip(
              label: 'Tất cả',
              isSelected: _selectedFloor == null,
              onTap: () {
                setState(() {
                  _selectedFloor = null;
                });
              },
            ),
            ...List.generate(10, (index) => index + 1).map((floor) {
              return _buildFilterChip(
                label: 'Tầng $floor',
                isSelected: _selectedFloor == floor,
                onTap: () {
                  setState(() {
                    _selectedFloor = floor;
                  });
                },
              );
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
      checkmarkColor: Theme.of(context).colorScheme.primary,
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () {
              setState(() {
                _selectedStatus = null;
                _selectedType = null;
                _selectedFloor = null;
              });
            },
            child: const Text('Xóa bộ lọc'),
          ),
        ),
        const SizedBox(width: AppConstants.spacingM),
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              widget.onApplyFilters(_selectedStatus, _selectedType, _selectedFloor);
              Navigator.of(context).pop();
            },
            child: const Text('Áp dụng'),
          ),
        ),
      ],
    );
  }
}