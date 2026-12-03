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