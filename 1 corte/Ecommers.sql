-- 1. TIPOS ENUM
CREATE TYPE rol_usuario AS ENUM ('administrador', 'cliente', 'vendedor');
CREATE TYPE estado_carrito AS ENUM ('activo', 'abandonado', 'convertido');
CREATE TYPE plataforma_social AS ENUM ('google', 'facebook', 'github');

-- 2. TABLAS (Sin FKs internas para asegurar compatibilidad en importación)
CREATE TABLE usuarios (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    slug TEXT UNIQUE NOT NULL,
    email TEXT UNIQUE NOT NULL,
    telefono TEXT,
    rol rol_usuario DEFAULT 'cliente',
    nombre TEXT,
    avatar TEXT,
    creado_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    actualizado_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE categorias (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    categoria_padre_id UUID,
    slug TEXT UNIQUE NOT NULL,
    nombre TEXT NOT NULL,
    creado_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE productos (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    categoria_id UUID,
    titulo TEXT NOT NULL,
    precio DECIMAL(12,2) NOT NULL,
    creado_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE carritos (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    usuario_id UUID,
    estado estado_carrito DEFAULT 'activo',
    creado_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE items_carrito (
    carrito_id UUID,
    producto_id UUID,
    cantidad INT NOT NULL DEFAULT 1,
    PRIMARY KEY (carrito_id, producto_id)
);

CREATE TABLE pedidos (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    usuario_id UUID,
    creado_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE lineas_pedido (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    pedido_id UUID,
    producto_id UUID,
    precio_unitario DECIMAL(12,2) NOT NULL,
    cantidad INT NOT NULL
);

CREATE TABLE resenas (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    usuario_id UUID,
    producto_id UUID,
    calificacion INT,
    comentario TEXT,
    creado_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 3. RELACIONES (Esto es lo que DrawDB usa para dibujar las líneas)
-- Relación Categoría -> Subcategoría
ALTER TABLE categorias ADD CONSTRAINT fk_categoria_padre FOREIGN KEY (categoria_padre_id) REFERENCES categorias(id);

-- Relación Producto -> Categoría
ALTER TABLE productos ADD CONSTRAINT fk_producto_categoria FOREIGN KEY (categoria_id) REFERENCES categorias(id);

-- Relaciones de Carrito e Items
ALTER TABLE carritos ADD CONSTRAINT fk_carrito_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id);
ALTER TABLE items_carrito ADD CONSTRAINT fk_item_carrito FOREIGN KEY (carrito_id) REFERENCES carritos(id);
ALTER TABLE items_carrito ADD CONSTRAINT fk_item_producto FOREIGN KEY (producto_id) REFERENCES productos(id);

-- Relaciones de Pedidos
ALTER TABLE pedidos ADD CONSTRAINT fk_pedido_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id);
ALTER TABLE lineas_pedido ADD CONSTRAINT fk_linea_pedido FOREIGN KEY (pedido_id) REFERENCES pedidos(id);
ALTER TABLE lineas_pedido ADD CONSTRAINT fk_linea_producto FOREIGN KEY (producto_id) REFERENCES productos(id);

-- Relaciones de Reseñas
ALTER TABLE resenas ADD CONSTRAINT fk_resena_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id);
ALTER TABLE resenas ADD CONSTRAINT fk_resena_producto FOREIGN KEY (producto_id) REFERENCES productos(id);