USE plataforma_eventos;

SET SQL_SAFE_UPDATES = 0;

INSERT INTO endereco (cep, logradouro, numero, complemento, bairro, cidade, uf) VALUES
    ('01310200', 'Avenida Paulista', '1578', NULL, 'Bela Vista', 'São Paulo', 'SP'),
    ('04538133', 'Rua Funchal', '500', 'Pavilhão B', 'Vila Olímpia', 'São Paulo', 'SP'),
    ('01302907', 'Rua da Consolação', '930', 'Bloco C', 'Consolação', 'São Paulo', 'SP'),
    ('05001200', 'Avenida Francisco Matarazzo', '1705', NULL, 'Água Branca', 'São Paulo', 'SP'),
    ('01046010', 'Rua Sete de Abril', '230', NULL, 'República', 'São Paulo', 'SP'),
    ('05422030', 'Rua dos Pinheiros', '870', '3º andar', 'Pinheiros', 'São Paulo', 'SP'),
    ('09015080', 'Rua Coronel Fernando Prestes', '410', NULL, 'Centro', 'Santo André', 'SP');

INSERT INTO local_evento (id_endereco, nome, capacidade_maxima) VALUES
    (1, 'Teatro Paulista', 1500),
    (2, 'Centro de Convenções Funchal', 5000),
    (3, 'Auditório Universitário Consolação', 400),
    (4, 'Arena Matarazzo', 12000),
    (5, 'Espaço Cultural República', 800),
    (6, 'Hub Pinheiros Coworking', 120),
    (7, 'Salão de Eventos Vila Nova', 300);

INSERT INTO organizador (nome_exibicao, tipo_pessoa, email) VALUES
    ('Sons do Brasil Produções', 'PJ', 'contato@sonsdobrasil.com.br'),
    ('DataLab Treinamentos', 'PJ', 'cursos@datalab.com.br'),
    ('Profa. Helena Martins', 'PF', 'helena.martins@gmail.com'),
    ('Liga Paulista de Esportes', 'PJ', 'eventos@ligapaulista.org.br'),
    ('Coletivo Movimento Dança', 'PJ', 'producao@movimentodanca.art.br'),
    ('Rafael Nogueira', 'PF', 'rafael.nogueira@outlook.com');

INSERT INTO evento (id_organizador, id_local, titulo, descricao, categoria, data_inicio, data_fim, status) VALUES
    (1, 1, 'Noite de MPB', 'Show com clássicos da música popular brasileira.', 'Show', '2026-12-12 21:00:00', '2026-12-12 23:30:00', 'Agendado'),
    (2, 6, 'Workshop de SQL Avançado', 'Imersão prática em consultas, índices e procedures.', 'Workshop', '2026-12-05 09:00:00', '2026-12-05 17:00:00', 'Agendado'),
    (3, 3, 'Palestra: IA na Educação', 'Impactos da inteligência artificial no ensino superior.', 'Palestra', '2026-12-10 19:00:00', '2026-12-10 21:00:00', 'Agendado'),
    (4, 4, 'Final do Campeonato Paulista de Vôlei', 'Partida final da temporada 2026.', 'Esporte', '2027-01-16 16:00:00', '2027-01-16 19:00:00', 'Agendado'),
    (1, 2, 'Festival de Verão Indie', 'Festival com bandas independentes nacionais.', 'Show', '2027-01-23 15:00:00', '2027-01-24 02:00:00', 'Agendado'),
    (5, 5, 'Espetáculo de Dança Contemporânea', 'Apresentação do Coletivo Movimento Dança.', 'Teatro', '2026-12-19 20:00:00', '2026-12-19 22:00:00', 'Agendado'),
    (2, 2, 'Congresso de Tecnologia 2026', 'Palestras e painéis sobre nuvem, dados e segurança.', 'Palestra', '2026-11-28 08:00:00', '2026-11-29 18:00:00', 'Em Andamento'),
    (1, 1, 'Tributo ao Rock Nacional', 'Banda tributo aos sucessos do rock dos anos 80.', 'Show', '2026-10-17 21:00:00', '2026-10-17 23:59:00', 'Encerrado'),
    (6, 6, 'Workshop de Fotografia Mobile', 'Técnicas de fotografia com celular.', 'Workshop', '2026-10-24 14:00:00', '2026-10-24 18:00:00', 'Encerrado'),
    (4, 4, 'Torneio de Futsal Universitário', 'Torneio entre atléticas universitárias.', 'Esporte', '2026-11-07 09:00:00', '2026-11-07 18:00:00', 'Encerrado'),
    (3, 3, 'Palestra: Finanças Pessoais', 'Como organizar o orçamento e investir.', 'Palestra', '2026-12-03 19:00:00', '2026-12-03 21:00:00', 'Cancelado'),
    (5, 5, 'Oficina de Cerâmica', 'Oficina introdutória de modelagem em argila.', 'Workshop', '2027-02-06 10:00:00', '2027-02-06 13:00:00', 'Agendado');

INSERT INTO lote (id_evento, descricao, preco_unitario, qtd_total, qtd_disponivel, data_inicio_venda, data_fim_venda) VALUES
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

INSERT INTO participante (nome, cpf, email) VALUES
    ('Ana Beatriz Souza', '39053344705', 'ana.souza@gmail.com'),
    ('Bruno Henrique Lima', '52998224725', 'bruno.lima@hotmail.com'),
    ('Carla Fernandes Rocha', '11144477735', 'carla.rocha@yahoo.com.br'),
    ('Diego Alves Pereira', '86288366757', 'diego.pereira@gmail.com'),
    ('Eduarda Costa Ribeiro', '71428793860', 'eduarda.ribeiro@outlook.com'),
    ('Felipe Martins Araújo', '15350946056', 'felipe.araujo@gmail.com'),
    ('Gabriela Nunes Teixeira', '28625587887', 'gabi.teixeira@gmail.com'),
    ('Henrique Duarte Melo', '60736325092', 'henrique.melo@uol.com.br'),
    ('Isabela Carvalho Dias', '34608514300', 'isabela.dias@gmail.com'),
    ('João Pedro Barbosa', '47120334809', 'joaopedro.barbosa@gmail.com'),
    ('Larissa Moreira Campos', '93541134780', 'larissa.campos@gmail.com'),
    ('Marcos Vinícius Torres', '82176985061', 'marcos.torres@hotmail.com');

INSERT INTO pedido (id_participante, data_pedido, status, valor_total, taxa_servico) VALUES
    (1, '2026-10-05 10:15:00', 'Pago', 490.00, 39.20),  -- pedido 1
    (2, '2026-10-08 14:30:00', 'Pago', 180.00, 18.00),  -- pedido 2
    (3, '2026-10-10 09:00:00', 'Pago', 200.00, 20.00),  -- pedido 3
    (4, '2026-10-12 19:45:00', 'Pago', 310.00, 24.80),  -- pedido 4
    (5, '2026-10-20 11:20:00', 'Pago', 80.00, 8.00),  -- pedido 5
    (6, '2026-10-22 16:00:00', 'Pago', 220.00, 17.60),  -- pedido 6
    (1, '2026-10-25 08:30:00', 'Pago', 60.00, 6.00),  -- pedido 7
    (7, '2026-11-02 13:10:00', 'Pago', 830.00, 66.40),  -- pedido 8
    (8, '2026-11-05 17:40:00', 'Pago', 470.00, 37.60),  -- pedido 9
    (9, '2026-11-08 20:00:00', 'Cancelado', 50.00, 5.00),  -- pedido 10
    (10, '2026-11-10 10:05:00', 'Estornado', 120.00, 12.00),  -- pedido 11
    (2, '2026-11-15 09:50:00', 'Pago', 170.00, 17.00),  -- pedido 12
    (3, '2026-11-20 15:25:00', 'Pendente', 120.00, 12.00),  -- pedido 13
    (5, '2026-11-25 18:00:00', 'Pago', 440.00, 35.20),  -- pedido 14
    (6, '2026-11-27 21:30:00', 'Pendente', 300.00, 24.00);  -- pedido 15

INSERT INTO item_pedido (id_pedido, id_lote, quantidade, preco_unitario) VALUES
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

INSERT INTO pagamento (id_pedido, metodo, data_confirmacao, valor_liquidado) VALUES
    (1, 'Cartão de Crédito', '2026-10-05 10:16:10', 490.00),
    (2, 'PIX', '2026-10-08 14:31:02', 180.00),
    (3, 'PIX', '2026-10-10 09:00:45', 200.00),
    (4, 'Cartão de Crédito', '2026-10-12 19:46:30', 310.00),
    (5, 'Boleto', '2026-10-22 08:05:00', 80.00),
    (6, 'PIX', '2026-10-22 16:01:15', 220.00),
    (7, 'PIX', '2026-10-25 08:31:00', 60.00),
    (8, 'Cartão de Crédito', '2026-11-02 13:11:40', 830.00),
    (9, 'Boleto', '2026-11-07 10:20:00', 470.00),
    (11, 'Cartão de Crédito', '2026-11-10 10:06:20', 120.00),
    (12, 'PIX', '2026-11-15 09:51:05', 170.00),
    (14, 'Cartão de Crédito', '2026-11-25 18:02:00', 440.00);

UPDATE participante
   SET email = 'ana.beatriz.souza@gmail.com'
 WHERE id_participante = 1;

UPDATE pedido
   SET status = 'Pago'
 WHERE id_pedido = 13;

DELETE FROM participante
 WHERE id_participante = 12;

DELETE FROM local_evento
 WHERE id_local = 7;

DELETE FROM endereco
 WHERE id_endereco = 7;

