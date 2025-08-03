import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../config/app_theme.dart';
import '../../../config/constants.dart';
import '../../../controllers/hotel_provider.dart';
import '../../../models/booking.dart';
import '../../../models/room.dart';
import '../../../models/guest.dart';

class AddBookingScreen extends StatefulWidget {
  const AddBookingScreen({super.key});

  @override
  State<AddBookingScreen> createState() => _AddBookingScreenState();
}

class _AddBookingScreenState extends State<AddBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _numberOfGuestsController = TextEditingController();
  final _totalAmountController = TextEditingController();
  final _paidAmountController = TextEditingController();
  final _specialRequestsController = TextEditingController();
  
  DateTime? _checkInDate;
  DateTime? _checkOutDate;
  Room? _selectedRoom;
  Guest? _selectedGuest;
  BookingStatus _selectedStatus = BookingStatus.confirmed;
  PaymentStatus _selectedPaymentStatus = PaymentStatus.pending;
  bool _isLoading = false;
  
  List<Room> _availableRooms = [];
  List<Guest> _guests = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _numberOfGuestsController.dispose();
    _totalAmountController.dispose();
    _paidAmountController.dispose();
    _specialRequestsController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final provider = Provider.of<HotelProvider>(context, listen: false);
    await Future.wait([
      provider.loadRooms(),
      provider.loadGuests(),
    ]);
    
    if (mounted) {
      setState(() {
        _availableRooms = provider.rooms.where((room) => room.status == RoomStatus.available).toList();
        _guests = provider.guests;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tạo đặt phòng mới'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveBooking,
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
              _buildGuestAndRoomSection(),
              const SizedBox(height: AppConstants.spacingL),
              _buildDateSection(),
              const SizedBox(height: AppConstants.spacingL),
              _buildBookingDetailsSection(),
              const SizedBox(height: AppConstants.spacingL),
              _buildPaymentSection(),
              const SizedBox(height: AppConstants.spacingL),
              _buildAdditionalInfoSection(),
              const SizedBox(height: AppConstants.spacingXL),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuestAndRoomSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Khách hàng và Phòng',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.spacingM),
            DropdownButtonFormField<Guest>(
              value: _selectedGuest,
              decoration: const InputDecoration(
                labelText: 'Khách hàng *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              hint: const Text('Chọn khách hàng'),
              items: _guests.map((guest) {
                return DropdownMenuItem(
                  value: guest,
                  child: Text('${guest.firstName} ${guest.lastName} - ${guest.email}'),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedGuest = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Vui lòng chọn khách hàng';
                }
                return null;
              },
            ),
            const SizedBox(height: AppConstants.spacingM),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Navigate to add guest screen
                      context.push('/guests/add').then((_) => _loadData());
                    },
                    icon: const Icon(Icons.person_add),
                    label: const Text('Thêm khách mới'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingM),
            DropdownButtonFormField<Room>(
              value: _selectedRoom,
              decoration: const InputDecoration(
                labelText: 'Phòng *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.hotel),
              ),
              hint: const Text('Chọn phòng'),
              items: _availableRooms.map((room) {
                return DropdownMenuItem(
                  value: room,
                  child: Text('${room.roomNumber} - ${room.type.displayName} (${room.pricePerNight.toStringAsFixed(0)} VND/đêm)'),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedRoom = value;
                  if (value != null) {
                    _calculateTotalAmount();
                  }
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Vui lòng chọn phòng';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thời gian',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.spacingM),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _selectCheckInDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Ngày nhận phòng *',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(
                        _checkInDate != null
                            ? _formatDate(_checkInDate!)
                            : 'Chọn ngày nhận phòng',
                        style: TextStyle(
                          color: _checkInDate != null
                              ? Theme.of(context).textTheme.bodyLarge?.color
                              : Theme.of(context).hintColor,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppConstants.spacingM),
                Expanded(
                  child: InkWell(
                    onTap: _selectCheckOutDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Ngày trả phòng *',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(
                        _checkOutDate != null
                            ? _formatDate(_checkOutDate!)
                            : 'Chọn ngày trả phòng',
                        style: TextStyle(
                          color: _checkOutDate != null
                              ? Theme.of(context).textTheme.bodyLarge?.color
                              : Theme.of(context).hintColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_checkInDate != null && _checkOutDate != null)
              Padding(
                padding: const EdgeInsets.only(top: AppConstants.spacingM),
                child: Container(
                  padding: const EdgeInsets.all(AppConstants.spacingS),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(AppConstants.radiusM),
                  ),
                  child: Text(
                    'Số đêm: ${_checkOutDate!.difference(_checkInDate!).inDays}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[700],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingDetailsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chi tiết đặt phòng',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.spacingM),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _numberOfGuestsController,
                    decoration: const InputDecoration(
                      labelText: 'Số khách *',
                      hintText: '2',
                      border: OutlineInputBorder(),
                      suffixText: 'người',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng nhập số khách';
                      }
                      final guests = int.tryParse(value);
                      if (guests == null || guests < 1) {
                        return 'Số khách phải lớn hơn 0';
                      }
                      if (_selectedRoom != null && guests > _selectedRoom!.capacity) {
                        return 'Vượt quá sức chứa phòng (${_selectedRoom!.capacity})';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: AppConstants.spacingM),
                Expanded(
                  child: DropdownButtonFormField<BookingStatus>(
                    value: _selectedStatus,
                    decoration: const InputDecoration(
                      labelText: 'Trạng thái *',
                      border: OutlineInputBorder(),
                    ),
                    items: BookingStatus.values.map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status.displayName),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedStatus = value;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thanh toán',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.spacingM),
            TextFormField(
              controller: _totalAmountController,
              decoration: const InputDecoration(
                labelText: 'Tổng tiền (VND) *',
                border: OutlineInputBorder(),
                suffixText: 'VND',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập tổng tiền';
                }
                final amount = double.tryParse(value);
                if (amount == null || amount < 0) {
                  return 'Tổng tiền không hợp lệ';
                }
                return null;
              },
            ),
            const SizedBox(height: AppConstants.spacingM),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _paidAmountController,
                    decoration: const InputDecoration(
                      labelText: 'Đã thanh toán (VND)',
                      border: OutlineInputBorder(),
                      suffixText: 'VND',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value != null && value.trim().isNotEmpty) {
                        final paidAmount = double.tryParse(value);
                        if (paidAmount == null || paidAmount < 0) {
                          return 'Số tiền không hợp lệ';
                        }
                        final totalAmount = double.tryParse(_totalAmountController.text);
                        if (totalAmount != null && paidAmount > totalAmount) {
                          return 'Không được vượt quá tổng tiền';
                        }
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: AppConstants.spacingM),
                Expanded(
                  child: DropdownButtonFormField<PaymentStatus>(
                    value: _selectedPaymentStatus,
                    decoration: const InputDecoration(
                      labelText: 'Trạng thái thanh toán',
                      border: OutlineInputBorder(),
                    ),
                    items: PaymentStatus.values.map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status.displayName),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedPaymentStatus = value;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdditionalInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thông tin bổ sung',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.spacingM),
            TextFormField(
              controller: _specialRequestsController,
              decoration: const InputDecoration(
                labelText: 'Yêu cầu đặc biệt',
                hintText: 'Ghi chú thêm về yêu cầu của khách...',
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

  Future<void> _selectCheckInDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _checkInDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('vi', 'VN'),
    );
    if (picked != null && picked != _checkInDate) {
      setState(() {
        _checkInDate = picked;
        if (_checkOutDate != null && _checkOutDate!.isBefore(picked)) {
          _checkOutDate = null;
        }
        _calculateTotalAmount();
      });
    }
  }

  Future<void> _selectCheckOutDate() async {
    if (_checkInDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn ngày nhận phòng trước'),
        ),
      );
      return;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _checkOutDate ?? _checkInDate!.add(const Duration(days: 1)),
      firstDate: _checkInDate!.add(const Duration(days: 1)),
      lastDate: _checkInDate!.add(const Duration(days: AppConstants.maxBookingDays)),
      locale: const Locale('vi', 'VN'),
    );
    if (picked != null && picked != _checkOutDate) {
      setState(() {
        _checkOutDate = picked;
        _calculateTotalAmount();
      });
    }
  }

  void _calculateTotalAmount() {
    if (_selectedRoom != null && _checkInDate != null && _checkOutDate != null) {
      final nights = _checkOutDate!.difference(_checkInDate!).inDays;
      final totalAmount = _selectedRoom!.pricePerNight * nights;
      _totalAmountController.text = totalAmount.toStringAsFixed(0);
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Future<void> _saveBooking() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_checkInDate == null || _checkOutDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn ngày nhận phòng và trả phòng'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final bookingData = {
        'guestId': _selectedGuest!.id,
        'roomId': _selectedRoom!.id,
        'checkInDate': _checkInDate!.toIso8601String(),
        'checkOutDate': _checkOutDate!.toIso8601String(),
        'numberOfGuests': int.parse(_numberOfGuestsController.text),
        'totalAmount': double.parse(_totalAmountController.text),
        'paidAmount': _paidAmountController.text.trim().isNotEmpty 
            ? double.parse(_paidAmountController.text) 
            : 0.0,
        'status': _selectedStatus.toString().split('.').last,
        'paymentStatus': _selectedPaymentStatus.toString().split('.').last,
        'specialRequests': _specialRequestsController.text.trim().isNotEmpty 
            ? _specialRequestsController.text.trim() 
            : null,
      };

      final provider = Provider.of<HotelProvider>(context, listen: false);
      await provider.createBooking(bookingData);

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
            content: Text('Lỗi khi tạo đặt phòng: $e'),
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