-- Datos de ejemplo (solo se ejecuta en el primer arranque con volumen vacío)
USE despacho_db;

INSERT INTO venta (direccion_compra, valor_compra, fecha_compra, despacho_generado) VALUES
('P Sherman Calle Wallabi 42 Syndey', 22990, '2024-02-02', 0),
('Avenida siempre viva 69', 12590, '2024-03-05', 0),
('Avenida Por atrás 1313', 13990, '2024-04-20', 0),
('Calle presidente kirby 8528', 9990, '2024-04-15', 0);
