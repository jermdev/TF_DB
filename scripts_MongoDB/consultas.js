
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


// CONSULTA 2 (Corregida: calcula el promedio de kilometraje por orden sin sesgo)
// Propósito de negocio: Evaluar la carga operativa y productividad de los
// técnicos inspectores en órdenes finalizadas ("Completada" o "Aprobada por
// Cliente"), detallando cuántas inspecciones realizaron, cuántos subsistemas
// evaluaron en total y el kilometraje promedio real de los vehículos atendidos.
db.ordenes_inspeccion_tecnica.aggregate([
  {
    $match: {
      estado_inspeccion: { $in: ["Completada", "Aprobada por Cliente"] }
    }
  },
  {
    $group: {
      _id: {
        id_empleado: "$inspector.id_empleado",
        nombre_inspector: "$inspector.nombre_completo"
      },
      total_inspecciones: { $sum: 1 },
      total_sistemas_evaluados: { $sum: { $size: "$checklist_sistemas" } },
      kilometraje_promedio_atendido: { $avg: "$vehiculo.kilometraje_ingreso" }
    }
  },
  {
    $project: {
      _id: 0,
      id_empleado: "$_id.id_empleado",
      inspector: "$_id.nombre_inspector",
      total_inspecciones: 1,
      total_sistemas_evaluados: 1,
      kilometraje_promedio_atendido: { $round: ["$kilometraje_promedio_atendido", 2] }
    }
  },
  {
    $sort: { total_inspecciones: -1, total_sistemas_evaluados: -1 }
  }
]);


// ============================================================================
// INTEGRANTE 2: Ccasani Marreros, Walter Alessio
// ============================================================================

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


// CONSULTA 4 ($lookup entre colecciones)
// Propósito de negocio: Cruzar las fallas urgentes detectadas en las inspecciones
// con la colección especificaciones_repuestos según la categoría del sistema
// afectado para sugerir automáticamente códigos de pieza al asesor de servicio.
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


// ============================================================================
// INTEGRANTE 3: Fernández Borda, Farid Sebastián Janson
// ============================================================================

// CONSULTA 5 (Documentada)
// Propósito de negocio: Analizar la demanda de inspecciones y el desgaste
// kilométrico promedio por marca de vehículo atendida en el taller para
// orientar campañas de mantenimiento preventivo.
db.ordenes_inspeccion_tecnica.aggregate([
  {
    $group: {
      _id: "$vehiculo.marca",
      total_inspecciones: { $sum: 1 },
      km_promedio_ingreso: { $round: [{ $avg: "$vehiculo.kilometraje_ingreso" }, 2] }
    }
  },
  {
    $project: {
      _id: 0,
      marca: "$_id",
      total_inspecciones: 1,
      km_promedio_ingreso: 1
    }
  },
  {
    $sort: { total_inspecciones: -1, km_promedio_ingreso: -1 }
  }
]);


// CONSULTA 6 (Reemplazada para evitar duplicidad y explotar especificaciones_repuestos)
// Propósito de negocio: Cuantificar la cobertura del catálogo técnico de
// repuestos agrupando por marca y modelo compatible, detallando las categorías
// disponibles para evaluar el nivel de soporte técnico por flota.
db.especificaciones_repuestos.aggregate([
  {
    $unwind: "$compatibilidad_modelos"
  },
  {
    $group: {
      _id: {
        marca: "$compatibilidad_modelos.marca",
        modelo: "$compatibilidad_modelos.modelo"
      },
      total_repuestos_compatibles: { $sum: 1 },
      categorias_cubiertas: { $addToSet: "$categoria" },
      codigos_parte: { $addToSet: "$codigo_parte" }
    }
  },
  {
    $project: {
      _id: 0,
      marca: "$_id.marca",
      modelo: "$_id.modelo",
      total_repuestos_compatibles: 1,
      categorias_cubiertas: 1,
      codigos_parte: 1
    }
  },
  {
    $sort: { total_repuestos_compatibles: -1, marca: 1 }
  }
]);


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
