DROP DATABASE IF EXISTS plataforma_eventos;
CREATE DATABASE plataforma_eventos;

USE plataforma_eventos;


CREATE TABLE organizador (
    id_organizador  INT AUTO_INCREMENT PRIMARY KEY,
    nome_exibicao   VARCHAR(100) NOT NULL,
    tipo_pessoa     VARCHAR(10)  NOT NULL DEFAULT 'PF',
    email           VARCHAR(254) NOT NULL UNIQUE,
    CONSTRAINT chk_organizador_tipo_pessoa
        CHECK (tipo_pessoa IN ('PF', 'PJ'))
);

CREATE TABLE endereco (
    id_endereco  INT AUTO_INCREMENT PRIMARY KEY,
    cep          CHAR(8)      NOT NULL,
    logradouro   VARCHAR(150) NOT NULL,
    numero       VARCHAR(10)  NOT NULL,
    complemento  VARCHAR(50),
    bairro       VARCHAR(80)  NOT NULL,
    cidade       VARCHAR(80)  NOT NULL,
    uf           CHAR(2)      NOT NULL,
    CONSTRAINT chk_endereco_cep CHECK (cep REGEXP '^[0-9]{8}$')
);

CREATE TABLE participante (
    id_participante  INT AUTO_INCREMENT PRIMARY KEY,
    nome             VARCHAR(100) NOT NULL,
    cpf              CHAR(11)     NOT NULL UNIQUE,
    email            VARCHAR(254) NOT NULL UNIQUE,
    CONSTRAINT chk_participante_cpf CHECK (cpf REGEXP '^[0-9]{11}$')
);

-- Local do evento (1 endereço : 1 local; capacidade máxima de público)
CREATE TABLE local_evento (
    id_local           INT AUTO_INCREMENT PRIMARY KEY,
    id_endereco        INT          NOT NULL UNIQUE,
    nome               VARCHAR(100) NOT NULL,
    capacidade_maxima  INT          NOT NULL,
    CONSTRAINT chk_local_capacidade CHECK (capacidade_maxima > 0),
    CONSTRAINT fk_local_endereco
        FOREIGN KEY (id_endereco) REFERENCES endereco (id_endereco)
);

CREATE TABLE evento (
    id_evento       INT AUTO_INCREMENT PRIMARY KEY,
    id_organizador  INT          NOT NULL,
    id_local        INT          NOT NULL,
    titulo          VARCHAR(150) NOT NULL,
    descricao       TEXT,
    categoria       VARCHAR(20)  NOT NULL,
    data_inicio     DATETIME     NOT NULL,
    data_fim        DATETIME     NOT NULL,
    status          VARCHAR(20)  NOT NULL DEFAULT 'Agendado',
    CONSTRAINT chk_evento_datas
        CHECK (data_fim > data_inicio),
    CONSTRAINT chk_evento_status
        CHECK (status IN ('Agendado', 'Em Andamento', 'Encerrado', 'Cancelado')),
    CONSTRAINT chk_evento_categoria
        CHECK (categoria IN ('Show', 'Workshop', 'Palestra', 'Esporte', 'Teatro', 'Outro')),
    CONSTRAINT fk_evento_organizador
        FOREIGN KEY (id_organizador) REFERENCES organizador (id_organizador),
    CONSTRAINT fk_evento_local
        FOREIGN KEY (id_local) REFERENCES local_evento (id_local)
);

CREATE TABLE lote (
    id_lote            INT AUTO_INCREMENT PRIMARY KEY,
    id_evento          INT           NOT NULL,
    descricao          VARCHAR(100)  NOT NULL,
    preco_unitario     DECIMAL(10,2) NOT NULL,
    qtd_total          INT           NOT NULL,
    qtd_disponivel     INT           NOT NULL,
    data_inicio_venda  DATETIME      NOT NULL,
    data_fim_venda     DATETIME      NOT NULL,
    CONSTRAINT chk_lote_preco
        CHECK (preco_unitario >= 0),
    CONSTRAINT chk_lote_qtd_total
        CHECK (qtd_total > 0),
    CONSTRAINT chk_lote_qtd_disponivel
        CHECK (qtd_disponivel BETWEEN 0 AND qtd_total),
    CONSTRAINT chk_lote_periodo_venda
        CHECK (data_fim_venda > data_inicio_venda),
    CONSTRAINT fk_lote_evento
        FOREIGN KEY (id_evento) REFERENCES evento (id_evento)
);

CREATE TABLE log_alteracao_preco (
    id_log          INT AUTO_INCREMENT PRIMARY KEY,
    id_lote         INT           NOT NULL,
    preco_anterior  DECIMAL(10,2) NOT NULL,
    preco_novo      DECIMAL(10,2) NOT NULL,
    usuario         VARCHAR(100)  NOT NULL,
    data_alteracao  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_log_lote
        FOREIGN KEY (id_lote) REFERENCES lote (id_lote)
);

CREATE TABLE pedido (
    id_pedido        INT AUTO_INCREMENT PRIMARY KEY,
    id_participante  INT           NOT NULL,
    data_pedido      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status           VARCHAR(20)   NOT NULL DEFAULT 'Pendente',
    valor_total      DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    taxa_servico     DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT chk_pedido_status
        CHECK (status IN ('Pendente', 'Pago', 'Cancelado', 'Estornado')),
    CONSTRAINT chk_pedido_valores
        CHECK (valor_total >= 0 AND taxa_servico >= 0),
    CONSTRAINT fk_pedido_participante
        FOREIGN KEY (id_participante) REFERENCES participante (id_participante)
);

CREATE TABLE item_pedido (
    id_item         INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido       INT           NOT NULL,
    id_lote         INT           NOT NULL,
    quantidade      INT           NOT NULL,
    preco_unitario  DECIMAL(10,2) NOT NULL,
    CONSTRAINT chk_item_quantidade CHECK (quantidade > 0),
    CONSTRAINT chk_item_preco      CHECK (preco_unitario >= 0),
    CONSTRAINT fk_item_pedido
        FOREIGN KEY (id_pedido) REFERENCES pedido (id_pedido),
    CONSTRAINT fk_item_lote
        FOREIGN KEY (id_lote) REFERENCES lote (id_lote)
);

CREATE TABLE pagamento (
    id_pagamento      INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido         INT           NOT NULL UNIQUE,
    metodo            VARCHAR(20)   NOT NULL,
    data_confirmacao  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    valor_liquidado   DECIMAL(10,2) NOT NULL,
    CONSTRAINT chk_pagamento_metodo
        CHECK (metodo IN ('PIX', 'Cartão de Crédito', 'Boleto')),
    CONSTRAINT chk_pagamento_valor
        CHECK (valor_liquidado >= 0),
    CONSTRAINT fk_pagamento_pedido
        FOREIGN KEY (id_pedido) REFERENCES pedido (id_pedido)
);

CREATE INDEX idx_evento_data_status ON evento (data_inicio, status);
CREATE INDEX idx_pedido_status_data ON pedido (status, data_pedido);
CREATE INDEX idx_participante_nome ON participante (nome);
