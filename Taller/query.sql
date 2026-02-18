--  CONSULTAS DEL TALLER
-- vehículos dentro
SELECT * FROM registro_parqueo
WHERE fecha_hora_salida IS NULL;

-- espacios disponibles
SELECT * FROM espacio
WHERE estado='disponible';

-- ocupación actual
SELECT COUNT(*) AS ocupados
FROM registro_parqueo
WHERE fecha_hora_salida IS NULL;

-- historial cliente
SELECT *
FROM registro_parqueo rp
JOIN vehiculo v ON rp.placa=v.placa
WHERE v.id_cliente=1;
