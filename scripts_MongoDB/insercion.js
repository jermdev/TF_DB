db.ordenes_inspeccion_tecnica.insertMany([
  {
    id_orden: 1,
    numero_orden: "OT-2026-001",
    vehiculo: {
      id_vehiculo: 1,
      placa: "ABC-123",
      marca: "Toyota",
      modelo: "Corolla",
      kilometraje_ingreso: 45200
    },
    inspector: {
      id_empleado: 2,
      nombre_completo: "Luis Ramírez"
    },
    fecha_inspeccion: new Date("2026-11-10T09:15:00Z"),
    nivel_combustible: "1/2",
    checklist_sistemas: [
      {
        sistema: "Frenos",
        estado: "Requiere Cambio",
        observacion: "Pastillas delanteras con desgaste al 85 %",
        mediciones: { espesor_pastilla_mm: 2.1, disco_rayado: false }
      },
      {
        sistema: "Motor",
        estado: "Desgaste Leve",
        observacion: "Aceite degradado, corresponde mantenimiento preventivo de 45 000 km",
        mediciones: { nivel_aceite: "Mínimo", fuga_visible: false }
      },
      {
        sistema: "Sistema Eléctrico",
        estado: "Óptimo",
        observacion: "Alternador y batería operando en rango nominal",
        mediciones: { voltaje_reposo_v: 12.6, voltaje_carga_v: 14.2 }
      }
    ],
    evidencias_multimedia: [
      {
        tipo: "foto",
        url: "https://storage.fleetpulse.pe/inspecciones/ot-001-frenos.jpg",
        descripcion: "Desgaste de pastilla delantera izquierda"
      }
    ],
    recomendaciones_tecnicas: [
      "Reemplazar juego de pastillas delanteras",
      "Realizar cambio de aceite sintético 5W-30 y filtro"
    ],
    estado_inspeccion: "Aprobada por Cliente"
  },
  {
    id_orden: 2,
    numero_orden: "OT-2026-002",
    vehiculo: {
      id_vehiculo: 2,
      placa: "XYZ-789",
      marca: "Hyundai",
      modelo: "Tucson",
      kilometraje_ingreso: 78500
    },
    inspector: {
      id_empleado: 3,
      nombre_completo: "Carlos Vega"
    },
    fecha_inspeccion: new Date("2026-11-12T14:30:00Z"),
    nivel_combustible: "3/4",
    checklist_sistemas: [
      {
        sistema: "Suspensión",
        estado: "Crítico",
        observacion: "Amortiguador delantero derecho con fuga de aceite hidráulico",
        mediciones: { rebote_anormal: true, bujes_agrietados: true }
      },
      {
        sistema: "Neumáticos",
        estado: "Desgaste Leve",
        observacion: "Desgaste irregular en borde externo por falta de alineamiento",
        mediciones: { profundidad_cocada_mm: 3.4, presion_psi: 31 }
      }
    ],
    evidencias_multimedia: [
      {
        tipo: "foto",
        url: "https://storage.fleetpulse.pe/inspecciones/ot-002-amortiguador.jpg",
        descripcion: "Fuga de fluido en amortiguador delantero derecho"
      }
    ],
    recomendaciones_tecnicas: [
      "Cambio urgente de par de amortiguadores delanteros",
      "Alineamiento y balanceo computarizado"
    ],
    estado_inspeccion: "Completada"
  }
]);

db.especificaciones_repuestos.insertMany([
  {
    id_repuesto: 1,
    codigo_parte: "REP-001",
    nombre_pieza: "Filtro de aceite",
    categoria: "Motor",
    compatibilidad_modelos: [
      { marca: "Toyota", modelo: "Corolla", anio_inicio: 2018, anio_fin: 2025 }
    ],
    atributos_tecnicos: {
      tipo_rosca: "M20x1.5",
      altura_mm: 85,
      valvula_antidrenaje: true
    }
  },
  {
    id_repuesto: 2,
    codigo_parte: "REP-002",
    nombre_pieza: "Pastillas de freno delanteras",
    categoria: "Frenos",
    compatibilidad_modelos: [
      { marca: "Toyota", modelo: "Corolla", anio_inicio: 2019, anio_fin: 2025 }
    ],
    atributos_tecnicos: {
      material: "Cerámica",
      espesor_nuevo_mm: 12.5,
      incluye_sensor_desgaste: true
    }
  },
  {
    id_repuesto: 3,
    codigo_parte: "REP-004",
    nombre_pieza: "Amortiguador delantero hidráulico",
    categoria: "Suspensión",
    compatibilidad_modelos: [
      { marca: "Hyundai", modelo: "Tucson", anio_inicio: 2018, anio_fin: 2024 }
    ],
    atributos_tecnicos: {
      tipo: "Gas-Hidráulico",
      posicion: "Delantero Derecho",
      recorrido_mm: 165
    }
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