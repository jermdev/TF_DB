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

// CONSULTA 3 (Filtros anidados)
// Propósito de negocio: Filtrar órdenes de inspección de vehículos con
// kilometraje mayor o igual a 40 000 km que presenten fallas urgentes
// ("Requiere Cambio" o "Crítico") en los sistemas de Frenos o Suspensión.
db.ordenes_inspeccion_tecnica.find(
  {
    "vehiculo.kilometraje_ingreso": { $gte: 40000 },
    estado_inspeccion: { $in: ["Completada", "Aprobada por Cliente"] },
    checklist_sistemas: {
      $elemMatch: {
        sistema: { $in: ["Frenos", "Suspensión"] },
        estado: { $in: ["Requiere Cambio", "Crítico"] }
      }
    }
  },
  {
    _id: 0,
    numero_orden: 1,
    "vehiculo.placa": 1,
    "vehiculo.marca": 1,
    "vehiculo.modelo": 1,
    "vehiculo.kilometraje_ingreso": 1,
    "inspector.nombre_completo": 1,
    "checklist_sistemas.$": 1
  }
);
// CONSULTA 4 ($lookup)
// Propósito de negocio: Cruzar las fallas urgentes detectadas en las inspecciones
// con la colección especificaciones_repuestos según la categoría del sistema afectado.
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
    $lookup: {
      from: "especificaciones_repuestos",
      localField: "checklist_sistemas.sistema",
      foreignField: "categoria",
      as: "repuestos_sugeridos"
    }
  },
  {
    $project: {
      _id: 0,
      numero_orden: 1,
      placa: "$vehiculo.placa",
      modelo: "$vehiculo.modelo",
      sistema_afectado: "$checklist_sistemas.sistema",
      estado_falla: "$checklist_sistemas.estado",
      "repuestos_sugeridos.codigo_parte": 1,
      "repuestos_sugeridos.nombre_pieza": 1
    }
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

use FleetPulse_NoSQL

// CONSULTA 5 ($match, $sort)
// Propósito de negocio: Buscar las órdenes de inspección técnica
// de un vehículo específico mediante su placa y ordenarlas
// desde la fecha de inspección más reciente hasta la más antigua.

db.ordenes_inspeccion_tecnica.aggregate([
    {
        $match: {
            "vehiculo.placa": "ABC-123"
        }
    },
    {
        $sort: {
            fecha_inspeccion: -1
        }
    }
])


// CONSULTA 2 ($sort, $project, $filter, $map, $dateToString)
// Propósito de negocio: Generar un reporte de inspecciones técnicas
// mostrando los datos del vehículo, inspector y fecha de inspección,
// identificando los sistemas que requieren cambio o se encuentran
// en estado crítico para facilitar su atención.

db.ordenes_inspeccion_tecnica.aggregate([
    {
        $sort: {
            fecha_inspeccion: -1
        }
    },
    {
        $project: {
            _id: 0,
            numero_orden: 1,
            placa: "$vehiculo.placa",

            vehiculo: {
                $concat: [
                    "$vehiculo.marca",
                    " ",
                    "$vehiculo.modelo"
                ]
            },

            inspector: "$inspector.nombre_completo",

            fecha: {
                $dateToString: {
                    format: "%d/%m/%Y %H:%M",
                    date: "$fecha_inspeccion",
                    timezone: "America/Lima"
                }
            },

            nivel_combustible: 1,

            sistemas_a_atender: {
                $map: {
                    input: {
                        $filter: {
                            input: "$checklist_sistemas",
                            as: "s",
                            cond: {
                                $in: [
                                    "$$s.estado",
                                    ["Requiere Cambio", "Crítico"]
                                ]
                            }
                        }
                    },
                    as: "s",
                    in: {
                        sistema: "$$s.sistema",
                        estado: "$$s.estado"
                    }
                }
            },

            estado_inspeccion: 1
        }
    }
])
