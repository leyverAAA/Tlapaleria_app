import '/core/utils/formato.dart';

class Product {
  final String id;
  final String name;
  final double price;
  final String category;
  final String description;
  final String image;
  final int stock;
  final bool esLocal;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.description,
    required this.image,
    this.stock = 0,
    this.esLocal = false,
  });

  bool get isAvailable => stock > 0;

  String get precioTexto => formatoPrecio(price);

  Product copyWith({
    String? id,
    String? name,
    double? price,
    String? category,
    String? description,
    String? image,
    int? stock,
    bool? esLocal,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      category: category ?? this.category,
      description: description ?? this.description,
      image: image ?? this.image,
      stock: stock ?? this.stock,
      esLocal: esLocal ?? this.esLocal,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': name,
      'precio': price,
      'categoria': category,
      'descripcion': description,
      'rutaImagen': image,
      'stock': stock,
    };
  }

  factory Product.fromMap(
    String id,
    Map<String, dynamic> data, {
    bool esLocal = false,
  }) {
    final rawStock = data['stock'] ?? data['inventario'] ?? data['cantidad'];
    return Product(
      id: id,
      name:
          (data['nombre'] as String?) ??
          (data['name'] as String?) ??
          'Producto sin nombre',
      price: ((data['precio'] ?? data['price']) as num?)?.toDouble() ?? 0.0,
      category:
          (data['categoria'] as String?) ??
          (data['category'] as String?) ??
          'Ferretería',
      description:
          (data['descripcion'] as String?) ??
          (data['description'] as String?) ??
          '',
      image:
          (data['rutaImagen'] as String?) ?? (data['image'] as String?) ?? '',
      stock: (rawStock as num?)?.toInt() ?? 0,
      esLocal: esLocal,
    );
  }
}
