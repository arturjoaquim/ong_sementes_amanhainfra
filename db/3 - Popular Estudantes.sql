-- =================================================================
-- POPULANDO ESTUDANTES E RESPONSÁVEIS (DADOS FICTÍCIOS)
-- Usuário Criador Padrão: 1 (USER_ADMIN)
-- =================================================================

-- -----------------------------------------------------------------
-- 1. RESPONSÁVEL 1: Maria Silva (Mãe)
-- -----------------------------------------------------------------

-- 1.1 Cadastro (Pessoa Física)
INSERT INTO pessoas.cadastro (tipo_pessoa, criado_por_id)
VALUES (1, 1);

-- 1.2 Detalhes Pessoa Física
INSERT INTO pessoas.fisicas (pessoa_id, nome, naturalidade_id, raca_id, data_nascimento, sexo_id, nome_pai, nome_mae, atualizado_por_id)
VALUES (
    (SELECT id FROM pessoas.cadastro ORDER BY id DESC LIMIT 1),
    'Maria Silva',
    1, -- Brasil
    1, -- Branca
    '1985-05-15',
    2, -- Feminino
    'João Silva',
    'Ana Silva',
    1
);

-- 1.3 Endereço
INSERT INTO pessoas.enderecos (pessoa_id, cep, numero, logradouro, bairro, cidade_nome, uf_sigla, criado_por_id)
VALUES (
    (SELECT id FROM pessoas.cadastro ORDER BY id DESC LIMIT 1),
    '12345-000',
    '100',
    'Rua das Flores',
    'Centro',
    'São Paulo',
    'SP',
    1
);

-- 1.4 Contato
INSERT INTO pessoas.contatos (pessoa_id, celular, possui_whatsapp, email, criado_por_id)
VALUES (
    (SELECT id FROM pessoas.cadastro ORDER BY id DESC LIMIT 1),
    '11999998888',
    true,
    'maria.silva@email.com',
    1
);

-- 1.5 Registrar como Responsável Legal
INSERT INTO academico.responsaveis_legais (pessoa_id, criado_por_id)
VALUES (
    (SELECT id FROM pessoas.cadastro ORDER BY id DESC LIMIT 1),
    1
);


-- -----------------------------------------------------------------
-- 2. ESTUDANTE 1: João Silva (Filho de Maria)
-- -----------------------------------------------------------------

-- 2.1 Cadastro
INSERT INTO pessoas.cadastro (tipo_pessoa, criado_por_id)
VALUES (1, 1);

-- 2.2 Detalhes Pessoa Física
INSERT INTO pessoas.fisicas (pessoa_id, nome, naturalidade_id, raca_id, data_nascimento, sexo_id, nome_mae, atualizado_por_id)
VALUES (
    (SELECT id FROM pessoas.cadastro ORDER BY id DESC LIMIT 1),
    'João Silva',
    1, -- Brasil
    3, -- Parda
    '2015-02-20',
    1, -- Masculino
    'Maria Silva',
    1
);

-- 2.3 Endereço (Mesmo da mãe)
INSERT INTO pessoas.enderecos (pessoa_id, cep, numero, logradouro, bairro, cidade_nome, uf_sigla, criado_por_id)
VALUES (
    (SELECT id FROM pessoas.cadastro ORDER BY id DESC LIMIT 1),
    '12345-000', '100', 'Rua das Flores', 'Centro', 'São Paulo', 'SP', 1
);

-- 2.4 Registrar como Aluno
INSERT INTO academico.alunos (
    pessoa_id,
    origem_inscricao_id,
    possui_autonomia_transporte,
    responsavel_transporte,
    periodo_preferencial_id,
    data_matricula,
    ativo,
    criado_por_id
)
VALUES (
    (SELECT id FROM pessoas.cadastro ORDER BY id DESC LIMIT 1),
    1, -- Demanda Espontânea
    false,
    'Maria Silva',
    1, -- Manhã
    CURRENT_DATE,
    true,
    1
);

-- 2.5 Vínculo Aluno-Responsável
INSERT INTO academico.alunos_responsaveis (aluno_id, responsavel_id, parentesco_id, criado_por_id)
VALUES (
    (SELECT id FROM academico.alunos ORDER BY id DESC LIMIT 1),
    (SELECT id FROM academico.responsaveis_legais WHERE pessoa_id = (SELECT pessoa_id FROM pessoas.fisicas WHERE nome = 'Maria Silva' LIMIT 1)),
    1, -- Pai/Mãe
    1
);

-- 2.6 Escolaridade do Aluno
INSERT INTO pessoas.escolaridade (pessoa_id, instituicao_nome, nivel_ensino_id, periodo_id, status_ensino_id, atualizado_por_id)
VALUES (
    (SELECT id FROM pessoas.cadastro ORDER BY id DESC LIMIT 1),
    'Escola Municipal Aprender',
    3, -- 2º Ano Fundamental
    1, -- Manhã
    1, -- Cursando
    1
);

-- 2.7 Família e Social (João Silva)
INSERT INTO social.familias (tipo_domicilio_id, avaliacao_familiar, cras_referencia, criado_por_id)
VALUES (
    2, -- Alugado
    'Família estruturada mas com baixa renda. Mãe solo.',
    'CRAS Centro',
    1
);

INSERT INTO social.membros_familia (familia_id, nome, parentesco_id, profissao, renda_mensal, criado_por_id)
VALUES
    ((SELECT id FROM social.familias ORDER BY id DESC LIMIT 1), 'Maria Silva', 1, 'Diarista', 1200.00, 1),
    ((SELECT id FROM social.familias ORDER BY id DESC LIMIT 1), 'João Silva Pai', 1, 'Desempregado', 0.00, 1);

INSERT INTO academico.condicoes_domiciliares (aluno_id, familia_id, estado_civil_pais_id, mantem_contato_conjuge, fica_sozinho_casa, criado_por_id)
VALUES (
    (SELECT id FROM academico.alunos WHERE pessoa_id = (SELECT pessoa_id FROM pessoas.fisicas WHERE nome = 'João Silva' LIMIT 1)),
    (SELECT id FROM social.familias ORDER BY id DESC LIMIT 1),
    3, -- Divorciado
    false,
    true,
    1
);

-- 2.8 Saúde (João Silva)
INSERT INTO academico.prontuarios_saude (aluno_id, ubs_referencia, usa_oculos, criado_por_id)
VALUES (
    (SELECT id FROM academico.alunos WHERE pessoa_id = (SELECT pessoa_id FROM pessoas.fisicas WHERE nome = 'João Silva' LIMIT 1)),
    'UBS Centro',
    true,
    1
);

INSERT INTO academico.medicamentos_aluno (prontuario_id, nome_medicamento, frequencia, dosagem, criado_por_id)
VALUES (
    (SELECT id FROM academico.prontuarios_saude ORDER BY id DESC LIMIT 1),
    'Ritalina',
    'Diariamente',
    '10mg',
    1
);

INSERT INTO academico.tratamentos_medicos (prontuario_id, descricao_tratamento, local_acompanhamento_id, criado_por_id)
VALUES (
    (SELECT id FROM academico.prontuarios_saude ORDER BY id DESC LIMIT 1),
    'Acompanhamento Psicológico',
    3, -- CAPS
    1
);

-- 2.9 Interação Social (João Silva)
INSERT INTO academico.interacao_social (aluno_id, nivel_interacao, grupo_social_descricao, criado_por_id)
VALUES (
    (SELECT id FROM academico.alunos WHERE pessoa_id = (SELECT pessoa_id FROM pessoas.fisicas WHERE nome = 'João Silva' LIMIT 1)),
    4,
    'Participativo e comunicativo',
    1
);


-- -----------------------------------------------------------------
-- 3. RESPONSÁVEL 2: José Santos (Pai)
-- -----------------------------------------------------------------

INSERT INTO pessoas.cadastro (tipo_pessoa, criado_por_id) VALUES (1, 1);

INSERT INTO pessoas.fisicas (pessoa_id, nome, naturalidade_id, raca_id, data_nascimento, sexo_id, atualizado_por_id)
VALUES (
    (SELECT id FROM pessoas.cadastro ORDER BY id DESC LIMIT 1),
    'José Santos', 1, 2, '1980-10-10', 1, 1
);

INSERT INTO pessoas.enderecos (pessoa_id, cep, numero, logradouro, bairro, cidade_nome, uf_sigla, criado_por_id)
VALUES (
    (SELECT id FROM pessoas.cadastro ORDER BY id DESC LIMIT 1),
    '54321-999', '50', 'Av. Brasil', 'Jardim América', 'Rio de Janeiro', 'RJ', 1
);

INSERT INTO pessoas.contatos (pessoa_id, celular, possui_whatsapp, email, criado_por_id)
VALUES (
    (SELECT id FROM pessoas.cadastro ORDER BY id DESC LIMIT 1),
    '21988887777', true, 'jose.santos@email.com', 1
);

INSERT INTO academico.responsaveis_legais (pessoa_id, criado_por_id)
VALUES (
    (SELECT id FROM pessoas.cadastro ORDER BY id DESC LIMIT 1), 1
);


-- -----------------------------------------------------------------
-- 4. ESTUDANTE 2: Ana Santos (Filha de José)
-- -----------------------------------------------------------------

INSERT INTO pessoas.cadastro (tipo_pessoa, criado_por_id) VALUES (1, 1);

INSERT INTO pessoas.fisicas (pessoa_id, nome, naturalidade_id, raca_id, data_nascimento, sexo_id, nome_pai, atualizado_por_id)
VALUES (
    (SELECT id FROM pessoas.cadastro ORDER BY id DESC LIMIT 1),
    'Ana Santos', 1, 2, '2012-07-07', 2, 'José Santos', 1
);

INSERT INTO pessoas.enderecos (pessoa_id, cep, numero, logradouro, bairro, cidade_nome, uf_sigla, criado_por_id)
VALUES (
    (SELECT id FROM pessoas.cadastro ORDER BY id DESC LIMIT 1),
    '54321-999', '50', 'Av. Brasil', 'Jardim América', 'Rio de Janeiro', 'RJ', 1
);

INSERT INTO academico.alunos (
    pessoa_id, origem_inscricao_id, possui_autonomia_transporte, responsavel_transporte, periodo_preferencial_id, data_matricula, ativo, criado_por_id
)
VALUES (
    (SELECT id FROM pessoas.cadastro ORDER BY id DESC LIMIT 1),
    2, -- Encaminhamento CRAS
    true,
    'Próprio',
    2, -- Tarde
    CURRENT_DATE,
    true,
    1
);

INSERT INTO academico.alunos_responsaveis (aluno_id, responsavel_id, parentesco_id, criado_por_id)
VALUES (
    (SELECT id FROM academico.alunos ORDER BY id DESC LIMIT 1),
    (SELECT id FROM academico.responsaveis_legais WHERE pessoa_id = (SELECT pessoa_id FROM pessoas.fisicas WHERE nome = 'José Santos' LIMIT 1)),
    1, -- Pai/Mãe
    1
);

INSERT INTO pessoas.escolaridade (pessoa_id, instituicao_nome, nivel_ensino_id, periodo_id, status_ensino_id, atualizado_por_id)
VALUES (
    (SELECT id FROM pessoas.cadastro ORDER BY id DESC LIMIT 1),
    'Colégio Estadual Futuro',
    6, -- 5º Ano Fundamental
    2, -- Tarde
    1, -- Cursando
    1
);

-- 4.1 Família e Social (Ana Santos)
INSERT INTO social.familias (tipo_domicilio_id, avaliacao_familiar, criado_por_id)
VALUES (
    1, -- Próprio
    'Família estável.',
    1
);

INSERT INTO social.membros_familia (familia_id, nome, parentesco_id, profissao, renda_mensal, criado_por_id)
VALUES
    ((SELECT id FROM social.familias ORDER BY id DESC LIMIT 1), 'José Santos', 1, 'Mecânico', 3500.00, 1),
    ((SELECT id FROM social.familias ORDER BY id DESC LIMIT 1), 'Pedro Santos', 4, 'Estudante', 0.00, 1); -- Irmão

INSERT INTO academico.condicoes_domiciliares (aluno_id, familia_id, estado_civil_pais_id, mantem_contato_conjuge, fica_sozinho_casa, criado_por_id)
VALUES (
    (SELECT id FROM academico.alunos WHERE pessoa_id = (SELECT pessoa_id FROM pessoas.fisicas WHERE nome = 'Ana Santos' LIMIT 1)),
    (SELECT id FROM social.familias ORDER BY id DESC LIMIT 1),
    4, -- Viúvo
    false,
    false,
    1
);

-- 4.2 Saúde (Ana Santos)
INSERT INTO academico.prontuarios_saude (aluno_id, ubs_referencia, usa_oculos, criado_por_id)
VALUES (
    (SELECT id FROM academico.alunos WHERE pessoa_id = (SELECT pessoa_id FROM pessoas.fisicas WHERE nome = 'Ana Santos' LIMIT 1)),
    'UBS Jardim América',
    false,
    1
);

-- 4.3 Interação Social (Ana Santos)
INSERT INTO academico.interacao_social (aluno_id, nivel_interacao, grupo_social_descricao, criado_por_id)
VALUES (
    (SELECT id FROM academico.alunos WHERE pessoa_id = (SELECT pessoa_id FROM pessoas.fisicas WHERE nome = 'Ana Santos' LIMIT 1)),
    3,
    'Tímida, poucos amigos',
    1
);
