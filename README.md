# MySQL essencial

Referência rápida em português do que mais se usa no MySQL 8.0: comandos `CREATE` e as funções do dia a dia.

## Índice

1. [CREATE](#1-create)
2. [Texto](#2-texto)
3. [Números](#3-números)
4. [Data e hora](#4-data-e-hora)
5. [Agregação](#5-agregação)
6. [Controle de fluxo](#6-controle-de-fluxo)
7. [Funções de janela](#7-funções-de-janela)
8. [JSON](#8-json)
9. [Conversão e diversas](#9-conversão-e-diversas)

---

## 1. CREATE

### Banco de dados

```sql
CREATE DATABASE IF NOT EXISTS loja
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE loja;
```

### Tabela

```sql
CREATE TABLE clientes (
  id         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nome       VARCHAR(100)  NOT NULL,
  email      VARCHAR(150)  NOT NULL UNIQUE,
  ativo      TINYINT(1)    NOT NULL DEFAULT 1,
  criado_em  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP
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
```

Variações úteis:

```sql
CREATE TABLE IF NOT EXISTS log_acessos (id INT PRIMARY KEY, acao VARCHAR(50));
CREATE TABLE clientes_copia LIKE clientes;                     -- mesma estrutura
CREATE TABLE clientes_ativos AS SELECT * FROM clientes WHERE ativo = 1;  -- estrutura + dados
CREATE TEMPORARY TABLE tmp_resultado (id INT, valor DECIMAL(10,2));      -- some ao fechar a sessão
```

### Tipos de dados mais usados

| Tipo | Uso |
|---|---|
| `INT`, `BIGINT`, `TINYINT(1)` | Inteiros e booleanos |
| `DECIMAL(10,2)` | Dinheiro e valores exatos |
| `FLOAT`, `DOUBLE` | Números aproximados |
| `VARCHAR(n)`, `CHAR(n)` | Texto curto |
| `TEXT`, `LONGTEXT` | Texto longo |
| `DATE`, `DATETIME`, `TIMESTAMP`, `TIME` | Datas e horas |
| `ENUM('a','b')` | Lista fixa de opções |
| `JSON` | Documentos JSON |
| `BLOB` | Dados binários |

### Índice

```sql
CREATE INDEX idx_pedidos_data ON pedidos (data_pedido);
CREATE UNIQUE INDEX idx_clientes_email ON clientes (email);
CREATE INDEX idx_pedidos_cli_data ON pedidos (cliente_id, data_pedido);  -- composto
CREATE FULLTEXT INDEX idx_clientes_nome ON clientes (nome);
```

### View

```sql
CREATE OR REPLACE VIEW vw_total_por_cliente AS
SELECT c.id, c.nome, SUM(p.total) AS total
FROM clientes c
JOIN pedidos p ON p.cliente_id = c.id
GROUP BY c.id, c.nome;
```

### Função

```sql
DELIMITER //

CREATE FUNCTION calcula_desconto(preco DECIMAL(10,2), percentual DECIMAL(5,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
  RETURN ROUND(preco * (1 - percentual / 100), 2);
END //

DELIMITER ;

SELECT calcula_desconto(200, 15);  -- 170.00
```

### Procedure

```sql
DELIMITER //

CREATE PROCEDURE novo_pedido(IN p_cliente INT, IN p_total DECIMAL(10,2))
BEGIN
  INSERT INTO pedidos (cliente_id, total, data_pedido)
  VALUES (p_cliente, p_total, CURDATE());
END //

DELIMITER ;

CALL novo_pedido(1, 150.00);
```

### Trigger

```sql
CREATE TRIGGER trg_clientes_email_minusculo
BEFORE INSERT ON clientes
FOR EACH ROW
SET NEW.email = LOWER(NEW.email);
```

### Usuário e permissões

```sql
CREATE USER 'app'@'localhost' IDENTIFIED BY 'senha_forte_aqui';
GRANT SELECT, INSERT, UPDATE ON loja.* TO 'app'@'localhost';
```

### Remover e alterar

```sql
DROP TABLE IF EXISTS log_acessos;
DROP FUNCTION IF EXISTS calcula_desconto;
ALTER TABLE clientes ADD COLUMN telefone VARCHAR(20);
```

---

## 2. Texto

| Função | Descrição | Exemplo → Resultado |
|---|---|---|
| `CONCAT(a,b,...)` | Junta textos | `CONCAT('My','SQL')` → `'MySQL'` |
| `CONCAT_WS(sep,a,b,...)` | Junta com separador | `CONCAT_WS('-','2026','12','19')` → `'2026-12-19'` |
| `UPPER(s)` / `LOWER(s)` | Maiúsculas / minúsculas | `UPPER('mysql')` → `'MYSQL'` |
| `TRIM(s)` | Remove espaços das pontas | `TRIM('  oi  ')` → `'oi'` |
| `LENGTH(s)` | Tamanho em bytes | `LENGTH('olá')` → `4` |
| `CHAR_LENGTH(s)` | Tamanho em caracteres | `CHAR_LENGTH('olá')` → `3` |
| `SUBSTRING(s,pos[,len])` | Extrai parte do texto | `SUBSTRING('Quadratically',5)` → `'ratically'` |
| `LEFT(s,n)` / `RIGHT(s,n)` | Primeiros / últimos N caracteres | `LEFT('foobarbar',5)` → `'fooba'` |
| `REPLACE(s,de,para)` | Substitui ocorrências | `REPLACE('www.mysql.com','w','W')` → `'WWW.mysql.com'` |
| `LPAD(s,len,pad)` | Completa à esquerda | `LPAD('7',3,'0')` → `'007'` |
| `INSTR(s,sub)` | Posição de um trecho | `INSTR('foobar','bar')` → `4` |
| `LIKE` | Padrão com `%` e `_` | `'abc' LIKE 'a%'` → `1` |
| `REGEXP_LIKE(s,re)` | Testa expressão regular | `REGEXP_LIKE('abc','^a')` → `1` |

## 3. Números

| Função | Descrição | Exemplo → Resultado |
|---|---|---|
| `ROUND(x[,casas])` | Arredonda | `ROUND(2.567,2)` → `2.57` |
| `TRUNCATE(x,casas)` | Corta casas decimais | `TRUNCATE(2.567,2)` → `2.56` |
| `CEIL(x)` | Arredonda para cima | `CEIL(1.23)` → `2` |
| `FLOOR(x)` | Arredonda para baixo | `FLOOR(-1.23)` → `-2` |
| `ABS(x)` | Valor absoluto | `ABS(-5)` → `5` |
| `MOD(a,b)` | Resto da divisão | `MOD(10,3)` → `1` |
| `POW(x,y)` | Potência | `POW(2,10)` → `1024` |
| `RAND()` | Número aleatório de 0 a 1 | `FLOOR(RAND()*100)` |

## 4. Data e hora

| Função | Descrição | Exemplo → Resultado |
|---|---|---|
| `NOW()` | Data e hora atuais | `NOW()` |
| `CURDATE()` | Data atual | `CURDATE()` |
| `DATE_FORMAT(d,fmt)` | Formata data | `DATE_FORMAT('2026-12-19','%d/%m/%Y')` → `'19/12/2026'` |
| `STR_TO_DATE(s,fmt)` | Texto para data | `STR_TO_DATE('19/12/2026','%d/%m/%Y')` → `'2026-12-19'` |
| `DATE_ADD(d,INTERVAL n unid)` | Soma intervalo | `DATE_ADD('2026-12-19',INTERVAL 1 MONTH)` → `'2027-01-19'` |
| `DATE_SUB(d,INTERVAL n unid)` | Subtrai intervalo | `DATE_SUB('2026-12-19',INTERVAL 7 DAY)` → `'2026-12-12'` |
| `DATEDIFF(d1,d2)` | Diferença em dias | `DATEDIFF('2026-12-25','2026-12-19')` → `6` |
| `TIMESTAMPDIFF(unid,d1,d2)` | Diferença na unidade escolhida | `TIMESTAMPDIFF(YEAR,'1990-05-10','2026-12-19')` → `36` |
| `YEAR(d)` / `MONTH(d)` / `DAY(d)` | Partes da data | `MONTH('2026-12-19')` → `12` |
| `LAST_DAY(d)` | Último dia do mês | `LAST_DAY('2026-02-10')` → `'2026-02-28'` |
| `EXTRACT(unid FROM d)` | Extrai parte da data | `EXTRACT(YEAR FROM '2026-12-19')` → `2026` |

Códigos comuns do `DATE_FORMAT`: `%d` dia, `%m` mês, `%Y` ano com 4 dígitos, `%H` hora 0-23, `%i` minutos, `%s` segundos.

## 5. Agregação

| Função | Descrição | Exemplo |
|---|---|---|
| `COUNT(*)` | Conta linhas | `SELECT COUNT(*) FROM pedidos;` |
| `COUNT(DISTINCT x)` | Conta valores distintos | `SELECT COUNT(DISTINCT cliente_id) FROM pedidos;` |
| `SUM(x)` | Soma | `SELECT SUM(total) FROM pedidos;` |
| `AVG(x)` | Média | `SELECT AVG(total) FROM pedidos;` |
| `MIN(x)` / `MAX(x)` | Menor / maior valor | `SELECT MAX(total) FROM pedidos;` |
| `GROUP_CONCAT(x SEPARATOR s)` | Junta valores em um texto | `SELECT GROUP_CONCAT(nome SEPARATOR ', ') FROM clientes;` |

```sql
SELECT cliente_id, COUNT(*) AS qtd, SUM(total) AS soma
FROM pedidos
GROUP BY cliente_id
HAVING SUM(total) > 1000
ORDER BY soma DESC;
```

## 6. Controle de fluxo

| Função | Descrição | Exemplo → Resultado |
|---|---|---|
| `CASE WHEN ... THEN ... ELSE ... END` | Condicional com várias opções | ver abaixo |
| `IF(cond,a,b)` | Se/senão | `IF(1>2,'a','b')` → `'b'` |
| `IFNULL(a,b)` | `b` se `a` for NULL | `IFNULL(NULL,'x')` → `'x'` |
| `COALESCE(a,b,...)` | Primeiro valor não nulo | `COALESCE(NULL,NULL,3)` → `3` |
| `NULLIF(a,b)` | NULL se `a = b` | `NULLIF(1,1)` → `NULL` |
| `GREATEST(a,b,...)` | Maior valor da lista | `GREATEST(1,5,3)` → `5` |
| `LEAST(a,b,...)` | Menor valor da lista | `LEAST(4,2,8)` → `2` |

```sql
SELECT nome,
       CASE
         WHEN total < 100 THEN 'Baixo'
         WHEN total < 500 THEN 'Médio'
         ELSE 'Alto'
       END AS faixa
FROM vw_total_por_cliente;
```

## 7. Funções de janela

Sintaxe: `funcao() OVER (PARTITION BY ... ORDER BY ...)`

| Função | Descrição |
|---|---|
| `ROW_NUMBER()` | Número sequencial |
| `RANK()` | Posição, com saltos nos empates |
| `DENSE_RANK()` | Posição, sem saltos nos empates |
| `LAG(x)` / `LEAD(x)` | Valor da linha anterior / seguinte |
| `SUM(x) OVER (...)` | Soma acumulada |

```sql
SELECT cliente_id, data_pedido, total,
       ROW_NUMBER() OVER (PARTITION BY cliente_id ORDER BY data_pedido) AS ordem,
       SUM(total)   OVER (PARTITION BY cliente_id ORDER BY data_pedido) AS acumulado,
       LAG(total)   OVER (PARTITION BY cliente_id ORDER BY data_pedido) AS pedido_anterior
FROM pedidos;
```

## 8. JSON

| Função | Descrição | Exemplo → Resultado |
|---|---|---|
| `JSON_OBJECT(k,v,...)` | Cria objeto | `JSON_OBJECT('id',1,'nome','Ana')` → `{"id": 1, "nome": "Ana"}` |
| `JSON_ARRAY(...)` | Cria array | `JSON_ARRAY(1,'a')` → `[1, "a"]` |
| `JSON_EXTRACT(doc,caminho)` | Extrai valor | `JSON_EXTRACT('{"a":[10,20]}','$.a[1]')` → `20` |
| `col->'$.a'` | Atalho de `JSON_EXTRACT` | `dados->'$.nome'` |
| `col->>'$.a'` | Igual, mas sem aspas | `dados->>'$.nome'` |
| `JSON_SET(doc,caminho,v)` | Insere ou altera | `JSON_SET('{"a":1}','$.b',2)` → `{"a": 1, "b": 2}` |
| `JSON_CONTAINS(doc,alvo)` | Documento contém o alvo | `JSON_CONTAINS('[1,2,3]','2')` → `1` |

```sql
CREATE TABLE perfis (id INT PRIMARY KEY, dados JSON);
INSERT INTO perfis VALUES (1, '{"nome":"Ana","tags":["dev","mysql"]}');
SELECT dados->>'$.nome' AS nome FROM perfis;
```

## 9. Conversão e diversas

| Função | Descrição | Exemplo → Resultado |
|---|---|---|
| `CAST(x AS tipo)` | Converte tipo | `CAST('123' AS UNSIGNED)` → `123` |
| `CONVERT(x,tipo)` | Converte tipo | `CONVERT('5',SIGNED)` → `5` |
| `LAST_INSERT_ID()` | Último `AUTO_INCREMENT` gerado | `SELECT LAST_INSERT_ID();` |
| `UUID()` | Gera um UUID | `SELECT UUID();` |
| `VERSION()` | Versão do servidor | `SELECT VERSION();` |

---

Resultados escritos a partir da documentação do MySQL 8.0, sem execução em servidor.
