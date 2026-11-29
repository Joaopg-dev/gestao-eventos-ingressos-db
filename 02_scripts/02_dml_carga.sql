USE plataforma_eventos;

SET SQL_SAFE_UPDATES = 0;

INSERT INTO endereco
    (cep, logradouro, numero, complemento, bairro, cidade, uf)
VALUES
    ('01001000', 'Praça da Sé', '100', 'Bloco A', 'Sé', 'São Paulo', 'SP'),
    ('01310100', 'Avenida Paulista', '1000', 'Pavilhão B', 'Bela Vista', 'São Paulo', 'SP'),
    ('01302001', 'Rua da Consolação', '500', 'Bloco C', 'Consolação', 'São Paulo', 'SP'),
    ('05001200', 'Avenida Francisco Matarazzo', NULL, 'Portão Sul (S/N)', 'Água Branca', 'São Paulo', 'SP'),
    ('01046010', 'Rua Sete de Abril', '120A', NULL, 'República', 'São Paulo', 'SP'),
    ('05422030', 'Rua dos Pinheiros', '200', '3º andar', 'Pinheiros', 'São Paulo', 'SP'),
    ('09015080', 'Rua Coronel Fernando Prestes', '400', NULL, 'Centro', 'Santo André', 'SP');

INSERT INTO local
    (endereco_id, nome, capacidade)
VALUES
    (1, 'Teatro Central Paulista', 1500),
    (2, 'Centro de Convenções Paulista', 5000),
    (3, 'Auditório Acadêmico Consolação', 400),
    (4, 'Arena Parque Oeste', 12000),
    (5, 'Espaço Cultural República', 800),
    (6, 'Hub Pinheiros Coworking', 120),
    (7, 'Salão de Eventos Centro ABC', 300),
    (2, 'Auditório Anexo Paulista', 350);

INSERT INTO organizador
    (nome_exibicao, tipo_pessoa, email)
VALUES
    ('Horizonte Sonoro Produções', 'PJ', 'contato.horizonte@example.com'),
    ('Trilha Tech Treinamentos', 'PJ', 'cursos.trilhatech@example.com'),
    ('Profa. Helena Martins', 'PF', 'helena.martins@example.com'),
    ('Liga Metropolitana de Esportes', 'PJ', 'eventos.ligametropolitana@example.org'),
    ('Coletivo Passo Livre', 'PJ', 'producao.passolivre@example.com'),
    ('Rafael Nogueira', 'PF', 'rafael.nogueira@example.com');

INSERT INTO organizador_pf
    (id, cpf)
VALUES
    (3, '01234567890'),
    (6, '12345678909');

INSERT INTO organizador_pj
    (id, cnpj, razao_social, nome_fantasia)
VALUES
    (1, '11111111000191', 'Horizonte Sonoro Produções Artísticas Ltda.', 'Horizonte Sonoro Produções'),
    (2, '22222222000191', 'Trilha Tech Educação e Tecnologia Ltda.', 'Trilha Tech Treinamentos'),
    (4, '98765432000198', 'Associação Liga Metropolitana de Esportes Amadores', NULL),
    (5, '99999999000191', 'Coletivo Passo Livre Artes Cênicas Ltda.', 'Coletivo Passo Livre');

INSERT INTO evento
    (organizador_id, local_id, titulo, descricao, categoria, data_inicio, data_termino, status)
VALUES
    (1, 1, 'Noite de MPB', 'Show com clássicos da música popular brasileira.', 'Show', '2026-12-12 21:00:00', '2026-12-12 23:30:00', 'Agendado'),
    (2, 6, 'Workshop de SQL Avançado', 'Imersão prática em consultas, índices e procedures.', 'Workshop', '2026-12-05 09:00:00', '2026-12-05 17:00:00', 'Agendado'),
    (3, 3, 'Palestra: IA na Educação', 'Impactos da inteligência artificial no ensino superior.', 'Palestra', '2026-12-10 19:00:00', '2026-12-10 21:00:00', 'Agendado'),
    (4, 4, 'Final do Campeonato Paulista de Vôlei', 'Partida final da temporada 2026.', 'Esporte', '2027-01-16 16:00:00', '2027-01-16 19:00:00', 'Agendado'),
    (1, 2, 'Festival de Verão Indie', 'Festival com bandas independentes nacionais.', 'Show', '2027-01-23 15:00:00', '2027-01-24 02:00:00', 'Agendado'),
    (5, 5, 'Espetáculo de Dança Contemporânea', 'Apresentação do Coletivo Passo Livre.', 'Teatro', '2026-12-19 20:00:00', '2026-12-19 22:00:00', 'Agendado'),
    (2, 2, 'Congresso de Tecnologia 2026', 'Palestras e painéis sobre nuvem, dados e segurança.', 'Palestra', '2026-11-28 08:00:00', '2026-11-29 18:00:00', 'Em Andamento'),
    (1, 1, 'Tributo ao Rock Nacional', 'Banda tributo aos sucessos do rock dos anos 80.', 'Show', '2026-10-17 21:00:00', '2026-10-17 23:59:00', 'Encerrado'),
    (6, 6, 'Workshop de Fotografia Mobile', 'Técnicas de fotografia com celular.', 'Workshop', '2026-10-24 14:00:00', '2026-10-24 18:00:00', 'Encerrado'),
    (4, 4, 'Torneio de Futsal Universitário', 'Torneio entre atléticas universitárias.', 'Esporte', '2026-11-07 09:00:00', '2026-11-07 18:00:00', 'Encerrado'),
    (3, 3, 'Palestra: Finanças Pessoais', 'Como organizar o orçamento e investir.', 'Palestra', '2026-12-03 19:00:00', '2026-12-03 21:00:00', 'Cancelado'),
    (5, 5, 'Oficina de Cerâmica', 'Oficina introdutória de modelagem em argila.', 'Workshop', '2027-02-06 10:00:00', '2027-02-06 13:00:00', 'Agendado');

INSERT INTO lote
    (evento_id, descricao, preco_unitario, qtd_total, qtd_disponivel, validade_inicio, validade_fim)
VALUES
    (1, '1º Lote - Plateia', 120.00, 600, 597, '2026-10-01 00:00:00', '2026-12-12 20:00:00'),
    (1, 'Plateia - Meia-Entrada', 60.00, 300, 300, '2026-10-01 00:00:00', '2026-12-12 20:00:00'),
    (1, 'Camarote VIP', 250.00, 100, 99, '2026-10-01 00:00:00', '2026-12-12 20:00:00'),
    (2, 'Inscrição Padrão', 180.00, 80, 79, '2026-10-01 00:00:00', '2026-12-04 23:59:00'),
    (2, 'Inscrição Estudante', 90.00, 30, 29, '2026-10-01 00:00:00', '2026-12-04 23:59:00'),
    (3, 'Entrada Geral', 30.00, 300, 298, '2026-10-01 00:00:00', '2026-12-10 18:00:00'),
    (3, 'Gratuito - Alunos', 0.00, 80, 79, '2026-10-01 00:00:00', '2026-12-10 18:00:00'),
    (4, 'Arquibancada', 50.00, 8000, 7995, '2026-10-15 00:00:00', '2027-01-16 14:00:00'),
    (4, 'Cadeira Numerada', 110.00, 2000, 1998, '2026-10-15 00:00:00', '2027-01-16 14:00:00'),
    (5, 'Pista - 1º Lote', 150.00, 2500, 2495, '2026-10-20 00:00:00', '2027-01-23 12:00:00'),
    (5, 'Pista - 2º Lote', 190.00, 1500, 1500, '2026-12-15 00:00:00', '2027-01-23 12:00:00'),
    (5, 'Área VIP', 380.00, 500, 499, '2026-10-20 00:00:00', '2027-01-23 12:00:00'),
    (6, 'Inteira', 80.00, 500, 498, '2026-10-01 00:00:00', '2026-12-19 18:00:00'),
    (6, 'Meia-Entrada', 40.00, 200, 198, '2026-10-01 00:00:00', '2026-12-19 18:00:00'),
    (7, 'Credencial Congresso', 220.00, 3000, 2997, '2026-09-01 00:00:00', '2026-11-27 23:59:00'),
    (8, 'Pista', 100.00, 1200, 1198, '2026-08-01 00:00:00', '2026-10-17 20:00:00'),
    (9, 'Inscrição', 150.00, 40, 39, '2026-09-01 00:00:00', '2026-10-24 13:00:00'),
    (10, 'Ingresso Único', 20.00, 3000, 2996, '2026-09-15 00:00:00', '2026-11-07 08:00:00'),
    (11, 'Entrada Geral', 25.00, 350, 350, '2026-10-15 00:00:00', '2026-12-03 18:00:00'),
    (12, 'Inscrição Oficina', 160.00, 25, 25, '2026-11-20 00:00:00', '2027-02-05 23:59:00');

INSERT INTO log_alteracao_preco
    (lote_id, preco_anterior, preco_novo, alterado_por, data_alteracao)
VALUES
    (1, 100.00, 120.00, 'admin.horizonte@example.com', '2026-09-25 14:30:00'),
    (10, 130.00, 150.00, 'admin.horizonte@example.com', '2026-10-18 10:00:00'),
    (11, 180.00, 190.00, 'admin.horizonte@example.com', '2026-11-15 09:15:00');

INSERT INTO participante
    (nome, cpf, email)
VALUES
    ('Ana Beatriz Souza', '11144477735', 'ana.souza@example.com'),
    ('Bruno Henrique Lima', '52998224725', 'bruno.lima@example.com'),
    ('Carla Fernandes Rocha', '39053344705', 'carla.rocha@example.com'),
    ('Diego Alves Pereira', '15350946056', 'diego.pereira@example.com'),
    ('Eduarda Costa Ribeiro', '00000000191', 'eduarda.ribeiro@example.com'),
    ('Felipe Martins Araújo', '98765432100', 'felipe.araujo@example.com'),
    ('Gabriela Nunes Teixeira', '11122233396', 'gabi.teixeira@example.com'),
    ('Henrique Duarte Melo', '22233344405', 'henrique.melo@example.com'),
    ('Isabela Carvalho Dias', '33344455508', 'isabela.dias@example.com'),
    ('João Pedro Barbosa', '44455566619', 'joaopedro.barbosa@example.com'),
    ('Larissa Moreira Campos', '55566677720', 'larissa.campos@example.com'),
    ('Marcos Vinícius Torres', '66677788830', 'marcos.torres@example.com');

INSERT INTO pedido
    (participante_id, status, valor_total, taxa_servico, data_pedido)
VALUES
    (1, 'Pago', 490.00, 39.20, '2026-10-05 10:15:00'),       -- pedido 1
    (2, 'Pago', 180.00, 18.00, '2026-10-08 14:30:00'),       -- pedido 2
    (3, 'Pago', 200.00, 20.00, '2026-10-10 09:00:00'),       -- pedido 3
    (4, 'Pago', 310.00, 24.80, '2026-10-12 19:45:00'),       -- pedido 4
    (5, 'Pago', 80.00, 8.00, '2026-10-20 11:20:00'),         -- pedido 5
    (6, 'Pago', 220.00, 17.60, '2026-10-22 16:00:00'),       -- pedido 6
    (1, 'Pago', 60.00, 6.00, '2026-10-25 08:30:00'),         -- pedido 7
    (7, 'Pago', 830.00, 66.40, '2026-11-02 13:10:00'),       -- pedido 8
    (8, 'Pago', 470.00, 37.60, '2026-11-05 17:40:00'),       -- pedido 9
    (9, 'Cancelado', 50.00, 5.00, '2026-11-08 20:00:00'),    -- pedido 10
    (10, 'Estornado', 120.00, 12.00, '2026-11-10 10:05:00'), -- pedido 11
    (2, 'Pago', 170.00, 17.00, '2026-11-15 09:50:00'),       -- pedido 12
    (3, 'Pendente', 120.00, 12.00, '2026-11-20 15:25:00'),   -- pedido 13
    (5, 'Pago', 440.00, 35.20, '2026-11-25 18:00:00'),       -- pedido 14
    (6, 'Pendente', 300.00, 24.00, '2026-11-27 21:30:00');   -- pedido 15

INSERT INTO item_pedido
    (pedido_id, lote_id, quantidade, preco_unitario)
VALUES
    (1, 1, 2, 120.00),
    (1, 3, 1, 250.00),
    (2, 4, 1, 180.00),
    (3, 16, 2, 100.00),
    (4, 17, 1, 150.00),
    (4, 13, 2, 80.00),
    (5, 18, 4, 20.00),
    (6, 15, 1, 220.00),
    (7, 6, 2, 30.00),
    (7, 7, 1, 0.00),
    (8, 10, 3, 150.00),
    (8, 12, 1, 380.00),
    (9, 8, 5, 50.00),
    (9, 9, 2, 110.00),
    (10, 19, 2, 25.00),
    (11, 2, 2, 60.00),
    (12, 14, 2, 40.00),
    (12, 5, 1, 90.00),
    (13, 1, 1, 120.00),
    (14, 15, 2, 220.00),
    (15, 10, 2, 150.00);

INSERT INTO pagamento
    (pedido_id, metodo, valor, data_pagamento)
VALUES
    (1, 'Cartão de Crédito', 490.00, '2026-10-05 10:16:10'),
    (2, 'PIX', 180.00, '2026-10-08 14:31:02'),
    (3, 'PIX', 200.00, '2026-10-10 09:00:45'),
    (4, 'Cartão de Crédito', 310.00, '2026-10-12 19:46:30'),
    (5, 'Boleto', 80.00, '2026-10-22 08:05:00'),
    (6, 'PIX', 220.00, '2026-10-22 16:01:15'),
    (7, 'PIX', 60.00, '2026-10-25 08:31:00'),
    (8, 'Cartão de Crédito', 830.00, '2026-11-02 13:11:40'),
    (9, 'Boleto', 470.00, '2026-11-07 10:20:00'),
    (11, 'Cartão de Crédito', 120.00, '2026-11-10 10:06:20'),
    (12, 'PIX', 170.00, '2026-11-15 09:51:05'),
    (14, 'Cartão de Crédito', 440.00, '2026-11-25 18:02:00');

UPDATE participante
SET email = 'ana.beatriz.souza@example.com'
WHERE id = 1;

UPDATE pedido
SET status = 'Pago'
WHERE id = 13;

DELETE FROM participante
WHERE id = 12;

DELETE FROM local
WHERE id = 7;

DELETE FROM endereco
WHERE id = 7;