# Copilot / AI Agent Instructions for ong-sementes-amanha (ERP)

These instructions help AI coding agents be productive in this Java Spring Boot repository.

1. Project Overview
- **Stack:** Java 21, Spring Boot 4 (parent in `erp/pom.xml`), Maven wrapper (`erp/mvnw`).
- **Modules:** code lives under `erp/src/main/java/br/ong/sementesamanha/erp/modules/` organized by feature (e.g. `education`).
- **Layers/patterns:** each feature uses packages named `application` (DTOs), `domain` (entities, VOs), and `infraestructure` (controllers). Note: the project consistently uses the misspelling `infraestructure` — preserve this when creating or moving files.

2. How to build, run and test
- Build with the project's Maven wrapper from the `erp` folder: `cd erp && ./mvnw clean package`.
- Run the app in dev: `cd erp && ./mvnw spring-boot:run`.
- Run tests: `cd erp && ./mvnw test`.
- Produced artifact: `erp/target/erp-0.0.1-SNAPSHOT.jar` — run with `java -jar` if needed.
- Docker-compose exists at repository root; to start containerized services: `docker compose up -d` (verify service names in `docker-compose.yml`).

3. Key files and examples (quick references)
- Application entry: `erp/src/main/java/br/ong/sementesamanha/erp/ErpApplication.java`.
- Example controller: `erp/src/main/java/.../education/infraestructure/controllers/StudentController.java` — routes under `/student`, example endpoint `GET /student/preview` returning `StudentPreviewDTO`.
- DTO example: `StudentPreviewDTO` is implemented as a Java `record` at `application/dtos/StudentPreviewDTO.java`.
- Domain entities: see `domain/entities/IndividualPerson.java` and `Person.java`. Entities currently mix access styles (some public fields, some private fields without accessors) — prefer to follow existing visibility to avoid breaking code unless refactoring intentionally.

4. Project-specific conventions and gotchas
- Package spelling: use `infraestructure` (not `infrastructure`) when adding controller or web-layer classes.
- DTOs are often Java `record`s (immutable data carriers). Use records when appropriate for simple read models.
- Entities mix plain fields and records: do not assume Lombok is applied everywhere — Lombok is a dependency but classes in codebase may be plain POJOs.
- Controller classes may be package-private (no `public` modifier) and still annotated with `@RestController`. Do not change visibility unless necessary.
- Java version: set to 21 in `erp/pom.xml`. Ensure code generation and local environment target Java 21.

5. Integrations and external dependencies
- Database: development uses H2 (runtime dependency) and Postgres is listed for runtime. Configuration lives in `erp/src/main/resources/application.properties` (inspect for datasource profiles).
- Security: Spring Security is included — be cautious modifying authentication-related configuration or endpoints.
- Docker/backup: there is a `backup/` folder with its own `Dockerfile` and scripts. Check `docker-compose.yml` for how services are composed.

6. When editing code, follow these practical rules for AI edits
- Preserve package structure and the `infraestructure` spelling.
- Prefer minimal, focused changes. If changing field visibility or adding getters/setters, update only the affected classes and associated usages.
- If adding new endpoints, register them under the existing module package for that feature (e.g., `modules/education/infraestructure/controllers`).
- Use the Maven wrapper (`erp/mvnw`) in commands and CI to avoid JDK/maven-version mismatch.

7. Tests and verification
- After changes, run `cd erp && ./mvnw -DskipTests=false test` and ensure `ErpApplicationTests` passes (currently only context load test).
- For quick sanity, run `cd erp && ./mvnw spring-boot:run` and hit sample endpoint:

  curl 'http://localhost:8080/student/preview?studentName=nomeEstudante'

8. Editing README or docs
- There is no top-level `README.md`. If you add one, reference the `erp` subfolder and include the basic build/run commands above.

9. Examples of code patterns to follow
- Controller returning DTO record:

  - `StudentController` returns `List<StudentPreviewDTO>` and uses `@RequestMapping("/student")` + `@GetMapping("/preview")`.

 - Domain entity example:

  - `IndividualPerson` fields live in `domain/entities/IndividualPerson.java` and reference other domain types (e.g. `PersonAddress`, `PersonContact`). Keep domain model cohesion when extending.

10. Questions & follow-ups
- If anything is unclear (e.g., intended DB profile, deployment via docker-compose, or preferred style for entities), ask the repository owner before performing sweeping refactors.

---
If you'd like, I can:
- open a follow-up PR with mild refactors (consistent field visibility), or
- add a small `README.md` at the repo root with build/run instructions.

Please tell me which parts to expand or if you want a different tone/level of detail.
