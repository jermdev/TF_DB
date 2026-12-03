USE FleetPulse;
GO

-- Funcion: calcula lo que falta pagar en una orden de trabajo.
CREATE OR ALTER FUNCTION fn_SaldoOrdenTrabajo (@id_orden INT)
RETURNS DECIMAL(10, 2)
AS
BEGIN
    DECLARE @saldo DECIMAL(10, 2);

    SELECT @saldo = COALESCE(ot.monto_total, 0) - COALESCE(SUM(p.monto_pagado), 0)
    FROM TB_Orden_Trabajo AS ot
    LEFT JOIN TB_Pago AS p
        ON p.id_orden = ot.id_orden
    WHERE ot.id_orden = @id_orden
    GROUP BY ot.monto_total;

    RETURN @saldo;
END;
GO

-- 1. Consulta una orden y clasifica su estado de pago.
CREATE OR ALTER PROCEDURE usp_ConsultarSaldoOrden
    @id_orden INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        DECLARE @saldo DECIMAL(10, 2);

        IF @id_orden IS NULL OR @id_orden <= 0
            THROW 50001, 'El id de la orden debe ser un numero positivo.', 1;
        ELSE IF NOT EXISTS
        (
            SELECT 1
            FROM TB_Orden_Trabajo
            WHERE id_orden = @id_orden
              AND monto_total IS NOT NULL
        )
            THROW 50002, 'La orden no existe o aun no tiene un monto total.', 1;
        ELSE
        BEGIN
            SET @saldo = dbo.fn_SaldoOrdenTrabajo(@id_orden);

            SELECT
                ot.id_orden,
                ot.numero_orden,
                ot.monto_total,
                COALESCE(SUM(p.monto_pagado), 0) AS total_pagado,
                @saldo AS saldo,
                CASE
                    WHEN @saldo > 0 THEN 'Pendiente'
                    WHEN @saldo < 0 THEN 'Sobrepagada'
                    ELSE 'Pagada'
                END AS estado_pago
            FROM TB_Orden_Trabajo AS ot
            LEFT JOIN TB_Pago AS p
                ON p.id_orden = ot.id_orden
            WHERE ot.id_orden = @id_orden
            GROUP BY ot.id_orden, ot.numero_orden, ot.monto_total;
        END;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;
GO

-- 2. Registra un pago para una orden existente.
CREATE OR ALTER PROCEDURE usp_RegistrarPago
    @id_pago INT,
    @id_orden INT,
    @monto_pagado DECIMAL(10, 2),
    @metodo_pago VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF @id_pago IS NULL OR @id_pago <= 0
            THROW 50003, 'El id del pago debe ser un numero positivo.', 1;
        ELSE IF @id_orden IS NULL OR @id_orden <= 0
            THROW 50004, 'El id de la orden debe ser un numero positivo.', 1;
        ELSE IF @monto_pagado IS NULL OR @monto_pagado <= 0
            THROW 50005, 'El monto del pago debe ser mayor que cero.', 1;
        ELSE IF @metodo_pago IS NULL OR LTRIM(RTRIM(@metodo_pago)) = ''
            THROW 50006, 'Debe indicar el metodo de pago.', 1;
        ELSE IF NOT EXISTS
        (
            SELECT 1
            FROM TB_Orden_Trabajo
            WHERE id_orden = @id_orden
              AND monto_total IS NOT NULL
        )
            THROW 50007, 'La orden no existe o aun no tiene un monto total.', 1;
        ELSE IF EXISTS
        (
            SELECT 1
            FROM TB_Pago
            WHERE id_pago = @id_pago
        )
            THROW 50008, 'Ya existe un pago con ese id.', 1;
        ELSE IF EXISTS
        (
            SELECT 1
            FROM TB_Orden_Trabajo
            WHERE id_orden = @id_orden
              AND estado = 'Cancelada'
        )
            THROW 50017, 'No se pueden registrar pagos en una orden cancelada.', 1;
        ELSE IF @monto_pagado > dbo.fn_SaldoOrdenTrabajo(@id_orden)
            THROW 50018, 'El monto ingresado excede el saldo pendiente de la orden.', 1;
        ELSE
        BEGIN
            INSERT INTO TB_Pago
                (id_pago, id_orden, fecha_pago, monto_pagado, metodo_pago)
            VALUES
                (@id_pago, @id_orden, SYSDATETIME(), @monto_pagado, @metodo_pago);

            SELECT @id_pago AS id_pago, 'Pago registrado correctamente.' AS resultado;
        END;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;
GO

-- 3. Programa una cita de mantenimiento para un vehiculo de un cliente.
CREATE OR ALTER PROCEDURE usp_RegistrarCitaMantenimiento
    @id_cita INT,
    @id_cliente INT,
    @id_vehiculo INT,
    @fecha_hora_programada DATETIME,
    @motivo_cita VARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF @id_cita IS NULL OR @id_cita <= 0
            THROW 50009, 'El id de la cita debe ser un numero positivo.', 1;
        ELSE IF @id_cliente IS NULL OR @id_cliente <= 0
            THROW 50010, 'El id del cliente debe ser un numero positivo.', 1;
        ELSE IF @id_vehiculo IS NULL OR @id_vehiculo <= 0
            THROW 50011, 'El id del vehiculo debe ser un numero positivo.', 1;
        ELSE IF @fecha_hora_programada IS NULL
                 OR @fecha_hora_programada <= GETDATE()
            THROW 50012, 'La cita debe programarse para una fecha futura.', 1;
        ELSE IF @motivo_cita IS NULL OR LTRIM(RTRIM(@motivo_cita)) = ''
            THROW 50013, 'Debe indicar el motivo de la cita.', 1;
        ELSE IF NOT EXISTS
        (
            SELECT 1
            FROM TB_Cliente
            WHERE id_cliente = @id_cliente
        )
            THROW 50014, 'El cliente indicado no existe.', 1;
        ELSE IF NOT EXISTS
        (
            SELECT 1
            FROM TB_Vehiculo
            WHERE id_vehiculo = @id_vehiculo
              AND id_cliente = @id_cliente
        )
            THROW 50015, 'El vehiculo no existe o no pertenece al cliente indicado.', 1;
        ELSE IF EXISTS
        (
            SELECT 1
            FROM TB_Cita_Mantenimiento
            WHERE id_cita = @id_cita
        )
            THROW 50016, 'Ya existe una cita con ese id.', 1;
        ELSE IF EXISTS
        (
            SELECT 1
            FROM TB_Cita_Mantenimiento
            WHERE id_vehiculo = @id_vehiculo
              AND fecha_hora_programada = @fecha_hora_programada
              AND estado_cita IN ('Pendiente', 'Confirmada')
        )
            THROW 50019, 'El vehiculo ya tiene una cita activa programada en ese horario.', 1;
        ELSE
        BEGIN
            INSERT INTO TB_Cita_Mantenimiento
                (id_cita, id_cliente, id_vehiculo, fecha_hora_programada, motivo_cita, estado_cita)
            VALUES
                (@id_cita, @id_cliente, @id_vehiculo, @fecha_hora_programada, @motivo_cita, 'Pendiente');

            SELECT @id_cita AS id_cita, 'Cita registrada correctamente.' AS resultado;
        END;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;
GO

EXEC usp_ConsultarSaldoOrden @id_orden = 1;
GO

EXEC usp_RegistrarPago
    @id_pago = 4,
    @id_orden = 1,
    @monto_pagado = 50.00,
    @metodo_pago = 'Yape';
GO

EXEC usp_RegistrarCitaMantenimiento
    @id_cita = 6,
    @id_cliente = 1,
    @id_vehiculo = 1,
    @fecha_hora_programada = '2026-12-20 10:00:00',
    @motivo_cita = 'Revision de kilometraje y niveles';
GO



-- 1. Vehiculos registrados con su propietario, marca y modelo.
SELECT
    v.id_vehiculo,
    v.placa,
    CONCAT(c.nombres, ' ', c.apellido) AS cliente,
    ma.nombre_marca,
    mo.nombre_modelo,
    v.anio_fabricacion,
    v.kilometraje_actual
FROM TB_Vehiculo AS v
INNER JOIN TB_Cliente AS c
    ON c.id_cliente = v.id_cliente
INNER JOIN TB_Modelo_Vehiculo AS mo
    ON mo.id_modelo = v.id_modelo
INNER JOIN TB_Marca_Vehiculo AS ma
    ON ma.id_marca = mo.id_marca
ORDER BY c.apellido, c.nombres, v.placa;
GO

-- 2. Ordenes de trabajo con cliente, vehiculo, empleado responsable y estado de pagos.
SELECT
    ot.id_orden,
    ot.numero_orden,
    CONCAT(c.nombres, ' ', c.apellido) AS cliente,
    v.placa,
    CONCAT(e.nombres, ' ', e.apellidos) AS empleado_responsable,
    ot.estado,
    ot.monto_total,
    COALESCE(p.total_pagado, 0) AS total_pagado,
    COALESCE(ot.monto_total, 0) - COALESCE(p.total_pagado, 0) AS saldo
FROM TB_Orden_Trabajo AS ot
INNER JOIN TB_Vehiculo AS v
    ON v.id_vehiculo = ot.id_vehiculo
INNER JOIN TB_Cliente AS c
    ON c.id_cliente = v.id_cliente
INNER JOIN TB_Empleado AS e
    ON e.id_empleado = ot.id_empleado
LEFT JOIN
(
    SELECT id_orden, SUM(monto_pagado) AS total_pagado
    FROM TB_Pago
    GROUP BY id_orden
) AS p
    ON p.id_orden = ot.id_orden
ORDER BY ot.fecha_ingreso DESC, ot.id_orden;
GO

--Trigger

CREATE OR ALTER TRIGGER TRG_Control_Precios_Stock
ON TB_Repuesto
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(precio_venta_publico) OR UPDATE(stock_actual)
    BEGIN
        -- 1. Control de precios: impedir que el precio de venta sea menor al costo de compra
        IF EXISTS
        (
            SELECT 1
            FROM inserted
            WHERE precio_venta_publico < costo_compra
        )
        BEGIN
            ROLLBACK TRANSACTION;
            THROW 50020, 'Auditoria de control: El precio de venta no puede ser menor al costo de compra.', 1;
        END;

        -- 2. Control de precios: impedir rebajas mayores al 20% en una sola operacion
        IF EXISTS
        (
            SELECT 1
            FROM inserted AS i
            INNER JOIN deleted AS d
                ON i.id_repuesto = d.id_repuesto
            WHERE i.precio_venta_publico < (d.precio_venta_publico * 0.80)
        )
        BEGIN
            ROLLBACK TRANSACTION;
            THROW 50021, 'Auditoria de control: No se permite reducir el precio de venta en mas de un 20% en una sola operacion.', 1;
        END;

        -- 3. Auditoria de stock: emitir alerta si el stock llega o cae por debajo del minimo
        IF EXISTS
        (
            SELECT 1
            FROM inserted
            WHERE stock_actual<=stock_minimo
        )
        BEGIN
            PRINT 'Auditoria de stock: El repuesto actualizado alcanzo cayo por debajo de su stock minimo';
        END;      
    END;
END;
GO

UPDATE TB_Repuesto
SET precio_venta_publico = 58.00,
    stock_actual = 3
WHERE codigo_parte = 'REP-002';
GO

SELECT id_repuesto, codigo_parte, nombre_pieza, stock_actual, stock_minimo, costo_compra, precio_venta_publico
FROM TB_Repuesto
WHERE codigo_parte = 'REP-002';
GO

UPDATE TB_Repuesto
SET precio_venta_publico = 30.00
WHERE codigo_parte = 'REP-002';
GO

--SUBCONSULTAS 
SELECT
    c.numero_documento,
    CONCAT(c.nombres, ' ', c.apellido) AS cliente,
    v.placa,
    CONCAT(ma.nombre_marca, ' ', mo.nombre_modelo) AS vehiculo,
    ot.numero_orden,
    ot.fecha_ingreso,
    ot.monto_total AS monto_orden,
    -- Subconsulta 1: calcula el promedio general de las ordenes finalizadas
    (
        SELECT CAST(AVG(monto_total) AS DECIMAL(10,2))
        FROM TB_Orden_Trabajo
        WHERE estado = 'Finalizada'
    ) AS promedio_taller,
    -- Subconsulta 2: suma los pagos realizados especificamente a esa orden
    (
        SELECT COALESCE(SUM(p.monto_pagado), 0)
        FROM TB_Pago AS p
        WHERE p.id_orden = ot.id_orden
    ) AS total_pagado
FROM TB_Cliente AS c
INNER JOIN TB_Vehiculo AS v
    ON v.id_cliente = c.id_cliente
INNER JOIN TB_Modelo_Vehiculo AS mo
    ON mo.id_modelo = v.id_modelo
INNER JOIN TB_Marca_Vehiculo AS ma
    ON ma.id_marca = mo.id_marca
INNER JOIN TB_Orden_Trabajo AS ot
    ON ot.id_vehiculo = v.id_vehiculo
WHERE ot.estado = 'Finalizada'
  -- Subconsulta 3: filtra solo ordenes por encima del promedio del negocio
  AND ot.monto_total >
  (
      SELECT AVG(monto_total)
      FROM TB_Orden_Trabajo
      WHERE estado = 'Finalizada'
  )
ORDER BY ot.monto_total DESC;
GO

SELECT
    r.codigo_parte,
    r.nombre_pieza,
    r.categoria,
    pr.razon_social AS proveedor_abastecedor,
    oc.numero_factura_proveedor,
    r.costo_compra,
    r.precio_venta_publico,
    -- Subconsulta 1: unidades totales instaladas en ordenes de trabajo
    (
        SELECT COALESCE(SUM(dor.cantidad_utilizada), 0)
        FROM TB_Detalle_Orden_Repuesto AS dor
        WHERE dor.id_repuesto = r.id_repuesto
    ) AS unidades_consumidas,
    -- Subconsulta 2: ingresos facturados por este repuesto
    (
        SELECT COALESCE(SUM(dor.subtotal), 0)
        FROM TB_Detalle_Orden_Repuesto AS dor
        WHERE dor.id_repuesto = r.id_repuesto
    ) AS ingresos_generados
FROM TB_Repuesto AS r
INNER JOIN TB_Detalle_Compra AS dc
    ON dc.id_repuesto = r.id_repuesto
INNER JOIN TB_Orden_Compra AS oc
    ON oc.id_compra = dc.id_compra
INNER JOIN TB_Proveedor AS pr
    ON pr.id_proveedor = oc.id_proveedor
-- Subconsulta 3: filtra repuestos usados en ordenes de trabajo finalizadas
WHERE r.id_repuesto IN
(
    SELECT DISTINCT dor.id_repuesto
    FROM TB_Detalle_Orden_Repuesto AS dor
    INNER JOIN TB_Orden_Trabajo AS ot
        ON ot.id_orden = dor.id_orden
    WHERE ot.estado = 'Finalizada'
)
ORDER BY ingresos_generados DESC;
GO


/*Consultas relacionales */
/* CONSULTA 1 :Consulta Financiera: Pagos registrados por método de pago (FINANCIERA)
Agrupa TB_Pago por metodo_pago para ver cuántos pagos se hicieron,
cuánto se cobró en total, el promedio, el pago mínimo y el pago máximo.
No filtra por estado de orden, así que si hay pagos cargados en TB_Pago.txt,
siempre te mostrará resultados */



SELECT
    p.metodo_pago,
    COUNT(*) AS cantidad_pagos,
    SUM(p.monto_pagado) AS total_cobrado,
    AVG(p.monto_pagado) AS promedio_pago,
    MIN(p.monto_pagado) AS pago_minimo,
    MAX(p.monto_pagado) AS pago_maximo
FROM TB_Pago AS p
INNER JOIN TB_Orden_Trabajo AS o
    ON p.id_orden = o.id_orden
GROUP BY p.metodo_pago
HAVING COUNT(*) >= 1
ORDER BY total_cobrado DESC;
GO
/* CONSULTA 2: Consulta Financiera: Facturación e IGV por tipo de comprobante (FINANCIERA)
   Une TB_Comprobante_Pago con TB_Orden_Trabajo y agrupa por tipo_comprobante
   (por ejemplo boleta o factura) para mostrar el total emitido, el IGV acumulado,
   el monto promedio y los topes mínimo y máximo */


SELECT
    cp.tipo_comprobante,
    COUNT(cp.id_comprobante) AS cantidad_comprobantes,
    SUM(cp.igv) AS total_igv,
    SUM(cp.total) AS monto_total_facturado,
    AVG(cp.total) AS promedio_comprobante,
    MIN(cp.total) AS monto_minimo,
    MAX(cp.total) AS monto_maximo
FROM TB_Comprobante_Pago AS cp
INNER JOIN TB_Orden_Trabajo AS o
    ON cp.id_orden = o.id_orden
GROUP BY cp.tipo_comprobante
HAVING SUM(cp.total) > 0
ORDER BY monto_total_facturado DESC;
GO

/* CONSULTA 3: Consulta Operativa: Órdenes de trabajo por marca de vehículo (OPERATIVA)
Une TB_Orden_Trabajo, TB_Vehiculo, TB_Modelo_Vehiculo y TB_Marca_Vehiculo
para mostrar cuántas órdenes se han registrado por nombre_marca, el monto
acumulado y promedio de las órdenes, y el kilometraje promedio de ingreso.
Al agrupar por marca sin restringir a un solo estado, es mucho más probable 
que te devuelva varias filas con tus datos actuales. */


SELECT
    ma.nombre_marca AS marca_vehiculo,
    COUNT(ot.id_orden) AS total_ordenes,
    SUM(ISNULL(ot.monto_total, 0)) AS monto_total_ordenes,
    AVG(ISNULL(ot.monto_total, 0)) AS monto_promedio_orden,
    AVG(CAST(ISNULL(ot.kilometraje_ingreso, 0) AS BIGINT)) AS km_promedio_ingreso,
    MIN(ot.fecha_ingreso) AS primera_orden,
    MAX(ot.fecha_ingreso) AS ultima_orden
FROM TB_Orden_Trabajo AS ot
INNER JOIN TB_Vehiculo AS v
    ON ot.id_vehiculo = v.id_vehiculo
INNER JOIN TB_Modelo_Vehiculo AS mo
    ON v.id_modelo = mo.id_modelo
INNER JOIN TB_Marca_Vehiculo AS ma
    ON mo.id_marca = ma.id_marca
GROUP BY ma.nombre_marca
HAVING COUNT(ot.id_orden) >= 1
ORDER BY total_ordenes DESC, monto_total_ordenes DESC;
GO
