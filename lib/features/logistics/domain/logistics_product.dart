class LogisticsProduct {
  const LogisticsProduct({
    this.id,
    this.code,
    this.name,
    this.description,
    this.quantity,
    this.unit,
    this.isPrepared = false,
    this.isLoaded = false,
  });

  final String? id;
  final String? code;
  final String? name;
  final String? description;
  final num? quantity;
  final String? unit;
  final bool isPrepared;
  final bool isLoaded;

  factory LogisticsProduct.fromJson(Map<String, dynamic> json) {
    return LogisticsProduct(
      id: _toString(json['id'] ?? json['productId'] ?? json['product_id']),
      code: _toString(json['code'] ?? json['codigo'] ?? json['sku']),
      name: _toString(json['name'] ?? json['nombre'] ?? json['product_name']),
      description: _toString(json['description'] ?? json['descripcion']),
      quantity: _toNum(json['quantity'] ?? json['cantidad']),
      unit: _toString(json['unit'] ?? json['unidad']),
      isPrepared: json['isPrepared'] == true || json['prepared'] == true,
      isLoaded: json['isLoaded'] == true || json['loaded'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'description': description,
        'quantity': quantity,
        'unit': unit,
        'isPrepared': isPrepared,
        'isLoaded': isLoaded,
      };

  static String? _toString(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }

  static num? _toNum(dynamic value) {
    if (value == null) return null;
    if (value is num) return value;
    return num.tryParse(value.toString());
  }
}
