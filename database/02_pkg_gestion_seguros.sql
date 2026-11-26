-- ============================================================================
-- Archivo: 02_pkg_gestion_seguros.sql
-- Descripción: Paquete Core con reglas de negocio, cálculo de primas y auditoría
-- ============================================================================

CREATE OR REPLACE PACKAGE pkg_gestion_seguros AS
    -- Calcula la prima anual según el ramo y la suma asegurada
    FUNCTION fn_calcular_prima(
        p_ramo           IN VARCHAR2,
        p_suma_asegurada IN NUMBER
    ) RETURN NUMBER;

    -- Valida vigencia y cobertura antes de aprobar/rechazar un siniestro
    PROCEDURE pr_procesar_siniestro(
        p_siniestro_id   IN NUMBER,
        p_monto_aprobado IN NUMBER,
        p_nuevo_estado   IN VARCHAR2
    );
END pkg_gestion_seguros;
/

CREATE OR REPLACE PACKAGE BODY pkg_gestion_seguros AS

    FUNCTION fn_calcular_prima(
        p_ramo           IN VARCHAR2,
        p_suma_asegurada IN NUMBER
    ) RETURN NUMBER IS
        v_tasa NUMBER := 0.030;
    BEGIN
        CASE UPPER(TRIM(p_ramo))
            WHEN 'AUTO'  THEN v_tasa := 0.045;
            WHEN 'SALUD' THEN v_tasa := 0.060;
            WHEN 'VIDA'  THEN v_tasa := 0.025;
            WHEN 'HOGAR' THEN v_tasa := 0.030;
            ELSE v_tasa := 0.030;
        END CASE;

        RETURN ROUND(NVL(p_suma_asegurada, 0) * v_tasa, 2);
    END fn_calcular_prima;

    PROCEDURE pr_procesar_siniestro(
        p_siniestro_id   IN NUMBER,
        p_monto_aprobado IN NUMBER,
        p_nuevo_estado   IN VARCHAR2
    ) IS
        v_estado_poliza VARCHAR2(20);
        v_suma_maxima   NUMBER;
    BEGIN
        SELECT p.estado, p.suma_asegurada
          INTO v_estado_poliza, v_suma_maxima
          FROM seg_siniestros s
          JOIN seg_polizas p ON s.poliza_id = p.poliza_id
         WHERE s.siniestro_id = p_siniestro_id;

        IF v_estado_poliza != 'ACTIVA' THEN
            RAISE_APPLICATION_ERROR(-20001, 'No se puede aprobar un siniestro de una póliza inactiva o vencida.');
        END IF;

        IF NVL(p_monto_aprobado, 0) > v_suma_maxima THEN
            RAISE_APPLICATION_ERROR(-20002, 'El monto aprobado supera la suma asegurada de la póliza.');
        END IF;

        UPDATE seg_siniestros
           SET monto_aprobado = NVL(p_monto_aprobado, 0),
               estado         = p_nuevo_estado
         WHERE siniestro_id   = p_siniestro_id;

        INSERT INTO seg_auditoria (tabla_afectada, registro_id, accion, usuario)
        VALUES (
            'SEG_SINIESTROS',
            p_siniestro_id,
            'Cambio estado a ' || p_nuevo_estado || ' (Monto: ' || NVL(p_monto_aprobado, 0) || ')',
            NVL(V('APP_USER'), USER)
        );
    END pr_procesar_siniestro;

END pkg_gestion_seguros;
/
