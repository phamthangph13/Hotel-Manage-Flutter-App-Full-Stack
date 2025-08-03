import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../controllers/hotel_provider.dart';
import '../../../models/booking.dart';
import '../../../models/room.dart';
import '../../../models/guest.dart';
import '../../../config/constants.dart';

class BookingFormScreen extends StatefulWidget {
  final Booking? booking;

  const BookingFormScreen({super.key, this.booking});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _guestNameController = TextEditingController();
  final _guestEmailController = TextEditingController();
  final _guestPhoneController = TextEditingController();
  final _numberOfGuestsController = TextEditingController();
  final _specialRequestsController = TextEditingController();
  
  DateTime? _checkInDate;
  DateTime? _checkOutDate;
  Room? _selectedRoom;
  BookingStatus _selectedStatus = BookingStatus.pending;
  bool _isLoading = false;
  List<Room> _availableRooms = [];
  List<Guest> _guests = [];
  Guest? _selectedGuest;

  bool get _isEditing => widget.booking != null;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final provider = Provider.of<HotelProvider>(context, listen: false);
    await provider.loadRooms();
    await provider.loadGuests();
    
    setState(() {
      _availableRooms = provider.rooms.where((room) => 
        room.status == RoomStatus.available || 
        (_isEditing && room.roomNumber == widget.booking?.room?.roomNumber)
      ).toList();
      _guests = provider.guests;
    });
    
    // Populate fields after loading data if editing
    if (_isEditing) {
      _populateFields();
    }
  }

  void _populateFields() {
    final booking = widget.booking!;
    _guestNameController.text = booking.guest?.fullName ?? '';
    _guestEmailController.text = booking.guest?.email ?? '';
    _guestPhoneController.text = booking.guest?.phone ?? '';
    _numberOfGuestsController.text = booking.numberOfGuests.toString();
    _specialRequestsController.text = booking.specialRequests ?? '';
    _checkInDate = booking.checkInDate;
    _checkOutDate = booking.checkOutDate;
    _selectedStatus = booking.status;
    
    // Find the room
    try {
      _selectedRoom = _availableRooms.firstWhere(
        (room) => room.roomNumber == booking.room?.roomNumber,
      );
    } catch (e) {
      // If room not found in available rooms, set to null
      _selectedRoom = null;
      // Show warning to user
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Phòng ${booking.room?.roomNumber} hiện không có sẵn trong danh sách'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      });
    }
    
    // Try to find existing guest
    try {
      _selectedGuest = _guests.firstWhere(
        (guest) => guest.email == booking.guest?.email,
      );
    } catch (e) {
      _selectedGuest = null;
    }
  }

  @override
  void dispose() {
    _guestNameController.dispose();
    _guestEmailController.dispose();
    _guestPhoneController.dispose();
    _numberOfGuestsController.dispose();
    _specialRequestsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Chỉnh sửa Booking' : 'Tạo Booking mới'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Guest Information Section
            _buildSectionHeader('Thông tin khách hàng', Icons.person),
            const SizedBox(height: 16),
            _buildGuestSelector(),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _guestNameController,
              label: 'Tên khách hàng *',
              icon: Icons.person,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập tên khách hàng';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _guestEmailController,
                    label: 'Email *',
                    icon: Icons.email,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập email';
                      }
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                        return 'Email không hợp lệ';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(
                    controller: _guestPhoneController,
                    label: 'Số điện thoại *',
                    icon: Icons.phone,
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập số điện thoại';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Booking Details Section
            _buildSectionHeader('Chi tiết đặt phòng', Icons.hotel),
            const SizedBox(height: 16),
            _buildRoomSelector(),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _numberOfGuestsController,
              label: 'Số lượng khách *',
              icon: Icons.people,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập số lượng khách';
                }
                final guests = int.tryParse(value);
                if (guests == null || guests < 1) {
                  return 'Số lượng khách phải lớn hơn 0';
                }
                if (_selectedRoom != null && guests > _selectedRoom!.capacity) {
                  return 'Số khách vượt quá sức chứa phòng (${_selectedRoom!.capacity})';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDateSelector(
                    label: 'Ngày nhận phòng *',
                    date: _checkInDate,
                    onDateSelected: (date) {
                      setState(() {
                        _checkInDate = date;
                        // Reset checkout date if it's before checkin
                        if (_checkOutDate != null && _checkOutDate!.isBefore(date)) {
                          _checkOutDate = null;
                        }
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildDateSelector(
                    label: 'Ngày trả phòng *',
                    date: _checkOutDate,
                    onDateSelected: (date) {
                      setState(() {
                        _checkOutDate = date;
                      });
                    },
                    firstDate: _checkInDate?.add(const Duration(days: 1)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildBookingStatusSelector(),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _specialRequestsController,
              label: 'Yêu cầu đặc biệt',
              icon: Icons.note,
              maxLines: 3,
              hintText: 'Ví dụ: Phòng tầng cao, giường đôi, không hút thuốc...',
            ),
            const SizedBox(height: 24),
            
            // Price Summary
            if (_selectedRoom != null && _checkInDate != null && _checkOutDate != null)
              _buildPriceSummary(),
            
            const SizedBox(height: 32),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isLoading ? null : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Hủy'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveBooking,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[600],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(_isEditing ? 'Cập nhật' : 'Tạo Booking'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.blue[600], size: 24),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blue[600],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    int maxLines = 1,
    String? hintText,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }

  Widget _buildGuestSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Chọn khách hàng có sẵn (tùy chọn)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<Guest>(
          value: _selectedGuest,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.person_search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          hint: const Text('Chọn khách hàng có sẵn'),
          items: _guests.map((guest) {
            return DropdownMenuItem<Guest>(
              value: guest,
              child: Text('${guest.firstName} ${guest.lastName} (${guest.email})'),
            );
          }).toList(),
          onChanged: (guest) {
            setState(() {
              _selectedGuest = guest;
              if (guest != null) {
                _guestNameController.text = '${guest.firstName} ${guest.lastName}';
                _guestEmailController.text = guest.email;
                _guestPhoneController.text = guest.phone;
              }
            });
          },
        ),
      ],
    );
  }

  Widget _buildRoomSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Chọn phòng *',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<Room>(
          value: _selectedRoom,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.door_front_door),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          hint: const Text('Chọn phòng'),
          validator: (value) {
            if (value == null) {
              return 'Vui lòng chọn phòng';
            }
            return null;
          },
          items: _availableRooms.map((room) {
            return DropdownMenuItem<Room>(
              value: room,
              child: Text(
                '${room.roomNumber} - ${room.type.displayName} (${room.capacity} khách) - ${AppConstants.currencySymbol}${room.pricePerNight.toStringAsFixed(0)}/đêm',
              ),
            );
          }).toList(),
          onChanged: (room) {
            setState(() {
              _selectedRoom = room;
            });
          },
        ),
      ],
    );
  }

  Widget _buildDateSelector({
    required String label,
    required DateTime? date,
    required Function(DateTime) onDateSelected,
    DateTime? firstDate,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final selectedDate = await showDatePicker(
              context: context,
              initialDate: date ?? DateTime.now(),
              firstDate: firstDate ?? DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (selectedDate != null) {
              onDateSelected(selectedDate);
            }
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[400]!),
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey[50],
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today),
                const SizedBox(width: 8),
                Text(
                  date != null
                      ? '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}'
                      : 'Chọn ngày',
                  style: TextStyle(
                    color: date != null ? Colors.black : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBookingStatusSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Trạng thái booking *',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: BookingStatus.values.map((status) {
            final isSelected = _selectedStatus == status;
            return FilterChip(
              label: Text(status.displayName),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedStatus = status;
                });
              },
              selectedColor: _getStatusColor(status).withOpacity(0.2),
              checkmarkColor: _getStatusColor(status),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPriceSummary() {
    final nights = _checkOutDate!.difference(_checkInDate!).inDays;
    final roomPrice = _selectedRoom!.pricePerNight * nights;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tóm tắt giá',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue[600],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Phòng ${_selectedRoom!.roomNumber} x $nights đêm'),
              Text('${AppConstants.currencySymbol}${roomPrice.toStringAsFixed(0)}'),
            ],
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tổng cộng',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                '${AppConstants.currencySymbol}${roomPrice.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return Colors.orange;
      case BookingStatus.confirmed:
        return Colors.green;
      case BookingStatus.checkedIn:
        return Colors.blue;
      case BookingStatus.checkedOut:
        return Colors.grey;
      case BookingStatus.cancelled:
        return Colors.red;
      case BookingStatus.noShow:
        return Colors.purple;
    }
  }

  Future<void> _saveBooking() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_checkInDate == null || _checkOutDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn ngày nhận và trả phòng'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final provider = Provider.of<HotelProvider>(context, listen: false);
      
      final nights = _checkOutDate!.difference(_checkInDate!).inDays;
      final totalAmount = _selectedRoom!.pricePerNight * nights;
      
      // If no guest is selected, we need to create guest data inline
      String? guestId;
      if (_selectedGuest != null) {
        guestId = _selectedGuest!.id;
      }
      
      final bookingData = {
        if (guestId != null) 'guestId': guestId,
        'roomId': _selectedRoom!.id,
        'guestName': _guestNameController.text.trim(),
        'guestEmail': _guestEmailController.text.trim(),
        'guestPhone': _guestPhoneController.text.trim(),
        'roomNumber': _selectedRoom!.roomNumber,
        'checkInDate': DateTime(_checkInDate!.year, _checkInDate!.month, _checkInDate!.day).toIso8601String(),
        'checkOutDate': DateTime(_checkOutDate!.year, _checkOutDate!.month, _checkOutDate!.day).toIso8601String(),
        'numberOfGuests': int.parse(_numberOfGuestsController.text),
        'status': _selectedStatus.toString().split('.').last,
        'totalAmount': totalAmount,
        'specialRequests': _specialRequestsController.text.trim(),
        'services': [], // Empty for now, can be extended later
      };

      bool success;
      if (_isEditing) {
        success = await provider.updateBooking(widget.booking!.id, bookingData);
      } else {
        final result = await provider.createBooking(bookingData);
        success = result != null;
      }

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _isEditing
                    ? 'Cập nhật booking thành công'
                    : 'Tạo booking thành công',
              ),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _isEditing
                    ? 'Lỗi khi cập nhật booking'
                    : 'Lỗi khi tạo booking',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: $e'),
            backgroundColor: Colors.red,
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