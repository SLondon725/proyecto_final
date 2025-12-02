DROP DATABASE IF EXISTS mi_proyecto_f;
CREATE DATABASE mi_proyecto_f CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE mi_proyecto_f;

-- ============================================================
-- 1. TABLAS DE GESTIÓN (TRANSVERSALES)
-- ============================================================

CREATE TABLE rol(
    id_rol SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre_rol VARCHAR(20)
);

CREATE TABLE usuario(
    id_usuario INTEGER UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre_completo VARCHAR(80), 
    num_documento CHAR(12),
    correo VARCHAR(100) UNIQUE,
    contra_encript VARCHAR(140),
    id_rol SMALLINT UNSIGNED,
    estado BOOLEAN,  -- True = 1 Activo   False = 0 Inactivo
    FOREIGN KEY (id_rol) REFERENCES rol(id_rol)
); 


-- ============================================================
-- 2. TABLAS DE DIMENSIONES (CATÁLOGOS)
-- ============================================================

CREATE TABLE IF NOT EXISTS `centros_formacion` (
	`cod_centro` SMALLINT UNSIGNED NOT NULL UNIQUE,
	`nombre_centro` VARCHAR(160),
	`cod_regional` TINYINT UNSIGNED,
	`nombre_regional` VARCHAR(80),
	PRIMARY KEY(`cod_centro`)
);

CREATE TABLE IF NOT EXISTS `municipios` (
	`cod_municipio` CHAR(5) NOT NULL UNIQUE,        -- CODIGO DANE
	`nombre_municipio` VARCHAR(80),                 -- Cambio: nombre a nombre_municipio
	PRIMARY KEY(`cod_municipio`)
);


CREATE TABLE IF NOT EXISTS `estrategias` (          -- Cambio: estrategia a estrategias (se puso en plural)
	`cod_estrategia` CHAR(5) NOT NULL UNIQUE, 
	`nombre_estrategia` VARCHAR(80),                           -- nombre oficial de la estrategia
	PRIMARY KEY(`cod_estrategia`)
);

-- Tabla para manejar cambios de estrategias por vigencia
CREATE TABLE `estrategias_vigencia` (
    `id_estrategia_vigencia` INTEGER UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `cod_estrategia` CHAR(5) NOT NULL,
    `vigencia` SMALLINT UNSIGNED NOT NULL,
    `nombre_oficial` VARCHAR(100),          -- es el nombre oficial de la vigencia del anio en el que rige
    `estado` BOOLEAN,
    UNIQUE(`cod_estrategia`, `vigencia`),
    FOREIGN KEY (`cod_estrategia`) REFERENCES `estrategias`(`cod_estrategia`)
);

-- Hacer carga backend 
-- Programas que pueden ofertarse se carga del CATALOGO DE PROGRAMAS
CREATE TABLE `programas_formacion` (
    `cod_programa` VARCHAR(16) PRIMARY KEY,        -- PRF_CODIGO
    `cod_version` VARCHAR(20),                    -- cod_VERSION
    `PRF_version` TINYINT UNSIGNED,                    -- PRF_VERSION
    `tipo_formacion` VARCHAR(30),                    -- TIPO DE FORMACION
    `nombre_programa` VARCHAR(255) NOT NULL,          -- PRF_DENOMINACION
    `nivel_formacion` VARCHAR(30),                    -- NIVEL DE FORMACION
    `duracion_maxima` SMALLINT UNSIGNED,                       -- PRF_DURACION_MAXIMA
    `dur_etapa_lectiva` SMALLINT UNSIGNED,                       -- PRF_DUR_ETAPA_LECTIVA
    `dur_etapa_productiva` SMALLINT UNSIGNED,                       -- PRF_DUR_ETAPA_PROD
    `fecha_registro` DATE,                           -- PRF_FCH_REGISTRO
    `fecha_activo` DATE,                           -- Fecha Activo (En Ejecución)
    `edad_min_requerida` CHAR(2),                       -- PRF_EDAD_MIN_REQUERIDA
    `grado_min_requerido` VARCHAR(50),                    -- PRF_GRADO_MIN_REQUERIDO
    `descripcion_req` TEXT,                           -- PRF_DESCRIPCION_REQUISITO
    `resolucion` VARCHAR(250),                    -- PRF_RESOLUCION
    `fecha_resolucion` DATE,                           -- PRF_FECHA_RESOLUCION
    `apoyo_fic` VARCHAR(2),                     -- PRF_APOYO_FIC
    `creditos` TINYINT UNSIGNED,                            -- PRF_CREDITOS
    `alamedida` VARCHAR(2),                     -- PRF_ALAMEDIDA
    `linea_tecnologica` VARCHAR(50),                   -- Linea Tecnológica
    `red_tecnologica`  VARCHAR(80),                   -- Red Tecnológica
    `red_conocimiento` VARCHAR(80),                   -- Red de Conocimiento
    `modalidad` VARCHAR(30),                    -- Modalidad
    `apuestas_prioritarias` VARCHAR(80),                  -- Apuestas Prioritarias
    `fic` VARCHAR(2),                     -- FIC (NO/SI)
    `tipo_permiso` VARCHAR(30),                    -- TIPO PERMISO
    `multiple_inscripcion` VARCHAR(2),                     -- Multiple Inscripcion
    `indice` TEXT,                    -- Indice
    `ocupacion` VARCHAR(200),                   -- Ocupación
    `estado` BOOLEAN,
    `url_pdf` VARCHAR(250),
    INDEX idx_nivel_modalidad (`nivel_formacion`, `modalidad`)
);

CREATE TABLE `calendario_trimestre` (   -- Cambio: Se debe revisar el backend ya que se cambio por completo la estructura de la tabla
    `id_calendario_trimestre` SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `vigencia` SMALLINT UNSIGNED NOT NULL,      -- Anio
    `trimestre` TINYINT UNSIGNED NOT NULL CHECK (`trimestre` BETWEEN 1 AND 4),
    `mes` TINYINT UNSIGNED,
    `fecha_inicio` DATE NOT NULL,
    `fecha_fin` DATE NOT NULL,
    UNIQUE(`vigencia`, `trimestre`)
);

-- otro_grupo: Preguntar al modulo de convenios sobre esta tabla ya que ellos son las que la manejan y la normalizan - Completado
-- Se cambio la tabla colegios por instituciones para asociarlo con el modulo convenios
CREATE TABLE `instituciones` (
	`nit_institucion` VARCHAR(20),
	`nombre_institucion` VARCHAR(100),
	`direccion` VARCHAR(100),
	`cod_municipio` CHAR(5),
	`cant_convenios` TINYINT,
	PRIMARY KEY(`nit_institucion`),
	FOREIGN KEY (`cod_municipio`) REFERENCES `municipios`(`cod_municipio`)
);
-- Tabla del modulo egresados
CREATE TABLE `egresado_convenio` (
	`documento` VARCHAR(20) NOT NULL UNIQUE,
	`num_proceso` VARCHAR(20) UNIQUE,
	PRIMARY KEY(`documento`)
);

CREATE TABLE `convenios` (
	`id_convenio` INT AUTO_INCREMENT,
	`tipo_convenio` VARCHAR(50),
	`num_convenio` VARCHAR(50) UNIQUE,
	`nombre_convenio` VARCHAR(255),
	`nit_institucion` VARCHAR(20),
	`num_proceso` VARCHAR(20), -- no se tiene la tabla egresado_convenio
	`nombre_institucion` VARCHAR(100),
	`estado_convenio` VARCHAR(20),
	`objetivo_convenio` TEXT,
	`tipo_proceso` VARCHAR(50),
	`fecha_firma` DATE,
	`fecha_inicio` DATE,
	`duracion_convenio` VARCHAR(20),
	`plazo_ejecucion` DATE,
	`prorroga` DATE DEFAULT NULL,
	`plazo_prorroga` DATE,
	`duracion_total` VARCHAR(20),
	`fecha_publicacion_proceso` DATE,
	`enlace_secop` VARCHAR(100),
	`supervisor` VARCHAR(80),
	`precio_estimado` DECIMAL(15,2),
	`tipo_convenio_sena` VARCHAR(50),
	`persona_apoyo_fpi` VARCHAR(80),	
	`enlace_evidencias` VARCHAR(100),
	`fecha_vigencia` DATE,
	PRIMARY KEY(`id_convenio`),
	FOREIGN KEY(`num_proceso`) REFERENCES `egresado_convenio`(`num_proceso`),
	FOREIGN KEY(`nit_institucion`) REFERENCES `instituciones`(`nit_institucion`)
);


-- ============================================================
-- 3. TABLAS DE HECHOS (DATOS TRANSACCIONALES)
-- ============================================================

-- TABLA PRINCIPAL: METAS CARGADAS MANUALMENTE (Dirección General)
CREATE TABLE `metas` (
    `id_meta` INTEGER UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `cod_centro` SMALLINT UNSIGNED NOT NULL,
    `cod_programa` VARCHAR(16) NOT NULL,
    `vigencia` SMALLINT UNSIGNED NOT NULL,
    `meta_total` SMALLINT UNSIGNED NOT NULL,
    `estrategia_observaciones` VARCHAR(200),
    UNIQUE(`cod_centro`, `cod_programa`, `vigencia`),
    FOREIGN KEY (`cod_centro`) REFERENCES `centros_formacion`(`cod_centro`),
    FOREIGN KEY (`cod_programa`) REFERENCES `programas_formacion`(`cod_programa`),
    INDEX idx_vigencia (`vigencia`),
    INDEX idx_centro_programa (`cod_centro`, `cod_programa`)
);

-- TABLA PRINCIPAL: EJECUCIÓN (PE04 - Fichas de formación)
CREATE TABLE `grupos` (
    `ficha` INTEGER UNSIGNED PRIMARY KEY UNIQUE,
    `cod_programa` VARCHAR(16) NOT NULL,
    `cod_centro` SMALLINT UNSIGNED NOT NULL,
    `modalidad` VARCHAR(80),
    `etapa_ficha` VARCHAR(80) NOT NULL,  -- Programada, En Ejecución, Terminada, Cancelada
    `fecha_inicio` DATE NOT NULL,
    `fecha_fin` DATE NOT NULL,
    `cod_municipio` CHAR(5),
    `cod_estrategia` CHAR(5),
    `nombre_responsable` VARCHAR(150),
    `cupo_asignado` SMALLINT UNSIGNED,
    `num_aprendices_fem` SMALLINT UNSIGNED DEFAULT 0,
    `num_aprendices_mas` SMALLINT UNSIGNED DEFAULT 0,
    `num_aprendices_nobin` SMALLINT UNSIGNED DEFAULT 0,
    `num_aprendices_total` SMALLINT UNSIGNED DEFAULT 0,  
    `num_aprendices_activos` SMALLINT UNSIGNED DEFAULT 0,
    `tipo_doc_empresa` CHAR(5),
    `num_doc_empresa` VARCHAR(30),
    `nombre_empresa` VARCHAR(140),
    `es_ficha_pasa` BOOLEAN,  -- 1 si viene de vigencia anterior
    `num_convenio` VARCHAR(50),
    FOREIGN KEY (`cod_programa`) REFERENCES `programas_formacion`(`cod_programa`) ON UPDATE NO ACTION ON DELETE NO ACTION,
    FOREIGN KEY (`cod_centro`) REFERENCES `centros_formacion`(`cod_centro`) ON UPDATE NO ACTION ON DELETE NO ACTION,
    FOREIGN KEY (`cod_municipio`) REFERENCES `municipios`(`cod_municipio`) ON UPDATE NO ACTION ON DELETE NO ACTION,
    FOREIGN KEY (`cod_estrategia`) REFERENCES `estrategias`(`cod_estrategia`) ON UPDATE NO ACTION ON DELETE NO ACTION,
    FOREIGN KEY (`num_convenio`) REFERENCES `convenios`(`num_convenio`) ON UPDATE NO ACTION ON DELETE NO ACTION,
    INDEX idx_estado (`etapa_ficha`),
    INDEX idx_centro_programa (`cod_centro`, `cod_programa`),
    INDEX idx_fecha (`fecha_inicio`, `fecha_fin`),
    INDEX idx_ficha_pasa (`es_ficha_pasa`)
);

-- TABLA: POBLACIÓN DIFERENCIAL (PE14)
CREATE TABLE `poblacion` (
    `id_poblacion` INTEGER UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `ficha` INTEGER UNSIGNED NOT NULL,                      -- Identificador de ficha (grupo)
    `cod_centro` SMALLINT UNSIGNED,
    `cod_municipio` CHAR(5),
    `cod_programa` VARCHAR(16) NOT NULL,
    -- Variables diferenciales agregadas por condición y género/no binario
    `ind_des_m` TINYINT UNSIGNED DEFAULT 0,
    `ind_des_f` TINYINT UNSIGNED DEFAULT 0,
    `ind_des_nb` TINYINT UNSIGNED DEFAULT 0,
    `ind_des_tot` TINYINT UNSIGNED DEFAULT 0,
    `ind_des_cdf_m` TINYINT UNSIGNED DEFAULT 0,
    `ind_des_cdf_f` TINYINT UNSIGNED DEFAULT 0,
    `ind_des_cdf_nb` TINYINT UNSIGNED DEFAULT 0,
    `ind_des_cdf_tot` TINYINT UNSIGNED DEFAULT 0,
    `afr_des_m` TINYINT UNSIGNED DEFAULT 0,
    `afr_des_f` TINYINT UNSIGNED DEFAULT 0,
    `afr_des_nb` TINYINT UNSIGNED DEFAULT 0,
    `afr_des_tot` TINYINT UNSIGNED DEFAULT 0,
    `afr_des_cdf_m` TINYINT UNSIGNED DEFAULT 0,
    `afr_des_cdf_f` TINYINT UNSIGNED DEFAULT 0,
    `afr_des_cdf_nb` TINYINT UNSIGNED DEFAULT 0,
    `afr_des_cdf_tot` TINYINT UNSIGNED DEFAULT 0,
    `des_m` TINYINT UNSIGNED DEFAULT 0,
    `des_f` TINYINT UNSIGNED DEFAULT 0,
    `des_nb` TINYINT UNSIGNED DEFAULT 0,
    `des_tot` TINYINT UNSIGNED DEFAULT 0,
    `des_cdf_m` TINYINT UNSIGNED DEFAULT 0,
    `des_cdf_f` TINYINT UNSIGNED DEFAULT 0,
    `des_cdf_nb` TINYINT UNSIGNED DEFAULT 0,
    `des_cdf_tot` TINYINT UNSIGNED DEFAULT 0,
    `desdisc_m` TINYINT UNSIGNED DEFAULT 0,
    `desdisc_f` TINYINT UNSIGNED DEFAULT 0,
    `desdisc_nb` TINYINT UNSIGNED DEFAULT 0,
    `desdisc_tot` TINYINT UNSIGNED DEFAULT 0,
    `despojo_m` TINYINT UNSIGNED DEFAULT 0,
    `despojo_f` TINYINT UNSIGNED DEFAULT 0,
    `despojo_nb` TINYINT UNSIGNED DEFAULT 0,
    `despojo_tot` TINYINT UNSIGNED DEFAULT 0,
    `actarm_m` TINYINT UNSIGNED DEFAULT 0,
    `actarm_f` TINYINT UNSIGNED DEFAULT 0,
    `actarm_nb` TINYINT UNSIGNED DEFAULT 0,
    `actarm_tot` TINYINT UNSIGNED DEFAULT 0,
    `amen_m` TINYINT UNSIGNED DEFAULT 0,
    `amen_f` TINYINT UNSIGNED DEFAULT 0,
    `amen_nb` TINYINT UNSIGNED DEFAULT 0,
    `amen_tot` TINYINT UNSIGNED DEFAULT 0,
    `delsex_m` TINYINT UNSIGNED DEFAULT 0,
    `delsex_f` TINYINT UNSIGNED DEFAULT 0,
    `delsex_nb` TINYINT UNSIGNED DEFAULT 0,
    `delsex_tot` TINYINT UNSIGNED DEFAULT 0,
    `desforz_m` TINYINT UNSIGNED DEFAULT 0,
    `desforz_f` TINYINT UNSIGNED DEFAULT 0,
    `desforz_nb` TINYINT UNSIGNED DEFAULT 0,
    `desforz_tot` TINYINT UNSIGNED DEFAULT 0,
    `homicidio_m` TINYINT UNSIGNED DEFAULT 0,
    `homicidio_f` TINYINT UNSIGNED DEFAULT 0,
    `homicidio_nb` TINYINT UNSIGNED DEFAULT 0,
    `homicidio_tot` TINYINT UNSIGNED DEFAULT 0,
    `minas_m` TINYINT UNSIGNED DEFAULT 0,
    `minas_f` TINYINT UNSIGNED DEFAULT 0,
    `minas_nb` TINYINT UNSIGNED DEFAULT 0,
    `minas_tot` TINYINT UNSIGNED DEFAULT 0,
    `secu_m` TINYINT UNSIGNED DEFAULT 0,
    `secu_f` TINYINT UNSIGNED DEFAULT 0,
    `secu_nb` TINYINT UNSIGNED DEFAULT 0,
    `secu_tot` TINYINT UNSIGNED DEFAULT 0,
    `tort_m` TINYINT UNSIGNED DEFAULT 0,
    `tort_f` TINYINT UNSIGNED DEFAULT 0,
    `tort_nb` TINYINT UNSIGNED DEFAULT 0,
    `tort_tot` TINYINT UNSIGNED DEFAULT 0,
    `usomen_m` TINYINT UNSIGNED DEFAULT 0,
    `usomen_f` TINYINT UNSIGNED DEFAULT 0,
    `usomen_nb` TINYINT UNSIGNED DEFAULT 0,
    `usomen_tot` TINYINT UNSIGNED DEFAULT 0,
    `herido_m` TINYINT UNSIGNED DEFAULT 0,
    `herido_f` TINYINT UNSIGNED DEFAULT 0,
    `herido_nb` TINYINT UNSIGNED DEFAULT 0,
    `herido_tot` TINYINT UNSIGNED DEFAULT 0,
    `reclut_m` TINYINT UNSIGNED DEFAULT 0,
    `reclut_f` TINYINT UNSIGNED DEFAULT 0,
    `reclut_nb` TINYINT UNSIGNED DEFAULT 0,
    `reclut_tot` TINYINT UNSIGNED DEFAULT 0,
    `neg_m` TINYINT UNSIGNED DEFAULT 0,
    `neg_f` TINYINT UNSIGNED DEFAULT 0,
    `neg_nb` TINYINT UNSIGNED DEFAULT 0,
    `neg_tot` TINYINT UNSIGNED DEFAULT 0,
    `afr_m` TINYINT UNSIGNED DEFAULT 0,
    `afr_f` TINYINT UNSIGNED DEFAULT 0,
    `afr_nb` TINYINT UNSIGNED DEFAULT 0,
    `afr_tot` TINYINT UNSIGNED DEFAULT 0,
    `palenq_m` TINYINT UNSIGNED DEFAULT 0,
    `palenq_f` TINYINT UNSIGNED DEFAULT 0,
    `palenq_nb` TINYINT UNSIGNED DEFAULT 0,
    `palenq_tot` TINYINT UNSIGNED DEFAULT 0,
    `raiz_m` TINYINT UNSIGNED DEFAULT 0,
    `raiz_f` TINYINT UNSIGNED DEFAULT 0,
    `raiz_nb` TINYINT UNSIGNED DEFAULT 0,
    `raiz_tot` TINYINT UNSIGNED DEFAULT 0,
    `disc_m` TINYINT UNSIGNED DEFAULT 0,
    `disc_f` TINYINT UNSIGNED DEFAULT 0,
    `disc_nb` TINYINT UNSIGNED DEFAULT 0,
    `disc_tot` TINYINT UNSIGNED DEFAULT 0,
    `dau_m` TINYINT UNSIGNED DEFAULT 0,
    `dau_f` TINYINT UNSIGNED DEFAULT 0,
    `dau_nb` TINYINT UNSIGNED DEFAULT 0,
    `dau_tot` TINYINT UNSIGNED DEFAULT 0,
    `dvis_m` TINYINT UNSIGNED DEFAULT 0,
    `dvis_f` TINYINT UNSIGNED DEFAULT 0,
    `dvis_nb` TINYINT UNSIGNED DEFAULT 0,
    `dvis_tot` TINYINT UNSIGNED DEFAULT 0,
    `dfis_m` TINYINT UNSIGNED DEFAULT 0,
    `dfis_f` TINYINT UNSIGNED DEFAULT 0,
    `dfis_nb` TINYINT UNSIGNED DEFAULT 0,
    `dfis_tot` TINYINT UNSIGNED DEFAULT 0,
    `dint_m` TINYINT UNSIGNED DEFAULT 0,
    `dint_f` TINYINT UNSIGNED DEFAULT 0,
    `dint_nb` TINYINT UNSIGNED DEFAULT 0,
    `dint_tot` TINYINT UNSIGNED DEFAULT 0,
    `dpsi_m` TINYINT UNSIGNED DEFAULT 0,
    `dpsi_f` TINYINT UNSIGNED DEFAULT 0,
    `dpsi_nb` TINYINT UNSIGNED DEFAULT 0,
    `dpsi_tot` TINYINT UNSIGNED DEFAULT 0,
    `dmult_m` TINYINT UNSIGNED DEFAULT 0,
    `dmult_f` TINYINT UNSIGNED DEFAULT 0,
    `dmult_nb` TINYINT UNSIGNED DEFAULT 0,
    `dmult_tot` TINYINT UNSIGNED DEFAULT 0,
    `sordc_m` TINYINT UNSIGNED DEFAULT 0,
    `sordc_f` TINYINT UNSIGNED DEFAULT 0,
    `sordc_nb` TINYINT UNSIGNED DEFAULT 0,
    `sordc_tot` TINYINT UNSIGNED DEFAULT 0,
    `desnat_m` TINYINT UNSIGNED DEFAULT 0,
    `desnat_f` TINYINT UNSIGNED DEFAULT 0,
    `desnat_nb` TINYINT UNSIGNED DEFAULT 0,
    `desnat_tot` TINYINT UNSIGNED DEFAULT 0,
    `desnat_cdf_m` TINYINT UNSIGNED DEFAULT 0,
    `desnat_cdf_f` TINYINT UNSIGNED DEFAULT 0,
    `desnat_cdf_nb` TINYINT UNSIGNED DEFAULT 0,
    `desnat_cdf_tot` TINYINT UNSIGNED DEFAULT 0,
    `adolcl_m` TINYINT UNSIGNED DEFAULT 0,
    `adolcl_f` TINYINT UNSIGNED DEFAULT 0,
    `adolcl_nb` TINYINT UNSIGNED DEFAULT 0,
    `adolcl_tot` TINYINT UNSIGNED DEFAULT 0,
    `adoltrab_m` TINYINT UNSIGNED DEFAULT 0,
    `adoltrab_f` TINYINT UNSIGNED DEFAULT 0,
    `adoltrab_nb` TINYINT UNSIGNED DEFAULT 0,
    `adoltrab_tot` TINYINT UNSIGNED DEFAULT 0,
    `ind_m` TINYINT UNSIGNED DEFAULT 0,
    `ind_f` TINYINT UNSIGNED DEFAULT 0,
    `ind_nb` TINYINT UNSIGNED DEFAULT 0,
    `ind_tot` TINYINT UNSIGNED DEFAULT 0,
    `inpec_m` TINYINT UNSIGNED DEFAULT 0,
    `inpec_f` TINYINT UNSIGNED DEFAULT 0,
    `inpec_nb` TINYINT UNSIGNED DEFAULT 0,
    `inpec_tot` TINYINT UNSIGNED DEFAULT 0,
    `jovul_m` TINYINT UNSIGNED DEFAULT 0,
    `jovul_f` TINYINT UNSIGNED DEFAULT 0,
    `jovul_nb` TINYINT UNSIGNED DEFAULT 0,
    `jovul_tot` TINYINT UNSIGNED DEFAULT 0,
    `mujcdf_m` TINYINT UNSIGNED DEFAULT 0,
    `mujcdf_f` TINYINT UNSIGNED DEFAULT 0,
    `mujcdf_nb` TINYINT UNSIGNED DEFAULT 0,
    `mujcdf_tot` TINYINT UNSIGNED DEFAULT 0,
    `rein_m` TINYINT UNSIGNED DEFAULT 0,
    `rein_f` TINYINT UNSIGNED DEFAULT 0,
    `rein_nb` TINYINT UNSIGNED DEFAULT 0,
    `rein_tot` TINYINT UNSIGNED DEFAULT 0,
    `adoldesv_m` TINYINT UNSIGNED DEFAULT 0,
    `adoldesv_f` TINYINT UNSIGNED DEFAULT 0,
    `adoldesv_nb` TINYINT UNSIGNED DEFAULT 0,
    `adoldesv_tot` TINYINT UNSIGNED DEFAULT 0,
    `rempal_m` TINYINT UNSIGNED DEFAULT 0,
    `rempal_f` TINYINT UNSIGNED DEFAULT 0,
    `rempal_nb` TINYINT UNSIGNED DEFAULT 0,
    `rempal_tot` TINYINT UNSIGNED DEFAULT 0,
    `sobmin_m` TINYINT UNSIGNED DEFAULT 0,
    `sobmin_f` TINYINT UNSIGNED DEFAULT 0,
    `sobmin_nb` TINYINT UNSIGNED DEFAULT 0,
    `sobmin_tot` TINYINT UNSIGNED DEFAULT 0,
    `soldcamp_m` TINYINT UNSIGNED DEFAULT 0,
    `soldcamp_f` TINYINT UNSIGNED DEFAULT 0,
    `soldcamp_nb` TINYINT UNSIGNED DEFAULT 0,
    `soldcamp_tot` TINYINT UNSIGNED DEFAULT 0,
    `tedad_m` TINYINT UNSIGNED DEFAULT 0,
    `tedad_f` TINYINT UNSIGNED DEFAULT 0,
    `tedad_nb` TINYINT UNSIGNED DEFAULT 0,
    `tedad_tot` TINYINT UNSIGNED DEFAULT 0,
    `rom_m` TINYINT UNSIGNED DEFAULT 0,
    `rom_f` TINYINT UNSIGNED DEFAULT 0,
    `rom_nb` TINYINT UNSIGNED DEFAULT 0,
    `rom_tot` TINYINT UNSIGNED DEFAULT 0,
    `camp_m` TINYINT UNSIGNED DEFAULT 0,
    `camp_f` TINYINT UNSIGNED DEFAULT 0,
    `camp_nb` TINYINT UNSIGNED DEFAULT 0,
    `camp_tot` TINYINT UNSIGNED DEFAULT 0,
    `ning_m` TINYINT UNSIGNED DEFAULT 0,
    `ning_f` TINYINT UNSIGNED DEFAULT 0,
    `ning_nb` TINYINT UNSIGNED DEFAULT 0,
    `ning_tot` TINYINT UNSIGNED DEFAULT 0,
    `arts_m` TINYINT UNSIGNED DEFAULT 0,
    `arts_f` TINYINT UNSIGNED DEFAULT 0,
    `arts_nb` TINYINT UNSIGNED DEFAULT 0,
    `arts_tot` TINYINT UNSIGNED DEFAULT 0,
    `empr_m` TINYINT UNSIGNED DEFAULT 0,
    `empr_f` TINYINT UNSIGNED DEFAULT 0,
    `empr_nb` TINYINT UNSIGNED DEFAULT 0,
    `empr_tot` TINYINT UNSIGNED DEFAULT 0,
    `micro_m` TINYINT UNSIGNED DEFAULT 0,
    `micro_f` TINYINT UNSIGNED DEFAULT 0,
    `micro_nb` TINYINT UNSIGNED DEFAULT 0,
    `micro_tot` TINYINT UNSIGNED DEFAULT 0,
    `remcie_m` TINYINT UNSIGNED DEFAULT 0,
    `remcie_f` TINYINT UNSIGNED DEFAULT 0,
    `remcie_nb` TINYINT UNSIGNED DEFAULT 0,
    `remcie_tot` TINYINT UNSIGNED DEFAULT 0,
    `gran_tot` TINYINT UNSIGNED DEFAULT 0,
    FOREIGN KEY (`ficha`) REFERENCES `grupos`(`ficha`) ON UPDATE NO ACTION ON DELETE NO ACTION,
    FOREIGN KEY (`cod_centro`) REFERENCES `centros_formacion`(`cod_centro`) ON UPDATE NO ACTION ON DELETE NO ACTION,
    FOREIGN KEY (`cod_municipio`) REFERENCES `municipios`(`cod_municipio`) ON UPDATE NO ACTION ON DELETE NO ACTION,
    FOREIGN KEY (`cod_programa`) REFERENCES `programas_formacion`(`cod_programa`) ON UPDATE NO ACTION ON DELETE NO ACTION,
    INDEX idx_ficha (`ficha`)
);


-- ============================================================
-- 4. TABLAS DE PARÁMETROS Y CONFIGURACIÓN
-- ============================================================

-- Parámetros de trimestralización (% de meta esperada por trimestre)
CREATE TABLE `trimestralizacion` (
    `id_trimestre` TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `vigencia` SMALLINT UNSIGNED NOT NULL,
    `trimestre` TINYINT UNSIGNED NOT NULL CHECK (`trimestre` BETWEEN 1 AND 4),
    `porcentaje` DECIMAL(5,2) NOT NULL CHECK (`porcentaje` > 0 AND `porcentaje` <= 100),
    UNIQUE(`vigencia`, `trimestre`)
);

-- Parámetros de semáforo (umbrales de cumplimiento por vigencia)
CREATE TABLE `semaforo` (
    `id_semaforo` TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `vigencia` SMALLINT UNSIGNED NOT NULL UNIQUE,
    `umbral_verde` DECIMAL(5,2) NOT NULL DEFAULT 90.00,
    `umbral_amarillo` DECIMAL(5,2) NOT NULL DEFAULT 70.00,
    `umbral_rojo` DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    CHECK (`umbral_verde` >= `umbral_amarillo` AND `umbral_amarillo` >= `umbral_rojo`)
);

-- Alertas (DF53 - Fichas sin programación o problemas)
CREATE TABLE `alertas` (
    `id_alerta` SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `ficha` INTEGER UNSIGNED NOT NULL,
    `tipo_alerta` VARCHAR(100) NOT NULL,
    `descripcion_alerta` TEXT,
    `severidad` VARCHAR(10) NOT NULL,  -- Alta, Media, Baja
    `resuelta` BOOLEAN,
    FOREIGN KEY (`ficha`) REFERENCES `grupos`(`ficha`),
    INDEX idx_severidad (`severidad`),
    INDEX idx_resuelta (`resuelta`)
);


-- ============================================================
-- 5. VISTA MATERIALIZADA: Cumplimiento vs Meta
-- ============================================================

CREATE VIEW v_cumplimiento_metas AS
SELECT 
    c.cod_centro,
    c.nombre_centro,
    p.cod_programa,
    p.nombre_programa,
    t.vigencia,
    t.trimestre,
    pt.porcentaje AS porcentaje_trimestre,
    fm.meta_total,
    ROUND(fm.meta_total * (pt.porcentaje / 100), 0) AS meta_esperada,
    COALESCE(SUM(
        CASE 
            WHEN fe.etapa_ficha IN ('En Ejecución', 'Terminada')
            AND fe.fecha_inicio >= t.fecha_inicio
            AND fe.fecha_inicio <= t.fecha_fin
            THEN COALESCE(fe.num_aprendices_certificados, fe.num_aprendices_activos, 0)
            ELSE 0
        END
    ), 0) AS ejecutado,
    CASE 
        WHEN ROUND(fm.meta_total * (pt.porcentaje / 100), 0) = 0 THEN 0
        ELSE ROUND(
            COALESCE(SUM(
                CASE 
                    WHEN fe.etapa_ficha IN ('En Ejecución', 'Terminada')
                    AND fe.fecha_inicio >= t.fecha_inicio
                    AND fe.fecha_inicio <= t.fecha_fin
                    THEN COALESCE(fe.num_aprendices_certificados, fe.num_aprendices_activos, 0)
                    ELSE 0
                END
            ), 0) / (fm.meta_total * (pt.porcentaje / 100)) * 100, 2
        )
    END AS cumplimiento_porcentaje,
    CASE 
        WHEN ROUND(
            COALESCE(SUM(
                CASE 
                    WHEN fe.etapa_ficha IN ('En Ejecución', 'Terminada')
                    AND fe.fecha_inicio >= t.fecha_inicio
                    AND fe.fecha_inicio <= t.fecha_fin
                    THEN COALESCE(fe.num_aprendices_certificados, fe.num_aprendices_activos, 0)
                    ELSE 0
                END
            ), 0) / (fm.meta_total * (pt.porcentaje / 100)) * 100, 2
        ) >= ps.umbral_verde THEN 'VERDE'
        WHEN ROUND(
            COALESCE(SUM(
                CASE 
                    WHEN fe.etapa_ficha IN ('En Ejecución', 'Terminada')
                    AND fe.fecha_inicio >= t.fecha_inicio
                    AND fe.fecha_inicio <= t.fecha_fin
                    THEN COALESCE(fe.num_aprendices_certificados, fe.num_aprendices_activos, 0)
                    ELSE 0
                END
            ), 0) / (fm.meta_total * (pt.porcentaje / 100)) * 100, 2
        ) >= ps.umbral_amarillo THEN 'AMARILLO'
        ELSE 'ROJO'
    END AS semaforo
FROM centros_formacion c
CROSS JOIN programas_formacion p
CROSS JOIN calendario_trimestre t
LEFT JOIN metas fm ON fm.cod_centro = c.cod_centro 
    AND fm.cod_programa = p.cod_programa 
    AND fm.vigencia = t.vigencia
LEFT JOIN grupos fe ON fe.cod_centro = c.cod_centro 
    AND fe.cod_programa = p.cod_programa
LEFT JOIN trimestralizacion pt ON pt.vigencia = t.vigencia 
    AND pt.trimestre = t.trimestre
LEFT JOIN semaforo ps ON ps.vigencia = t.vigencia
WHERE fm.id_meta IS NOT NULL
GROUP BY 
    c.cod_centro, c.nombre_centro, 
    p.cod_programa, p.nombre_programa, 
    t.vigencia, t.trimestre, pt.porcentaje, 
    fm.meta_total, ps.umbral_verde, ps.umbral_amarillo;



-- ============================================================
-- 6. VISTA: Fichas que Pasan
-- ============================================================

CREATE VIEW v_fichas_pasan AS
SELECT 
    fe.ficha,
    c.nombre_centro,
    p.nombre_programa,
    fe.fecha_inicio,
    fe.fecha_fin,
    SUM(fe.num_aprendices_activos) AS total_aprendices_activos,
    SUM(fe.num_aprendices_certificados) AS total_aprendices_certificados,
    fe.etapa_ficha
FROM grupos fe
INNER JOIN centros_formacion c ON fe.cod_centro = c.cod_centro
INNER JOIN programas_formacion p ON fe.cod_programa = p.cod_programa
WHERE fe.es_ficha_pasa = 1 
    AND fe.etapa_ficha IN ('En Ejecución', 'Terminada')
GROUP BY fe.ficha, c.nombre_centro, p.nombre_programa, 
         fe.fecha_inicio, fe.fecha_fin, fe.etapa_ficha;


-- ============================================================
-- 7. VISTA: Población Diferencial
-- ============================================================

CREATE VIEW v_poblacion_diferencial AS
SELECT 
    c.nombre_centro,
    p.nombre_programa,
    COUNT(DISTINCT fp.ficha) AS total_fichas,
    SUM(fp.ind_des_tot) AS total_indigena_desplazados,
    SUM(fp.afr_tot) AS total_afro,
    SUM(fp.des_tot) AS total_desplazados,
    SUM(fp.desdisc_tot) AS total_discapacidad,
    SUM(fp.ind_nb) AS total_indigena_no_binario,
    SUM(fp.afr_nb) AS total_afro_no_binario,
    SUM(fp.des_nb) AS total_desplazados_no_binario,
    SUM(fp.desdisc_nb) AS total_discapacidad_no_binario,
    SUM(fp.gran_tot) AS gran_total
FROM poblacion fp
INNER JOIN grupos fe ON fp.ficha = fe.ficha
INNER JOIN centros_formacion c ON fe.cod_centro = c.cod_centro
INNER JOIN programas_formacion p ON fe.cod_programa = p.cod_programa
WHERE fe.etapa_ficha IN ('En Ejecución', 'Terminada')
GROUP BY c.nombre_centro, p.nombre_programa;




-- ============================================================
-- 8. VISTA: instituciones Articulados - KPIs
-- ============================================================

CREATE VIEW v_instituciones_kpis AS
SELECT 
    i.nit_institucion,
    i.nombre_institucion,
    m.nombre_municipio,
    p.nombre_programa,
    COUNT(DISTINCT g.ficha) AS total_fichas,
    SUM(g.num_aprendices_matriculados) AS total_matriculados,
    SUM(g.num_aprendices_certificados) AS total_certificados,
    ROUND(
        SUM(g.num_aprendices_certificados) / 
        NULLIF(SUM(g.num_aprendices_matriculados), 0) * 100, 
        2
    ) AS tasa_certificacion
FROM grupos g
INNER JOIN instituciones i ON g.nit_institucion = i.nit_institucion
INNER JOIN municipios m ON i.cod_municipio = m.cod_municipio
INNER JOIN programas_formacion p ON g.cod_programa = p.cod_programa
WHERE g.nit_institucion IS NOT NULL
GROUP BY i.nit_institucion, i.nombre_institucion, m.nombre_municipio, p.nombre_programa
ORDER BY total_certificados DESC;



-- ============================================================
-- 9. ÍNDICES ADICIONALES (OPTIMIZACIÓN)
-- ============================================================

CREATE INDEX idx_metas_vigencia ON metas(vigencia);
CREATE INDEX idx_grupos_estado_fecha ON grupos(etapa_ficha, fecha_inicio);
CREATE INDEX idx_poblacion_ficha ON poblacion(ficha);
CREATE INDEX idx_alertas_severidad ON alertas(severidad, resuelta);


-- ============================================================
-- 10. CONSULTAS
-- ============================================================

-- -- CONSULTA 1: Cumplimiento vs Meta por Trimestre
-- SELECT * FROM v_cumplimiento_metas
-- WHERE vigencia = 2025 
--     AND cod_centro = 9121
-- ORDER BY trimestre;


-- -- CONSULTA 2: Fichas que Pasan
-- SELECT * FROM v_fichas_pasan
-- ORDER BY fecha_inicio DESC;


-- -- CONSULTA 3: Población Diferencial
-- -- SELECT * FROM v_poblacion_diferencial
-- -- ORDER BY total_aprendices DESC;


-- -- CONSULTA 4: instituciones en Articulación
-- SELECT * FROM v_instituciones_kpis
-- WHERE total_fichas > 0
-- ORDER BY tasa_certificacion DESC;


-- -- CONSULTA 5: Alertas Activas (Alta y Media)
-- SELECT 
--     fa.id_alerta,
--     fe.ficha,
--     c.nombre_centro,
--     p.nombre_programa,
--     fa.tipo_alerta,
--     fa.descripcion_alerta,
--     fa.severidad,
--     fa.fecha_alerta,
--     u.nombre_completo AS usuario_creador
-- FROM alertas fa
-- LEFT JOIN grupos fe ON fa.ficha = fe.ficha
-- LEFT JOIN centros_formacion c ON fe.cod_centro = c.cod_centro
-- LEFT JOIN programas_formacion p ON fe.cod_programa = p.cod_programa
-- LEFT JOIN usuario u ON fa.usuario_resolucion = u.id_usuario
-- WHERE fa.resuelta = 0 
--     AND fa.severidad IN ('Alta', 'Media')
-- ORDER BY fa.severidad DESC, fa.fecha_alerta DESC;


-- -- CONSULTA 6: Resumen Ejecutivo por Centro
-- SELECT 
--     c.nombre_centro,
--     COUNT(DISTINCT fe.ficha) AS total_fichas,
--     SUM(fe.num_aprendices_matriculados) AS total_matriculados,
--     SUM(fe.num_aprendices_certificados) AS total_certificados,
--     ROUND(
--         SUM(fe.num_aprendices_certificados) / 
--         NULLIF(SUM(fe.num_aprendices_matriculados), 0) * 100, 2
--     ) AS tasa_certificacion,
--     COUNT(DISTINCT CASE WHEN fe.es_ficha_pasa = 1 THEN fe.ficha END) AS fichas_pasan,
--     COUNT(DISTINCT CASE WHEN fa.severidad = 'Alta' AND fa.resuelta = 0 THEN fa.id_alerta END) AS alertas_pendientes
-- FROM grupos fe
-- INNER JOIN centros_formacion c ON fe.cod_centro = c.cod_centro
-- LEFT JOIN alertas fa ON fe.ficha = fa.ficha
-- WHERE fe.etapa_ficha IN ('En Ejecución', 'Terminada')
-- GROUP BY c.cod_centro, c.nombre_centro
-- ORDER BY tasa_certificacion DESC;


-- -- CONSULTA 7: Detalle de Metas vs Ejecución
-- SELECT 
--     c.nombre_centro,
--     p.nombre_programa,
--     fm.meta_total,
--     COUNT(DISTINCT fe.ficha) AS fichas_activas,
--     SUM(fe.num_aprendices_activos) AS aprendices_activos,
--     SUM(fe.num_aprendices_certificados) AS aprendices_certificados,
--     fm.meta_total - COALESCE(SUM(fe.num_aprendices_certificados), 0) AS brecha
-- FROM metas fm
-- LEFT JOIN grupos fe ON fm.cod_centro = fe.cod_centro 
--     AND fm.cod_programa = fe.cod_programa
--     AND fe.etapa_ficha IN ('En Ejecución', 'Terminada')
-- INNER JOIN centros_formacion c ON fm.cod_centro = c.cod_centro
-- INNER JOIN programas_formacion p ON fm.cod_programa = p.cod_programa
-- WHERE fm.vigencia = 2025
-- GROUP BY fm.cod_centro, fm.cod_programa, c.nombre_centro, p.nombre_programa, fm.meta_total
-- HAVING brecha != 0
-- ORDER BY brecha DESC;