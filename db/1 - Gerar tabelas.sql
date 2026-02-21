/* SCRIPT DDL UNIFICADO E MODERNIZADO
   BANCO: POSTGRESQL
   PADRÃO: Best Practices (Snake Case, Nomes Completos, Auditoria Integrada)
*/

-- =================================================================
-- 1. ESTRUTURA DE SCHEMAS
-- =================================================================
CREATE SCHEMA IF NOT EXISTS sistema;   -- Controle de Acesso e Config
CREATE SCHEMA IF NOT EXISTS lookup;    -- Tabelas Auxiliares / Enums (Antigo Dominio)
CREATE SCHEMA IF NOT EXISTS pessoas;   -- Core de Dados PF/PJ
CREATE SCHEMA IF NOT EXISTS rh;        -- Recursos Humanos
CREATE SCHEMA IF NOT EXISTS social;    -- Assistência Social
CREATE SCHEMA IF NOT EXISTS academico; -- Gestão Educacional

-- =================================================================
-- 2. SCHEMA: SISTEMA (Usuários e Acessos)
-- =================================================================

CREATE TABLE sistema.usuarios (
                                  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                  login VARCHAR(50) NOT NULL UNIQUE,
                                  senha_hash VARCHAR(255) NOT NULL,
                                  ativo BOOLEAN DEFAULT TRUE,

    -- Auditoria
                                  criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                  criado_por_id BIGINT NOT NULL, -- Constraint adicionada posteriormente (auto-referência)
                                  atualizado_em TIMESTAMP,
                                  atualizado_por_id BIGINT
);

CREATE TABLE sistema.grupos_acesso (
                                       id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                       nome VARCHAR(50) NOT NULL UNIQUE,
                                       descricao TEXT,

                                       criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                       criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                       atualizado_em TIMESTAMP,
                                       atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE sistema.usuarios_grupos (
                                         usuario_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                         grupo_id BIGINT NOT NULL REFERENCES sistema.grupos_acesso(id),
                                         criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                         criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                         PRIMARY KEY (usuario_id, grupo_id)
);

-- Adicionando FK circular de auditoria em usuarios
ALTER TABLE sistema.usuarios ADD CONSTRAINT fk_usr_atualizador FOREIGN KEY (atualizado_por_id) REFERENCES sistema.usuarios(id);

-- Comentários
COMMENT ON TABLE sistema.usuarios IS 'Tabela de Usuários do Sistema com credenciais de acesso.';
COMMENT ON TABLE sistema.grupos_acesso IS 'Perfis ou Grupos de permissão de acesso.';

-- =================================================================
-- 3. SCHEMA: LOOKUP (Tabelas Auxiliares)
-- =================================================================

CREATE TABLE lookup.cargos (
                               id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                               nome VARCHAR(50) NOT NULL UNIQUE,
                               descricao VARCHAR(100) NOT NULL,
                               criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                               criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                               atualizado_em TIMESTAMP,
                               atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE lookup.periodos (
                                 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                 nome VARCHAR(50) NOT NULL UNIQUE,
                                 descricao VARCHAR(100) NOT NULL,
                                 criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                 criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                 atualizado_em TIMESTAMP,
                                 atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE lookup.status_ensino (
                                      id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                      nome VARCHAR(50) NOT NULL UNIQUE,
                                      descricao VARCHAR(100) NOT NULL,
                                      criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                      criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                      atualizado_em TIMESTAMP,
                                      atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE lookup.niveis_ensino (
                                      id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                      nome VARCHAR(50) NOT NULL UNIQUE,
                                      descricao VARCHAR(100) NOT NULL,
                                      criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                      criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                      atualizado_em TIMESTAMP,
                                      atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE lookup.graus_parentesco (
                                         id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                         nome VARCHAR(50) NOT NULL UNIQUE,
                                         descricao VARCHAR(100) NOT NULL,
                                         criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                         criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                         atualizado_em TIMESTAMP,
                                         atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE lookup.origens_inscricao (
                                          id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                          nome VARCHAR(50) NOT NULL UNIQUE,
                                          descricao VARCHAR(100) NOT NULL,
                                          criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                          criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                          atualizado_em TIMESTAMP,
                                          atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE lookup.sexos (
                              id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                              nome VARCHAR(50) NOT NULL UNIQUE,
                              sigla CHAR(1),
                              criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                              criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                              atualizado_em TIMESTAMP,
                              atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE lookup.paises (
                               id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                               nome VARCHAR(50) NOT NULL UNIQUE,
                               criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                               criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                               atualizado_em TIMESTAMP,
                               atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE lookup.tipos_oficina (
                                      id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                      nome VARCHAR(50) NOT NULL UNIQUE,
                                      descricao VARCHAR(100) NOT NULL,
                                      criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                      criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                      atualizado_em TIMESTAMP,
                                      atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE lookup.beneficios_economicos (
                                              id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                              nome VARCHAR(50) NOT NULL UNIQUE,
                                              descricao VARCHAR(100) NOT NULL,
                                              criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                              criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                              atualizado_em TIMESTAMP,
                                              atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE lookup.tipos_documento (
                                        id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                        nome VARCHAR(50) NOT NULL UNIQUE,
                                        descricao VARCHAR(100) NOT NULL,
                                        criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                        criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                        atualizado_em TIMESTAMP,
                                        atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE lookup.racas (
                              id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                              nome VARCHAR(50) NOT NULL UNIQUE,
                              criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                              criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                              atualizado_em TIMESTAMP,
                              atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE lookup.estados_civis (
                                      id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                      nome VARCHAR(50) NOT NULL UNIQUE,
                                      criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                      criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                      atualizado_em TIMESTAMP,
                                      atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE lookup.tipos_domicilio (
                                        id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                        nome VARCHAR(50) NOT NULL UNIQUE,
                                        descricao VARCHAR(100) NOT NULL,
                                        criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                        criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                        atualizado_em TIMESTAMP,
                                        atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE lookup.locais_acompanhamento_medico (
                                                     id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                                     nome VARCHAR(50) NOT NULL UNIQUE,
                                                     descricao VARCHAR(100) NOT NULL,
                                                     criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                                     criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                                     atualizado_em TIMESTAMP,
                                                     atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

-- =================================================================
-- 4. SCHEMA: PESSOAS (Central de Cadastros)
-- =================================================================

CREATE TABLE pessoas.cadastro (
                                  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                  tipo_pessoa INT NOT NULL CHECK (tipo_pessoa IN (1, 2)), -- 1: Física, 2: Jurídica
    -- Auditoria
                                  criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                  criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                  atualizado_em TIMESTAMP,
                                  atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE pessoas.fisicas (
                                 pessoa_id BIGINT PRIMARY KEY REFERENCES pessoas.cadastro(id),
                                 nome VARCHAR(255) NOT NULL,
                                 naturalidade_id BIGINT REFERENCES lookup.paises(id),
                                 raca_id BIGINT REFERENCES lookup.racas(id),
                                 data_nascimento DATE,
                                 sexo_id BIGINT REFERENCES lookup.sexos(id),
                                 nome_pai VARCHAR(255),
                                 nome_mae VARCHAR(255),

                                 atualizado_em TIMESTAMP,
                                 atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE pessoas.juridicas (
                                   pessoa_id BIGINT PRIMARY KEY REFERENCES pessoas.cadastro(id),
                                   razao_social VARCHAR(255) NOT NULL,
                                   nome_fantasia VARCHAR(255),

                                   atualizado_em TIMESTAMP,
                                   atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE pessoas.enderecos (
                                   id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                   pessoa_id BIGINT NOT NULL REFERENCES pessoas.cadastro(id),
                                   cep VARCHAR(10),
                                   numero VARCHAR(20),
                                   complemento VARCHAR(100),
                                   bairro VARCHAR(100),
                                   logradouro VARCHAR(150),
                                   cidade_nome VARCHAR(100),
                                   uf_sigla CHAR(2),

                                   criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                   criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                   atualizado_em TIMESTAMP,
                                   atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE pessoas.contatos (
                                  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                  pessoa_id BIGINT NOT NULL REFERENCES pessoas.cadastro(id),
                                  telefone_fixo VARCHAR(20),
                                  celular VARCHAR(20),
                                  possui_whatsapp BOOLEAN DEFAULT FALSE,
                                  email VARCHAR(150),

                                  criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                  criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                  atualizado_em TIMESTAMP,
                                  atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE pessoas.documentos (
                                    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                    pessoa_id BIGINT NOT NULL REFERENCES pessoas.cadastro(id),
                                    tipo_documento_id BIGINT NOT NULL REFERENCES lookup.tipos_documento(id),
                                    numero VARCHAR(50) NOT NULL,
                                    dados_extras JSONB,
                                    ativo BOOLEAN DEFAULT TRUE,

                                    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                    criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                    atualizado_em TIMESTAMP,
                                    atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE pessoas.escolaridade (
                                      pessoa_id BIGINT NOT NULL REFERENCES pessoas.cadastro(id),
                                      instituicao_nome VARCHAR(200),
                                      nivel_ensino_id BIGINT REFERENCES lookup.niveis_ensino(id),
                                      periodo_id BIGINT REFERENCES lookup.periodos(id),
                                      status_ensino_id BIGINT REFERENCES lookup.status_ensino(id),

                                      PRIMARY KEY (pessoa_id),
                                      atualizado_em TIMESTAMP,
                                      atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

-- =================================================================
-- 5. SCHEMA: RH (Recursos Humanos)
-- =================================================================

CREATE TABLE rh.funcionarios (
                                 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                 pessoa_id BIGINT NOT NULL REFERENCES pessoas.cadastro(id),
                                 cargo_id BIGINT REFERENCES lookup.cargos(id),
                                 usuario_sistema_id BIGINT REFERENCES sistema.usuarios(id),

                                 criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                 criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                 atualizado_em TIMESTAMP,
                                 atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

-- =================================================================
-- 6. SCHEMA: SOCIAL (Assistência)
-- =================================================================

CREATE TABLE social.familias (
                                 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                 tipo_domicilio_id BIGINT REFERENCES lookup.tipos_domicilio(id),
                                 avaliacao_familiar TEXT,
                                 data_vencimento_info DATE,
                                 cras_referencia VARCHAR(100),

                                 criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                 criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                 atualizado_em TIMESTAMP,
                                 atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE social.membros_familia (
                                        id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                        familia_id BIGINT NOT NULL REFERENCES social.familias(id),
                                        nome VARCHAR(255) NOT NULL,
                                        profissao VARCHAR(100),
                                        renda_mensal NUMERIC(15, 2),
                                        parentesco_id BIGINT REFERENCES lookup.graus_parentesco(id),
                                        ativo BOOLEAN DEFAULT TRUE,

                                        criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                        criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id)
);

CREATE TABLE social.visitas_domiciliares (
                                             id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                             familia_id BIGINT NOT NULL REFERENCES social.familias(id),
                                             data_visita TIMESTAMP NOT NULL,
                                             resumo VARCHAR(255),
                                             relatorio_completo TEXT,

                                             criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                             criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id)
);

CREATE TABLE social.familias_beneficios (
                                            familia_id BIGINT NOT NULL REFERENCES social.familias(id),
                                            beneficio_id BIGINT NOT NULL REFERENCES lookup.beneficios_economicos(id),
                                            criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                            criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                            PRIMARY KEY (familia_id, beneficio_id)
);

CREATE TABLE social.riscos_familiares (
                                          id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                          familia_id BIGINT NOT NULL REFERENCES social.familias(id),
                                          descricao_risco TEXT,
                                          is_prioridade BOOLEAN DEFAULT FALSE,

                                          criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                          criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id)
);

-- =================================================================
-- 7. SCHEMA: ACADÊMICO (Alunos e Atividades)
-- =================================================================

CREATE TABLE academico.alunos (
                                  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                  pessoa_id BIGINT NOT NULL REFERENCES pessoas.cadastro(id),
                                  origem_inscricao_id BIGINT REFERENCES lookup.origens_inscricao(id),
                                  possui_autonomia_transporte BOOLEAN DEFAULT FALSE,
                                  responsavel_transporte VARCHAR(255),
                                  periodo_preferencial_id BIGINT REFERENCES lookup.periodos(id),
                                  data_matricula DATE NOT NULL,
                                  ativo BOOLEAN DEFAULT TRUE,

                                  criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                  criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                  atualizado_em TIMESTAMP,
                                  atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE academico.responsaveis_legais (
                                               id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                               pessoa_id BIGINT NOT NULL REFERENCES pessoas.cadastro(id),
                                               criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                               criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                               atualizado_em TIMESTAMP,
                                               atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE academico.alunos_responsaveis (
                                               aluno_id BIGINT NOT NULL REFERENCES academico.alunos(id),
                                               responsavel_id BIGINT NOT NULL REFERENCES academico.responsaveis_legais(id),
                                               parentesco_id BIGINT REFERENCES lookup.graus_parentesco(id),
                                               criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                               criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                               PRIMARY KEY (aluno_id, responsavel_id)
);

CREATE TABLE academico.condicoes_domiciliares (
                                                  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                                  aluno_id BIGINT NOT NULL REFERENCES academico.alunos(id),
                                                  familia_id BIGINT REFERENCES social.familias(id),
                                                  estado_civil_pais_id BIGINT REFERENCES lookup.estados_civis(id),
                                                  mantem_contato_conjuge BOOLEAN,
                                                  fica_sozinho_casa BOOLEAN,
                                                  criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                                  criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                                  atualizado_em TIMESTAMP,
                                                  atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE academico.prontuarios_saude (
                                             id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                             aluno_id BIGINT NOT NULL REFERENCES academico.alunos(id),
                                             ubs_referencia VARCHAR(200),
                                             usa_oculos BOOLEAN,
                                             data_vencimento_info DATE,
                                             criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                             criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                             atualizado_em TIMESTAMP,
                                             atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE academico.medicamentos_aluno (
                                              id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                              prontuario_id BIGINT NOT NULL REFERENCES academico.prontuarios_saude(id),
                                              nome_medicamento VARCHAR(200) NOT NULL,
                                              frequencia VARCHAR(100),
                                              dosagem VARCHAR(50),
                                              criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                              criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                              atualizado_em TIMESTAMP,
                                              atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE academico.tratamentos_medicos (
                                               id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                               prontuario_id BIGINT NOT NULL REFERENCES academico.prontuarios_saude(id),
                                               descricao_tratamento TEXT,
                                               observacoes TEXT,
                                               local_acompanhamento_id BIGINT REFERENCES lookup.locais_acompanhamento_medico(id),
                                               criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                               criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                               atualizado_em TIMESTAMP,
                                               atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE academico.apontamentos_aluno (
                                               id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                               aluno_id BIGINT NOT NULL REFERENCES academico.alunos(id),
                                               is_positivo BOOLEAN,
                                               resumo VARCHAR(255),
                                               descricao_completa TEXT,
                                               data_apontamento TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                                               registrado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                               atualizado_em TIMESTAMP,
                                               atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE academico.oficinas (
                                id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                nome_oficina VARCHAR(200) NOT NULL,
                                maximo_participantes INT NOT NULL,
                                ativo BOOLEAN DEFAULT TRUE,
                                criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                atualizado_em TIMESTAMP,
                                atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE academico.oficina_matriculas (
                                            id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                            oficina_id BIGINT REFERENCES academico.oficinas(id),
                                            aluno_id BIGINT REFERENCES academico.alunos(id),
                                            ativo BOOLEAN DEFAULT TRUE,
                                            criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                            criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                            atualizado_em TIMESTAMP,
                                            atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE academico.oficina_sessoes (
                                    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                    oficina_id BIGINT REFERENCES academico.oficinas(id),
                                    educador_responsavel_id BIGINT REFERENCES rh.funcionarios(id),
                                    link_lista_presenca VARCHAR(500),
                                    descricao TEXT,
                                    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                    criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                    atualizado_em TIMESTAMP,
                                    atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE academico.oficina_presencas (
                                         id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                         sessao_oficina_id BIGINT NOT NULL REFERENCES academico.oficina_sessoes(id),
                                         matricula_id BIGINT NOT NULL REFERENCES academico.oficina_matriculas(id),
                                         ativo BOOLEAN DEFAULT TRUE,
                                         criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                         criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                         atualizado_em TIMESTAMP,
                                         atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

CREATE TABLE academico.oficina_apontamentos (
                                            id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                            sessao_oficina_id BIGINT NOT NULL REFERENCES academico.oficina_sessoes(id),
                                            apontamento_id BIGINT NOT NULL REFERENCES academico.apontamentos_aluno(id)
);

CREATE TABLE academico.interacao_social (
                                            id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                            aluno_id BIGINT NOT NULL REFERENCES academico.alunos(id),
                                            nivel_interacao INT,
                                            grupo_social_descricao VARCHAR(100),
                                            criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                            criado_por_id BIGINT NOT NULL REFERENCES sistema.usuarios(id),
                                            atualizado_em TIMESTAMP,
                                            atualizado_por_id BIGINT REFERENCES sistema.usuarios(id)
);

-- Indexes
CREATE INDEX idx_pes_tipo ON pessoas.cadastro(tipo_pessoa);
CREATE INDEX idx_pf_nat ON pessoas.fisicas(naturalidade_id);
CREATE INDEX idx_end_pes ON pessoas.enderecos(pessoa_id);
CREATE INDEX idx_doc_pes ON pessoas.documentos(pessoa_id);
CREATE INDEX idx_doc_numero ON pessoas.documentos(numero);
CREATE INDEX idx_fun_pes ON rh.funcionarios(pessoa_id);
CREATE INDEX idx_fam_dom ON social.familias(tipo_domicilio_id);
CREATE INDEX idx_mem_fam ON social.membros_familia(familia_id);
CREATE INDEX idx_aln_pes ON academico.alunos(pessoa_id);
CREATE INDEX idx_aln_per ON academico.alunos(periodo_preferencial_id);
CREATE INDEX idx_prontuario_aln ON academico.prontuarios_saude(aluno_id);
CREATE INDEX idx_ocorrencia_aln ON academico.apontamentos_aluno(aluno_id);
CREATE INDEX idx_ofc_edu ON academico.oficina_sessoes(educador_responsavel_id);

-- Comments
COMMENT ON TABLE pessoas.cadastro IS 'Tabela Mestra de Pessoas (Generalização PF/PJ).';
COMMENT ON TABLE pessoas.fisicas IS 'Dados específicos de Pessoa Física.';
COMMENT ON TABLE pessoas.juridicas IS 'Dados específicos de Pessoa Jurídica.';
COMMENT ON TABLE academico.alunos IS 'Cadastro principal dos alunos/educandos.';
COMMENT ON TABLE academico.apontamentos_aluno IS 'Registro de comportamentos e acontecimentos diários.';
COMMENT ON TABLE academico.prontuarios_saude IS 'Ficha unificada de saúde do aluno.';