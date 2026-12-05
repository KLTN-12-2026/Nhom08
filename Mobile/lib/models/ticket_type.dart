class TicketType {
  final int value;
  final String label;
  final String icon;

  TicketType({
    required this.value,
    required this.label,
    required this.icon,
  });

  factory TicketType.fromJson(Map<String, dynamic> json) {
    return TicketType(
      value: json['value'] as int,
      label: json['label'] as String? ?? '',
      icon: json['icon'] as String? ?? '',
    );
  }
}
