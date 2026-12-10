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

## 2. Arquitetura e System Design na AWS

### ✅ Diagrama de Arquitetura em Nuvem (AWS System Design)

A infraestrutura foi desenhada para a AWS visando alta disponibilidade, segurança em camadas (VPC multi-tier) e otimização de custos para o contexto da ONG:

```mermaid
flowchart TD
    Users(["Usuários / Navegadores"])

    subgraph Edge ["AWS Edge Network (Ponto Único de Entrada - Zero Taxa Fixa)"]
        CF["Amazon CloudFront (CDN + SSL)"]
        S3["Amazon S3 Bucket (Frontend Angular SPA)"]
        HttpApi["Amazon API Gateway HTTP (Serverless / Taxa Fixa = $0)"]
    end

    subgraph AWS_VPC ["AWS VPC Otimizada (Multi-AZ 10.0.0.0/16)"]
        subgraph PublicSubnets ["Subnets Públicas (Sem NAT Gateway e Sem ALB)"]
            VpcLink["API Gateway VPC Link"]
            IGW["Internet Gateway"]
            subgraph FargateTasks ["ECS Service (Fargate) com AWS Cloud Map"]
                Task1["Spring Boot Task 1"]
                Task2["Spring Boot Task 2 (Auto-scaling N réplicas)"]
            end
        end

        subgraph PrivateDBSubnets ["Subnets Isoladas - Banco de Dados"]
            RDS[("Amazon RDS PostgreSQL 15")]
        end
    end

    subgraph AutomationSecurity ["Segurança, Automação & Observabilidade"]
        SM["AWS Secrets Manager (Credenciais Seguras)"]
        Scheduler["Amazon EventBridge Scheduler (Start/Stop RDS 100% Grátis)"]
        CW["Amazon CloudWatch Logs"]
        ECR["Amazon ECR (Docker Registry)"]
        AutoSchedule["Application Auto Scaling (Fargate Desliga 22h / Liga 06:30h)"]
    end

    %% Fluxos de Conexão
    Users -->|"Acesso Web (HTTPS)"| CF
    CF -->|"/* (Rotas do App)"| S3
    CF -->|"/api/* (Chamadas REST com Cookie/Sessão)"| HttpApi
    HttpApi -->|"VPC Link Privado"| VpcLink
    VpcLink -->|"Multivalue DNS (Cloud Map)"| Task1
    VpcLink -->|"Multivalue DNS (Cloud Map)"| Task2
    SM -.->|"Injeção segura de credenciais"| Task1
    Task1 -->|"Conexão PostgreSQL :5432"| RDS
    Task2 -->|"Conexão PostgreSQL :5432"| RDS
    Scheduler -.->|"Stop 22:05 / Start 06:15"| RDS
    AutoSchedule -.->|"Scale Down 22:00 / Scale Up 06:30"| Task1
    Task1 -.->|"Egress direto via IGW (Assign Public IP)"| IGW
    Task1 -.->|"Logs"| CW
    ECR -.->|"Pull de Imagem"| Task1
```

### ✅ Camadas da Infraestrutura
1. **Frontend & Ponto de Entrada Único (Edge):** **Amazon CloudFront** unifica Frontend (Angular no S3) e Backend (API Gateway em `/api/*`). Isso elimina problemas de CORS, preserva cookies de autenticação (`JSESSIONID`) e **possui taxa fixa de $0/mês**.
2. **Backend Serverless & Balanceamento de Carga:** **Amazon API Gateway HTTP** integrado com **AWS Cloud Map (Service Discovery)** e VPC Link. Permite escalar para **múltiplas réplicas ECS Fargate** balanceando o tráfego de forma nativa e automática, **sem precisar de Application Load Balancer (ALB)**.
3. **Agendamento Noturno 100% Automatizado:**
   * **ECS Fargate:** Escala para 0 réplicas às 22:00 e retorna para 1 réplica às 06:30 (Segunda a Sexta) via `Application Auto Scaling`.
   * **RDS PostgreSQL:** Instância entra em estado *Stop* às 22:05 e é reiniciada às 06:15 via **Amazon EventBridge Scheduler** (custo zero de execução).
4. **Banco de Dados (Isolado):** **Amazon RDS PostgreSQL** em subnets estritamente isoladas, aceitando conexões exclusivamente originadas do Security Group do ECS.
5. **Segurança de Credenciais:** **AWS Secrets Manager** gera automaticamente senhas randômicas e injeta diretamente na memória da tarefa Fargate.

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

---

## 13. 💡 Gestão de Custos e Benefícios para ONGs

### 💰 Otimizações de Custo Aplicadas na Infraestrutura
1. **Sem NAT Gateway:** As tarefas ECS Fargate utilizam saída direta pelo Internet Gateway via subnets públicas, com o **Security Group bloqueando 100% de conexões externas diretas** e permitindo tráfego somente através do Application Load Balancer. Isso elimina a taxa fixa de aproximadamente **$33/mês** do NAT Gateway da AWS.
2. **Desligamento Fora do Expediente (Scheduled Scaling):** O ECS Service conta com agendamento via `Application Auto Scaling` para zerar o número de tarefas das **22:00 às 06:30** e durante os fins de semana, reduzindo o consumo de vCPU e memória do Fargate em mais de **60%**.
3. **Secrets Manager Automatizado:** Credenciais de banco seguras e randômicas sem necessidade de intervenção humana ou risco de vazamento em código.

### 🎁 Programa de Créditos AWS para ONGs (TechSoup)
* A organização tem direito ao **[AWS Nonprofits Credit Program](https://aws.amazon.com/nonprofits/)** (acessível no Brasil através da **TechSoup Brasil**).
* Este programa concede anualmente entre **US$ 1.000 e US$ 2.000 em créditos de nuvem AWS**, o que é suficiente para custear 100% desta infraestrutura por um ano inteiro ou mais.
* **Passo a passo sugerido:**
  1. Cadastrar a ONG na [TechSoup Brasil](https://www.techsoupbrasil.org.br/).
  2. Solicitar o token de validação de organização sem fins lucrativos.
  3. Resgatar os créditos no console AWS em *Billing and Cost Management -> Credits*.


### Passo a Passo para Deploy na AWS

1. **Configurar Credenciais da AWS:**
   ```bash
   aws configure
   ```

2. **Preparar Variáveis do Ambiente:**
   ```bash
   cd terraform/environments/prod
   cp terraform.tfvars.example terraform.tfvars
   # Edite o arquivo terraform.tfvars definindo db_password e variáveis desejadas
   ```

3. **Inicializar e Aplicar o Terraform:**
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

4. **Publicação dos Artefatos:**
   * **Backend:** Fazer build da imagem Docker do Spring Boot, efetuar login no ECR retornado pelo output `ecr_repository_url`, taggear e dar `docker push`.
   * **Frontend:** Gerar o build do Angular (`ng build --configuration production`) e sincronizar no bucket S3 retornado por `frontend_s3_bucket`:
     ```bash
     aws s3 sync ./dist/ s3://<frontend_s3_bucket>/ --delete
     aws cloudfront create-invalidation --distribution-id <cloudfront_distribution_id> --paths "/*"
     ```

