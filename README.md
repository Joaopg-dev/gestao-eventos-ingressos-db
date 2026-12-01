# Banco de Dados para Plataforma de Gestão de Eventos e Ingressos

> **Nota:** Este repositório armazena o Projeto Prático Final da disciplina de Banco de Dados na UMC (Prof. Felipe Camargo).

---

## Integrantes do Projeto

- Guilherme Caetano de Lima (RGM: 11261505853)
- João Pedro Gomes da Silva Rodrigues (RGM: 11261505854)

## Ambiente Utilizado

- Versão do SGBD: MySQL 8.0 (versão 8.0.16, necessária para as constraints `CHECK`)
- Interface do SGBD: MySQL Workbench

## Estrutura do Projeto

```
plataforma-de-gestao-de-eventos-e-ingressos/
├── 01_modelagem/
│   ├── 01_mer_descricao.pdf
│   ├── 02_der_conceitual.png
│   ├── 03_modelo_logico.png
│   └── 04_modelo_fisico.png
├── 02_scripts/
│   ├── 01_ddl_estrutura.sql
│   ├── 02_dml_carga.sql
│   ├── 03_objetos_prog.sql
│   ├── 04_dql_consultas.sql
│   └── 05_dtl_testes.sql
├── 03_evidencias/
│   └── descricao-do-desenvolvimento-e-funcoes-do-projeto.pdf
└── README.md
```

## Ordem de Execução dos Scripts

1. Executar `01_ddl_estrutura.sql` para criar o schema `plataforma_eventos`, as tabelas, as constraints e os índices. O script começa com `DROP DATABASE IF EXISTS`, então pode ser executado de novo para recriar tudo do zero.
2. Executar `02_dml_carga.sql` para popular os dados iniciais. O final do script traz os UPDATEs e DELETEs que demonstram a integridade referencial.
3. Executar `03_objetos_prog.sql` para compilar Views, Functions, Procedures e Triggers.
4. Executar `04_dql_consultas.sql` para visualizar os relatórios analíticos.
5. Executar `05_dtl_testes.sql` para os testes de transação (COMMIT, ROLLBACK, SAVEPOINT) e para a demonstração das procedures e triggers.

> **Nota:** No MySQL Workbench, abra cada arquivo e execute com o raio (Ctrl+Shift+Enter).

## Tabelas do Banco de Dados

| Tabela | Descrição |
|---|---|
| `organizador` | Pessoa física ou jurídica que cadastra eventos |
| `endereco` | Endereço completo (atributo composto do local, separado para atender à 3FN) |
| `local_evento` | Local do evento e sua capacidade máxima de público |
| `evento` | Evento com categoria, datas, status, organizador e local |
| `lote` | Lotes de ingressos de cada evento: preço, quantidades e período de venda |
| `participante` | Comprador, com CPF e e-mail únicos |
| `pedido` | Pedido de compra: status, valor total e taxa de serviço |
| `item_pedido` | Tabela associativa que resolve o N:N entre `pedido` e `lote` |
| `pagamento` | Pagamento do pedido (1:1): método, data de confirmação e valor liquidado |
| `log_alteracao_preco` | Histórico de alterações de preço dos lotes (auditoria) |

## Como as Regras de Negócio São Garantidas

| Regra | Implementação |
|---|---|
| Data de término do evento posterior à de início | `CHECK chk_evento_datas` |
| Preço do lote nunca negativo | `CHECK chk_lote_preco` |
| Estoque do lote entre 0 e a quantidade total | `CHECK chk_lote_qtd_disponivel` |
| Soma dos lotes não ultrapassa a capacidade do local | Triggers `trg_validar_capacidade_lote_insert` e `_update` (um CHECK não consegue comparar várias linhas nem consultar outra tabela) |
| CPF e e-mail únicos | `UNIQUE` em `participante.cpf` e `participante.email` |
| Status e categorias válidos | `CHECK` com a lista de valores permitidos |
| Baixa automática de estoque | Trigger `trg_atualizar_estoque_apos_venda` |
| Auditoria de preço | Trigger `trg_auditoria_preco_lote` |

## Decisões de Modelagem

- **Preço no item do pedido:** `item_pedido.preco_unitario` guarda o preço praticado no momento da compra. Isso não é redundância, porque o preço do lote pode ser alterado depois (e fica registrado no log) sem mudar o histórico das vendas já feitas.
- **Valor total e taxa:** `pedido.valor_total` é a soma dos itens. `pedido.taxa_servico` é a taxa da plataforma calculada por `fn_calcular_taxa_servico`: 10% para valores até R$ 200,00 e 8% acima disso.
- **Receita líquida:** na view `vw_resumo_financeiro_eventos`, a receita líquida é a receita bruta menos a taxa da plataforma. Como um pedido pode ter ingressos de eventos diferentes, a taxa é dividida entre os eventos na proporção do valor de cada item.
- **Ingressos vendidos:** contam como vendidos os ingressos de pedidos com status `Pago`. Já o estoque (`qtd_disponivel`) também reserva os ingressos de pedidos `Pendente`, e `sp_cancelar_pedido` devolve essa quantidade ao estoque.
- **Transações:** as procedures não abrem nem fecham transações. Quem chama decide entre COMMIT e ROLLBACK, como mostra o script `05_dtl_testes.sql`. Assim, um pedido com vários itens pode ser confirmado ou desfeito como uma unidade só.

## Justificativa dos Índices Criados

- **`idx_evento_data_status`**, nas colunas `(data_inicio, status)` da tabela `evento`: acelera a busca de eventos por período e situação, como na vitrine de próximos eventos e na Consulta 4, que filtra por intervalo de datas e exclui eventos cancelados. A coluna `data_inicio` vem primeiro porque o filtro por faixa de datas e o `ORDER BY data_inicio` usam esse prefixo do índice.
- **`idx_pedido_status_data`**, nas colunas `(status, data_pedido)` da tabela `pedido`: os relatórios financeiros (view `vw_resumo_financeiro_eventos` e Consultas 1, 3 e 5) sempre filtram `status = 'Pago'`. Com o status primeiro, o banco localiza direto os pedidos pagos, e `data_pedido` permite filtrar ou ordenar por período dentro desse grupo.
- **`idx_participante_nome`**, na coluna `nome` da tabela `participante`: otimiza a busca de clientes pelo nome (por exemplo, `WHERE nome LIKE 'Ana%'`) em telas de atendimento, evitando a leitura da tabela inteira.

> **Nota:** As chaves estrangeiras também ganham índices automaticamente no InnoDB, o que acelera os JOINs entre as tabelas.
