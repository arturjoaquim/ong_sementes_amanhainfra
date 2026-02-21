-- =================================================================
-- POPULANDO TABELAS DE LOOKUP
-- Responsável: Matheuzinho (Manager)
-- Usuário Criador Padrão: 1
-- =================================================================

insert into sistema.usuarios (login, senha_hash , criado_por_id ) values ('USER_ADMIN', '312dsa42!$!$ad.SAFÇÃSa231', 1);

-- 1. Sexos
INSERT INTO lookup.sexos (nome, sigla, criado_por_id) VALUES
('Masculino', 'M', 1),
('Feminino', 'F', 1),
('Não Binário', 'N', 1);

-- 2. Raças / Etnias (Padrão IBGE)
INSERT INTO lookup.racas (nome, criado_por_id) VALUES
('Branca', 1),
('Preta', 1),
('Parda', 1),
('Amarela', 1),
('Indígena', 1),
('Não Declarado', 1);

-- 3. Estados Civis
INSERT INTO lookup.estados_civis (nome, criado_por_id) VALUES
('Solteiro(a)', 1),
('Casado(a)', 1),
('Divorciado(a)', 1),
('Viúvo(a)', 1),
('União Estável', 1);

-- 4. Níveis de Ensino
INSERT INTO lookup.niveis_ensino (nome, descricao, criado_por_id) VALUES
('Educação Infantil', 'Creche e Pré-escola', 1),
('1º Ano - Fundamental', 'Ensino Fundamental I - Anos Iniciais', 1),
('2º Ano - Fundamental', 'Ensino Fundamental I - Anos Iniciais', 1),
('3º Ano - Fundamental', 'Ensino Fundamental I - Anos Iniciais', 1),
('4º Ano - Fundamental', 'Ensino Fundamental I - Anos Iniciais', 1),
('5º Ano - Fundamental', 'Ensino Fundamental I - Anos Iniciais', 1),
('6º Ano - Fundamental', 'Ensino Fundamental II - Anos Finais', 1),
('7º Ano - Fundamental', 'Ensino Fundamental II - Anos Finais', 1),
('8º Ano - Fundamental', 'Ensino Fundamental II - Anos Finais', 1),
('9º Ano - Fundamental', 'Ensino Fundamental II - Anos Finais', 1),
('Ensino Médio', '1º ao 3º ano', 1),
('Ensino Superior', 'Graduação', 1);

-- 5. Status de Ensino
INSERT INTO lookup.status_ensino (nome, descricao, criado_por_id) VALUES
('Cursando', 'Aluno matriculado e frequente', 1),
('Concluído', 'Formado no nível indicado', 1),
('Interrompido', 'Trancou ou abandonou os estudos', 1);

-- 6. Períodos (Turnos)
INSERT INTO lookup.periodos (nome, descricao, criado_por_id) VALUES
('Manhã', 'Período Matutino', 1),
('Tarde', 'Período Vespertino', 1),
('Noite', 'Período Noturno', 1),
('Integral', 'Dia completo', 1);

-- 7. Graus de Parentesco
INSERT INTO lookup.graus_parentesco (nome, descricao, criado_por_id) VALUES
('Pai/Mãe', 'Progenitores diretos', 1),
('Avô/Avó', 'Ascendentes de segundo grau', 1),
('Tio(a)', 'Parentes colaterais', 1),
('Irmão/Irmã', 'Fraternos', 1),
('Outros', 'Responsável legal sem vínculo biológico direto', 1);

-- 8. Tipos de Domicílio
INSERT INTO lookup.tipos_domicilio (nome, descricao, criado_por_id) VALUES
('Próprio', 'Imóvel quitado', 1),
('Alugado', 'Imóvel sob contrato de locação', 1),
('Cedido', 'Imóvel emprestado por terceiros ou familiares', 1),
('Ocupação', 'Situação de vulnerabilidade habitacional', 1);

-- 9. Benefícios Econômicos
INSERT INTO lookup.beneficios_economicos (nome, descricao, criado_por_id) VALUES
('Bolsa Família', 'Programa de transferência de renda federal', 1),
('BPC', 'Benefício de Prestação Continuada (LOAS)', 1),
('Auxílio Gás', 'Subsídio para cozinha', 1),
('Renda Cidadã', 'Programa estadual/municipal', 1);

-- 10. Tipos de Documento
INSERT INTO lookup.tipos_documento (nome, descricao, criado_por_id) VALUES
('CPF', 'Cadastro de Pessoa Física', 1),
('RG', 'Registro Geral / Identidade', 1),
('Certidão de Nascimento', 'Registro civil de nascimento', 1),
('CNPJ', 'Cadastro Nacional da Pessoa Jurídica', 1),
('NIS', 'Número de Identificação Social', 1);

-- 11. Origens de Inscrição
INSERT INTO lookup.origens_inscricao (nome, descricao, criado_por_id) VALUES
('Demanda Espontânea', 'Procura direta pela instituição', 1),
('Encaminhamento CRAS', 'Vindo do Centro de Referência de Assistência Social', 1),
('Encaminhamento Conselho Tutelar', 'Vindo por medida protetiva', 1),
('Indicação Familiar', 'Indicação de outros alunos', 1);

-- 12. Cargos (RH)
INSERT INTO lookup.cargos (nome, descricao, criado_por_id) VALUES
('Educador Social', 'Responsável pelas oficinas e atividades', 1),
('Coordenador Pedagógico', 'Gestão do aprendizado e currículo', 1),
('Assistente Social', 'Acompanhamento familiar e vulnerabilidades', 1),
('Auxiliar Administrativo', 'Suporte à secretaria e gestão', 1),
('Serviços Gerais', 'Manutenção e limpeza', 1);

-- 14. Locais de Acompanhamento Médico
INSERT INTO lookup.locais_acompanhamento_medico (nome, descricao, criado_por_id) VALUES
('UBS', 'Unidade Básica de Saúde (Postinho)', 1),
('AME', 'Ambulatório Médico de Especialidades', 1),
('CAPS', 'Centro de Atenção Psicossocial', 1),
('Hospital Público', 'Atendimento hospitalar municipal/estadual', 1),
('Clínica Particular', 'Atendimento via convênio ou particular', 1);

-- 15. Países
INSERT INTO lookup.paises (nome, criado_por_id) VALUES
('Brasil', 1),
('Argentina', 1),
('Paraguai', 1),
('Uruguai', 1);
