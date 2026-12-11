-- Base de datos para AS Burger / ComandaHamburguesas
-- Compatible con las consultas SQL identificadas en los servicios.
-- Motor recomendado: MySQL 8.0+ (InnoDB).


CREATE DATABASE IF NOT EXISTS comanda_hamburguesas
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE comanda_hamburguesas;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS not_ingredient;
DROP TABLE IF EXISTS order_details;
DROP TABLE IF EXISTS `order`;
DROP TABLE IF EXISTS products_ingredients;
DROP TABLE IF EXISTS ingredients;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS category;
DROP TABLE IF EXISTS users;

SET FOREIGN_KEY_CHECKS = 1;

-- 1. Usuarios
CREATE TABLE users (
  idusers CHAR(36) NOT NULL,
  name VARCHAR(100) NOT NULL,
  password VARCHAR(255) NOT NULL,
  phone VARCHAR(20) NULL,
  rol TINYINT UNSIGNED NOT NULL,
  actual_order CHAR(36) NULL,
  PRIMARY KEY (idusers),
  INDEX idx_users_rol (rol)
) ENGINE=InnoDB;

-- 2. Categorías
CREATE TABLE category (
  idcategory CHAR(36) NOT NULL,
  name VARCHAR(80) NOT NULL,
  PRIMARY KEY (idcategory)
) ENGINE=InnoDB;

-- 3. Productos
CREATE TABLE products (
  idproducts CHAR(36) NOT NULL,
  name VARCHAR(120) NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  description VARCHAR(500) NULL,
  category_idcategory CHAR(36) NOT NULL,
  active TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (idproducts),
  INDEX idx_products_category (category_idcategory),
  CONSTRAINT fk_products_category
    FOREIGN KEY (category_idcategory)
    REFERENCES category(idcategory)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 4. Ingredientes
CREATE TABLE ingredients (
  idingredients CHAR(36) NOT NULL,
  name VARCHAR(100) NOT NULL,
  extra TINYINT(1) NOT NULL DEFAULT 0,
  cost DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  stock DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `required` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (idingredients)
) ENGINE=InnoDB;

-- 5. Relación muchos a muchos entre productos e ingredientes
CREATE TABLE products_ingredients (
  products_idProducts CHAR(36) NOT NULL,
  ingredients_idingredients CHAR(36) NOT NULL,
  PRIMARY KEY (products_idProducts, ingredients_idingredients),
  CONSTRAINT fk_pi_product
    FOREIGN KEY (products_idProducts)
    REFERENCES products(idproducts)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  CONSTRAINT fk_pi_ingredient
    FOREIGN KEY (ingredients_idingredients)
    REFERENCES ingredients(idingredients)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 6. Pedidos
CREATE TABLE `order` (
  idorder CHAR(36) NOT NULL,
  total DECIMAL(10,2) NOT NULL,
  origin VARCHAR(50) NULL,
  comments VARCHAR(500) NULL,
  client VARCHAR(100) NOT NULL,
  users_idusers CHAR(36) NOT NULL,
  status TINYINT UNSIGNED NOT NULL DEFAULT 0,
  active TINYINT(1) NOT NULL DEFAULT 1,
  date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  start_order DATETIME NULL,
  finish_order DATETIME NULL,
  PRIMARY KEY (idorder),
  INDEX idx_order_user (users_idusers),
  INDEX idx_order_status (status),
  INDEX idx_order_active_date (active, date),
  CONSTRAINT fk_order_user
    FOREIGN KEY (users_idusers)
    REFERENCES users(idusers)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB;


ALTER TABLE users
  ADD INDEX idx_users_actual_order (actual_order),
  ADD CONSTRAINT fk_users_actual_order
    FOREIGN KEY (actual_order)
    REFERENCES `order`(idorder)
    ON UPDATE CASCADE
    ON DELETE SET NULL;

-- 7. Detalles de cada pedido
CREATE TABLE order_details (
  idorderdetail CHAR(36) NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  order_type VARCHAR(50) NULL,
  comments VARCHAR(500) NULL,
  order_idorder CHAR(36) NOT NULL,
  products_idproducts CHAR(36) NOT NULL,
  PRIMARY KEY (idorderdetail),
  INDEX idx_order_details_order (order_idorder),
  INDEX idx_order_details_product (products_idproducts),
  CONSTRAINT fk_order_details_order
    FOREIGN KEY (order_idorder)
    REFERENCES `order`(idorder)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  CONSTRAINT fk_order_details_product
    FOREIGN KEY (products_idproducts)
    REFERENCES products(idproducts)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 8. Ingredientes excluidos de un detalle de pedido
CREATE TABLE not_ingredient (
  ingredients_idingredients CHAR(36) NOT NULL,
  order_details_idorderdetail CHAR(36) NOT NULL,
  `type` VARCHAR(50) NULL,
  PRIMARY KEY (ingredients_idingredients, order_details_idorderdetail),
  INDEX idx_not_ingredient_detail (order_details_idorderdetail),
  CONSTRAINT fk_not_ingredient_ingredient
    FOREIGN KEY (ingredients_idingredients)
    REFERENCES ingredients(idingredients)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT fk_not_ingredient_detail
    FOREIGN KEY (order_details_idorderdetail)
    REFERENCES order_details(idorderdetail)
    ON UPDATE CASCADE
    ON DELETE CASCADE
) ENGINE=InnoDB;


INSERT INTO category (idcategory, name) VALUES
('da99cc44-03a0-457a-8711-4660c3b5b45b', 'Hamburguesas'),
('64afaea8-be6c-49ae-8e99-32132dd89630', 'Alitas'),
('4716bb4e-0793-4c76-9b48-3dd8e7a9ba9a', 'Snacks');

INSERT INTO ingredients
(idingredients, name, extra, cost, stock, `required`) VALUES
('a1000000-0000-4000-8000-000000000001', 'Carne de res', 0, 0.00, 100, 1),
('a1000000-0000-4000-8000-000000000002', 'Pan para hamburguesa', 0, 0.00, 100, 1),
('a1000000-0000-4000-8000-000000000003', 'Queso amarillo', 1, 10.00, 100, 0),
('a1000000-0000-4000-8000-000000000004', 'Lechuga', 0, 0.00, 100, 0),
('a1000000-0000-4000-8000-000000000005', 'Tomate', 0, 0.00, 100, 0),
('a1000000-0000-4000-8000-000000000006', 'Alitas de pollo', 0, 0.00, 100, 1),
('a1000000-0000-4000-8000-000000000007', 'Papas', 0, 0.00, 100, 1);

INSERT INTO products
(idproducts, name, price, description, category_idcategory, active) VALUES
('b2000000-0000-4000-8000-000000000001', 'Hamburguesa clásica', 89.00, 'Hamburguesa de res con vegetales.', 'da99cc44-03a0-457a-8711-4660c3b5b45b', 1),
('b2000000-0000-4000-8000-000000000002', 'Orden de alitas', 99.00, 'Orden de alitas de pollo.', '64afaea8-be6c-49ae-8e99-32132dd89630', 1),
('b2000000-0000-4000-8000-000000000003', 'Papas a la francesa', 45.00, 'Porción de papas a la francesa.', '4716bb4e-0793-4c76-9b48-3dd8e7a9ba9a', 1);

INSERT INTO products_ingredients
(products_idProducts, ingredients_idingredients) VALUES
('b2000000-0000-4000-8000-000000000001', 'a1000000-0000-4000-8000-000000000001'),
('b2000000-0000-4000-8000-000000000001', 'a1000000-0000-4000-8000-000000000002'),
('b2000000-0000-4000-8000-000000000001', 'a1000000-0000-4000-8000-000000000003'),
('b2000000-0000-4000-8000-000000000001', 'a1000000-0000-4000-8000-000000000004'),
('b2000000-0000-4000-8000-000000000001', 'a1000000-0000-4000-8000-000000000005'),
('b2000000-0000-4000-8000-000000000002', 'a1000000-0000-4000-8000-000000000006'),
('b2000000-0000-4000-8000-000000000003', 'a1000000-0000-4000-8000-000000000007');


