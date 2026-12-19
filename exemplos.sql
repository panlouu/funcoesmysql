-- =====================================================================
-- MySQL essencial: exemplos executáveis (MySQL 8.0+)
-- Uso: mysql -u root -p < exemplos.sql
--
-- Atenção: o script apaga e recria o banco "mysql_essencial".
-- Use um servidor de testes e não troque o nome por um banco real.
-- =====================================================================

DROP DATABASE IF EXISTS mysql_essencial;

CREATE DATABASE mysql_essencial
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE mysql_essencial;

-- ---------------------------------------------------------------------
-- 1. CREATE: tabelas
-- ---------------------------------------------------------------------
CREATE TABLE clientes (
  id         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nome       VARCHAR(100) NOT NULL,
  email      VARCHAR(150) NOT NULL UNIQUE,
  ativo      TINYINT(1)   NOT NULL DEFAULT 1,
  criado_em  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE pedidos (
  id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  cliente_id  INT UNSIGNED  NOT NULL,
  total       DECIMAL(10,2) NOT NULL,
  data_pedido DATE          NOT NULL,
  CONSTRAINT fk_pedidos_cliente
    FOREIGN KEY (cliente_id) REFERENCES clientes (id)
    ON DELETE CASCADE
);

CREATE TABLE perfis (
  id    INT PRIMARY KEY,
  dados JSON
);

-- Variações
CREATE TABLE clientes_copia LIKE clientes;
CREATE TEMPORARY TABLE tmp_resultado (id INT, valor DECIMAL(10,2));

-- ---------------------------------------------------------------------
-- 2. CREATE: índices
-- ---------------------------------------------------------------------
CREATE INDEX idx_pedidos_data     ON pedidos (data_pedido);
CREATE INDEX idx_pedidos_cli_data ON pedidos (cliente_id, data_pedido);

-- ---------------------------------------------------------------------
-- 3. CREATE: trigger, view, função e procedure
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_clientes_email_minusculo
BEFORE INSERT ON clientes
FOR EACH ROW
SET NEW.email = LOWER(NEW.email);

CREATE OR REPLACE VIEW vw_total_por_cliente AS
SELECT c.id, c.nome, SUM(p.total) AS total
FROM clientes c
JOIN pedidos p ON p.cliente_id = c.id
GROUP BY c.id, c.nome;

DELIMITER //

CREATE FUNCTION calcula_desconto(preco DECIMAL(10,2), percentual DECIMAL(5,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
  RETURN ROUND(preco * (1 - percentual / 100), 2);
END //

CREATE PROCEDURE novo_pedido(IN p_cliente INT, IN p_total DECIMAL(10,2))
BEGIN
  INSERT INTO pedidos (cliente_id, total, data_pedido)
  VALUES (p_cliente, p_total, CURDATE());
END //

DELIMITER ;

-- ---------------------------------------------------------------------
-- 4. Dados de exemplo
-- ---------------------------------------------------------------------
INSERT INTO clientes (nome, email) VALUES
  ('Ana',   'ana@email.com'),
  ('Bruno', 'Bruno@Email.com'),   -- o trigger converte para minúsculas
  ('Carla', 'carla@email.com');

INSERT INTO pedidos (cliente_id, total, data_pedido) VALUES
  (1, 150.00, '2026-10-05'),
  (1, 320.50, '2026-11-12'),
  (2,  89.90, '2026-11-20'),
  (3, 720.00, '2026-12-01'),
  (1,  45.00, '2026-12-10');

INSERT INTO perfis VALUES
  (1, '{"nome":"Ana","tags":["dev","mysql"]}');

CALL novo_pedido(2, 150.00);

-- ---------------------------------------------------------------------
-- 5. Texto
-- ---------------------------------------------------------------------
SELECT CONCAT('My', 'SQL')                          AS concat;       -- MySQL
SELECT CONCAT_WS('-', '2026', '12', '19')           AS concat_ws;    -- 2026-12-19
SELECT UPPER('mysql'), LOWER('MySQL');                               -- MYSQL, mysql
SELECT TRIM('  oi  ')                               AS trim;         -- oi
SELECT LENGTH('olá'), CHAR_LENGTH('olá');                            -- 4, 3
SELECT SUBSTRING('Quadratically', 5)                AS substring;    -- ratically
SELECT LEFT('foobarbar', 5), RIGHT('foobarbar', 4);                  -- fooba, rbar
SELECT REPLACE('www.mysql.com', 'w', 'W')           AS replace;      -- WWW.mysql.com
SELECT LPAD('7', 3, '0')                            AS lpad;         -- 007
SELECT INSTR('foobar', 'bar')                       AS instr;        -- 4
SELECT 'abc' LIKE 'a%'                              AS like_;        -- 1
SELECT REGEXP_LIKE('abc', '^a')                     AS regexp_like;  -- 1
SELECT nome, email FROM clientes WHERE email LIKE '%@email.com';

-- ---------------------------------------------------------------------
-- 6. Números
-- ---------------------------------------------------------------------
SELECT ROUND(2.567, 2), TRUNCATE(2.567, 2);                          -- 2.57, 2.56
SELECT CEIL(1.23), FLOOR(-1.23);                                     -- 2, -2
SELECT ABS(-5), MOD(10, 3), POW(2, 10);                              -- 5, 1, 1024
SELECT FLOOR(RAND() * 100)                          AS aleatorio;    -- 0 a 99

-- ---------------------------------------------------------------------
-- 7. Data e hora
-- ---------------------------------------------------------------------
SELECT NOW(), CURDATE();
SELECT DATE_FORMAT('2026-12-19', '%d/%m/%Y')        AS formatada;    -- 19/12/2026
SELECT STR_TO_DATE('19/12/2026', '%d/%m/%Y')        AS data;         -- 2026-12-19
SELECT DATE_ADD('2026-12-19', INTERVAL 1 MONTH)     AS mais_1_mes;   -- 2027-01-19
SELECT DATE_SUB('2026-12-19', INTERVAL 7 DAY)       AS menos_7_dias; -- 2026-12-12
SELECT DATEDIFF('2026-12-25', '2026-12-19')         AS dias;         -- 6
SELECT TIMESTAMPDIFF(YEAR, '1990-05-10', '2026-12-19') AS anos;      -- 36
SELECT YEAR('2026-12-19'), MONTH('2026-12-19'), DAY('2026-12-19');   -- 2026, 12, 19
SELECT LAST_DAY('2026-02-10')                       AS ultimo_dia;   -- 2026-02-28
SELECT EXTRACT(YEAR FROM '2026-12-19')              AS ano;          -- 2026

-- ---------------------------------------------------------------------
-- 8. Agregação
-- ---------------------------------------------------------------------
SELECT COUNT(*), COUNT(DISTINCT cliente_id) FROM pedidos;
SELECT SUM(total), AVG(total), MIN(total), MAX(total) FROM pedidos;
SELECT GROUP_CONCAT(nome SEPARATOR ', ') AS clientes FROM clientes;

SELECT cliente_id, COUNT(*) AS qtd, SUM(total) AS soma
FROM pedidos
GROUP BY cliente_id
HAVING SUM(total) > 100
ORDER BY soma DESC;

-- ---------------------------------------------------------------------
-- 9. Controle de fluxo
-- ---------------------------------------------------------------------
SELECT IF(1 > 2, 'a', 'b');                                          -- b
SELECT IFNULL(NULL, 'x');                                            -- x
SELECT COALESCE(NULL, NULL, 3);                                      -- 3
SELECT NULLIF(1, 1);                                                 -- NULL
SELECT GREATEST(1, 5, 3), LEAST(4, 2, 8);                            -- 5, 2

SELECT nome, total,
       CASE
         WHEN total < 200 THEN 'Baixo'
         WHEN total < 600 THEN 'Médio'
         ELSE 'Alto'
       END AS faixa
FROM vw_total_por_cliente;

-- ---------------------------------------------------------------------
-- 10. Funções de janela
-- ---------------------------------------------------------------------
SELECT cliente_id, data_pedido, total,
       ROW_NUMBER() OVER w AS ordem,
       RANK()       OVER (ORDER BY total DESC) AS posicao_geral,
       SUM(total)   OVER w AS acumulado,
       LAG(total)   OVER w AS pedido_anterior
FROM pedidos
WINDOW w AS (PARTITION BY cliente_id ORDER BY data_pedido);

-- ---------------------------------------------------------------------
-- 11. JSON
-- ---------------------------------------------------------------------
SELECT JSON_OBJECT('id', 1, 'nome', 'Ana')          AS objeto;       -- {"id": 1, "nome": "Ana"}
SELECT JSON_ARRAY(1, 'a')                           AS array_;       -- [1, "a"]
SELECT JSON_EXTRACT('{"a":[10,20]}', '$.a[1]')      AS extraido;     -- 20
SELECT JSON_SET('{"a":1}', '$.b', 2)                AS alterado;     -- {"a": 1, "b": 2}
SELECT JSON_CONTAINS('[1,2,3]', '2')                AS contem;       -- 1

SELECT dados->'$.nome'  AS com_aspas,
       dados->>'$.nome' AS sem_aspas
FROM perfis;

-- ---------------------------------------------------------------------
-- 12. Conversão e diversas
-- ---------------------------------------------------------------------
SELECT CAST('123' AS UNSIGNED), CONVERT('5', SIGNED);                -- 123, 5
SELECT UUID();
SELECT VERSION(), DATABASE();
SELECT calcula_desconto(200, 15)                    AS com_desconto; -- 170.00
SELECT LAST_INSERT_ID();

-- ---------------------------------------------------------------------
-- Limpeza (opcional): descomente para remover o banco de exemplo
-- ---------------------------------------------------------------------
-- DROP DATABASE mysql_essencial;
