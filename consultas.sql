USE FleetPulse;
GO

-- Funcion: calcula lo que falta pagar en una orden de trabajo.
CREATE OR ALTER FUNCTION dbo.fn_SaldoOrdenTrabajo (@id_orden INT)
RETURNS DECIMAL(10, 2)
AS
BEGIN
    DECLARE @saldo DECIMAL(10, 2);

    SELECT @saldo = ot.monto_total - COALESCE(SUM(p.monto_pagado), 0)
    FROM dbo.TB_Orden_Trabajo AS ot
    LEFT JOIN dbo.TB_Pago AS p
        ON p.id_orden = ot.id_orden
    WHERE ot.id_orden = @id_orden
    GROUP BY ot.monto_total;

    RETURN @saldo;
END;
GO

-- 1. Consulta una orden y clasifica su estado de pago.
CREATE OR ALTER PROCEDURE dbo.usp_ConsultarSaldoOrden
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
            FROM dbo.TB_Orden_Trabajo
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
            FROM dbo.TB_Orden_Trabajo AS ot
            LEFT JOIN dbo.TB_Pago AS p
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
CREATE OR ALTER PROCEDURE dbo.usp_RegistrarPago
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
            FROM dbo.TB_Orden_Trabajo
            WHERE id_orden = @id_orden
              AND monto_total IS NOT NULL
        )
            THROW 50007, 'La orden no existe o aun no tiene un monto total.', 1;
        ELSE IF EXISTS
        (
            SELECT 1
            FROM dbo.TB_Pago
            WHERE id_pago = @id_pago
        )
            THROW 50008, 'Ya existe un pago con ese id.', 1;
        ELSE
        BEGIN
            INSERT INTO dbo.TB_Pago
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
CREATE OR ALTER PROCEDURE dbo.usp_RegistrarCitaMantenimiento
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
            FROM dbo.TB_Cliente
            WHERE id_cliente = @id_cliente
        )
            THROW 50014, 'El cliente indicado no existe.', 1;
        ELSE IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.TB_Vehiculo
            WHERE id_vehiculo = @id_vehiculo
              AND id_cliente = @id_cliente
        )
            THROW 50015, 'El vehiculo no existe o no pertenece al cliente indicado.', 1;
        ELSE IF EXISTS
        (
            SELECT 1
            FROM dbo.TB_Cita_Mantenimiento
            WHERE id_cita = @id_cita
        )
            THROW 50016, 'Ya existe una cita con ese id.', 1;
        ELSE
        BEGIN
            INSERT INTO dbo.TB_Cita_Mantenimiento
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

-- 2. Vehiculos con sus clientes, modelo y marca.
SELECT
    v.id_vehiculo,
    v.placa,
    CONCAT(c.nombres, ' ', c.apellido) AS cliente,
    ma.nombre_marca,
    mo.nombre_modelo,
    v.anio_fabricacion,
    v.kilometraje_actual
FROM dbo.TB_Vehiculo AS v
INNER JOIN dbo.TB_Cliente AS c
    ON c.id_cliente = v.id_cliente
INNER JOIN dbo.TB_Modelo_Vehiculo AS mo
    ON mo.id_modelo = v.id_modelo
INNER JOIN dbo.TB_Marca_Vehiculo AS ma
    ON ma.id_marca = mo.id_marca
ORDER BY c.apellido, c.nombres, v.placa;
GO

-- 3. Ordenes de trabajo con vehiculo, cliente, empleado y pagos acumulados.
SELECT
    ot.id_orden,
    ot.numero_orden,
    CONCAT(c.nombres, ' ', c.apellido) AS cliente,
    v.placa,
    CONCAT(e.nombres, ' ', e.apellidos) AS empleado_responsable,
    ot.estado,
    ot.monto_total,
    COALESCE(p.total_pagado, 0) AS total_pagado,
    ot.monto_total - COALESCE(p.total_pagado, 0) AS saldo
FROM dbo.TB_Orden_Trabajo AS ot
INNER JOIN dbo.TB_Vehiculo AS v
    ON v.id_vehiculo = ot.id_vehiculo
INNER JOIN dbo.TB_Cliente AS c
    ON c.id_cliente = v.id_cliente
INNER JOIN dbo.TB_Empleado AS e
    ON e.id_empleado = ot.id_empleado
LEFT JOIN
(
    SELECT id_orden, SUM(monto_pagado) AS total_pagado
    FROM dbo.TB_Pago
    GROUP BY id_orden
) AS p
    ON p.id_orden = ot.id_orden
ORDER BY ot.fecha_ingreso DESC, ot.id_orden;
GO