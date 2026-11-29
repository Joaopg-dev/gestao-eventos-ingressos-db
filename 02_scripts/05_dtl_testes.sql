USE plataforma_eventos;
SET SQL_SAFE_UPDATES = 0;
SET autocommit = 1;

-- TESTE 1 - Compra completa com COMMIT

SELECT id_lote, descricao, qtd_disponivel FROM lote WHERE id_lote IN (8, 12);

START TRANSACTION;

    INSERT INTO pedido (id_participante) VALUES (4);   
    SET @pedido_teste1 = LAST_INSERT_ID();

    CALL sp_registrar_item_pedido(@pedido_teste1, 8, 2);   
    CALL sp_registrar_item_pedido(@pedido_teste1, 12, 1);  

    UPDATE pedido SET status = 'Pago' WHERE id_pedido = @pedido_teste1;

    INSERT INTO pagamento (id_pedido, metodo, data_confirmacao, valor_liquidado)
    SELECT id_pedido, 'PIX', NOW(), valor_total
      FROM pedido
     WHERE id_pedido = @pedido_teste1;

COMMIT;

SELECT id_lote, descricao, qtd_disponivel FROM lote WHERE id_lote IN (8, 12);
SELECT * FROM pedido     WHERE id_pedido = @pedido_teste1;
SELECT * FROM item_pedido WHERE id_pedido = @pedido_teste1;
SELECT * FROM pagamento  WHERE id_pedido = @pedido_teste1;

-- TESTE 2 - Trigger de auditoria de preço (trg_auditoria_preco_lote)

SELECT id_lote, descricao, preco_unitario FROM lote WHERE id_lote = 10;

UPDATE lote SET preco_unitario = 165.00 WHERE id_lote = 10;

SELECT * FROM log_alteracao_preco ORDER BY id_log DESC;

UPDATE lote SET qtd_disponivel = qtd_disponivel - 1 WHERE id_lote = 10;
UPDATE lote SET qtd_disponivel = qtd_disponivel + 1 WHERE id_lote = 10;
SELECT COUNT(*) AS registros_no_log FROM log_alteracao_preco;


-- TESTE 3 - ROLLBACK: tudo o que foi feito dentro da transação é desfeito

SELECT id_lote, preco_unitario, qtd_disponivel FROM lote WHERE id_lote = 9;
SELECT COUNT(*) AS registros_no_log_antes FROM log_alteracao_preco;

START TRANSACTION;

    INSERT INTO pedido (id_participante) VALUES (7);
    SET @pedido_teste3 = LAST_INSERT_ID();
    CALL sp_registrar_item_pedido(@pedido_teste3, 9, 3);
    UPDATE lote SET preco_unitario = 999.00 WHERE id_lote = 9;

    SELECT id_lote, preco_unitario, qtd_disponivel FROM lote WHERE id_lote = 9;

ROLLBACK;

SELECT id_lote, preco_unitario, qtd_disponivel FROM lote WHERE id_lote = 9;
SELECT COUNT(*) AS registros_no_log_depois FROM log_alteracao_preco;
SELECT COUNT(*) AS pedido_existe FROM pedido WHERE id_pedido = @pedido_teste3;


-- TESTE 4 - SAVEPOINT: desfaz só parte da transação

START TRANSACTION;

    INSERT INTO pedido (id_participante) VALUES (8);
    SET @pedido_teste4 = LAST_INSERT_ID();
    CALL sp_registrar_item_pedido(@pedido_teste4, 8, 1);    

    SAVEPOINT antes_do_vip;

    CALL sp_registrar_item_pedido(@pedido_teste4, 12, 2);   

    ROLLBACK TO SAVEPOINT antes_do_vip;

    UPDATE pedido
       SET valor_total  = (SELECT SUM(quantidade * preco_unitario)
                             FROM item_pedido WHERE id_pedido = @pedido_teste4),
           taxa_servico = fn_calcular_taxa_servico(
                            (SELECT SUM(quantidade * preco_unitario)
                               FROM item_pedido WHERE id_pedido = @pedido_teste4))
     WHERE id_pedido = @pedido_teste4;

COMMIT;

SELECT * FROM pedido      WHERE id_pedido = @pedido_teste4;
SELECT * FROM item_pedido WHERE id_pedido = @pedido_teste4;


-- TESTE 5 - sp_cancelar_pedido devolve os ingressos ao estoque

SELECT id_pedido, status FROM pedido WHERE id_pedido = 15;
SELECT id_lote, qtd_disponivel FROM lote WHERE id_lote = 10;

CALL sp_cancelar_pedido(15);

SELECT id_pedido, status FROM pedido WHERE id_pedido = 15;          
SELECT id_lote, qtd_disponivel FROM lote WHERE id_lote = 10;      

-- TESTE 6 - Relatórios atualizados pelas Views e Functions

SELECT * FROM vw_resumo_financeiro_eventos ORDER BY receita_bruta DESC;
SELECT id_evento, titulo, fn_lotacao_percentual_evento(id_evento) AS lotacao_pct
  FROM evento ORDER BY lotacao_pct DESC;

-- TESTE 7 - Validações que DEVEM gerar erro
-- Pedido pendente para os testes de erro:

INSERT INTO pedido (id_participante) VALUES (3);
SET @pedido_erro = LAST_INSERT_ID();

-- a) Lote fora do prazo de venda (lote 16: venda encerrada em 17/10/2026)
-- CALL sp_registrar_item_pedido(@pedido_erro, 16, 1);

-- b) Quantidade maior que o estoque (lote 20 tem 25 ingressos)
-- CALL sp_registrar_item_pedido(@pedido_erro, 20, 100);

-- c) Quantidade inválida
-- CALL sp_registrar_item_pedido(@pedido_erro, 20, 0);

-- d) Incluir item em pedido que não está Pendente (pedido 1 está Pago)
-- CALL sp_registrar_item_pedido(1, 20, 1);

-- e) Cancelar pedido já cancelado (pedido 10)
-- CALL sp_cancelar_pedido(10);

-- f) Lote que estoura a capacidade do local (evento 2: local com 120
--    lugares e 110 já distribuídos em lotes)
-- INSERT INTO lote (id_evento, descricao, preco_unitario, qtd_total, qtd_disponivel, data_inicio_venda, data_fim_venda)
-- VALUES (2, 'Lote Extra', 200.00, 50, 50, '2026-11-01', '2026-12-04');

-- g) Preço negativo (CHECK chk_lote_preco)
-- UPDATE lote SET preco_unitario = -5.00 WHERE id_lote = 1;

-- h) Data de término antes do início (CHECK chk_evento_datas)
-- UPDATE evento SET data_fim = '2026-12-01 00:00:00' WHERE id_evento = 1;
