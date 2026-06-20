-- ============================================================
-- script_bd.sql
-- Modelo Relacional de Recursos Humanos
-- Versión corregida para SQL Server
-- ============================================================

-- ============================================================
-- 0. VERIFICAR Y ELIMINAR BASE DE DATOS SI EXISTE
-- ============================================================

USE master;
GO

IF DB_ID(N'recursos_humanos') IS NOT NULL
BEGIN
    ALTER DATABASE recursos_humanos SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE recursos_humanos;
END
GO

CREATE DATABASE recursos_humanos;
GO

USE recursos_humanos;
GO

-- ============================================================
-- 1. CREACIÓN DE TABLAS
-- Orden: tablas padre, tablas hijas y tabla histórico
-- ============================================================

CREATE TABLE paises (
    pais_id INT IDENTITY(1,1),
    pais_nombre VARCHAR(80) NOT NULL,

    CONSTRAINT pk_paises PRIMARY KEY (pais_id)
);
GO

CREATE TABLE ciudades (
    ciud_id INT IDENTITY(1,1),
    ciud_pais_id INT NOT NULL,
    ciud_nombre VARCHAR(100) NOT NULL,

    CONSTRAINT pk_ciudades PRIMARY KEY (ciud_id),

    CONSTRAINT fk_ciudades_paises
        FOREIGN KEY (ciud_pais_id)
        REFERENCES paises(pais_id)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);
GO

CREATE TABLE localizaciones (
    localiz_id INT IDENTITY(1,1),
    localiz_ciudad_id INT NOT NULL,
    localiz_direccion VARCHAR(150) NOT NULL,

    CONSTRAINT pk_localizaciones PRIMARY KEY (localiz_id),

    CONSTRAINT fk_localizaciones_ciudades
        FOREIGN KEY (localiz_ciudad_id)
        REFERENCES ciudades(ciud_id)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);
GO

CREATE TABLE departamentos (
    dpto_id INT IDENTITY(1,1),
    dpto_nombre VARCHAR(100) NOT NULL,
    dpto_localiz_id INT NOT NULL,

    CONSTRAINT pk_departamentos PRIMARY KEY (dpto_id),

    CONSTRAINT fk_departamentos_localizaciones
        FOREIGN KEY (dpto_localiz_id)
        REFERENCES localizaciones(localiz_id)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);
GO

CREATE TABLE cargos (
    cargo_id INT IDENTITY(1,1),
    cargo_nombre VARCHAR(100) NOT NULL,
    cargo_sueldo_minimo DECIMAL(12,2) NOT NULL,
    cargo_sueldo_maximo DECIMAL(12,2) NOT NULL,

    CONSTRAINT pk_cargos PRIMARY KEY (cargo_id),

    CONSTRAINT chk_rango_sueldo_cargo
        CHECK (cargo_sueldo_minimo <= cargo_sueldo_maximo)
);
GO

CREATE TABLE empleados (
    empl_id INT IDENTITY(1,1),
    empl_primer_nombre VARCHAR(80) NOT NULL,
    empl_segundo_nombre VARCHAR(80) NULL,
    empl_email VARCHAR(120) NOT NULL UNIQUE,
    empl_fecha_nac DATE NOT NULL,
    empl_sueldo DECIMAL(12,2) NOT NULL,
    empl_comision DECIMAL(5,2) DEFAULT 0,
    empl_cargo_id INT NOT NULL,
    empl_gerente_id INT NULL,
    empl_dpto_id INT NOT NULL,
    empl_estado VARCHAR(10) NOT NULL DEFAULT 'ACTIVO',

    CONSTRAINT pk_empleados PRIMARY KEY (empl_id),

    CONSTRAINT fk_empleados_cargos
        FOREIGN KEY (empl_cargo_id)
        REFERENCES cargos(cargo_id)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,

    CONSTRAINT fk_empleados_gerente
        FOREIGN KEY (empl_gerente_id)
        REFERENCES empleados(empl_id)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,

    CONSTRAINT fk_empleados_departamentos
        FOREIGN KEY (empl_dpto_id)
        REFERENCES departamentos(dpto_id)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,

    CONSTRAINT chk_empleados_estado
        CHECK (empl_estado IN ('ACTIVO', 'RETIRADO'))
);
GO

CREATE TABLE historico (
    emphist_id INT IDENTITY(1,1),
    emphist_empl_id INT NOT NULL,
    emphist_fecha_retiro DATE NOT NULL,
    emphist_cargo_id INT NOT NULL,
    emphist_dpto_id INT NOT NULL,
    emphist_observacion VARCHAR(200) NULL,

    CONSTRAINT pk_historico PRIMARY KEY (emphist_id),

    CONSTRAINT fk_historico_empleados
        FOREIGN KEY (emphist_empl_id)
        REFERENCES empleados(empl_id)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,

    CONSTRAINT fk_historico_cargos
        FOREIGN KEY (emphist_cargo_id)
        REFERENCES cargos(cargo_id)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,

    CONSTRAINT fk_historico_departamentos
        FOREIGN KEY (emphist_dpto_id)
        REFERENCES departamentos(dpto_id)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);
GO

-- ============================================================
-- 2. INSERCIÓN DE DATOS DE PRUEBA
-- 5 registros por tabla
-- ============================================================

INSERT INTO paises (pais_nombre) VALUES
('Colombia'),
('México'),
('Argentina'),
('Chile'),
('Perú');
GO

INSERT INTO ciudades (ciud_pais_id, ciud_nombre) VALUES
(1, 'Medellín'),
(1, 'Bogotá'),
(1, 'Cali'),
(1, 'Barranquilla'),
(1, 'Bucaramanga');
GO

INSERT INTO localizaciones (localiz_ciudad_id, localiz_direccion) VALUES
(1, 'Sede Principal Clínica Salud Integral - Carrera 43A # 10-25'),
(2, 'Sede Norte Clínica Salud Integral - Calle 100 # 15-40'),
(3, 'Sede Occidente Clínica Salud Integral - Avenida 6N # 23-18'),
(4, 'Sede Caribe Clínica Salud Integral - Carrera 53 # 76-120'),
(5, 'Sede Oriente Clínica Salud Integral - Calle 45 # 28-60');
GO

INSERT INTO departamentos (dpto_nombre, dpto_localiz_id) VALUES
('Dirección Médica', 1),
('Consulta Externa', 1),
('Enfermería', 2),
('Admisiones y Facturación', 3),
('Archivo e Historia Clínica', 4);
GO

INSERT INTO cargos (cargo_nombre, cargo_sueldo_minimo, cargo_sueldo_maximo) VALUES
('Director Médico', 9000000, 18000000),
('Médico General', 4500000, 9000000),
('Enfermero Jefe', 3200000, 6500000),
('Auxiliar Administrativo de Admisiones', 1800000, 3500000),
('Coordinador de Historia Clínica', 3000000, 6000000);
GO

INSERT INTO empleados (
    empl_primer_nombre,
    empl_segundo_nombre,
    empl_email,
    empl_fecha_nac,
    empl_sueldo,
    empl_comision,
    empl_cargo_id,
    empl_gerente_id,
    empl_dpto_id
) VALUES
('Andrés', 'Felipe', 'andres.felipe@clinicasalud.com', '1980-03-14', 14500000, 0, 1, NULL, 1),
('Laura', 'Marcela', 'laura.marcela@clinicasalud.com', '1988-07-22', 7200000, 0, 2, 1, 2),
('Camila', 'Andrea', 'camila.andrea@clinicasalud.com', '1991-11-09', 4800000, 0, 3, 1, 3),
('Juan', 'David', 'juan.david@clinicasalud.com', '1996-05-18', 2600000, 0, 4, 1, 4),
('María', 'Fernanda', 'maria.fernanda@clinicasalud.com', '1990-09-30', 4200000, 0, 5, 1, 5);
GO

INSERT INTO historico (
    emphist_empl_id,
    emphist_fecha_retiro,
    emphist_cargo_id,
    emphist_dpto_id,
    emphist_observacion
) VALUES
(1, '2026-06-01', 1, 1, 'Registro histórico inicial del Director Médico'),
(2, '2026-06-02', 2, 2, 'Registro histórico inicial de Médico General'),
(3, '2026-06-03', 3, 3, 'Registro histórico inicial de Enfermero Jefe'),
(4, '2026-06-04', 4, 4, 'Registro histórico inicial de Auxiliar de Admisiones'),
(5, '2026-06-05', 5, 5, 'Registro histórico inicial de Coordinador de Historia Clínica');
GO

-- ============================================================
-- 3. CONSULTAS PARA CAPTURAS DE DATOS INSERTADOS
-- ============================================================

SELECT * FROM paises;
SELECT * FROM ciudades;
SELECT * FROM localizaciones;
SELECT * FROM departamentos;
SELECT * FROM cargos;
SELECT * FROM empleados;
SELECT * FROM historico;
GO

-- ============================================================
-- 4. CONSULTA GENERAL DEL MODELO RELACIONAL
-- ============================================================

SELECT 
    e.empl_id,
    CONCAT(e.empl_primer_nombre, ' ', ISNULL(e.empl_segundo_nombre, '')) AS empleado,
    e.empl_email,
    e.empl_estado,
    c.cargo_nombre,
    d.dpto_nombre,
    l.localiz_direccion,
    ci.ciud_nombre,
    p.pais_nombre,
    e.empl_sueldo
FROM empleados e
INNER JOIN cargos c 
    ON e.empl_cargo_id = c.cargo_id
INNER JOIN departamentos d 
    ON e.empl_dpto_id = d.dpto_id
INNER JOIN localizaciones l 
    ON d.dpto_localiz_id = l.localiz_id
INNER JOIN ciudades ci 
    ON l.localiz_ciudad_id = ci.ciud_id
INNER JOIN paises p 
    ON ci.ciud_pais_id = p.pais_id
ORDER BY e.empl_id;
GO

-- ============================================================
-- 5. OPERACIONES TRANSACCIONALES PARA ENTREGA 3
-- INSERT, SELECT, UPDATE Y DELETE LÓGICO
-- ============================================================

-- INSERT: insertar un nuevo empleado

INSERT INTO empleados (
    empl_primer_nombre,
    empl_segundo_nombre,
    empl_email,
    empl_fecha_nac,
    empl_sueldo,
    empl_comision,
    empl_cargo_id,
    empl_gerente_id,
    empl_dpto_id
) VALUES
(
    'Sofía',
    'Alejandra',
    'sofia.alejandra@clinicasalud.com',
    '1994-02-12',
    5200000,
    0,
    2,
    1,
    2
);
GO

-- SELECT: consultar empleado insertado

SELECT 
    e.empl_id,
    CONCAT(e.empl_primer_nombre, ' ', ISNULL(e.empl_segundo_nombre, '')) AS empleado,
    e.empl_email,
    c.cargo_nombre,
    d.dpto_nombre,
    e.empl_sueldo,
    e.empl_estado
FROM empleados e
INNER JOIN cargos c 
    ON e.empl_cargo_id = c.cargo_id
INNER JOIN departamentos d 
    ON e.empl_dpto_id = d.dpto_id
WHERE e.empl_id = 6;
GO

-- UPDATE: actualizar datos del empleado insertado

UPDATE empleados
SET 
    empl_sueldo = 5800000,
    empl_dpto_id = 3,
    empl_cargo_id = 3
WHERE empl_id = 6;
GO

-- SELECT: validar actualización

SELECT 
    e.empl_id,
    CONCAT(e.empl_primer_nombre, ' ', ISNULL(e.empl_segundo_nombre, '')) AS empleado,
    e.empl_email,
    c.cargo_nombre,
    d.dpto_nombre,
    e.empl_sueldo,
    e.empl_estado
FROM empleados e
INNER JOIN cargos c 
    ON e.empl_cargo_id = c.cargo_id
INNER JOIN departamentos d 
    ON e.empl_dpto_id = d.dpto_id
WHERE e.empl_id = 6;
GO

-- DELETE LÓGICO:
-- Primero se inserta el registro en histórico

INSERT INTO historico (
    emphist_empl_id,
    emphist_fecha_retiro,
    emphist_cargo_id,
    emphist_dpto_id,
    emphist_observacion
)
SELECT 
    empl_id,
    CAST(GETDATE() AS DATE),
    empl_cargo_id,
    empl_dpto_id,
    'Empleado retirado desde operación transaccional del Socket Server'
FROM empleados
WHERE empl_id = 6;
GO

-- Luego se marca el empleado como retirado

UPDATE empleados
SET empl_estado = 'RETIRADO'
WHERE empl_id = 6;
GO

-- SELECT: validar empleado retirado

SELECT 
    e.empl_id,
    CONCAT(e.empl_primer_nombre, ' ', ISNULL(e.empl_segundo_nombre, '')) AS empleado,
    e.empl_email,
    e.empl_estado,
    c.cargo_nombre,
    d.dpto_nombre,
    e.empl_sueldo
FROM empleados e
INNER JOIN cargos c 
    ON e.empl_cargo_id = c.cargo_id
INNER JOIN departamentos d 
    ON e.empl_dpto_id = d.dpto_id
WHERE e.empl_id = 6;
GO

-- SELECT: validar histórico completo

SELECT 
    h.emphist_id,
    CONCAT(e.empl_primer_nombre, ' ', ISNULL(e.empl_segundo_nombre, '')) AS empleado,
    h.emphist_fecha_retiro,
    c.cargo_nombre,
    d.dpto_nombre,
    h.emphist_observacion
FROM historico h
INNER JOIN empleados e 
    ON h.emphist_empl_id = e.empl_id
INNER JOIN cargos c 
    ON h.emphist_cargo_id = c.cargo_id
INNER JOIN departamentos d 
    ON h.emphist_dpto_id = d.dpto_id
ORDER BY h.emphist_id;
GO

-- ============================================================
-- 6. CONSULTAS DE VALIDACIÓN FINAL
-- ============================================================

-- Cantidad de registros por tabla

SELECT 'paises' AS tabla, COUNT(*) AS total_registros FROM paises
UNION ALL
SELECT 'ciudades', COUNT(*) FROM ciudades
UNION ALL
SELECT 'localizaciones', COUNT(*) FROM localizaciones
UNION ALL
SELECT 'departamentos', COUNT(*) FROM departamentos
UNION ALL
SELECT 'cargos', COUNT(*) FROM cargos
UNION ALL
SELECT 'empleados', COUNT(*) FROM empleados
UNION ALL
SELECT 'historico', COUNT(*) FROM historico;
GO

-- Empleados activos

SELECT 
    empl_id,
    CONCAT(empl_primer_nombre, ' ', ISNULL(empl_segundo_nombre, '')) AS empleado,
    empl_email,
    empl_estado
FROM empleados
WHERE empl_estado = 'ACTIVO';
GO

-- Empleados retirados

SELECT 
    empl_id,
    CONCAT(empl_primer_nombre, ' ', ISNULL(empl_segundo_nombre, '')) AS empleado,
    empl_email,
    empl_estado
FROM empleados
WHERE empl_estado = 'RETIRADO';
GO