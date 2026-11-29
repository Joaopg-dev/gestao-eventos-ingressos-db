DROP DATABASE IF EXISTS plataforma_eventos;

CREATE DATABASE plataforma_eventos
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE plataforma_eventos;

CREATE TABLE organizador (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    nome_exibicao   VARCHAR(100) NOT NULL,
    tipo_pessoa     VARCHAR(10)  NOT NULL DEFAULT 'PF',
    email           VARCHAR(254) NOT NULL UNIQUE,
    CONSTRAINT ck_organizador_tipo_pessoa
        CHECK (tipo_pessoa IN ('PF', 'PJ'))
);

CREATE TABLE organizador_pf (
    id   INT      PRIMARY KEY,
    cpf  CHAR(11) NOT NULL UNIQUE,
    CONSTRAINT ck_organizador_pf_cpf
        CHECK (cpf REGEXP '^[0-9]{11}$'),
    CONSTRAINT fk_organizador_pf_organizador
        FOREIGN KEY (id)
        REFERENCES organizador (id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE organizador_pj (
    id             INT          PRIMARY KEY,
    cnpj           CHAR(14)     NOT NULL UNIQUE,
    razao_social   VARCHAR(150) NOT NULL,
    nome_fantasia  VARCHAR(100),
    CONSTRAINT ck_organizador_pj_cnpj
        CHECK (cnpj REGEXP '^[0-9]{14}$'),
    CONSTRAINT fk_organizador_pj_organizador
        FOREIGN KEY (id)
        REFERENCES organizador (id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE endereco (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    cep          CHAR(8)      NOT NULL,
    logradouro   VARCHAR(150) NOT NULL,
    numero       VARCHAR(10),
    complemento  VARCHAR(50),
    bairro       VARCHAR(80)  NOT NULL,
    cidade       VARCHAR(80)  NOT NULL,
    uf           CHAR(2)      NOT NULL,
    CONSTRAINT ck_endereco_cep
        CHECK (cep REGEXP '^[0-9]{8}$')
);

CREATE TABLE participante (
    id               INT AUTO_INCREMENT PRIMARY KEY,
    nome             VARCHAR(100) NOT NULL,
    cpf              CHAR(11)     NOT NULL UNIQUE,
    email            VARCHAR(254) NOT NULL UNIQUE,
    CONSTRAINT ck_participante_cpf
        CHECK (cpf REGEXP '^[0-9]{11}$')
);

CREATE TABLE local (
    id                 INT AUTO_INCREMENT PRIMARY KEY,
    endereco_id        INT          NOT NULL,
    nome               VARCHAR(100) NOT NULL,
    capacidade         INT          NOT NULL,
    CONSTRAINT ck_local_capacidade
        CHECK (capacidade > 0),
    CONSTRAINT fk_local_endereco
        FOREIGN KEY (endereco_id)
        REFERENCES endereco (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE evento (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    organizador_id  INT          NOT NULL,
    local_id        INT          NOT NULL,
    titulo          VARCHAR(100) NOT NULL,
    descricao       TEXT,
    categoria       VARCHAR(50)  NOT NULL,
    data_inicio     DATETIME     NOT NULL,
    data_termino    DATETIME     NOT NULL,
    status          VARCHAR(20)  NOT NULL DEFAULT 'Agendado',
    CONSTRAINT ck_evento_datas
        CHECK (data_termino > data_inicio),
    CONSTRAINT ck_evento_status
        CHECK (status IN ('Agendado', 'Em Andamento', 'Encerrado', 'Cancelado')),
    CONSTRAINT ck_evento_categoria
        CHECK (categoria IN ('Show', 'Workshop', 'Palestra', 'Esporte', 'Teatro', 'Outro')),
    CONSTRAINT fk_evento_organizador
        FOREIGN KEY (organizador_id)
        REFERENCES organizador (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_evento_local
        FOREIGN KEY (local_id)
        REFERENCES local (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE lote (
    id                 INT AUTO_INCREMENT PRIMARY KEY,
    evento_id          INT           NOT NULL,
    descricao          VARCHAR(100)  NOT NULL,
    preco_unitario     DECIMAL(10,2) NOT NULL,
    qtd_total          INT           NOT NULL,
    qtd_disponivel     INT           NOT NULL,
    validade_inicio    DATETIME      NOT NULL,
    validade_fim       DATETIME      NOT NULL,
    CONSTRAINT ck_lote_preco
        CHECK (preco_unitario >= 0),
    CONSTRAINT ck_lote_qtd_total
        CHECK (qtd_total > 0),
    CONSTRAINT ck_lote_qtd_disponivel
        CHECK (qtd_disponivel BETWEEN 0 AND qtd_total),
    CONSTRAINT ck_lote_periodo_venda
        CHECK (validade_fim > validade_inicio),
    CONSTRAINT fk_lote_evento
        FOREIGN KEY (evento_id)
        REFERENCES evento (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE log_alteracao_preco (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    lote_id         INT           NOT NULL,
    preco_anterior  DECIMAL(10,2) NOT NULL,
    preco_novo      DECIMAL(10,2) NOT NULL,
    alterado_por    VARCHAR(100)  NOT NULL,
    data_alteracao  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_log_lote
        FOREIGN KEY (lote_id)
        REFERENCES lote (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE pedido (
    id               INT AUTO_INCREMENT PRIMARY KEY,
    participante_id  INT           NOT NULL,
    status           VARCHAR(20)   NOT NULL DEFAULT 'Pendente',
    valor_total      DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    taxa_servico     DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    data_pedido      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_pedido_status
        CHECK (status IN ('Pendente', 'Pago', 'Cancelado', 'Estornado')),
    CONSTRAINT ck_pedido_valores
        CHECK (valor_total >= 0 AND taxa_servico >= 0),
    CONSTRAINT fk_pedido_participante
        FOREIGN KEY (participante_id)
        REFERENCES participante (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE item_pedido (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    pedido_id       INT           NOT NULL,
    lote_id         INT           NOT NULL,
    quantidade      INT           NOT NULL,
    preco_unitario  DECIMAL(10,2) NOT NULL,
    CONSTRAINT ck_item_quantidade
        CHECK (quantidade > 0),
    CONSTRAINT ck_item_preco
        CHECK (preco_unitario >= 0),
    CONSTRAINT fk_item_pedido
        FOREIGN KEY (pedido_id)
        REFERENCES pedido (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_item_lote
        FOREIGN KEY (lote_id)
        REFERENCES lote (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE pagamento (
    id                INT AUTO_INCREMENT PRIMARY KEY,
    pedido_id         INT           NOT NULL UNIQUE,
    metodo            VARCHAR(30)   NOT NULL,
    valor             DECIMAL(10,2) NOT NULL,
    data_pagamento    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_pagamento_metodo
        CHECK (metodo IN ('PIX', 'Cartão de Crédito', 'Boleto')),
    CONSTRAINT ck_pagamento_valor
        CHECK (valor >= 0),
    CONSTRAINT fk_pagamento_pedido
        FOREIGN KEY (pedido_id)
        REFERENCES pedido (id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE INDEX idx_evento_data_status ON evento (data_inicio, status);
CREATE INDEX idx_pedido_status_data ON pedido (status, data_pedido);
CREATE INDEX idx_participante_nome ON participante (nome);