FROM resposta r
JOIN inscricao i ON i.num_inscricao = r.num_inscricao
JOIN candidato ca ON ca.id_candidato = i.id_candidato
JOIN questao q ON q.id_questao = r.id_questao
WHERE i.num_inscricao = @num_inscricao
ORDER BY q.numero;

-- R7) Consultar resultados por prova
SELECT i.num_inscricao, ca.nome AS candidato,
       p.nome AS prova, rp.acertos, rp.erros, rp.nota, rp.aprovado
FROM resultado_prova rp
JOIN inscricao i ON i.num_inscricao = rp.num_inscricao
JOIN candidato ca ON ca.id_candidato = i.id_candidato
JOIN prova p ON p.id_prova = rp.id_prova
ORDER BY ca.nome, p.nome;

-- R8) Listar somente os candidatos classificados, da maior para a menor nota
SELECT ca.nome AS candidato, i.num_inscricao, i.nota_total
FROM inscricao i
JOIN candidato ca ON ca.id_candidato = i.id_candidato
WHERE i.classificado = TRUE
ORDER BY i.nota_total DESC;

-- R9) Consultar pedidos de isenção e seus resultados
SELECT i.num_inscricao, c.nome AS candidato,
       ise.resultado, ise.data_resultado, ise.email_enviado
FROM isencao ise
JOIN inscricao i ON i.num_inscricao = ise.num_inscricao
JOIN candidato c ON c.id_candidato = i.id_candidato
ORDER BY i.num_inscricao;

-- R10) Consultar recursos apresentados
SELECT r.id_recurso, c.nome AS candidato, i.num_inscricao,
       q.numero AS questao, r.justificativa, r.resultado
FROM recurso r
JOIN inscricao i ON i.num_inscricao = r.num_inscricao
JOIN candidato c ON c.id_candidato = i.id_candidato
JOIN questao q ON q.id_questao = r.id_questao
ORDER BY r.id_recurso;

-- R11) Consultar boletos emitidos e situação do pagamento
SELECT b.id_boleto, i.num_inscricao, c.nome AS candidato,
       b.valor, b.vencimento, b.pago
FROM boleto b
JOIN inscricao i ON i.num_inscricao = b.num_inscricao
JOIN candidato c ON c.id_candidato = i.id_candidato
ORDER BY b.vencimento;


-- =====================================================================
-- U - UPDATE
-- =====================================================================

-- U1) Atualizar o e-mail do candidato cadastrado no exemplo
UPDATE candidato
SET email = 'ana.nova@email.com'
WHERE id_candidato = @id_candidato;

-- U2) Registrar que o candidato compareceu à prova
UPDATE inscricao
SET presente = TRUE
WHERE num_inscricao = @num_inscricao;

-- U3) Atualizar o resultado do pedido de isenção
UPDATE isencao
SET resultado = 'DEFERIDO',
    data_resultado = CURDATE(),
    email_enviado = TRUE
WHERE id_isencao = @id_isencao;

-- U4) Registrar o pagamento de um boleto existente
-- Substitua o número pelo id_boleto desejado.
-- UPDATE boleto SET pago = TRUE WHERE id_boleto = 1;

-- U5) Julgar um recurso como deferido
UPDATE recurso
SET resultado = 'DEFERIDO'
WHERE num_inscricao = @num_inscricao
  AND id_questao = @id_questao;

-- U6) Anular a questão após o julgamento do recurso
UPDATE questao
SET anulada = TRUE
WHERE id_questao = @id_questao;

-- U7) Atualizar a nota e a classificação após a correção/revisão
-- Valores ilustrativos: o cálculo real depende dos pesos e critérios do edital.
UPDATE inscricao
SET nota_total = 80.00,
    classificado = TRUE
WHERE num_inscricao = @num_inscricao;


-- =====================================================================
-- D - DELETE
-- =====================================================================

-- D1) Excluir um recurso específico
DELETE FROM recurso
WHERE id_recurso = (
    SELECT id_recurso
    FROM (
        SELECT id_recurso
        FROM recurso
        WHERE num_inscricao = @num_inscricao
        ORDER BY id_recurso DESC
        LIMIT 1
    ) AS recurso_exemplo
);

-- D2) Excluir uma inscrição de teste que não tenha registros dependentes.
-- Atenção: a inscrição do exemplo possui respostas, resultado, recurso e isenção.
-- Por isso, não execute este DELETE nela.
-- DELETE FROM inscricao WHERE num_inscricao = 2;

-- D3) Excluir um candidato que não possua inscrições.
-- DELETE FROM candidato WHERE id_candidato = 2;