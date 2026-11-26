# 🛡️ Core de Gestión de Pólizas y Siniestros (Oracle APEX + PL/SQL + ORDS)

Sistema integral de gestión aseguradora desarrollado sobre **Oracle Database 23ai Free**, **Oracle APEX** y **Oracle REST Data Services (ORDS)**. El proyecto implementa una arquitectura desacoplada donde las reglas críticas de negocio, validaciones y auditoría residen en paquetes **PL/SQL**, mientras que la interfaz web ofrece cotización en tiempo real mediante **JavaScript/AJAX** e interoperabilidad externa vía **API RESTful (JSON / OpenAPI 3.0)**.

---

## 🏗️ Arquitectura del Proyecto

```text
+-------------------------------------------------------------------+
|                   CAPA DE PRESENTACIÓN & INTEGRACIÓN              |
|  +-----------------------------+   +---------------------------+  |
|  |   Oracle APEX Front-End     |   |   Clientes Externos / API |  |
|  | - Dashboard Ejecutivo       |   | - Postman / Apps Móviles  |  |
|  | - Cotizador JS / AJAX       |   | - Swagger / OpenAPI 3.0   |  |
|  | - Bandeja de Siniestros     |   +-------------+-------------+  |
|  +--------------+--------------+                 |                |
+-----------------|--------------------------------|----------------+
                  |                                | HTTPS / JSON
                  v                                v
+-------------------------------------------------------------------+
|                 ORACLE REST DATA SERVICES (ORDS)                  |
|         Módulo: seguros.api (/ords/freepdb1/pruebas/seguros)      |
+---------------------------------+---------------------------------+
                                  |
                                  v
+-------------------------------------------------------------------+
|                 CAPA DE DATOS Y LÓGICA DE NEGOCIO                 |
|  +-------------------------------------------------------------+  |
|  | Paquete PL/SQL: PKG_GESTION_SEGUROS                         |  |
|  | - fn_calcular_prima()     -> Cálculo actuarial por ramo     |  |
|  | - pr_procesar_siniestro() -> Validaciones y auditoría       |  |
|  +-------------------------------------------------------------+  |
|  +-------------------------------------------------------------+  |
|  | Tablas Relacionales:                                        |  |
|  | SEG_ASEGURADOS | SEG_POLIZAS | SEG_SINIESTROS | SEG_AUDITORIA|  |
|  +-------------------------------------------------------------+  |
+-------------------------------------------------------------------+
```

---

## ⚙️ Reglas de Negocio en PL/SQL (`PKG_GESTION_SEGUROS`)

Toda la lógica transaccional está encapsulada en el paquete `pkg_gestion_seguros` para garantizar integridad de datos y reutilización:

1. **Cálculo Actuarial de Primas (`fn_calcular_prima`):**
   * Calcula automáticamente la prima anual aplicando tasas diferenciadas según el ramo (`AUTO`: 4.5%, `SALUD`: 6.0%, `VIDA`: 2.5%, `HOGAR`: 3.0%).
   * Invocado de forma asíncrona desde el formulario de Oracle APEX mediante *Dynamic Actions* (AJAX + JavaScript/jQuery) sin recargar la página.

2. **Validación y Aprobación de Siniestros (`pr_procesar_siniestro`):**
   * **Validación de Vigencia (`ORA-20001`):** Impide aprobar indemnizaciones si la póliza asociada se encuentra en estado `VENCIDA` o `CANCELADA`.
   * **Control de Límite de Cobertura (`ORA-20002`):** Bloquea cualquier aprobación cuyo monto supere la `suma_asegurada` contratada en la póliza.
   * **Trazabilidad y Auditoría:** Registra automáticamente cada cambio de estado en la tabla `SEG_AUDITORIA`, capturando el usuario de sesión (`V('APP_USER')`) y la marca de tiempo (`SYSTIMESTAMP`).

---

## 🌐 Documentación de Endpoints REST (ORDS)

El módulo `seguros.api` expone servicios JSON documentados bajo el estándar **OpenAPI 3.0 (Swagger)**.

* **Base URL:** `http://localhost:8080/ords/freepdb1/pruebas/seguros`
* **Especificación OpenAPI / Swagger:** `GET /ords/freepdb1/pruebas/open-api-catalog/seguros/`

### 1. Consultar Póliza por Número
Obtiene el detalle de una póliza activa o histórica y los datos del asegurado titular.

* **Método:** `GET`
* **Endpoint:** `/poliza/{numero}`
* **Ejemplo de Petición:**
  ```http
  GET /ords/freepdb1/pruebas/seguros/poliza/POL-AUTO-2026-001
  ```
* **Respuesta Exitosa (`200 OK`):**
  ```json
  {
    "items": [
      {
        "numero_poliza": "POL-AUTO-2026-001",
        "cedula_asegurado": "8-812-1450",
        "nombre_asegurado": "Carlos Mendoza",
        "ramo": "AUTO",
        "suma_asegurada": 20000,
        "prima_anual": 900,
        "estado": "ACTIVA",
        "fecha_inicio": "2026-01-15",
        "fecha_fin": "2027-01-15"
      }
    ]
  }
  ```

### 2. Registrar Siniestro Externo
Permite a talleres, clínicas o aplicaciones móviles reportar un reclamo en formato JSON utilizando `APEX_JSON`.

* **Método:** `POST`
* **Endpoint:** `/siniestro`
* **Body (`application/json`):**
  ```json
  {
    "numero_poliza": "POL-AUTO-2026-001",
    "descripcion": "Colisión trasera reportada desde taller afiliado",
    "monto_reclamado": 1250.00
  }
  ```
* **Respuesta Exitosa (`200 OK`):**
  ```json
  {
    "mensaje": "Siniestro registrado exitosamente",
    "siniestro_id": 621,
    "estado": "EN_REVISION"
  }
  ```
* **Respuesta de Error (`404 Not Found`):**
  ```json
  {
    "error": "Póliza no encontrada"
  }
  ```

---

## 📁 Estructura del Repositorio

```text
├── database/
│   ├── 01_schema_tablas.sql       # DDL de tablas, restricciones CHECK e índices
│   ├── 02_pkg_gestion_seguros.sql # Especificación y cuerpo del paquete PL/SQL
│   └── 03_datos_prueba.sql        # Juego de datos iniciales y casos borde
├── apex/
│   └── f103.sql                   # Exportación completa de la aplicación APEX (App 103)
├── api/
│   ├── openapi_seguros.json       # Especificación Swagger / OpenAPI 3.0 generada por ORDS
│   └── postman_collection.json    # Colección de pruebas automatizadas
└── README.md
```

---

## 🚀 Instalación y Despliegue Rápido

1. **Base de Datos:** Ejecutar en orden los scripts de la carpeta `/database` dentro de un esquema habilitado para APEX/ORDS.
2. **Aplicación Web:** Importar el archivo `/apex/f103.sql` desde **App Builder > Import**.
3. **Servicios REST:** Verificar que el esquema esté habilitado en ORDS y publicar el módulo `seguros.api`.
4. **Pruebas:** Importar `/api/postman_collection.json` o `/api/openapi_seguros.json` en Postman para validar los endpoints.
