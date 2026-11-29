USE plataforma_eventos;

DROP VIEW      IF EXISTS vw_resumo_financeiro_eventos;
DROP VIEW      IF EXISTS vw_detalhe_ingressos_participante;
DROP FUNCTION  IF EXISTS fn_calcular_taxa_servico;
DROP FUNCTION  IF EXISTS fn_lotacao_percentual_evento;
DROP PROCEDURE IF EXISTS sp_registrar_item_pedido;
DROP PROCEDURE IF EXISTS sp_cancelar_pedido;
DROP TRIGGER   IF EXISTS trg_atualizar_estoque_apos_venda;
DROP TRIGGER   IF EXISTS trg_auditoria_preco_lote;
DROP TRIGGER   IF EXISTS trg_validar_capacidade_lote_insert;
DROP TRIGGER   IF EXISTS trg_validar_capacidade_lote_update;

DELIMITER $$

CREATE FUNCTION fn_calcular_taxa_servico(p_valor_base DECIMAL(10,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
NO SQL
BEGIN
    IF p_valor_base IS NULL OR p_valor_base <= 0 THEN
        RETURN 0.00;
    END IF;

    IF p_valor_base <= 200.00 THEN
        RETURN ROUND(p_valor_base * 0.10, 2);
    END IF;

    RETURN ROUND(p_valor_base * 0.08, 2);
END$$

CREATE FUNCTION fn_lotacao_percentual_evento(p_evento_id INT)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE v_capacidade INT DEFAULT NULL;
    DECLARE v_vendidos   INT DEFAULT 0;

    SELECT loc.capacidade
    INTO v_capacidade
    FROM evento e
    JOIN local loc
        ON loc.id = e.local_id
    WHERE e.id = p_evento_id;

    IF v_capacidade IS NULL THEN
        RETURN NULL;
    END IF;

    SELECT COALESCE(SUM(i.quantidade), 0)
    INTO v_vendidos
    FROM lote l
    JOIN item_pedido i
        ON i.lote_id = l.id
    JOIN pedido p
        ON p.id = i.pedido_id
    WHERE l.evento_id = p_evento_id
        AND p.status = 'Pago';

    RETURN ROUND(v_vendidos * 100.0 / v_capacidade, 2);
END$$

CREATE TRIGGER trg_atualizar_estoque_apos_venda
AFTER INSERT ON item_pedido
FOR EACH ROW
BEGIN
    UPDATE lote
    SET qtd_disponivel = qtd_disponivel - NEW.quantidade
    WHERE id = NEW.lote_id;
END$$

CREATE TRIGGER trg_auditoria_preco_lote
AFTER UPDATE ON lote
FOR EACH ROW
BEGIN
    IF NOT (OLD.preco_unitario <=> NEW.preco_unitario) THEN
        INSERT INTO log_alteracao_preco
            (lote_id, preco_anterior, preco_novo, alterado_por, data_alteracao)
        VALUES
            (NEW.id, OLD.preco_unitario, NEW.preco_unitario, USER(), NOW());
    END IF;
END$$

CREATE TRIGGER trg_validar_capacidade_lote_insert
BEFORE INSERT ON lote
FOR EACH ROW
BEGIN
    DECLARE v_capacidade INT;
    DECLARE v_soma_lotes INT;

    SELECT loc.capacidade
    INTO v_capacidade
    FROM evento e
    JOIN local loc
        ON loc.id = e.local_id
    WHERE e.id = NEW.evento_id;

    SELECT COALESCE(SUM(qtd_total), 0)
    INTO v_soma_lotes
    FROM lote
    WHERE evento_id = NEW.evento_id;

    IF v_soma_lotes + NEW.qtd_total > v_capacidade THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A soma dos lotes ultrapassa a capacidade máxima do local do evento.';
    END IF;
END$$

CREATE TRIGGER trg_validar_capacidade_lote_update
BEFORE UPDATE ON lote
FOR EACH ROW
BEGIN
    DECLARE v_capacidade  INT;
    DECLARE v_soma_outros INT;

    IF NEW.qtd_total <> OLD.qtd_total OR NEW.evento_id <> OLD.evento_id THEN
        SELECT loc.capacidade
        INTO v_capacidade
        FROM evento e
        JOIN local loc
            ON loc.id = e.local_id
        WHERE e.id = NEW.evento_id;

        SELECT COALESCE(SUM(qtd_total), 0)
        INTO v_soma_outros
        FROM lote
        WHERE evento_id = NEW.evento_id
            AND id <> NEW.id;

        IF v_soma_outros + NEW.qtd_total > v_capacidade THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'A soma dos lotes ultrapassa a capacidade máxima do local do evento.';
        END IF;
    END IF;
END$$

CREATE PROCEDURE sp_registrar_item_pedido(
    IN p_pedido_id  INT,
    IN p_lote_id    INT,
    IN p_quantidade INT
)
BEGIN
    DECLARE v_status_pedido   VARCHAR(20) DEFAULT NULL;
    DECLARE v_status_evento   VARCHAR(20) DEFAULT NULL;
    DECLARE v_preco           DECIMAL(10,2);
    DECLARE v_disponivel      INT;
    DECLARE v_validade_inicio DATETIME;
    DECLARE v_validade_fim    DATETIME;
    DECLARE v_total           DECIMAL(10,2);
    DECLARE v_msg             VARCHAR(255);

    IF p_quantidade IS NULL OR p_quantidade <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A quantidade deve ser maior que zero.';
    END IF;

    SELECT status
    INTO v_status_pedido
    FROM pedido
    WHERE id = p_pedido_id;

    IF v_status_pedido IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Pedido não encontrado.';
    END IF;

    IF v_status_pedido <> 'Pendente' THEN
        SET v_msg = CONCAT('Só é possível incluir itens em pedidos Pendentes. Status atual: ', v_status_pedido, '.');
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = v_msg;
    END IF;

    SELECT l.preco_unitario, l.qtd_disponivel, l.validade_inicio, l.validade_fim, e.status
    INTO v_preco, v_disponivel, v_validade_inicio, v_validade_fim, v_status_evento
    FROM lote l
    JOIN evento e
        ON e.id = l.evento_id
    WHERE l.id = p_lote_id
    FOR UPDATE;

    IF v_status_evento IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Lote não encontrado.';
    END IF;

    IF v_status_evento IN ('Cancelado', 'Encerrado') THEN
        SET v_msg = CONCAT('O evento deste lote está ', v_status_evento, '.');
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = v_msg;
    END IF;

    IF NOW() NOT BETWEEN v_validade_inicio AND v_validade_fim THEN
        SET v_msg = CONCAT(
            'Lote fora do prazo de venda (',
            DATE_FORMAT(v_validade_inicio, '%d/%m/%Y %H:%i'), ' a ',
            DATE_FORMAT(v_validade_fim, '%d/%m/%Y %H:%i'), ').'
        );
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = v_msg;
    END IF;

    IF v_disponivel < p_quantidade THEN
        SET v_msg = CONCAT(
            'Quantidade indisponível. Restam ', v_disponivel,
            ' ingresso(s) neste lote.'
        );
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = v_msg;
    END IF;

    INSERT INTO item_pedido
        (pedido_id, lote_id, quantidade, preco_unitario)
    VALUES
        (p_pedido_id, p_lote_id, p_quantidade, v_preco);

    SELECT COALESCE(SUM(quantidade * preco_unitario), 0)
    INTO v_total
    FROM item_pedido
    WHERE pedido_id = p_pedido_id;

    UPDATE pedido
    SET valor_total  = v_total,
        taxa_servico = fn_calcular_taxa_servico(v_total)
    WHERE id = p_pedido_id;
END$$

CREATE PROCEDURE sp_cancelar_pedido(IN p_pedido_id INT)
BEGIN
    DECLARE v_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_msg    VARCHAR(255);

    SELECT status
    INTO v_status
    FROM pedido
    WHERE id = p_pedido_id
    FOR UPDATE;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Pedido não encontrado.';
    END IF;

    IF v_status NOT IN ('Pendente', 'Pago') THEN
        SET v_msg = CONCAT('O pedido não pode ser cancelado. Status atual: ', v_status, '.');
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = v_msg;
    END IF;

    UPDATE lote l
    JOIN (
        SELECT lote_id, SUM(quantidade) AS qtd
        FROM item_pedido
        WHERE pedido_id = p_pedido_id
        GROUP BY lote_id
    ) devolvidos
        ON devolvidos.lote_id = l.id
    SET l.qtd_disponivel = l.qtd_disponivel + devolvidos.qtd;

    UPDATE pedido
    SET status = 'Cancelado'
    WHERE id = p_pedido_id;
END$$

DELIMITER ;

CREATE VIEW vw_resumo_financeiro_eventos AS
SELECT e.id                                                        AS evento_id,
       e.titulo                                                    AS evento,
       e.data_inicio,
       e.status                                                    AS status_evento,
       o.nome_exibicao                                             AS organizador,
       COALESCE(SUM(i.quantidade), 0)                              AS total_ingressos_vendidos,
       ROUND(COALESCE(SUM(i.quantidade * i.preco_unitario), 0), 2) AS receita_bruta,
       ROUND(COALESCE(SUM(
           i.quantidade * i.preco_unitario
           - i.quantidade * i.preco_unitario * p.taxa_servico / NULLIF(p.valor_total, 0)
       ), 0), 2)                                                   AS receita_liquida
FROM evento e
JOIN organizador o
    ON o.id = e.organizador_id
LEFT JOIN lote l
    ON l.evento_id = e.id
LEFT JOIN (
    item_pedido i
    JOIN pedido p
        ON p.id = i.pedido_id
        AND p.status = 'Pago'
)
    ON i.lote_id = l.id
GROUP BY e.id, e.titulo, e.data_inicio, e.status, o.nome_exibicao;

CREATE VIEW vw_detalhe_ingressos_participante AS
SELECT pa.id                             AS participante_id,
       pa.nome                           AS participante,
       pa.cpf,
       pa.email,
       pe.id                             AS pedido_id,
       pe.data_pedido,
       pe.status                         AS status_pedido,
       e.titulo                          AS evento,
       e.data_inicio                     AS data_evento,
       loc.nome                          AS local,
       l.descricao                       AS lote,
       i.quantidade,
       i.preco_unitario,
       i.quantidade * i.preco_unitario   AS subtotal
FROM participante pa
JOIN pedido pe
    ON pe.participante_id = pa.id
JOIN item_pedido i
    ON i.pedido_id = pe.id
JOIN lote l
    ON l.id = i.lote_id
JOIN evento e
    ON e.id = l.evento_id
JOIN local loc
    ON loc.id = e.local_id;