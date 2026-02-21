# 📘 Documentação Técnica - ERP ONG Sementes do Amanhã

## 1. Visão Geral do Sistema

### ✅ Objetivo do Sistema
O **ERP Sementes do Amanhã** é uma plataforma de gestão integrada desenvolvida para otimizar os processos administrativos e pedagógicos da ONG. O sistema visa centralizar o cadastro de beneficiários, gestão de oficinas, acompanhamento social e controle de funcionários, eliminando o uso de planilhas descentralizadas e papelada excessiva.

**Público-alvo:** Administradores da ONG, Assistentes Sociais, Educadores e Equipe de RH.

### ✅ Escopo
**O que o sistema faz:**
*   **Gestão Educacional:** Cadastro de alunos, matrículas em oficinas, controle de frequência e diário de classe.
*   **Gestão Social:** Cadastro de famílias, análise de vulnerabilidade social, visitas domiciliares e composição familiar.
*   **Gestão de Pessoas:** Cadastro de funcionários e voluntários.
*   **Dashboard:** Visualização de métricas e indicadores de desempenho (KPIs).

**O que o sistema NÃO faz (nesta versão):**
*   Processamento de pagamentos ou doações financeiras online.
*   Gestão contábil/fiscal profunda (apenas controle básico de benefícios).
*   Portal do aluno (acesso externo para beneficiários).

### ✅ Tecnologias Utilizadas
*   **Back-end:** Java 21, Spring Boot 3.x (Web, Data JPA, Security, Validation).
*   **Front-end:** Angular 17+ (Standalone Components, Signals, TailwindCSS).
*   **Banco de Dados:** PostgreSQL (Recomendado/Padrão).
*   **Infraestrutura:** Docker, Docker Compose.
*   **Build Tools:** Maven (Back), NPM (Front).

---

## 2. Arquitetura

### ✅ Diagrama de Arquitetura (Conceitual)

O sistema segue uma arquitetura monolítica modular, separada em camadas bem definidas, comunicando-se via REST.

```mermaid
[Client (Browser)]  <-- HTTPS/JSON -->  [Load Balancer / Nginx]
                                              |
                                              v
                                     [Spring Boot Application]
                                     |   (Security Filter)   |
                                     |   (Controllers)       |
                                     |   (Services)          |
                                     |   (Repositories)      |
                                              |
                                              v
                                     [PostgreSQL Database]
```

*   **Front-end:** SPA (Single Page Application) em Angular.
*   **Back-end:** API RESTful stateless.
*   **Autenticação:** Stateful via **Sessão e Cookies** (JSESSIONID).

---

## 3. Estrutura do Projeto

### ✅ Organização de Pacotes

O projeto visa adotar uma estrutura baseada em **Domain-Driven Design (DDD)** simplificado, organizando o código por módulos de negócio (features) e não apenas por camadas técnicas.

#### Back-end (`src/main/java/br/ong/sementesamanha/erp`)
*   `modules/`
    *   `education/`: Núcleo do sistema (Alunos, Oficinas).
    *   `social/`: Assistência social (Famílias, Visitas).
    *   `admin/`: Controle de acesso e configurações.
    *   Dentro de cada módulo:
        *   `domain/`: Entidades JPA e Enums.
        *   `application/`: DTOs e Services (Regras de negócio).
        *   `infrastructure/`: Controllers, Repositories, Mappers e Specs.

> ⚠️ **Nota:** A separação modular completa no backend ainda está em andamento (ver Débitos Técnicos).

#### Front-end (`src/app`)
*   `core/`: Serviços globais (Auth, Interceptors, Guards).
*   `shared/`: Componentes reutilizáveis (Cards, Dialogs, Badges), Diretivas, Pipes.
*   `modules/`:
    *   `dashboard/`: Telas de visão geral.
    *   `education/`: Telas de alunos, oficinas e funcionários.
    *   `auth/`: Login e recuperação de senha.

---

## 4. Modelagem de Dados

### ✅ Modelo de Dados (Principais Entidades)

*   **IndividualPerson (Pessoa Física):** Tabela base contendo dados comuns (Nome, CPF, Data Nasc., Endereço).
*   **Student (Aluno):** Vinculado a uma `IndividualPerson`. Contém dados escolares e de saúde.
*   **Employee (Funcionário):** Vinculado a uma `IndividualPerson` e um `User`. Contém dados de cargo.
*   **Workshop (Oficina):** Atividade oferecida (Ex: Música, Futebol).
*   **WorkshopSession (Sessão):** Ocorrência específica de uma oficina (Turma/Horário).
*   **WorkshopEnrollment (Matrícula):** Vínculo N:N entre Aluno e Oficina.
*   **WorkshopPresence (Presença):** Registro de comparecimento vinculado à Matrícula e Sessão.
*   **Family (Família):** Agregador de membros familiares e condições habitacionais.

### ✅ Regras de Banco de Dados
*   **Constraints:** Chaves estrangeiras (`FK`) garantem integridade referencial (ex: não é possível excluir um aluno se houver matrículas ativas).
*   **Auditoria:** Entidades estendem `Auditable`, registrando automaticamente `created_at`, `updated_at` e `created_by`.

---

## 5. APIs e Integrações

### ✅ Endpoints Principais

A API segue o padrão REST nível 2.

| Recurso | Método | Endpoint | Descrição |
| :--- | :--- | :--- | :--- |
| **Auth** | POST | `/auth/login` | Autentica usuário e retorna Cookie de Sessão. |
| **Students** | GET | `/students/preview` | Lista resumida de alunos (com filtros). |
| **Students** | POST | `/students` | Cria um novo aluno (com guardiões e dados médicos). |
| **Workshops** | GET | `/workshops/{id}` | Detalhes completos da oficina e sessões. |
| **Workshops** | POST | `/workshops/sessions` | Cria uma nova sessão para uma oficina. |
| **Employees** | GET | `/employees` | Listagem de funcionários. |

---

## 6. Regras de Negócio

### Fluxos Principais
1.  **Cadastro de Aluno:**
    *   Obrigatório vincular a pelo menos um Responsável Legal (Guardian).
    *   Obrigatório preencher dados de endereço e contato.

2.  **Gestão de Oficinas:**
    *   Uma oficina tem um limite de vagas (`enrollmentLimit`).
    *   O sistema calcula a porcentagem de ocupação baseada nas matrículas ativas.
    *   A frequência é calculada baseada na presença nas sessões ocorridas após a data de matrícula do aluno.

---

## 7. Como Rodar o Projeto

### ✅ Pré-requisitos
*   Docker instalado na máquina.

### ✅ Configuração de Ambiente (.env)

Antes de iniciar, crie um arquivo `.env` na raiz do projeto com as seguintes variáveis para configurar o banco de dados:

```env
POSTGRES_DB=ongdb
POSTGRES_USER=onguser
POSTGRES_PASSWORD=minhaSenhaPostgres
BACKUP_KEEP_DAYS=14
GPG_PASS=meuGPGPassword
```

### ✅ Setup e Execução

1.  **Subir a Aplicação:**
    Para subir todo o ambiente (Banco de Dados e Aplicação Backend/Frontend) com build automático:
    ```bash
    docker compose --profile db --profile app up --build --attach-dependencies
    ```

2.  **Inicializar o Banco de Dados:**
    Após o banco de dados subir pela primeira vez, é **importante** executar os scripts SQL localizados na pasta `db/` para criar as tabelas e popular os dados iniciais (domínios, usuário admin).
    *   **Importante:** Utilize as credenciais definidas no arquivo `.env` (usuário `POSTGRES_USER` e senha `POSTGRES_PASSWORD`) para se conectar ao banco de dados e executar os scripts.
    *   Execute os scripts na ordem numérica (ex: `1 - ...`, `2 - ...`).

3.  **Acesso:**
    *   Aplicação: `http://localhost`
    *   **Login Padrão:**
        *   Usuário: `admin`
        *   Senha: `admin`

---

## 8. Segurança

*   **Autenticação:** Spring Security configurado para autenticação via **Sessão/Cookie**.
*   **CORS:** Configurado para aceitar requisições apenas da origem do front-end (localhost:4200 em dev).
*   **Senhas:** Armazenadas com hash BCrypt. Nenhuma senha é salva em texto plano.

---

## 9. 🚧 Débitos Técnicos e Melhorias Futuras

Esta seção lista pontos conhecidos que precisam de atenção ou refatoração futura.

### Arquitetura e Código
*   **Modularização do Backend:** A estrutura de pacotes sugere módulos independentes, mas o código atual ainda possui acoplamento entre domínios que deve ser refatorado para respeitar melhor os limites do DDD.
*   **Testes Automatizados:** O sistema atualmente **não possui cobertura de testes** (unitários ou integração). A meta futura é cobrir as principais regras de negócio.

### Regras de Negócio e Validações
*   **Controle de Acesso Granular (RBAC):** Falta implementar a restrição onde apenas usuários com perfil `ADMIN` ou `COORDENADOR` podem criar novas oficinas.
*   **Restrição de Educador:** Falta implementar a regra que permite apenas ao educador responsável lançar chamadas/sessões em suas respectivas oficinas.
*   **Unicidade de CPF:** Não há validação impedindo o cadastro de múltiplos registros (Pessoas) com o mesmo CPF.

---

## 10. Monitoramento e Observabilidade

*   **Logs:** Logs estruturados no console (padrão Spring Boot).
*   **Health Check:** Endpoint `/actuator/health` disponível para verificação de status da aplicação e conexão com banco.

---

## 11. Versionamento

*   O projeto utiliza **Semantic Versioning (SemVer)**.
*   **Commits:** Seguem o padrão *Conventional Commits* (ex: `feat: add workshop session`, `fix: student filter`).
