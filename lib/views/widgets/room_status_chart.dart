import 'package:flutter/material.dart';
import '../../config/constants.dart';
import '../../config/app_theme.dart';
import '../../models/room.dart';

class RoomStatusChart extends StatelessWidget {
  const RoomStatusChart({super.key});

  @override
  Widget build(BuildContext context) {
    // Mock data - replace with real data from provider
    final statusData = {
      RoomStatus.available: 45,
      RoomStatus.occupied: 60,
      RoomStatus.maintenance: 8,
      RoomStatus.cleaning: 5,
      RoomStatus.reserved: 2,
    };

    final total = statusData.values.reduce((a, b) => a + b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        child: Column(
          children: [
            _buildChart(context, statusData, total),
            const SizedBox(height: AppConstants.spacingL),
            _buildLegend(context, statusData, total),
          ],
        ),
      ),
    );
  }

  Widget _buildChart(BuildContext context, Map<RoomStatus, int> data, int total) {
    return SizedBox(
      height: 200,
      child: CustomPaint(
        painter: PieChartPainter(data, total),
        child: Container(),
      ),
    );
  }

  Widget _buildLegend(BuildContext context, Map<RoomStatus, int> data, int total) {
    return Column(
      children: data.entries.map((entry) {
        final percentage = (entry.value / total * 100).round();
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingXS),
          child: Row(
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: _getStatusColor(entry.key),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppConstants.spacingS),
              Expanded(
                child: Text(
                  entry.key.displayName,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              Text(
                '${entry.value} ($percentage%)',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Color _getStatusColor(RoomStatus status) {
    switch (status) {
      case RoomStatus.available:
        return AppTheme.successColor;
      case RoomStatus.occupied:
        return AppTheme.primaryColor;
      case RoomStatus.maintenance:
        return AppTheme.errorColor;
      case RoomStatus.cleaning:
        return AppTheme.warningColor;
      case RoomStatus.reserved:
        return AppTheme.infoColor;
    }
  }
}

class PieChartPainter extends CustomPainter {
  final Map<RoomStatus, int> data;
  final int total;

  PieChartPainter(this.data, this.total);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 * 0.8;
    
    double startAngle = -90 * (3.14159 / 180); // Start from top
    
    for (final entry in data.entries) {
      final sweepAngle = (entry.value / total) * 2 * 3.14159;
      
      final paint = Paint()
        ..color = _getStatusColor(entry.key)
        ..style = PaintingStyle.fill;
      
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );
      
      startAngle += sweepAngle;
    }
    
    // Draw center circle for donut effect
    final centerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(center, radius * 0.4, centerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;

  Color _getStatusColor(RoomStatus status) {
    switch (status) {
      case RoomStatus.available:
        return AppTheme.successColor;
      case RoomStatus.occupied:
        return AppTheme.primaryColor;
      case RoomStatus.maintenance:
        return AppTheme.errorColor;
      case RoomStatus.cleaning:
        return AppTheme.warningColor;
      case RoomStatus.reserved:
        return AppTheme.infoColor;
    }
  }
}