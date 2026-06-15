CREATE DATABASE BD_Catteria;
GO

USE BD_Catteria;
GO

-- ======================================================
--				TABELA DE CLIENTES
-- ======================================================

CREATE TABLE Cliente(
	IdCliente INT PRIMARY KEY IDENTITY,
	Nome VARCHAR(150) NOT NULL,
	Email VARCHAR(50) NOT NULL,
	Telefone VARCHAR(20) NOT NULL,
	DataCadastro DATE DEFAULT GETDATE()
);
GO

-- ======================================================
--				TABELA DE PEDIDOS
-- ======================================================

CREATE TABLE Pedido(
	IdPedido INT PRIMARY KEY IDENTITY,
	DataPedido DATETIME DEFAULT GETDATE(),
	ValorTotal DECIMAL(10,2),
	StatusPedido VARCHAR(50) NOT NULL,
	IdCliente INT NOT NULL,
		FOREIGN KEY (IdCliente) REFERENCES Cliente (IdCliente)
); 
GO

-- ======================================================
--				TABELA DE CATEGORIA
-- ======================================================

CREATE TABLE Categoria(
	IdCategoria  INT PRIMARY KEY IDENTITY,
	NomeCategoria VARCHAR(50) UNIQUE NOT NULL
); 
GO

-- ======================================================
--				TABELA DE PRODUTOS
-- ======================================================

CREATE TABLE Produto(
	IdProduto INT PRIMARY KEY IDENTITY,
	Nome VARCHAR(150) NOT NULL,
	Descricao VARCHAR(50) NOT NULL,
	Preco DECIMAL(10,2) NOT NULL,
	Estoque INT NOT NULL,
	IdCategoria INT,
		FOREIGN KEY (IdCategoria) REFERENCES Categoria (IdCategoria)
); 
GO

ALTER TABLE Produto
ALTER COLUMN Descricao VARCHAR(200) NOT NULL;

-- ======================================================
--				TABELA DE ITEM DE PEDIDOS
-- ======================================================

CREATE TABLE ItemPedido(
	IdItemPedido INT PRIMARY KEY IDENTITY,
	Quantidade INT NOT NULL,
	Subtotal DECIMAL(10,2) NOT NULL,
	IdPedido INT,
		FOREIGN KEY (IdPedido) REFERENCES Pedido (IdPedido),
	IdProduto INT,
		FOREIGN KEY (IdProduto) REFERENCES Produto (IdProduto)
); 
GO

-- ======================================================
--				TABELA DE CONTATO
-- ======================================================

CREATE TABLE Contato(
	IdContato INT PRIMARY KEY IDENTITY,
	Nome VARCHAR(150) NOT NULL,
	Email VARCHAR(50) NOT NULL,
	DataEnvio DATETIME DEFAULT GETDATE(),
	Mensagem VARCHAR(1000) NOT NULL
); 
GO

-- ======================================================
--				TABELA DE LOG (DELETE)
-- ======================================================
 
CREATE TABLE LOG_DeleteProduto (
	Id INT PRIMARY KEY IDENTITY,
	IdProduto INT,
	Nome VARCHAR(150),
	DataExclusao DATETIME DEFAULT GETDATE()
);
GO

-- ======================================================
--				TABELA DE LOG (UPDATE)
-- ======================================================

CREATE TABLE LOG_UpdateProduto (
	Id INT PRIMARY KEY IDENTITY,
	IdProduto INT NOT NULL,
	NomeAntigo VARCHAR(150) NOT NULL,
	NomeNovo VARCHAR(150)NOT NULL,
	PrecoAntigo DECIMAL(10,2)NOT NULL,
	PrecoNovo DECIMAL(10,2)NOT NULL,
	DataAtualizacao DATETIME DEFAULT GETDATE()
);
GO
-- ======================================================
--				TABELA DE LOG (INSERÇÃO)
-- ======================================================
 
CREATE TABLE LOG_InsertProduto (
	Id INT PRIMARY KEY IDENTITY,
	IdProduto INT NOT NULL,
	IdCategoria INT NOT NULL,
	Nome VARCHAR(150) NOT NULL,
	Descricao VARCHAR(200) NOT NULL,
	Preco DECIMAL (10,2) NOT NULL,
	Estoque INT NOT NULL,
	DataInsercao DATETIME DEFAULT GETDATE()
);
GO

-- ======================================================
--				TRIGGERS
-- ======================================================

CREATE TRIGGER TRG_logDeleteProduto
ON Produto
AFTER DELETE
AS
BEGIN

INSERT INTO LOG_DeleteProduto
(IdProduto,Nome)

SELECT 
IdProduto,
Nome
FROM deleted
END;
GO
-------------------------------------------
CREATE TRIGGER TRG_logUpdateProduto
ON Produto
AFTER UPDATE
AS 
BEGIN

INSERT INTO LOG_UpdateProduto
(IdProduto,NomeAntigo,NomeNovo,PrecoAntigo,PrecoNovo)

SELECT
d.IdProduto,
d.Nome,
i.Nome,
d.Preco,
i.Preco

FROM deleted d
INNER JOIN inserted i ON d.IdProduto = i.IdProduto
END;
GO
------------------------------------------
CREATE TRIGGER TRG_LogInsertProduto
ON Produto
AFTER INSERT 
AS
BEGIN

INSERT INTO LOG_InsertProduto
(IdProduto, IdCategoria, Nome, Descricao,Preco, Estoque)

SELECT 
	IdProduto,
	IdCategoria,
	Nome,
	Descricao,
	Preco, 
	Estoque
FROM inserted
END; 
GO

-- ======================================================
--				INSERTS
-- ======================================================

INSERT INTO CLIENTE (NOME, EMAIL, Telefone)
VALUES ('Gabrieli', 'GabrieliVictoria@gmail.com', '11 82984-6263'),
('Gabriel', 'GabrielGomes@gmail.com', '11 5524-4563')

SELECT * FROM Cliente

INSERT INTO Pedido (ValorTotal, StatusPedido, IdCliente)
VALUES
(96.27, 'Entregue', 1),
(65.90, 'Em Preparo', 2)
;
	
SELECT * FROM Pedido

INSERT INTO Categoria (NomeCategoria)
VALUES
('Café'),
('Bolo'),
('Doces'),
('Salgados'),
('Sobremesas'),
('Bebidas geladas'),
('Especiais da Casa');

INSERT INTO Produto (Nome, Descricao, Preco, Estoque, IdCategoria)
VALUES
('Café com Chantilly', 'Café cremoso com chantily suave e cremoso',15.05 ,40 ,2),
('Bolo de Mandioca', 'Bolo de Mandioca macio e fofinho!', 16.67, 10, 2),
('Brigadeiro Gourmet', 'Brigadeiro artesanal coberto com granulado belga', 8.50, 50, 3),
('Coxinha de Frango', 'Coxinha crocante recheada com frango temperado', 12.00, 35, 4),
('Pudim de Leite', 'Pudim tradicional com calda de caramelo', 18.90, 18, 5),
('Suco Natural de Laranja', 'Suco fresco e natural sem conservantes', 10.00, 30, 6),
('Combo da Tarde', 'Combo com café especial pão de queijo e fatia de bolo caseiro', 32.50, 10, 7);

SELECT * FROM Produto

INSERT INTO ItemPedido (Quantidade, Subtotal,IdPedido, IdProduto)
VALUES
(1, 16.67, 1, 2), 
(2, 30.10, 1, 1),
(3, 25.50, 1, 3),  
(2, 24.00, 1, 4),

(1, 18.90, 2, 5), 
(2, 17.00, 2, 3),
(3, 30.00, 2, 6);

SELECT * FROM ItemPedido

INSERT INTO Contato (Nome, Email, Mensagem)
VALUES 
('Matheus Verissimo de Almeida','MatheusEmail67@gmail.com','Meu Deus que bagulho bom, nota 10!');

SELECT * FROM Contato

-- ======================================================
--				UPDATE
-- ======================================================

UPDATE Produto
SET Preco = 18.40
WHERE Nome = 'Bolo de Mandioca'

SELECT * FROM Produto

-- ======================================================
--				DELETE
-- ======================================================

DELETE FROM Contato WHERE Mensagem LIKE '%bom%'

SELECT * FROM Contato

-- ======================================================
--				       ORDER BY
-- ======================================================

SELECT * FROM Produto ORDER BY Preco DESC;

-- ======================================================
--				CRIAÇÃO DE PROCEDURES
-- ======================================================

CREATE PROCEDURE SP_InserirProduto
@Nome VARCHAR(150),
@Descricao VARCHAR(100),
@Preco DECIMAL (10,2),
@Estoque INT,
@IdCategoria INT
AS
BEGIN
SET NOCOUNT ON;
INSERT INTO Produto (Nome,Descricao,Preco,Estoque,IdCategoria)
VALUES (@Nome,@Descricao,@Preco,@Estoque,@IdCategoria)
END;
GO

EXEC SP_InserirProduto 'Cheesecake', 'Cheesecake de morango', 30, 2,1;

SELECT * FROM Produto

------------------------------------------------------------
CREATE PROCEDURE SP_InserirCliente
@Nome VARCHAR(150),
@Email VARCHAR(50),
@Telefone VARCHAR(20)
AS
BEGIN
SET NOCOUNT ON;
INSERT INTO Cliente (Nome,Email,Telefone)
VALUES (@Nome,@Email,@Telefone)
END;
GO

EXEC SP_InserirCliente 'Alcino' ,'AlcinoFerreira@email.com','11 99998 9999';

SELECT * FROM Cliente;
-----------------------------------------------------------------------
CREATE PROCEDURE SP_CriarPedido
@StatusPedido VARCHAR(50),
@IdCliente INT
AS
BEGIN
SET NOCOUNT ON;
INSERT INTO Pedido (StatusPedido,IdCliente)
VALUES (@StatusPedido,@IdCliente);
END;
GO

EXEC SP_CriarPedido 'Saiu para a entrega',3;

SELECT * FROM Pedido;
-------------------------------------------------------------------

CREATE PROCEDURE SP_AddItemPedido
@IdPedido INT,
@IdProduto INT,
@QntItem INT,
@SubTotal DECIMAL(10,2)
AS
BEGIN
SET NOCOUNT ON;
INSERT INTO ItemPedido (IdPedido,IdProduto,Quantidade,Subtotal)
VALUES (@IdPedido,@IdProduto,@QntItem,@SubTotal);
END;
GO


-------------------------------------------------------------------
CREATE PROCEDURE SP_AtualizarStatusPedido
@StatusPedido VARCHAR (50),
@IdPedido INT
AS
BEGIN
SET NOCOUNT ON;
UPDATE Pedido SET StatusPedido = @StatusPedido WHERE IdPedido = @IdPedido;
END;
GO

EXEC SP_AtualizarStatusPedido 'Entregue',3;

SELECT * FROM Pedido;

-- ======================================================
--				CRIAÇÃO DE VIEWS
-- ======================================================

CREATE VIEW VW_DadosPedido
AS
SELECT
C.Nome AS Cliente,
C.Telefone AS Contato,
P.IdPedido AS [Numero do Pedido],
P.ValorTotal AS [Valor do Pedido],
P.DataPedido AS [Data do Pedido],
Prod.Nome AS Produto,
I.Quantidade,
I.Subtotal
FROM Pedido P
INNER JOIN Cliente C ON P.IdCliente = C.IdCliente
INNER JOIN ItemPedido I ON P.IdPedido = I.IdPedido
INNER JOIN Produto Prod ON I.IdProduto = Prod.IdProduto;

-- ======================================================
--				ATUALIZANDO A VIEW
-- ======================================================

ALTER VIEW VW_DadosPedido
AS
SELECT
    C.Nome AS Cliente,
    C.Telefone AS Contato,
    P.IdPedido AS [Numero do Pedido],
    
    -- Soma dos subtotais do pedido
    SUM(I.Subtotal) OVER(PARTITION BY P.IdPedido) AS [Valor Total Pedido],

    P.DataPedido AS [Data do Pedido],
    Prod.Nome AS Produto,
    I.Quantidade,
    I.Subtotal AS [Subtotal Item]

FROM Pedido P
INNER JOIN Cliente C 
    ON P.IdCliente = C.IdCliente

INNER JOIN ItemPedido I 
    ON P.IdPedido = I.IdPedido

INNER JOIN Produto Prod 
    ON I.IdProduto = Prod.IdProduto;
GO

SELECT * FROM VW_DadosPedido;

-- ======================================================
--				SELECTS
-- ======================================================

SELECT* FROM Pedido
WHERE StatusPedido = 'Entregue';
-----------------------------
SELECT
C.Nome AS Cliente,
C.Telefone AS Contato,
P.IdPedido AS [Numero do Pedido],
P.ValorTotal AS [Valor do Pedido],
P.DataPedido AS [Data do Pedido],
Prod.Nome AS Produto,
I.Quantidade,
I.Subtotal
FROM Pedido P
INNER JOIN Cliente C ON P.IdCliente = C.IdCliente
INNER JOIN ItemPedido I ON P.IdPedido = I.IdPedido
INNER JOIN Produto Prod ON I.IdProduto = Prod.IdProduto
WHERE C.Nome = 'Gabrieli';

