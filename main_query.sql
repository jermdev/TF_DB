create database FleetPulse
go

use FleetPulse
go

CREATE TABLE TB_Cita_Mantenimiento
(
  id_cita               INT          NOT NULL,
  id_cliente            INT          NOT NULL,
  id_vehiculo           INT          NOT NULL,
  fecha_hora_programada DATETIME     NOT NULL,
  motivo_cita           VARCHAR(255) NOT NULL,
  estado_cita           VARCHAR(20)  NOT NULL,
  CONSTRAINT PK_TB_Cita_Mantenimiento PRIMARY KEY (id_cita)
)
GO

CREATE TABLE TB_Cliente
(
  id_cliente         INT          NOT NULL,
  tipo_documento     VARCHAR(20)  NOT NULL,
  numero_documento   VARCHAR(20)  NOT NULL,
  nombres            VARCHAR(80)  NOT NULL,
  apellido           VARCHAR(80)  NOT NULL,
  telefono           VARCHAR(20) ,
  correo_electronico VARCHAR(100),
  direccion          VARCHAR(150),
  CONSTRAINT PK_TB_Cliente PRIMARY KEY (id_cliente)
)
GO

CREATE TABLE TB_Comprobante_Pago
(
  id_comprobante   INT           NOT NULL,
  id_orden         INT           NOT NULL,
  tipo_comprobante VARCHAR(20)   NOT NULL,
  numero_serie     VARCHAR(20)   NOT NULL,
  fecha_emision    DATE          NOT NULL,
  igv              DECIMAL(10,2) NOT NULL,
  total            DECIMAL(10,2) NOT NULL,
  CONSTRAINT PK_TB_Comprobante_Pago PRIMARY KEY (id_comprobante)
)
GO

CREATE TABLE TB_Detalle_Compra
(
  id_detalle_compra INT           NOT NULL,
  id_compra         INT           NOT NULL,
  id_repuesto       INT           NOT NULL,
  cantidad          INT           NOT NULL,
  costo_unitario    DECIMAL(10,2) NOT NULL,
  CONSTRAINT PK_TB_Detalle_Compra PRIMARY KEY (id_detalle_compra)
)
GO

CREATE TABLE TB_Detalle_Orden_Repuesto
(
  id_detalle_repuesto     INT           NOT NULL,
  id_orden                INT           NOT NULL,
  id_repuesto             INT           NOT NULL,
  cantidad_utilizada      INT           NOT NULL,
  precio_unitario_cobrado DECIMAL(10,2) NOT NULL,
  subtotal                DECIMAL(10,2) NOT NULL,
  CONSTRAINT PK_TB_Detalle_Orden_Repuesto PRIMARY KEY (id_detalle_repuesto)
)
GO

CREATE TABLE TB_Detalle_Orden_Servicio
(
  id_detalle_servicio INT           NOT NULL,
  id_orden            INT           NOT NULL,
  id_servicio         INT           NOT NULL,
  precio_cobrado      DECIMAL(10,2) NOT NULL,
  observaciones       VARCHAR(255) ,
  CONSTRAINT PK_TB_Detalle_Orden_Servicio PRIMARY KEY (id_detalle_servicio)
)
GO

CREATE TABLE TB_Empleado
(
  id_empleado   INT         NOT NULL,
  id_rol_puesto INT         NOT NULL,
  id_supervisor INT             NULL,
  dni           VARCHAR(15) NOT NULL,
  nombres       VARCHAR(80) NOT NULL,
  apellidos     VARCHAR(80) NOT NULL,
  telefono      VARCHAR(20),
  estado        VARCHAR(20) NOT NULL,
  CONSTRAINT PK_TB_Empleado PRIMARY KEY (id_empleado)
)
GO

CREATE TABLE TB_Garantia
(
  id_garantia          INT          NOT NULL,
  id_orden             INT          NOT NULL,
  fecha_inicio         DATE         NOT NULL,
  fecha_fin            DATE         NOT NULL,
  terminos_condiciones VARCHAR(MAX),
  CONSTRAINT PK_TB_Garantia PRIMARY KEY (id_garantia)
)
GO

CREATE TABLE TB_Marca_Vehiculo
(
  id_marca     INT         NOT NULL,
  nombre_marca VARCHAR(50) NOT NULL,
  CONSTRAINT PK_TB_Marca_Vehiculo PRIMARY KEY (id_marca)
)
GO

CREATE TABLE TB_Modelo_Vehiculo
(
  id_modelo     INT         NOT NULL,
  id_marca      INT         NOT NULL,
  nombre_modelo VARCHAR(50) NOT NULL,
  CONSTRAINT PK_TB_Modelo_Vehiculo PRIMARY KEY (id_modelo)
)
GO

CREATE TABLE TB_Orden_Compra
(
  id_compra                INT           NOT NULL,
  id_proveedor             INT           NOT NULL,
  fecha_compra             DATE          NOT NULL,
  numero_factura_proveedor VARCHAR(30)   NOT NULL,
  monto_total              DECIMAL(10,2) NOT NULL,
  CONSTRAINT PK_TB_Orden_Compra PRIMARY KEY (id_compra)
)
GO

CREATE TABLE TB_Orden_Trabajo
(
  id_orden              INT           NOT NULL,
  id_vehiculo           INT           NOT NULL,
  id_empleado           INT           NOT NULL,
  numero_orden          VARCHAR(20)   NOT NULL,
  fecha_ingreso         DATE          NOT NULL,
  fecha_salida_estimada DATE         ,
  fecha_salida_real     DATE         ,
  kilometraje_ingreso   INT          ,
  motivo_ingreso        VARCHAR(255) ,
  diagnostico_tecnico   VARCHAR(255) ,
  estado                VARCHAR(20)   NOT NULL,
  monto_total           DECIMAL(10,2),
  CONSTRAINT PK_TB_Orden_Trabajo PRIMARY KEY (id_orden)
)
GO

CREATE TABLE TB_Pago
(
  id_pago      INT           NOT NULL,
  id_orden     INT           NOT NULL,
  fecha_pago   DATETIME2     NOT NULL,
  monto_pagado DECIMAL(10,2) NOT NULL,
  metodo_pago  VARCHAR(30)   NOT NULL,
  CONSTRAINT PK_TB_Pago PRIMARY KEY (id_pago)
)
GO

CREATE TABLE TB_Proveedor
(
  id_proveedor    INT          NOT NULL,
  ruc             VARCHAR(11)  NOT NULL,
  razon_social    VARCHAR(120) NOT NULL,
  nombre_contacto VARCHAR(80)  NOT NULL,
  telefono        VARCHAR(20)  NOT NULL,
  correo          VARCHAR(100) NOT NULL,
  direccion       VARCHAR(150),
  CONSTRAINT PK_TB_Proveedor PRIMARY KEY (id_proveedor)
)
GO

CREATE TABLE TB_Recordatorio
(
  id_recordatorio        INT          NOT NULL,
  id_vehiculo            INT          NOT NULL,
  tipo_servicio_sugerido VARCHAR(100),
  fecha_aviso            DATE         NOT NULL,
  estado_envio           VARCHAR(20)  NOT NULL,
  CONSTRAINT PK_TB_Recordatorio PRIMARY KEY (id_recordatorio)
)
GO

CREATE TABLE TB_Repuesto
(
  id_repuesto          INT           NOT NULL,
  codigo_parte         VARCHAR(50)   NOT NULL,
  nombre_pieza         VARCHAR(100)  NOT NULL,
  categoria            VARCHAR(50)   NOT NULL,
  stock_actual         INT           NOT NULL,
  stock_minimo         INT           NOT NULL,
  costo_compra         DECIMAL(10,2) NOT NULL,
  precio_venta_publico DECIMAL(10,2) NOT NULL,
  CONSTRAINT PK_TB_Repuesto PRIMARY KEY (id_repuesto)
)
GO

CREATE TABLE TB_Rol_Puesto
(
  id_rol_puesto INT         NOT NULL,
  nombre_rol    VARCHAR(50) NOT NULL,
  CONSTRAINT PK_TB_Rol_Puesto PRIMARY KEY (id_rol_puesto)
)
GO

CREATE TABLE TB_Servicio
(
  id_servicio         INT           NOT NULL,
  nombre_servicio     VARCHAR(100)  NOT NULL,
  descripcion         VARCHAR(255) ,
  tiempo_estimado_min INT          ,
  precio_mano_obra    DECIMAL(10,2) NOT NULL,
  CONSTRAINT PK_TB_Servicio PRIMARY KEY (id_servicio)
)
GO

CREATE TABLE TB_Vehiculo
(
  id_vehiculo        INT         NOT NULL,
  id_cliente         INT         NOT NULL,
  id_modelo          INT         NOT NULL,
  placa              VARCHAR(10) NOT NULL,
  anio_fabricacion   INT        ,
  color              VARCHAR(30),
  kilometraje_actual INT        ,
  CONSTRAINT PK_TB_Vehiculo PRIMARY KEY (id_vehiculo)
)
GO

-- LLAVES FORANEAS Y RESTRICCIONES ESTRUCTURALES

ALTER TABLE TB_Modelo_Vehiculo
  ADD CONSTRAINT FK_TB_Marca_Vehiculo_TO_TB_Modelo_Vehiculo
    FOREIGN KEY (id_marca)
    REFERENCES TB_Marca_Vehiculo (id_marca)
GO

ALTER TABLE TB_Vehiculo
  ADD CONSTRAINT FK_TB_Cliente_TO_TB_Vehiculo
    FOREIGN KEY (id_cliente)
    REFERENCES TB_Cliente (id_cliente)
GO

ALTER TABLE TB_Vehiculo
  ADD CONSTRAINT FK_TB_Modelo_Vehiculo_TO_TB_Vehiculo
    FOREIGN KEY (id_modelo)
    REFERENCES TB_Modelo_Vehiculo (id_modelo)
GO

ALTER TABLE TB_Empleado
  ADD CONSTRAINT FK_TB_Rol_Puesto_TO_TB_Empleado
    FOREIGN KEY (id_rol_puesto)
    REFERENCES TB_Rol_Puesto (id_rol_puesto)
GO

ALTER TABLE TB_Empleado
  ADD CONSTRAINT FK_TB_Empleado_Supervisor
    FOREIGN KEY (id_supervisor)
    REFERENCES TB_Empleado (id_empleado)
GO

ALTER TABLE TB_Empleado
  ADD CONSTRAINT CK_TB_Empleado_NoAutoSupervisor
    CHECK (id_supervisor <> id_empleado)
GO

ALTER TABLE TB_Orden_Trabajo
  ADD CONSTRAINT FK_TB_Vehiculo_TO_TB_Orden_Trabajo
    FOREIGN KEY (id_vehiculo)
    REFERENCES TB_Vehiculo (id_vehiculo)
GO

ALTER TABLE TB_Orden_Trabajo
  ADD CONSTRAINT FK_TB_Empleado_TO_TB_Orden_Trabajo
    FOREIGN KEY (id_empleado)
    REFERENCES TB_Empleado (id_empleado)
GO

ALTER TABLE TB_Detalle_Orden_Servicio
  ADD CONSTRAINT FK_TB_Orden_Trabajo_TO_TB_Detalle_Orden_Servicio
    FOREIGN KEY (id_orden)
    REFERENCES TB_Orden_Trabajo (id_orden)
GO

ALTER TABLE TB_Detalle_Orden_Servicio
  ADD CONSTRAINT FK_TB_Servicio_TO_TB_Detalle_Orden_Servicio
    FOREIGN KEY (id_servicio)
    REFERENCES TB_Servicio (id_servicio)
GO

ALTER TABLE TB_Detalle_Orden_Repuesto
  ADD CONSTRAINT FK_TB_Orden_Trabajo_TO_TB_Detalle_Orden_Repuesto
    FOREIGN KEY (id_orden)
    REFERENCES TB_Orden_Trabajo (id_orden)
GO

ALTER TABLE TB_Detalle_Orden_Repuesto
  ADD CONSTRAINT FK_TB_Repuesto_TO_TB_Detalle_Orden_Repuesto
    FOREIGN KEY (id_repuesto)
    REFERENCES TB_Repuesto (id_repuesto)
GO

ALTER TABLE TB_Orden_Compra
  ADD CONSTRAINT FK_TB_Proveedor_TO_TB_Orden_Compra
    FOREIGN KEY (id_proveedor)
    REFERENCES TB_Proveedor (id_proveedor)
GO

ALTER TABLE TB_Detalle_Compra
  ADD CONSTRAINT FK_TB_Orden_Compra_TO_TB_Detalle_Compra
    FOREIGN KEY (id_compra)
    REFERENCES TB_Orden_Compra (id_compra)
GO

ALTER TABLE TB_Detalle_Compra
  ADD CONSTRAINT FK_TB_Repuesto_TO_TB_Detalle_Compra
    FOREIGN KEY (id_repuesto)
    REFERENCES TB_Repuesto (id_repuesto)
GO

ALTER TABLE TB_Cita_Mantenimiento
  ADD CONSTRAINT FK_TB_Cliente_TO_TB_Cita_Mantenimiento
    FOREIGN KEY (id_cliente)
    REFERENCES TB_Cliente (id_cliente)
GO

ALTER TABLE TB_Cita_Mantenimiento
  ADD CONSTRAINT FK_TB_Vehiculo_TO_TB_Cita_Mantenimiento
    FOREIGN KEY (id_vehiculo)
    REFERENCES TB_Vehiculo (id_vehiculo)
GO

ALTER TABLE TB_Recordatorio
  ADD CONSTRAINT FK_TB_Vehiculo_TO_TB_Recordatorio
    FOREIGN KEY (id_vehiculo)
    REFERENCES TB_Vehiculo (id_vehiculo)
GO

ALTER TABLE TB_Pago
  ADD CONSTRAINT FK_TB_Orden_Trabajo_TO_TB_Pago
    FOREIGN KEY (id_orden)
    REFERENCES TB_Orden_Trabajo (id_orden)
GO

ALTER TABLE TB_Comprobante_Pago
  ADD CONSTRAINT FK_TB_Orden_Trabajo_TO_TB_Comprobante_Pago
    FOREIGN KEY (id_orden)
    REFERENCES TB_Orden_Trabajo (id_orden)
GO

ALTER TABLE TB_Garantia
  ADD CONSTRAINT FK_TB_Orden_Trabajo_TO_TB_Garantia
    FOREIGN KEY (id_orden)
    REFERENCES TB_Orden_Trabajo (id_orden)
GO


--RESTRICCIONES UNIQUE

ALTER TABLE TB_Cliente
ADD CONSTRAINT UQ_TB_Cliente_Documento
UNIQUE (tipo_documento, numero_documento);
GO

ALTER TABLE TB_Vehiculo
ADD CONSTRAINT UQ_TB_Vehiculo_Placa
UNIQUE (placa);
GO

ALTER TABLE TB_Empleado
ADD CONSTRAINT UQ_TB_Empleado_DNI
UNIQUE (dni);
GO

ALTER TABLE TB_Proveedor
ADD CONSTRAINT UQ_TB_Proveedor_RUC
UNIQUE (ruc);
GO

ALTER TABLE TB_Repuesto
ADD CONSTRAINT UQ_TB_Repuesto_Codigo
UNIQUE (codigo_parte);
GO

ALTER TABLE TB_Orden_Trabajo
ADD CONSTRAINT UQ_TB_Orden_Trabajo_Numero
UNIQUE (numero_orden);
GO

ALTER TABLE TB_Orden_Compra
ADD CONSTRAINT UQ_TB_Orden_Compra_Factura
UNIQUE (id_proveedor, numero_factura_proveedor);
GO

ALTER TABLE TB_Marca_Vehiculo
ADD CONSTRAINT UQ_TB_Marca_Nombre
UNIQUE (nombre_marca);
GO

ALTER TABLE TB_Modelo_Vehiculo
ADD CONSTRAINT UQ_TB_Modelo_Marca_Nombre
UNIQUE (id_marca, nombre_modelo);
GO


--RESTRICCIONES CHECK DE INTEGRIDAD DE NEGOCIO

ALTER TABLE TB_Repuesto
ADD CONSTRAINT CK_TB_Repuesto_StockActual CHECK (stock_actual >= 0);
GO

ALTER TABLE TB_Repuesto
ADD CONSTRAINT CK_TB_Repuesto_StockMinimo CHECK (stock_minimo >= 0);
GO

ALTER TABLE TB_Repuesto
ADD CONSTRAINT CK_TB_Repuesto_CostoCompra CHECK (costo_compra >= 0);
GO

ALTER TABLE TB_Repuesto
ADD CONSTRAINT CK_TB_Repuesto_PrecioVentaPublico CHECK (precio_venta_publico >= 0);
GO

ALTER TABLE TB_Servicio
ADD CONSTRAINT CK_TB_Servicio_PrecioManoObra CHECK (precio_mano_obra >= 0);
GO

ALTER TABLE TB_Servicio
ADD CONSTRAINT CK_TB_Servicio_TiempoEstimadoMin CHECK (tiempo_estimado_min > 0);
GO

ALTER TABLE TB_Detalle_Orden_Repuesto
ADD CONSTRAINT CK_TB_Detalle_Orden_Repuesto_CantidadUtilizada CHECK (cantidad_utilizada > 0);
GO

ALTER TABLE TB_Detalle_Orden_Repuesto
ADD CONSTRAINT CK_TB_Detalle_Orden_Repuesto_PrecioUnitarioCobrado CHECK (precio_unitario_cobrado >= 0);
GO

ALTER TABLE TB_Detalle_Orden_Repuesto
ADD CONSTRAINT CK_TB_Detalle_Orden_Repuesto_Subtotal CHECK (subtotal >= 0);
GO

ALTER TABLE TB_Detalle_Orden_Servicio
ADD CONSTRAINT CK_TB_Detalle_Orden_Servicio_PrecioCobrado CHECK (precio_cobrado >= 0);
GO

ALTER TABLE TB_Detalle_Compra
ADD CONSTRAINT CK_TB_Detalle_Compra_Cantidad CHECK (cantidad > 0);
GO

ALTER TABLE TB_Detalle_Compra
ADD CONSTRAINT CK_TB_Detalle_Compra_CostoUnitario CHECK (costo_unitario >= 0);
GO

ALTER TABLE TB_Orden_Compra
ADD CONSTRAINT CK_TB_Orden_Compra_MontoTotal CHECK (monto_total >= 0);
GO

ALTER TABLE TB_Pago
ADD CONSTRAINT CK_TB_Pago_MontoPagado CHECK (monto_pagado > 0);
GO

ALTER TABLE TB_Comprobante_Pago
ADD CONSTRAINT CK_TB_Comprobante_Pago_IGV CHECK (igv >= 0);
GO

ALTER TABLE TB_Comprobante_Pago
ADD CONSTRAINT CK_TB_Comprobante_Pago_Total CHECK (total >= 0);
GO

ALTER TABLE TB_Vehiculo
ADD CONSTRAINT CK_TB_Vehiculo_KilometrajeActual CHECK (kilometraje_actual >= 0);
GO

ALTER TABLE TB_Orden_Trabajo
ADD CONSTRAINT CK_TB_Orden_Trabajo_KilometrajeIngreso CHECK (kilometraje_ingreso >= 0);
GO

ALTER TABLE TB_Orden_Trabajo
ADD CONSTRAINT CK_TB_Orden_Trabajo_MontoTotal CHECK (monto_total >= 0);
GO

ALTER TABLE TB_Orden_Trabajo
ADD CONSTRAINT CK_TB_Orden_Trabajo_FechaSalidaEstimada CHECK (fecha_salida_estimada >= fecha_ingreso);
GO

ALTER TABLE TB_Orden_Trabajo
ADD CONSTRAINT CK_TB_Orden_Trabajo_FechaSalidaReal CHECK (fecha_salida_real >= fecha_ingreso);
GO

ALTER TABLE TB_Orden_Trabajo
ADD CONSTRAINT CK_TB_Orden_Trabajo_Estado CHECK (estado IN ('Registrada', 'En Proceso', 'Por Entregar', 'Finalizada', 'Cancelada'));
GO

ALTER TABLE TB_Garantia
ADD CONSTRAINT CK_TB_Garantia_Fechas CHECK (fecha_fin >= fecha_inicio);
GO

ALTER TABLE TB_Cita_Mantenimiento
ADD CONSTRAINT CK_TB_Cita_Mantenimiento_EstadoCita CHECK (estado_cita IN ('Pendiente', 'Confirmada', 'Atendida', 'Cancelada'));
GO

ALTER TABLE TB_Empleado
ADD CONSTRAINT CK_TB_Empleado_Estado CHECK (estado IN ('Activo', 'Inactivo'));
GO

ALTER TABLE TB_Recordatorio
ADD CONSTRAINT CK_TB_Recordatorio_EstadoEnvio CHECK (estado_envio IN ('Pendiente', 'Enviado', 'Fallido', 'Cancelado'));
GO


--CONTROL DE TABLAS
SELECT * FROM TB_Cita_Mantenimiento
GO
SELECT * FROM TB_Cliente
GO
SELECT * FROM TB_Comprobante_Pago
GO
SELECT * FROM TB_Detalle_Compra
GO
SELECT * FROM TB_Detalle_Orden_Repuesto
GO
SELECT * FROM TB_Detalle_Orden_Servicio
GO
SELECT * FROM TB_Empleado
GO
SELECT * FROM TB_Garantia
GO
SELECT * FROM TB_Marca_Vehiculo
GO
SELECT * FROM TB_Modelo_Vehiculo
GO
SELECT * FROM TB_Orden_Compra
GO
SELECT * FROM TB_Orden_Trabajo
GO
SELECT * FROM TB_Pago
GO
SELECT * FROM TB_Proveedor
GO
SELECT * FROM TB_Recordatorio
GO
SELECT * FROM TB_Repuesto
GO
SELECT * FROM TB_Rol_Puesto
GO
SELECT * FROM TB_Servicio
GO
SELECT * FROM TB_Vehiculo
GO

--CARGAR DATOS
--cambiar la ruta de los archivos de texto según corresponda a tu entorno
BULK INSERT TB_Cliente
FROM 'C:\Users\Lenovo\Downloads\SQL DATA\TB_Cliente.txt'
WITH (FIRSTROW=1, FIELDTERMINATOR='\t', ROWTERMINATOR='\n')
GO

BULK INSERT TB_Marca_Vehiculo
FROM 'C:\Users\Lenovo\Downloads\SQL DATA\TB_Marca_Vehiculo.txt'
WITH (FIRSTROW=1, FIELDTERMINATOR='\t', ROWTERMINATOR='\n')
GO

BULK INSERT TB_Rol_Puesto
FROM 'C:\Users\Lenovo\Downloads\SQL DATA\TB_Rol_Puesto.txt'
WITH (FIRSTROW=1, FIELDTERMINATOR='\t', ROWTERMINATOR='\n')
GO

BULK INSERT TB_Proveedor
FROM 'C:\Users\Lenovo\Downloads\SQL DATA\TB_Proveedor.txt'
WITH (FIRSTROW=1, FIELDTERMINATOR='\t', ROWTERMINATOR='\n')
GO

BULK INSERT TB_Repuesto
FROM 'C:\Users\Lenovo\Downloads\SQL DATA\TB_Repuesto.txt'
WITH (FIRSTROW=1, FIELDTERMINATOR='\t', ROWTERMINATOR='\n')
GO

BULK INSERT TB_Servicio
FROM 'C:\Users\Lenovo\Downloads\SQL DATA\TB_Servicio.txt'
WITH (FIRSTROW=1, FIELDTERMINATOR='\t', ROWTERMINATOR='\n')
GO

BULK INSERT TB_Modelo_Vehiculo
FROM 'C:\Users\Lenovo\Downloads\SQL DATA\TB_Modelo_Vehiculo.txt'
WITH (FIRSTROW=1, FIELDTERMINATOR='\t', ROWTERMINATOR='\n')
GO

BULK INSERT TB_Vehiculo
FROM 'C:\Users\Lenovo\Downloads\SQL DATA\TB_Vehiculo.txt'
WITH (FIRSTROW=1, FIELDTERMINATOR='\t', ROWTERMINATOR='\n')
GO

BULK INSERT TB_Empleado
FROM 'C:\Users\Lenovo\Downloads\SQL DATA\TB_Empleado.txt'
WITH (FIRSTROW=1, FIELDTERMINATOR='\t', ROWTERMINATOR='\n')
GO

BULK INSERT TB_Orden_Compra
FROM 'C:\Users\Lenovo\Downloads\SQL DATA\TB_Orden_Compra.txt'
WITH (FIRSTROW=1, FIELDTERMINATOR='\t', ROWTERMINATOR='\n')
GO

BULK INSERT TB_Orden_Trabajo
FROM 'C:\Users\Lenovo\Downloads\SQL DATA\TB_Orden_Trabajo.txt'
WITH (FIRSTROW=1, FIELDTERMINATOR='\t', ROWTERMINATOR='\n')
GO

BULK INSERT TB_Detalle_Compra
FROM 'C:\Users\Lenovo\Downloads\SQL DATA\TB_Detalle_Compra.txt'
WITH (FIRSTROW=1, FIELDTERMINATOR='\t', ROWTERMINATOR='\n')
GO

BULK INSERT TB_Detalle_Orden_Servicio
FROM 'C:\Users\Lenovo\Downloads\SQL DATA\TB_Detalle_Orden_Servicio.txt'
WITH (FIRSTROW=1, FIELDTERMINATOR='\t', ROWTERMINATOR='\n')
GO

BULK INSERT TB_Detalle_Orden_Repuesto
FROM 'C:\Users\Lenovo\Downloads\SQL DATA\TB_Detalle_Orden_Repuesto.txt'
WITH (FIRSTROW=1, FIELDTERMINATOR='\t', ROWTERMINATOR='\n')
GO

BULK INSERT TB_Pago
FROM 'C:\Users\Lenovo\Downloads\SQL DATA\TB_Pago.txt'
WITH (FIRSTROW=1, FIELDTERMINATOR='\t', ROWTERMINATOR='\n')
GO

BULK INSERT TB_Comprobante_Pago
FROM 'C:\Users\Lenovo\Downloads\SQL DATA\TB_Comprobante_Pago.txt'
WITH (FIRSTROW=1, FIELDTERMINATOR='\t', ROWTERMINATOR='\n')
GO

BULK INSERT TB_Garantia
FROM 'C:\Users\Lenovo\Downloads\SQL DATA\TB_Garantia.txt'
WITH (FIRSTROW=1, FIELDTERMINATOR='\t', ROWTERMINATOR='\n')
GO

BULK INSERT TB_Recordatorio
FROM 'C:\Users\Lenovo\Downloads\SQL DATA\TB_Recordatorio.txt'
WITH (FIRSTROW=1, FIELDTERMINATOR='\t', ROWTERMINATOR='\n')
GO

BULK INSERT TB_Cita_Mantenimiento
FROM 'C:\Users\Lenovo\Downloads\SQL DATA\TB_Cita_Mantenimiento.txt'
WITH (FIRSTROW=1, FIELDTERMINATOR='\t', ROWTERMINATOR='\n')
GO


--BORRAR
/*DELETE FROM TB_Cita_Mantenimiento
DELETE FROM TB_Recordatorio
DELETE FROM TB_Garantia
DELETE FROM TB_Comprobante_Pago
DELETE FROM TB_Pago
DELETE FROM TB_Detalle_Orden_Repuesto
DELETE FROM TB_Detalle_Orden_Servicio
DELETE FROM TB_Detalle_Compra
DELETE FROM TB_Orden_Trabajo
DELETE FROM TB_Orden_Compra
DELETE FROM TB_Empleado
DELETE FROM TB_Vehiculo
DELETE FROM TB_Modelo_Vehiculo
DELETE FROM TB_Servicio
DELETE FROM TB_Repuesto
DELETE FROM TB_Proveedor
DELETE FROM TB_Rol_Puesto
DELETE FROM TB_Marca_Vehiculo
DELETE FROM TB_Cliente
GO*/