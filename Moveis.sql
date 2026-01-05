-- DDL SCRIPT PARA O BANCO DE DADOS E-COMMERCE (MySQL)

-- 1. CRIAÇÃO DO BANCO DE DADOS
CREATE DATABASE IF NOT EXISTS ecommerce_db;
USE ecommerce_db;

---
-- 2. CRIAÇÃO DAS TABELAS INDEPENDENTES
---

-- Tabela: CLIENTE
CREATE TABLE CLIENTE (
    id_cliente INT PRIMARY KEY AUTO_INCREMENT,
    Nome_cliente VARCHAR(100) NOT NULL,
    sobrenome VARCHAR(100),
    telefone VARCHAR(15),
    data_nasc DATE,
    senha VARCHAR(255) NOT NULL
);

-- Tabela: CATEGORIA
CREATE TABLE CATEGORIA (
    id_categoria INT PRIMARY KEY AUTO_INCREMENT,
    nomeCategoria VARCHAR(100) NOT NULL,
    descricao VARCHAR(255),
    estilo VARCHAR(50)
);

-- Tabela: MARCA
CREATE TABLE MARCA (
    id_marca INT PRIMARY KEY AUTO_INCREMENT,
    nomeMarca VARCHAR(100) NOT NULL,
    descr VARCHAR(255)
);

-- Tabela: FORNECEDOR
CREATE TABLE FORNECEDOR (
    id_fornecedor INT PRIMARY KEY AUTO_INCREMENT,
    nomeFantasia VARCHAR(150) NOT NULL,
    telefone VARCHAR(15),
    email VARCHAR(100)
);

-- Tabela: MÉTODO_PAG
CREATE TABLE METODO_PAG (
    id_metodopag INT PRIMARY KEY AUTO_INCREMENT,
    descricao VARCHAR(100) NOT NULL
);

-- Tabela: PRODUTO (Base para muitos relacionamentos N:M)
CREATE TABLE PRODUTO (
    id_produto INT PRIMARY KEY AUTO_INCREMENT,
    dimensao VARCHAR(50),
    peso DECIMAL(6, 2),
    material VARCHAR(100),
    marca_fornecedor VARCHAR(100), -- Manter por estar no DER
    data_cad DATE,
    estoque INT NOT NULL,
    preco DECIMAL(10, 2) NOT NULL
);

---
-- 3. CRIAÇÃO DAS TABELAS COM CHAVES ESTRANGEIRAS
---

-- Tabela: PEDIDO (FK para CLIENTE)
CREATE TABLE PEDIDO (
    id_pedido INT PRIMARY KEY AUTO_INCREMENT,
    dataPedido DATETIME NOT NULL,
    status VARCHAR(50) NOT NULL,
    valorTotal DECIMAL(10, 2) NOT NULL,
    id_cliente INT NOT NULL,
    
    FOREIGN KEY (id_cliente) REFERENCES CLIENTE(id_cliente)
);

-- Tabela: ENDEREÇO (FK para CLIENTE)
CREATE TABLE ENDERECO (
    id_endereco INT PRIMARY KEY AUTO_INCREMENT,
    complemento VARCHAR(100),
    numero VARCHAR(10),
    bairro VARCHAR(100),
    cidade VARCHAR(100) NOT NULL,
    estado CHAR(2) NOT NULL,
    cep VARCHAR(10),
    id_cliente INT NOT NULL,
    
    FOREIGN KEY (id_cliente) REFERENCES CLIENTE(id_cliente)
);

-- Tabela: CONTA (FK para CLIENTE - Relacionamento 1:1, garantido por UNIQUE)
CREATE TABLE CONTA (
    id_conta INT PRIMARY KEY AUTO_INCREMENT,
    senha VARCHAR(255) NOT NULL,
    login VARCHAR(100) UNIQUE NOT NULL,
    ultimo_login DATETIME,
    role VARCHAR(50),
    id_cliente INT UNIQUE NOT NULL, 
    
    FOREIGN KEY (id_cliente) REFERENCES CLIENTE(id_cliente)
);

-- Tabela: ADM (FK para CONTA - Relacionamento 1:1, garantido por UNIQUE)
CREATE TABLE ADM (
    id_adm INT PRIMARY KEY AUTO_INCREMENT,
    Nivel_acesso VARCHAR(50),
    nome VARCHAR(100),
    email VARCHAR(100) UNIQUE NOT NULL,
    senha VARCHAR(255) NOT NULL,
    id_conta INT UNIQUE NOT NULL, 
    
    FOREIGN KEY (id_conta) REFERENCES CONTA(id_conta)
);

-- Tabela: SUBGATEGORIA (FK para CATEGORIA)
CREATE TABLE SUBGATEGORIA (
    id_subcategoria INT PRIMARY KEY AUTO_INCREMENT,
    nomeSub VARCHAR(100) NOT NULL,
    descricao VARCHAR(255),
    id_categoria INT NOT NULL,
    
    FOREIGN KEY (id_categoria) REFERENCES CATEGORIA(id_categoria)
);

-- Tabela: PAGAMENTO (FK para METODO_PAG e PEDIDO - 1:1 com PEDIDO)
CREATE TABLE PAGAMENTO (
    id_pagamento INT PRIMARY KEY AUTO_INCREMENT,
    valor DECIMAL(10, 2) NOT NULL,
    data_pag DATETIME NOT NULL,
    codFranquia VARCHAR(50),
    id_metodopag INT NOT NULL,
    id_pedido INT UNIQUE NOT NULL, 
    
    FOREIGN KEY (id_metodopag) REFERENCES METODO_PAG(id_metodopag),
    FOREIGN KEY (id_pedido) REFERENCES PEDIDO(id_pedido)
);

-- Tabela: ENTREGA (FK para PEDIDO e ENDEREÇO - 1:1 com PEDIDO)
CREATE TABLE ENTREGA (
    id_entrega INT PRIMARY KEY AUTO_INCREMENT,
    prazo DATE,
    frete DECIMAL(5, 2),
    cod_rastreio VARCHAR(50),
    id_pedido INT UNIQUE NOT NULL, 
    id_endereco INT NOT NULL,
    
    FOREIGN KEY (id_pedido) REFERENCES PEDIDO(id_pedido),
    FOREIGN KEY (id_endereco) REFERENCES ENDERECO(id_endereco)
);

---
-- 4. CRIAÇÃO DAS TABELAS N:M (JUNÇÃO) E ENTIDADES FRACAS
---

-- Tabela: ITEM_PEDIDO (N:M entre PEDIDO e PRODUTO)
CREATE TABLE ITEM_PEDIDO (
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL,
    preco_uni DECIMAL(10, 2) NOT NULL,
    subtotal DECIMAL(10, 2) NOT NULL,
    
    PRIMARY KEY (id_pedido, id_produto),
    FOREIGN KEY (id_pedido) REFERENCES PEDIDO(id_pedido),
    FOREIGN KEY (id_produto) REFERENCES PRODUTO(id_produto)
);

-- Tabela: AVALIAÇÃO (N:M entre CLIENTE e PRODUTO)
CREATE TABLE AVALIACAO (
    id_cliente INT NOT NULL,
    id_produto INT NOT NULL,
    nota_avaliacao DECIMAL(2, 1),
    comentario TEXT,
    
    PRIMARY KEY (id_cliente, id_produto),
    FOREIGN KEY (id_cliente) REFERENCES CLIENTE(id_cliente),
    FOREIGN KEY (id_produto) REFERENCES PRODUTO(id_produto)
);

-- Tabela: PRODUTO_SUBGATEGORIA (N:M entre PRODUTO e SUBGATEGORIA)
CREATE TABLE PRODUTO_SUBGATEGORIA (
    id_produto INT NOT NULL,
    id_subcategoria INT NOT NULL,
    
    PRIMARY KEY (id_produto, id_subcategoria),
    FOREIGN KEY (id_produto) REFERENCES PRODUTO(id_produto),
    FOREIGN KEY (id_subcategoria) REFERENCES SUBGATEGORIA(id_subcategoria)
);

-- Tabela: PRODUTO_MARCA (N:M entre PRODUTO e MARCA)
CREATE TABLE PRODUTO_MARCA (
    id_produto INT NOT NULL,
    id_marca INT NOT NULL,
    
    PRIMARY KEY (id_produto, id_marca),
    FOREIGN KEY (id_produto) REFERENCES PRODUTO(id_produto),
    FOREIGN KEY (id_marca) REFERENCES MARCA(id_marca)
);

-- Tabela: PRODUTO_FORNECEDOR (N:M entre PRODUTO e FORNECEDOR)
CREATE TABLE PRODUTO_FORNECEDOR (
    id_produto INT NOT NULL,
    id_fornecedor INT NOT NULL,
    
    PRIMARY KEY (id_produto, id_fornecedor),
    FOREIGN KEY (id_produto) REFERENCES PRODUTO(id_produto),
    FOREIGN KEY (id_fornecedor) REFERENCES FORNECEDOR(id_fornecedor)
);