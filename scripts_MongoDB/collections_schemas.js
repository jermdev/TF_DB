// Seleccionar o crear la base de datos en MongoDB
use FleetPulse_NoSQL;

// ============================================================================
// COLECCIÓN 1 (Tu diseño - Sec. 3.4.1 / 3.4.2): ordenes_inspeccion_tecnica
// Vinculada por referencia extendida a TB_Orden_Trabajo, TB_Vehiculo y TB_Empleado
// ============================================================================
db.createCollection("ordenes_inspeccion_tecnica", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "Esquema de Inspección Técnica Vehicular",
      required: [
        "id_orden",
        "numero_orden",
        "vehiculo",
        "inspector",
        "fecha_inspeccion",
        "nivel_combustible",
        "checklist_sistemas",
        "estado_inspeccion"
      ],
      properties: {
        id_orden: {
          bsonType: "number",
          minimum: 1,
          description: "FK lógica hacia TB_Orden_Trabajo.id_orden en SQL Server"
        },
        numero_orden: {
          bsonType: "string",
          pattern: "^OT-[0-9]{4}-[0-9]+$",
          description: "Código único de orden (ej. OT-2026-001)"
        },
        vehiculo: {
          bsonType: "object",
          required: ["id_vehiculo", "placa", "marca", "modelo", "kilometraje_ingreso"],
          properties: {
            id_vehiculo: { bsonType: "number", minimum: 1 },
            placa: {
              bsonType: "string",
              pattern: "^[A-Z0-9]{3}-[0-9]{3}$",
              description: "Placa del vehículo en formato peruano (ej. ABC-123)"
            },
            marca: { bsonType: "string" },
            modelo: { bsonType: "string" },
            kilometraje_ingreso: { bsonType: "number", minimum: 0 }
          }
        },
        inspector: {
          bsonType: "object",
          required: ["id_empleado", "nombre_completo"],
          properties: {
            id_empleado: { bsonType: "number", minimum: 1 },
            nombre_completo: { bsonType: "string" }
          }
        },
        fecha_inspeccion: {
          bsonType: "date",
          description: "Fecha y hora exacta de la revisión en bahía"
        },
        nivel_combustible: {
          bsonType: "string",
          enum: ["Reserva", "1/4", "1/2", "3/4", "Lleno"],
          description: "Nivel de combustible registrado en recepción"
        },
        checklist_sistemas: {
          bsonType: "array",
          minItems: 1,
          description: "Evaluación dinámica por subsistema del vehículo",
          items: {
            bsonType: "object",
            required: ["sistema", "estado", "observacion"],
            properties: {
              sistema: {
                bsonType: "string",
                enum: ["Motor", "Frenos", "Suspensión", "Sistema Eléctrico", "Neumáticos", "Carrocería", "Transmisión"]
              },
              estado: {
                bsonType: "string",
                enum: ["Óptimo", "Desgaste Leve", "Requiere Cambio", "Crítico"]
              },
              observacion: { bsonType: "string" },
              mediciones: {
                bsonType: "object",
                description: "Campos técnicos variables según el sistema (ej. voltaje, espesor_pastilla_mm, presion_psi)"
              }
            }
          }
        },
        evidencias_multimedia: {
          bsonType: "array",
          description: "Fotos o videos opcionales de daños previos o piezas desgastadas",
          items: {
            bsonType: "object",
            required: ["tipo", "url", "descripcion"],
            properties: {
              tipo: { bsonType: "string", enum: ["foto", "video"] },
              url: { bsonType: "string" },
              descripcion: { bsonType: "string" }
            }
          }
        },
        recomendaciones_tecnicas: {
          bsonType: "array",
          items: { bsonType: "string" }
        },
        estado_inspeccion: {
          bsonType: "string",
          enum: ["En Revisión", "Completada", "Aprobada por Cliente"]
        }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

// Índices para acelerar tus consultas de agregación y búsqueda por orden/placa
db.ordenes_inspeccion_tecnica.createIndex({ id_orden: 1 }, { unique: true });
db.ordenes_inspeccion_tecnica.createIndex({ "vehiculo.placa": 1 });


// ============================================================================
// COLECCIÓN 2 (Complemento script 4.3.2 - coordinado con Walter):
// especificaciones_repuestos (Atributos técnicos variables según categoría)
// ============================================================================
db.createCollection("especificaciones_repuestos", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      title: "Esquema de Especificaciones Técnicas de Repuestos",
      required: ["id_repuesto", "codigo_parte", "nombre_pieza", "categoria", "atributos_tecnicos"],
      properties: {
        id_repuesto: { bsonType: "number", minimum: 1 },
        codigo_parte: { bsonType: "string" },
        nombre_pieza: { bsonType: "string" },
        categoria: { bsonType: "string" },
        compatibilidad_modelos: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: ["marca", "modelo", "anio_inicio", "anio_fin"],
            properties: {
              marca: { bsonType: "string" },
              modelo: { bsonType: "string" },
              anio_inicio: { bsonType: "number" },
              anio_fin: { bsonType: "number" }
            }
          }
        },
        atributos_tecnicos: {
          bsonType: "object",
          description: "Propiedades dinámicas (ej. viscosidad para aceites, amperaje para baterías, rosca para filtros)"
        }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

db.especificaciones_repuestos.createIndex({ id_repuesto: 1 }, { unique: true });

db.ordenes_inspeccion_tecnica.insertMany([
  {
    id_orden: 1,
    numero_orden: "OT-2026-001",
    vehiculo: { id_vehiculo: 10, placa: "ABC-123", marca: "Toyota", modelo: "Hilux", kilometraje_ingreso: 85000 },
    inspector: { id_empleado: 5, nombre_completo: "Carlos Ramírez" },
    fecha_inspeccion: new Date("2026-11-10T09:30:00Z"),
    nivel_combustible: "1/2",
    checklist_sistemas: [
      { sistema: "Frenos", estado: "Requiere Cambio", observacion: "Pastillas desgastadas", mediciones: { espesor_pastilla_mm: 2 } },
      { sistema: "Motor", estado: "Óptimo", observacion: "Sin fugas" }
    ],
    recomendaciones_tecnicas: ["Cambiar pastillas delanteras"],
    estado_inspeccion: "Completada"
  },
  {
    id_orden: 2,
    numero_orden: "OT-2026-002",
    vehiculo: { id_vehiculo: 11, placa: "XYZ-456", marca: "Hyundai", modelo: "H1", kilometraje_ingreso: 120000 },
    inspector: { id_empleado: 6, nombre_completo: "Lucía Torres" },
    fecha_inspeccion: new Date("2026-11-12T14:00:00Z"),
    nivel_combustible: "3/4",
    checklist_sistemas: [
      { sistema: "Suspensión", estado: "Crítico", observacion: "Amortiguador roto" },
      { sistema: "Frenos", estado: "Desgaste Leve", observacion: "Discos con ligero desgaste" }
    ],
    estado_inspeccion: "En Revisión"
  },
  {
    id_orden: 3,
    numero_orden: "OT-2026-003",
    vehiculo: { id_vehiculo: 12, placa: "DEF-789", marca: "Toyota", modelo: "Corolla", kilometraje_ingreso: 45000 },
    inspector: { id_empleado: 5, nombre_completo: "Carlos Ramírez" },
    fecha_inspeccion: new Date("2026-11-15T11:15:00Z"),
    nivel_combustible: "Lleno",
    checklist_sistemas: [
      { sistema: "Neumáticos", estado: "Requiere Cambio", observacion: "Banda de rodadura baja", mediciones: { presion_psi: 28 } },
      { sistema: "Frenos", estado: "Crítico", observacion: "Líquido contaminado" }
    ],
    estado_inspeccion: "Aprobada por Cliente"
  }
]);

db.ordenes_inspeccion_tecnica.aggregate([
  {
    $group: {
      _id: "$vehiculo.marca",
      total_inspecciones: { $sum: 1 },
      km_promedio_ingreso: { $avg: "$vehiculo.kilometraje_ingreso" }
    }
  },
  { $sort: { km_promedio_ingreso: -1 } }
]);

db.ordenes_inspeccion_tecnica.aggregate([
  { $unwind: "$checklist_sistemas" },
  { $match: { "checklist_sistemas.estado": { $in: ["Requiere Cambio", "Crítico"] } } },
  {
    $group: {
      _id: "$checklist_sistemas.sistema",
      total_fallas: { $sum: 1 },
      km_promedio: { $avg: "$vehiculo.kilometraje_ingreso" }
    }
  },
  { $sort: { total_fallas: -1, km_promedio: -1 } }
]);
