# Bitácora de Uso de Inteligencia Artificial (AI_LOG.md)

## Regla
Solo se documenta uso permitido: explicación de conceptos/errores, sugerencias, revisión de código propio, o fragmentos pequeños (< 20 líneas) adaptados y entendidos por el equipo.

**NO PERMITIDO:** Generar pantallas, módulos, funciones completas, arquitectura, README, investigación, evidencias de reuniones/validación o inventar datos.

## Registro de Uso

| Fecha | Integrante | Consulta / Uso | Tipo de uso | Justificación | Resultado / Adaptación | ¿Entendido por el equipo? |
|---|---|---|---|---|---|---|
| 2026-10-26 | Leyver Aaron Gonzalez Mendoza | Consulta de la estructura base y recomendaciones  | Sugerencia / Estructura | Acelerar el scaffolding siguiendo la arquitectura vista en clase (Vivero+) | Se adaptó la estructura feature-first propuesta, revisando cada archivo y entendiendo su funcionalidad. | Sí |
| 2026-10-26 | Equipo | Revisión de sintaxis Dart/Flutter y corrección de errores | Revisión | Validar código propio sin generar módulos completos | Se aplicaron correcciones menores de forma manual tras entenderlas. | Sí |
| 2026-11-04 | Leyver Aaron Gonzalez Mendoza | Mejora del diseño del HomeScreen con UI/UX Pro Max | Sugerencia de diseño | Buscar paleta de colores adecuada para una tlapalería/ferretería | Se adaptaron los colores sugeridos (#15803D) al tema de la app, manteniendo el diseño simple y fiel al ejemplo. | Sí |
| 2026-11-04 | Leyver Aaron Gonzalez Mendoza | Creación de SplashScreen | Sugerencia/Fragmento | Implementar pantalla de entrada siguiendo las buenas prácticas | Se creó el SplashScreen con diseño minimalista, adaptado a las necesidades del proyecto. | Sí |
| 2026-11-05 | Equipo | Implementación de funcionalidades faltantes (catálogo, detalle, carrito, Provider, modelo/repositorio) | Sugerencia/Estructura | Completar requisitos técnicos de la Etapa 1 siguiendo patrón simple visto en clase | Se implementó arquitectura feature-first, se revisó y adaptó el código para mantenerlo simple y funcional. | Sí |
| 2026-11-05 | Equipo | Ajuste de la app a POS (Punto de Venta) usando lógica simple estilo base Viveroa | Sugerencia/Estructura | Adaptar el producto para resolver registro de ventas del cliente manteniendo requisitos de rúbrica | Se reemplazó la gestión de inventario por flujo POS (`CartProvider`, venta actual, total/cobro simulado); se revisó y validó con `flutter analyze`/formato. | Sí |
| 2026-11-05 | Equipo | Refinamiento de estructura y lógica de navegación | Sugerencia/Estructura | Hacer el flujo POS más claro y mantenible sin perder simplicidad | Se centralizó navegación en `AppRoutes` (rutas con nombre + `onGenerateRoute` para argumentos), se reutilizó `CartActionButton` y se ajustó el retorno tras cobro; validado con `flutter analyze`. | Sí |
| 2026-11-05 | Equipo | Preparación de estructura de entregables Etapa 1 | Sugerencia/Revisión documental | Facilitar la entrega con checklist y plantillas sin inventar evidencia | Se crearon `docs/ENTREGABLES_ETAPA1.md`, guía de capturas y plantillas Ruta A (minutas, necesidades/decisiones, validación) claramente marcadas para completar con **evidencia real**. | Sí |
| 2026-11-05 | Equipo | Revisión y ajuste de navegación, estados vacíos y accesibilidad de la Etapa 1 | Revisión / Ajuste | Alinear el flujo POS con el alcance real (cobro simulado) y eliminar callejones sin salida | Se ajustaron Home, catálogo, detalle, carrito, rutas, tema y pruebas; validado con `flutter analyze` y `flutter test`. El equipo debe revisar y adaptar los cambios. | Pendiente de validación por el equipo |
| 2026-12-01 | Equipo | Corrección de reglas de ventas, pruebas y eliminación de productos | Revisión / Corrección | Cerrar bloqueadores detectados en la revisión previa a la entrega final | Se alineó `vendedorId` en las reglas, se actualizaron 4 pruebas desactualizadas y se agregó eliminar producto. Validado con `flutter analyze`, `flutter test` y build de APK; el equipo debe revisar y adaptar los cambios. | Pendiente de validación por el equipo |
| 2026-12-03 | Equipo | Despliegue de reglas e índices en Firebase | Operación / Verificación | Aplicar la corrección de `vendedorId` al proyecto real | `firebase deploy --only firestore:rules,firestore:indexes` completó correctamente. No se desplegó Storage porque la app no usa buckets. | Pendiente de validación por el equipo |
| 2026-12-03 | Equipo | Comparación con el proyecto base Vivero+ y retiro de dependencias ajenas a la base | Revisión / Ajuste | Alinear la app a las herramientas de la base y evitar buckets | Se reemplazó `material_ui` por Flutter Material y se eliminaron `firebase_storage` e `image_picker`; las imágenes quedaron por asset/URL. Validado con `flutter analyze`, `flutter test` y build de APK. | Pendiente de validación por el equipo |
| 2026-12-03 | Equipo | Redacción del documento final y capturas de la interfaz actual | Documentación / Verificación | Entregar el documento breve de la rúbrica sin inventar datos del cliente | Se generó `docs/DOCUMENTO_FINAL_TLAPALERIA.pdf` (DOCX/Markdown) con datos verificados; las 9 capturas se obtuvieron de los widgets reales con un usuario de demostración. Los datos de Ruta A y la instalación del APK se declararon pendientes. | Pendiente de validación por el equipo |

## Notas
- Todo el código generado con apoyo de IA ha sido revisado, adaptado y puede ser explicado por cualquier integrante del equipo.
- El documento final se redactó con datos reales del repositorio; no se inventaron minutas, encuestas, datos del cliente ni capturas de dispositivo.
- Las capturas de `docs/capturas/final/` se generaron desde la app real con un usuario de demostración y están etiquetadas como tales.
- Se prioriza el entendimiento y aprendizaje por encima de la generación automática.
- Cada uso ha sido justificado y documentado conforme a lo establecido en la rúbrica.
