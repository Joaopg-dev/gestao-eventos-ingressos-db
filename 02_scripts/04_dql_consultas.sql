USE plataforma_eventos;

-- CONSULTA 1: INNER JOIN com 3 ou mais tabelas

SELECT pe.id                           AS pedido_id,
       pa.nome                         AS participante,
       e.titulo                        AS evento,
       loc.nome                        AS local,
       l.descricao                     AS lote,
       i.quantidade,
       i.preco_unitario,
       i.quantidade * i.preco_unitario AS subtotal,
       pe.data_pedido
FROM participante pa
INNER JOIN pedido pe
    ON pe.participante_id = pa.id
INNER JOIN item_pedido i
    ON i.pedido_id = pe.id
INNER JOIN lote l
    ON l.id = i.lote_id
INNER JOIN evento e
    ON e.id = l.evento_id
INNER JOIN local loc
    ON loc.id = e.local_id
WHERE pe.status = 'Pago'
ORDER BY pe.data_pedido, pe.id;

-- CONSULTA 2: LEFT JOIN para registros sem correspondência

SELECT e.id            AS evento_id,
       e.titulo,
       e.categoria,
       e.data_inicio,
       e.status,
       o.nome_exibicao AS organizador
FROM evento e
INNER JOIN organizador o
    ON o.id = e.organizador_id
LEFT JOIN lote l
    ON l.evento_id = e.id
LEFT JOIN (
    item_pedido i
    INNER JOIN pedido p
        ON p.id = i.pedido_id
        AND p.status = 'Pago'
)
    ON i.lote_id = l.id
GROUP BY e.id, e.titulo, e.categoria, e.data_inicio, e.status, o.nome_exibicao
HAVING COUNT(i.id) = 0
ORDER BY e.data_inicio;

-- Variação da consulta 2: participantes cadastrados que nunca fizeram pedido
SELECT pa.id AS participante_id,
       pa.nome,
       pa.email
FROM participante pa
LEFT JOIN pedido pe
    ON pe.participante_id = pa.id
WHERE pe.id IS NULL;

-- CONSULTA 3: Agregação (COUNT, SUM, AVG) com GROUP BY

SELECT e.categoria,
       COUNT(DISTINCT p.id)                  AS qtd_pedidos_pagos,
       SUM(i.quantidade)                     AS ingressos_vendidos,
       SUM(i.quantidade * i.preco_unitario)  AS receita_bruta,
       ROUND(
           SUM(i.quantidade * i.preco_unitario) / SUM(i.quantidade),
           2
       )                                     AS ticket_medio_ingresso,
       ROUND(AVG(i.preco_unitario), 2)       AS preco_medio_lotes_vendidos
FROM evento e
INNER JOIN lote l
    ON l.evento_id = e.id
INNER JOIN item_pedido i
    ON i.lote_id = l.id
INNER JOIN pedido p
    ON p.id = i.pedido_id
WHERE p.status = 'Pago'
GROUP BY e.categoria
ORDER BY receita_bruta DESC;

-- CONSULTA 4: ORDER BY + filtro de datas + Function

SELECT e.id                                            AS evento_id,
       e.titulo,
       e.categoria,
       DATE_FORMAT(e.data_inicio, '%d/%m/%Y %H:%i')    AS inicio,
       loc.nome                                        AS local,
       loc.capacidade,
       fn_lotacao_percentual_evento(e.id)              AS lotacao_percentual,
       MIN(l.preco_unitario)                           AS menor_preco,
       fn_calcular_taxa_servico(MIN(l.preco_unitario)) AS taxa_menor_preco
FROM evento e
INNER JOIN local loc
    ON loc.id = e.local_id
INNER JOIN lote l
    ON l.evento_id = e.id
WHERE e.data_inicio >= '2026-12-01 00:00:00'
    AND e.data_inicio < '2027-03-01 00:00:00'
    AND e.status <> 'Cancelado'
GROUP BY e.id, e.titulo, e.categoria, e.data_inicio, loc.nome, loc.capacidade
ORDER BY e.data_inicio ASC;

-- CONSULTA 5: Agregação com HAVING e subconsulta

SELECT pa.nome,
       pa.email,
       COUNT(pe.id)        AS qtd_pedidos_pagos,
       SUM(pe.valor_total) AS total_gasto_ingressos
FROM participante pa
INNER JOIN pedido pe
    ON pe.participante_id = pa.id
WHERE pe.status = 'Pago'
GROUP BY pa.id, pa.nome, pa.email
HAVING SUM(pe.valor_total) > (
    SELECT AVG(valor_total)
    FROM pedido
    WHERE status = 'Pago'
)
ORDER BY total_gasto_ingressos DESC;

-- Uso das Views

SELECT * FROM vw_resumo_financeiro_eventos ORDER BY receita_bruta DESC;
SELECT * FROM vw_detalhe_ingressos_participante ORDER BY participante, data_pedido;