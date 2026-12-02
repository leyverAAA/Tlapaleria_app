import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '/core/theme/app_theme.dart';
import '/core/widgets/custom_button.dart';
import '/core/widgets/product_image_tile.dart';
import '/data/repositories/storage_repository.dart';
import '/features/catalog/product_provider.dart';
import '/models/product.dart';

/// Formulario exclusivo para administradores (siguiendo la lógica de
/// `PlantFormScreen` del proyecto de referencia) para crear o editar productos.
class ProductFormScreen extends StatefulWidget {
  final Product? product;

  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  static const _categories = [
    'Herramientas',
    'Pinturas',
    'Fijación',
    'Medición',
    'Protección',
    'Construcción',
    'Plomería',
    'Eléctrico',
    'Ferretería',
  ];

  static const _presetAssets = [
    ('Martillo', 'assets/images/products/martillo.png'),
    ('Pintura', 'assets/images/products/pintura.png'),
    ('Tornillos', 'assets/images/products/tornillos.png'),
    ('Desarmador', 'assets/images/products/desarmador.png'),
    ('Cinta', 'assets/images/products/cinta_metrica.png'),
    ('Guantes', 'assets/images/products/guantes.jpg'),
    ('Llave', 'assets/images/products/llave_inglesa.png'),
    ('Casco', 'assets/images/products/casco.png'),
  ];

  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _imageController;
  late String _selectedCategory;
  String _previewPath = '';
  bool _saving = false;
  bool _uploading = false;
  String? _error;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.product;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _priceController = TextEditingController(
      text: existing == null
          ? ''
          : existing.price == existing.price.roundToDouble()
          ? existing.price.toStringAsFixed(0)
          : existing.price.toStringAsFixed(2),
    );
    _stockController = TextEditingController(
      text: existing == null ? '10' : '${existing.stock}',
    );
    _descriptionController = TextEditingController(
      text: existing?.description ?? '',
    );
    _imageController = TextEditingController(text: existing?.image ?? '');
    _selectedCategory =
        existing != null && _categories.contains(existing.category)
        ? existing.category
        : _categories.first;
    _previewPath = _imageController.text.trim();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descriptionController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    final price = double.parse(
      _priceController.text.trim().replaceAll(',', '.'),
    );
    final stock = int.parse(_stockController.text.trim());

    final product = Product(
      id: widget.product?.id ?? '',
      name: _nameController.text.trim(),
      price: price,
      category: _selectedCategory,
      description: _descriptionController.text.trim().isEmpty
          ? 'Producto de tlapalería disponible en mostrador.'
          : _descriptionController.text.trim(),
      image: _imageController.text.trim(),
      stock: stock,
      esLocal: widget.product?.esLocal ?? false,
    );

    try {
      final provider = context.read<ProductProvider>();
      if (_isEditing) {
        await provider.updateProduct(product);
      } else {
        await provider.addProduct(product);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error =
            'No se pudo guardar el producto. Revisa tu conexión o permisos.';
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickAndUploadImage() async {
    setState(() {
      _uploading = true;
      _error = null;
    });

    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (picked == null) return;

      final url = await StorageRepository().subirImagenProducto(picked);
      if (!mounted) return;
      setState(() {
        _imageController.text = url;
        _previewPath = url;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'No se pudo subir la imagen. Verifica Firebase Storage y tus permisos.';
      });
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar producto' : 'Nuevo producto'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Center(
              child: Container(
                width: 140,
                height: 140,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: AppRadius.xlAll,
                  border: Border.all(color: AppColors.border),
                ),
                child: ProductImageTile(
                  imagePath: _previewPath,
                  category: _selectedCategory,
                  iconSize: 54,
                  borderRadius: AppRadius.mdAll,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.xlAll,
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del producto',
                      hintText: 'Ej. Pinzas de presión 10"',
                      prefixIcon: Icon(Icons.inventory_2_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Ingresa el nombre del producto.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _priceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Precio (\$)',
                            hintText: '85.00',
                            prefixIcon: Icon(Icons.attach_money_rounded),
                          ),
                          validator: (value) {
                            final parsed = double.tryParse(
                              (value ?? '').trim().replaceAll(',', '.'),
                            );
                            if (parsed == null || parsed <= 0) {
                              return 'Precio inválido';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _stockController,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Inventario',
                            hintText: '10',
                            prefixIcon: Icon(Icons.numbers_rounded),
                          ),
                          validator: (value) {
                            final parsed = int.tryParse((value ?? '').trim());
                            if (parsed == null || parsed < 0) {
                              return 'Cantidad inválida';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Categoría',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: _categories
                        .map(
                          (cat) =>
                              DropdownMenuItem(value: cat, child: Text(cat)),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedCategory = value);
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Descripción',
                      hintText: 'Detalles breves del producto...',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _imageController,
                    onChanged: (value) =>
                        setState(() => _previewPath = value.trim()),
                    decoration: const InputDecoration(
                      labelText: 'Imagen (URL o ruta de asset)',
                      hintText: 'https://... o assets/images/products/...',
                      prefixIcon: Icon(Icons.image_outlined),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _uploading ? null : _pickAndUploadImage,
                      icon: _uploading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.cloud_upload_outlined, size: 18),
                      label: Text(
                        _uploading
                            ? 'Subiendo imagen...'
                            : 'Subir imagen a Firebase Storage',
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Imágenes rápidas del catálogo',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final preset in _presetAssets)
                        ActionChip(
                          label: Text(preset.$1),
                          onPressed: () {
                            _imageController.text = preset.$2;
                            setState(() => _previewPath = preset.$2);
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Text(
                _error!,
                style: const TextStyle(color: AppColors.danger),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 20),
            if (_saving)
              const Center(child: CircularProgressIndicator())
            else
              CustomButton(
                label: _isEditing ? 'Guardar cambios' : 'Agregar producto',
                icon: _isEditing ? Icons.save_outlined : Icons.add_rounded,
                onPressed: _save,
              ),
          ],
        ),
      ),
    );
  }
}
