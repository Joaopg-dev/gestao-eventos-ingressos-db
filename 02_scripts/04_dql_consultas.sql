

USE plataforma_eventos;


-- CONSULTA 1 - INNER JOIN com 3 ou mais tabelas

SELECT pe.id_pedido,
       pa.nome                         AS participante,
       e.titulo                        AS evento,
       le.nome                         AS local_evento,
       l.descricao                     AS lote,
       i.quantidade,
       i.preco_unitario,
       i.quantidade * i.preco_unitario AS subtotal,
       pe.data_pedido
  FROM participante pa
 INNER JOIN pedido pe       ON pe.id_participante = pa.id_participante
 INNER JOIN item_pedido i   ON i.id_pedido = pe.id_pedido
 INNER JOIN lote l          ON l.id_lote = i.id_lote
 INNER JOIN evento e        ON e.id_evento = l.id_evento
 INNER JOIN local_evento le ON le.id_local = e.id_local
 WHERE pe.status = 'Pago'
 ORDER BY pe.data_pedido, pe.id_pedido;


-- CONSULTA 2 - LEFT JOIN para registros sem correspondência

SELECT e.id_evento,
       e.titulo,
       e.categoria,
       e.data_inicio,
       e.status,
       o.nome_exibicao AS organizador
  FROM evento e
 INNER JOIN organizador o ON o.id_organizador = e.id_organizador
  LEFT JOIN lote l        ON l.id_evento = e.id_evento
  LEFT JOIN (item_pedido i
             INNER JOIN pedido p ON p.id_pedido = i.id_pedido
                                AND p.status = 'Pago')
         ON i.id_lote = l.id_lote
 GROUP BY e.id_evento, e.titulo, e.categoria, e.data_inicio, e.status, o.nome_exibicao
HAVING COUNT(i.id_item) = 0
 ORDER BY e.data_inicio;

-- Variação da consulta 2: participantes cadastrados que nunca fizeram pedido
SELECT pa.id_participante,
       pa.nome,
       pa.email
  FROM participante pa
  LEFT JOIN pedido pe ON pe.id_participante = pa.id_participante
 WHERE pe.id_pedido IS NULL;


-- CONSULTA 3 - Agregação (COUNT, SUM, AVG) com GROUP BY

SELECT e.categoria,
       COUNT(DISTINCT p.id_pedido)                     AS qtd_pedidos_pagos,
       SUM(i.quantidade)                               AS ingressos_vendidos,
       SUM(i.quantidade * i.preco_unitario)            AS receita_bruta,
       ROUND(SUM(i.quantidade * i.preco_unitario)
             / SUM(i.quantidade), 2)                   AS ticket_medio_ingresso,
       ROUND(AVG(i.preco_unitario), 2)                 AS preco_medio_lotes_vendidos
  FROM evento e
 INNER JOIN lote l        ON l.id_evento = e.id_evento
 INNER JOIN item_pedido i ON i.id_lote = l.id_lote
 INNER JOIN pedido p      ON p.id_pedido = i.id_pedido
 WHERE p.status = 'Pago'
 GROUP BY e.categoria
 ORDER BY receita_bruta DESC;


-- CONSULTA 4 - ORDER BY + filtro de datas + Function

SELECT e.id_evento,
       e.titulo,
       e.categoria,
       DATE_FORMAT(e.data_inicio, '%d/%m/%Y %H:%i')   AS inicio,
       le.nome                                        AS local_evento,
       le.capacidade_maxima,
       fn_lotacao_percentual_evento(e.id_evento)      AS lotacao_percentual,
       MIN(l.preco_unitario)                          AS menor_preco,
       fn_calcular_taxa_servico(MIN(l.preco_unitario)) AS taxa_menor_preco
  FROM evento e
 INNER JOIN local_evento le ON le.id_local = e.id_local
 INNER JOIN lote l          ON l.id_evento = e.id_evento
 WHERE e.data_inicio >= '2026-12-01 00:00:00'
   AND e.data_inicio <  '2027-03-01 00:00:00'
   AND e.status <> 'Cancelado'
 GROUP BY e.id_evento, e.titulo, e.categoria, e.data_inicio, le.nome, le.capacidade_maxima
 ORDER BY e.data_inicio ASC;

-- CONSULTA 5 - Agregação com HAVING e subconsulta

SELECT pa.nome,
       pa.email,
       COUNT(pe.id_pedido)  AS qtd_pedidos_pagos,
       SUM(pe.valor_total)  AS total_gasto_ingressos
  FROM participante pa
 INNER JOIN pedido pe ON pe.id_participante = pa.id_participante
 WHERE pe.status = 'Pago'
 GROUP BY pa.id_participante, pa.nome, pa.email
HAVING SUM(pe.valor_total) > (SELECT AVG(valor_total)
                                FROM pedido
                               WHERE status = 'Pago')
 ORDER BY total_gasto_ingressos DESC;


-- Uso das Views

SELECT * FROM vw_resumo_financeiro_eventos ORDER BY receita_bruta DESC;
SELECT * FROM vw_detalhe_ingressos_participante ORDER BY participante, data_pedido;
