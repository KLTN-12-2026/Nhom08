import 'package:flutter/material.dart';
import 'package:trove/core/config/themes/app_colors.dart';

class WeatherWidget extends StatefulWidget {
  final String? location;
  final double? temperature;
  final String? condition;
  final int? humidity;
  final double? windSpeed;

  const WeatherWidget({
    Key? key,
    this.location,
    this.temperature,
    this.condition,
    this.humidity,
    this.windSpeed,
  }) : super(key: key);

  @override
  State<WeatherWidget> createState() => _WeatherWidgetState();
}

class _WeatherWidgetState extends State<WeatherWidget>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    // Mock data
    final displayLocation = widget.location ?? 'Hồ Chí Minh';
    final displayTemp = widget.temperature ?? 32.0;
    final displayCondition = widget.condition ?? 'Nắng';
    final displayHumidity = widget.humidity ?? 65;
    final displayWindSpeed = widget.windSpeed ?? 12.5;

    return GestureDetector(
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: _isExpanded
                ? primaryColor.withOpacity(0.5)
                : Colors.transparent,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.15),
              blurRadius: _isExpanded ? 20 : 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Row: Location, Time, Icon
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: primaryColor,
                          size: 18,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          displayLocation,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getCurrentTime(),
                      style: const TextStyle(
                        fontSize: 13,
                        color: primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                _getWeatherIcon(displayCondition),
              ],
            ),
            const SizedBox(height: 16),
            // Main Temp & Condition
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  '${displayTemp.toStringAsFixed(0)}°',
                  style: const TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.w800,
                    color: primaryColor,
                    height: 1,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayCondition,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Cảm giác như ${(displayTemp + 2).toStringAsFixed(0)}°',
                        style: TextStyle(
                          fontSize: 14,
                          color: primaryColor.withOpacity(0.8),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // Expanded Details with AnimatedSize
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: SizedBox(
                height: _isExpanded ? null : 0,
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    Container(
                      height: 1,
                      color: primaryColor.withOpacity(0.2),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildDetailItem(
                            Icons.water_drop, '$displayHumidity%', 'Độ ẩm'),
                        _buildDetailItem(
                            Icons.air, '${displayWindSpeed}km/h', 'Gió'),
                        _buildDetailItem(
                            Icons.wb_sunny_outlined, 'Cao', 'UV Index'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Expand/Collapse Indicator
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: AnimatedRotation(
                  turns: _isExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 300),
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    color: primaryColor.withOpacity(0.5),
                    size: 24,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: primaryColor, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: primaryColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: primaryColor.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Icon _getWeatherIcon(String condition) {
    IconData iconData;
    switch (condition.toLowerCase()) {
      case 'nắng':
      case 'sunny':
        iconData = Icons.wb_sunny;
        break;
      case 'mây':
      case 'cloudy':
        iconData = Icons.cloud;
        break;
      case 'mưa':
      case 'rainy':
        iconData = Icons.umbrella;
        break;
      case 'giông':
      case 'thunderstorm':
        iconData = Icons.thunderstorm;
        break;
      default:
        iconData = Icons.wb_sunny;
    }
    return Icon(
      iconData,
      size: 48,
      color: primaryColor,
    );
  }

  String _getCurrentTime() {
    final now = DateTime.now();
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
