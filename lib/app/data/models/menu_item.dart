class MenuItem {
  final String id;
  final String name;
  final int price;
  final int quota; // kuota harian
  final int sold; // sudah terpesan
  final bool active;

  const MenuItem({
    required this.id,
    required this.name,
    required this.price,
    required this.quota,
    this.sold = 0,
    this.active = true,
  });

  int get remaining => quota - sold;

  Map<String, dynamic> toMap() => {
        'name': name,
        'price': price,
        'quota': quota,
        'sold': sold,
        'active': active,
      };

  factory MenuItem.fromMap(String id, Map<String, dynamic> m) => MenuItem(
        id: id,
        name: (m['name'] ?? '') as String,
        price: (m['price'] as num?)?.toInt() ?? 0,
        quota: (m['quota'] as num?)?.toInt() ?? 0,
        sold: (m['sold'] as num?)?.toInt() ?? 0,
        active: (m['active'] ?? true) as bool,
      );
}
