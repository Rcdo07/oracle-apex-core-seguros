-- 1. Insertar Asegurados (Clientes)
INSERT INTO seg_asegurados (asegurado_id, cedula, nombre, apellido, email, telefono)
VALUES (1, '8-812-1450', 'Carlos', 'Mendoza', 'carlos.mendoza@email.com', '6612-3456');

INSERT INTO seg_asegurados (asegurado_id, cedula, nombre, apellido, email, telefono)
VALUES (2, '4-745-982', 'María', 'Fernández', 'maria.fernandez@email.com', '6789-1234');

INSERT INTO seg_asegurados (asegurado_id, cedula, nombre, apellido, email, telefono)
VALUES (3, '2-710-441', 'Javier', 'Ríos', 'javier.rios@email.com', '6455-8899');

-- 2. Insertar Pólizas (Activas, Vencidas y de distintos ramos usando tu función)
-- Póliza 1: AUTO Activa (Suma: 20,000 -> Prima calculada: 900.00)
INSERT INTO seg_polizas (poliza_id, numero_poliza, asegurado_id, ramo, suma_asegurada, prima_anual, estado, fecha_inicio, fecha_fin)
VALUES (101, 'POL-AUTO-2026-001', 1, 'AUTO', 20000.00, pkg_gestion_seguros.fn_calcular_prima('AUTO', 20000), 'ACTIVA', DATE '2026-01-15', DATE '2027-01-15');

-- Póliza 2: SALUD Activa (Suma: 50,000 -> Prima calculada: 3,000.00)
INSERT INTO seg_polizas (poliza_id, numero_poliza, asegurado_id, ramo, suma_asegurada, prima_anual, estado, fecha_inicio, fecha_fin)
VALUES (102, 'POL-SALUD-2026-002', 2, 'SALUD', 50000.00, pkg_gestion_seguros.fn_calcular_prima('SALUD', 50000), 'ACTIVA', DATE '2026-03-01', DATE '2027-03-01');

-- Póliza 3: AUTO Vencida (Para probar que rechace siniestros de pólizas inactivas)
INSERT INTO seg_polizas (poliza_id, numero_poliza, asegurado_id, ramo, suma_asegurada, prima_anual, estado, fecha_inicio, fecha_fin)
VALUES (103, 'POL-AUTO-2025-099', 3, 'AUTO', 15000.00, pkg_gestion_seguros.fn_calcular_prima('AUTO', 15000), 'VENCIDA', DATE '2025-01-10', DATE '2026-01-10');

-- Póliza 4: VIDA Activa (Suma: 100,000 -> Prima calculada: 2,500.00)
INSERT INTO seg_polizas (poliza_id, numero_poliza, asegurado_id, ramo, suma_asegurada, prima_anual, estado, fecha_inicio, fecha_fin)
VALUES (104, 'POL-VIDA-2026-004', 1, 'VIDA', 100000.00, pkg_gestion_seguros.fn_calcular_prima('VIDA', 100000), 'ACTIVA', DATE '2026-05-01', DATE '2027-05-01');

-- 3. Insertar Siniestros (Casos de prueba listos para evaluar)
-- Siniestro 501: Válido (Póliza ACTIVA y monto dentro de la suma asegurada)
INSERT INTO seg_siniestros (siniestro_id, poliza_id, fecha_incidente, descripcion, monto_reclamado, estado)
VALUES (501, 101, DATE '2026-10-12', 'Colisión frontal leve en Vía España, daños en defensa y faro derecho.', 1850.00, 'EN_REVISION');

-- Siniestro 502: Excede la suma asegurada (Para probar el error ORA-20002)
INSERT INTO seg_siniestros (siniestro_id, poliza_id, fecha_incidente, descripcion, monto_reclamado, estado)
VALUES (502, 101, DATE '2026-11-05', 'Pérdida total por inundación y daños estructurales mayores.', 24500.00, 'EN_REVISION');

-- Siniestro 503: Póliza Vencida (Para probar el error ORA-20001)
INSERT INTO seg_siniestros (siniestro_id, poliza_id, fecha_incidente, descripcion, monto_reclamado, estado)
VALUES (503, 103, DATE '2026-11-18', 'Rotura de parabrisas en carretera.', 450.00, 'EN_REVISION');

-- Siniestro 504: Salud Válido (Póliza ACTIVA)
INSERT INTO seg_siniestros (siniestro_id, poliza_id, fecha_incidente, descripcion, monto_reclamado, estado)
VALUES (504, 102, DATE '2026-11-20', 'Hospitalización de urgencia y estudios diagnósticos.', 3200.00, 'EN_REVISION');

COMMIT;
