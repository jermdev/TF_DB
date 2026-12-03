use FleetPulse_NoSQL;

// CONSULTA 1 
// Propósito de negocio: Identificar los subsistemas vehiculares con mayor
// incidencia de fallas ("Requiere Cambio" o "Crítico") durante las
// inspecciones técnicas, calculando el total de hallazgos y los vehículos
// afectados para priorizar el stock de repuestos en almacén.

db.ordenes_inspeccion_tecnica.aggregate([
  {
    $unwind: "$checklist_sistemas"
  },
  {
    $match: {
      "checklist_sistemas.estado": { $in: ["Requiere Cambio", "Crítico"] }
    }
  },
  {
    $group: {
      _id: "$checklist_sistemas.sistema",
      total_incidencias: { $sum: 1 },
      casos_criticos: {
        $sum: {
          $cond: [{ $eq: ["$checklist_sistemas.estado", "Crítico"] }, 1, 0]
        }
      },
      placas_afectadas: { $addToSet: "$vehiculo.placa" }
    }
  },
  {
    $project: {
      _id: 0,
      sistema_vehicular: "$_id",
      total_incidencias: 1,
      casos_criticos: 1,
      cantidad_vehiculos_afectados: { $size: "$placas_afectadas" },
      placas_afectadas: 1
    }
  },
  {
    $sort: { total_incidencias: -1, casos_criticos: -1 }
  }
]);



// CONSULTA 2 
// Propósito de negocio: Evaluar la carga operativa y productividad de los
// técnicos inspectores en órdenes finalizadas ("Completada" o "Aprobada por
// Cliente"), detallando cuántas inspecciones realizaron, cuántos subsistemas
// evaluaron en total y el kilometraje promedio de los vehículos atendidos.
db.ordenes_inspeccion_tecnica.aggregate([
  {
    $match: {
      estado_inspeccion: { $in: ["Completada", "Aprobada por Cliente"] }
    }
  },
  {
    $unwind: "$checklist_sistemas"
  },
  {
    $group: {
      _id: {
        id_empleado: "$inspector.id_empleado",
        nombre_inspector: "$inspector.nombre_completo"
      },
      ordenes_distintas: { $addToSet: "$numero_orden" },
      total_sistemas_evaluados: { $sum: 1 },
      kilometraje_promedio_atendido: { $avg: "$vehiculo.kilometraje_ingreso" }
    }
  },
  {
    $project: {
      _id: 0,
      id_empleado: "$_id.id_empleado",
      inspector: "$_id.nombre_inspector",
      total_inspecciones: { $size: "$ordenes_distintas" },
      total_sistemas_evaluados: 1,
      kilometraje_promedio_atendido: { $round: ["$kilometraje_promedio_atendido", 2] }
    }
  },
  {
    $sort: { total_inspecciones: -1, total_sistemas_evaluados: -1 }
  }
]);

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
