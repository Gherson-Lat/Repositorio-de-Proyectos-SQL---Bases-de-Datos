# 🗄️ Repositorio de Proyectos SQL - Bases de Datos

Este repositorio contiene el desarrollo de dos sistemas de bases de datos independientes: un **E-commerce** y un **Sistema de Parqueadero**, organizados por cortes académicos.

---

## 🛒 1. Proyecto: E-commerce (Corte 1)
Ubicado en la carpeta `1 corte/`, este proyecto se enfoca en el flujo de ventas en línea.

* **Archivo Principal:** `Ecommers.sql`
* **Alcance:** * Gestión de inventarios y productos.
    * Registro de clientes y usuarios.
    * Procesamiento de órdenes de compra y facturación.

---

## 🅿️ 2. Proyecto: Gestión de Parqueadero (Taller)
Ubicado en la carpeta `Taller/`, este proyecto gestiona el control de entrada y salida de vehículos.

### 📂 Componentes del Sistema:
* **`Diagrama_parquadero.png`**: Modelo Entidad-Relación (MER) que explica visualmente la base de datos.
* **`Diagrama.sql`**: Script de definición de datos (DDL) para la creación de esquemas.
* **`Parqueadero.sql`**: Script principal para la implementación de tablas y relaciones.
* **`T_parqueadro.sql`**: Lógica de transacciones o tablas específicas del parqueadero.
* **`query.sql`**: Consultas de prueba (DML) para reportes de ocupación, cobros y tiempos.

---

## 🛠️ Requisitos del Entorno
* **Motor de BD:** Compatible con MySQL / MariaDB (o el motor que estés usando).
* **Herramientas:** MySQL Workbench, DBeaver o VS Code con extensión SQL.

---

## 🚀 Instrucciones de Despliegue

### Para el E-commerce:
1. Abrir el script `1 corte/Ecommers.sql`.
2. Ejecutar en una base de datos limpia para generar la estructura de ventas.

### Para el Parqueadero:
1. Consultar `Diagrama_parquadero.png` para entender las llaves primarias y foráneas.
2. Ejecutar `Parqueadero.sql` para crear la base de datos.
3. (Opcional) Ejecutar `T_parqueadro.sql` para cargar configuraciones adicionales.
4. Realizar pruebas de inserción y consulta con `query.sql`.

---

> **Nota:** Se recomienda revisar los nombres de los archivos para corregir posibles errores de escritura (typos) antes de pasar a producción.