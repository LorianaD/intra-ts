# IntraVerse — Backend

## Table of contents

- [1. Overview](#1-overview)
- [2. Architecture](#2-architecture)
- [3. Project structure](#3-project-structure)
- [4. Package responsibilities](#4-package-responsibilities)
- [5. Application entry point](#5-application-entry-point)
- [6. Resources](#6-resources)
- [7. REST API conventions](#7-rest-api-conventions)
- [8. Feature development workflow](#8-feature-development-workflow)
- [9. Testing](#9-testing)
- [10. Naming conventions](#10-naming-conventions)
- [11. Git and continuous integration](#11-git-and-continuous-integration)
- [12. Empty directories](#12-empty-directories)
- [13. Development principles](#13-development-principles)

## 1. Overview

The IntraVerse backend is a REST API built with Java and Spring Boot.

It is responsible for:

- Authentication and authorization.
- Business logic.
- Database access.
- Data validation.
- Error handling.
- Communication with the frontend.

The frontend and backend are independent applications. They communicate through HTTP requests and JSON responses.

The backend does not render HTML pages or manage frontend styles and scripts.

## 2. Architecture

The backend follows a layered architecture based on separation of concerns.

Each layer has a specific responsibility, making the application easier to understand, maintain, test and extend.

### Request lifecycle

```
Frontend (HTML / CSS / TypeScript)
                |
           HTTP Request
                |
                v
           Controller
                |
                v
             Service
                |
                v
           Repository
                |
                v
             Database
```

The response follows the reverse path:

```
Database
    |
    v
Repository
    |
    v
Service
    |
    v
Controller
    |
    v
JSON Response
    |
    v
Frontend
```

## 3. Project structure

```text
backend/
├── .mvn/
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/intraverse/backend/
│   │   │       ├── config/
│   │   │       │   └── README.md
│   │   │       ├── controller/
│   │   │       │   └── README.md
│   │   │       ├── dto/
│   │   │       │   └── README.md
│   │   │       ├── entity/
│   │   │       │   └── README.md
│   │   │       ├── enums/
│   │   │       │   └── README.md
│   │   │       ├── exception/
│   │   │       │   └── README.md
│   │   │       ├── repository/
│   │   │       │   └── README.md
│   │   │       ├── security/
│   │   │       │   └── README.md
│   │   │       ├── service/
│   │   │       │   └── README.md
│   │   │       └── BackendApplication.java
│   │   └── resources/
│   │       ├── application.properties
│   │       └── db/
│   │           └── migration/
│   │               └── README.md
│   └── test/
│       ├── java/
│       │   └── com/intraverse/backend/
│       │       └── BackendApplicationTests.java
│       ├── resources/
│       │   └── application-test.properties
│       └── README.md
├── Dockerfile
├── mvnw
├── mvnw.cmd
├── pom.xml
└── README.md
```

The backend documentation is organized into two levels:

- General documentation describing the application architecture,
  development workflow and conventions.
- Technical development guides located within their corresponding
  packages and directories.

Each technical guide provides explanations, code examples,
implementation patterns and best practices.

Illustrative examples in the development guides do not necessarily
represent the final IntraVerse database model or business requirements.

## 4. Package responsibilities

| Package | Responsibility | Development guide |
|---|---|---|
| `config` | Application configuration | [Configuration guide](src/main/java/com/intraverse/backend/config/README.md) |
| `controller` | REST API endpoints | [Controller guide](src/main/java/com/intraverse/backend/controller/README.md) |
| `dto` | Request and response data structures | [DTO guide](src/main/java/com/intraverse/backend/dto/README.md) |
| `entity` | Database entity mappings | [Entity guide](src/main/java/com/intraverse/backend/entity/README.md) |
| `enums` | Predefined values and constants | [Enum guide](src/main/java/com/intraverse/backend/enums/README.md) |
| `exception` | Custom exceptions and error handling | [Exception guide](src/main/java/com/intraverse/backend/exception/README.md) |
| `repository` | Database queries and persistence | [Repository guide](src/main/java/com/intraverse/backend/repository/README.md) |
| `security` | Authentication and authorization | [Security guide](src/main/java/com/intraverse/backend/security/README.md) |
| `service` | Business logic | [Service guide](src/main/java/com/intraverse/backend/service/README.md) |

### 4.1. Config

Contains application configuration classes.

Examples:

- CORS configuration.
- Application-wide configuration.
- External service configuration.

Example file:

```
config/
└── CorsConfig.java
```

### 4.2. Controller

Controllers expose REST API endpoints and handle incoming HTTP requests.

Their responsibilities are to:

- Receive HTTP requests.
- Receive and validate request data.
- Call the appropriate service.
- Return HTTP responses.

Controllers should not contain business logic or directly access the database.

Example files:

```
controller/
├── AuthController.java
├── UserController.java
└── ProjectController.java
```

Common annotations:

- `@RestController`
- `@RequestMapping`
- `@GetMapping`
- `@PostMapping`
- `@PutMapping`
- `@DeleteMapping`

### 4.3. DTO

DTO stands for Data Transfer Object.

DTOs define the data exchanged between the frontend and the backend.

They help prevent internal database entities and sensitive information from being exposed directly through the API.

Example files:

```
dto/
├── LoginRequest.java
├── LoginResponse.java
├── UserResponse.java
└── CreateProjectRequest.java
```

A request DTO contains data received from the frontend.

A response DTO contains data returned to the frontend.

For example, a user response must never expose the user's password or password hash.

### 4.4. Entity

Entities represent persistent data and define how Java objects are mapped to database tables.

They should follow the database model defined during the project design phase.

Example files:

```
entity/
├── User.java
├── Project.java
└── Promotion.java
```

Common annotations:

- `@Entity`
- `@Table`
- `@Id`
- `@Column`
- `@ManyToOne`
- `@OneToMany`
- `@ManyToMany`

Entities should not handle HTTP requests or API responses.

### 4.5. Enums

Enums define a fixed set of possible values.

They are useful for representing application roles, statuses and categories.

Example files:

```
enums/
├── UserRole.java
└── ProjectStatus.java
```

Illustrative example:

```java
public enum UserRole {
    STUDENT,
    TRAINER,
    ADMIN
}
```

Enum values must remain consistent with the functional requirements and database model.

### 4.6. Exception

Contains custom exceptions and centralized API error handling.

Example files:

```
exception/
├── ResourceNotFoundException.java
├── InvalidCredentialsException.java
└── GlobalExceptionHandler.java
```

A global exception handler can convert application exceptions into consistent HTTP responses.

Common annotations:

- `@RestControllerAdvice`
- `@ExceptionHandler`

### 4.7. Repository

Repositories manage database access.

Their responsibilities include:

- Retrieving records.
- Saving records.
- Updating records.
- Deleting records.
- Executing database queries.

Example files:

```
repository/
├── UserRepository.java
├── ProjectRepository.java
└── PromotionRepository.java
```

Spring Data JPA provides common database operations through repository interfaces.

Repositories should not contain business logic.

### 4.8. Security

Contains authentication and authorization mechanisms.

Its responsibilities may include:

- Security configuration.
- Password encoding.
- Authentication.
- Role-based access control.
- Request filtering.

Example files:

```
security/
├── SecurityConfig.java
└── CustomUserDetailsService.java
```

Additional classes will depend on the authentication strategy selected for the project.

### 4.9. Service

Services contain the application business logic.

Their responsibilities include:

- Applying business rules.
- Coordinating database operations.
- Checking application-level conditions.
- Managing transactions.
- Preparing data returned to controllers.

Example files:

```
service/
├── AuthService.java
├── UserService.java
└── ProjectService.java
```

Common annotations:

- `@Service`
- `@Transactional`

Services should remain independent of HTTP-specific logic.

## 5. Application entry point

The `BackendApplication.java` file is the main entry point of the Spring Boot application.

It starts the application and initializes the Spring context.

```java
@SpringBootApplication
public class BackendApplication {

    public static void main(String[] args) {
        SpringApplication.run(
            BackendApplication.class,
            args
        );
    }
}
```

All application packages are located under `com.intraverse.backend` so that Spring can automatically discover application components.

## 6. Resources

### 6.1. Application configuration

```
src/main/resources/application.properties
```

This file contains the main application configuration.

It may include:

- Server configuration.
- Database connection settings.
- JPA configuration.
- Logging configuration.
- Migration configuration.

Sensitive information such as passwords, API keys and secrets must not be committed to Git.

Use environment variables for sensitive configuration values.

### 6.2. Database migrations

```
src/main/resources/db/migration/
```

This directory is reserved for versioned SQL migration files following Flyway conventions.

Example:

```
migration/
├── V1__create_users_table.sql
├── V2__create_promotions_table.sql
└── V3__create_projects_table.sql
```

Migrations make database changes reproducible and version-controlled.

Once a migration has been applied to a shared database, avoid modifying it. Create a new migration instead.

For detailed instructions on database migrations, SQL conventions,
versioning, constraints and Flyway usage, refer to the
[Database migration development guide](src/main/resources/db/migration/README.md).

### 6.3. Frontend resources

The backend does not contain `static` or `templates` directories because IntraVerse uses a separate frontend application.

HTML pages, CSS files, TypeScript scripts, images and fonts are managed in the `frontend/` directory.

## 7. REST API conventions

API endpoints should use meaningful resource names.

Illustrative examples:

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/users` | Retrieve users |
| GET | `/api/users/{id}` | Retrieve a specific user |
| POST | `/api/users` | Create a user |
| PUT | `/api/users/{id}` | Update a user |
| DELETE | `/api/users/{id}` | Delete a user |
| POST | `/api/auth/login` | Authenticate a user |

These endpoints are examples and must be adapted to the project requirements and access control rules.

### HTTP status codes

| Status | Meaning | Spring constant |
|---|---|---|
| 200 | OK | `HttpStatus.OK` |
| 201 | Created | `HttpStatus.CREATED` |
| 204 | No Content | `HttpStatus.NO_CONTENT` |
| 400 | Bad Request | `HttpStatus.BAD_REQUEST` |
| 401 | Unauthorized | `HttpStatus.UNAUTHORIZED` |
| 403 | Forbidden | `HttpStatus.FORBIDDEN` |
| 404 | Not Found | `HttpStatus.NOT_FOUND` |
| 405 | Method Not Allowed | `HttpStatus.METHOD_NOT_ALLOWED` |
| 409 | Conflict | `HttpStatus.CONFLICT` |
| 415 | Unsupported Media Type | `HttpStatus.UNSUPPORTED_MEDIA_TYPE` |
| 422 | Unprocessable Content | `HttpStatus.UNPROCESSABLE_CONTENT` |
| 500 | Internal Server Error | `HttpStatus.INTERNAL_SERVER_ERROR` |
| 503 | Service Unavailable | `HttpStatus.SERVICE_UNAVAILABLE` |

API responses should use appropriate HTTP status codes and consistent
JSON structures.

Prefer named HTTP status constants over hardcoded numeric values.

```java
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;

return ResponseEntity.status(HttpStatus.CREATED).body(response);
```

Spring also provides convenience methods for common responses.

```java
return ResponseEntity.ok(response);
```

```java
return ResponseEntity.noContent().build();
```

For more information, refer to the:

- [Controller development guide](src/main/java/com/intraverse/backend/controller/README.md).
- [Exception handling guide](src/main/java/com/intraverse/backend/exception/README.md).
- [Security development guide](src/main/java/com/intraverse/backend/security/README.md).
```

## 8. Feature development workflow

When implementing a new feature or module, follow these steps:

1. Review the functional requirements.
2. Review the approved database model.
3. Create or update the Flyway migrations when required.
4. Create or update the JPA entities.
5. Define the required enums.
6. Create the repository interfaces.
7. Create the request and response DTOs.
8. Implement the business logic in the services.
9. Expose the required REST API endpoints.
10. Implement validation and error handling.
11. Apply authentication and authorization rules.
12. Write and run unit and integration tests.
13. Review the implementation and documentation.
14. Create a pull request.

### Recommended development order

| Step | Layer | Development guide |
|---|---|---|
| 1 | Database migrations | [Flyway](src/main/resources/db/migration/README.md) |
| 2 | Entities | [JPA and Hibernate](src/main/java/com/intraverse/backend/entity/README.md) |
| 3 | Enums | [Enums](src/main/java/com/intraverse/backend/enums/README.md) |
| 4 | Repositories | [Spring Data JPA](src/main/java/com/intraverse/backend/repository/README.md) |
| 5 | DTOs | [DTOs and validation](src/main/java/com/intraverse/backend/dto/README.md) |
| 6 | Services | [Business logic](src/main/java/com/intraverse/backend/service/README.md) |
| 7 | Controllers | [REST API](src/main/java/com/intraverse/backend/controller/README.md) |
| 8 | Exceptions | [Error handling](src/main/java/com/intraverse/backend/exception/README.md) |
| 9 | Security | [Authentication and authorization](src/main/java/com/intraverse/backend/security/README.md) |
| 10 | Configuration | [Application configuration](src/main/java/com/intraverse/backend/config/README.md) |
| 11 | Tests | [Unit and integration tests](src/test/README.md) |

### Example module

A project management feature may require:

```text
db/migration/Vx__create_projects_table.sql
entity/Project.java
enums/ProjectStatus.java
repository/ProjectRepository.java
dto/project/ProjectCreateRequest.java
dto/project/ProjectUpdateRequest.java
dto/project/ProjectResponse.java
dto/project/ProjectMapper.java
service/ProjectService.java
controller/ProjectController.java
```

The corresponding tests may include:

```text
repository/ProjectRepositoryTest.java
service/ProjectServiceTest.java
controller/ProjectControllerTest.java
```

Keep each class focused on its own responsibility.

Not every feature requires changes to every layer.

Security, validation, error handling and testing should be considered
throughout development, rather than only after implementation.

## 9. Testing

Backend tests are located in:

```
src/test/java/com/intraverse/backend/
```

Test-specific configuration is located in:

```
src/test/resources/application-test.properties
```

As the application grows, the test structure should mirror the main application structure.

Example:

```
test/
└── java/com/intraverse/backend/
    ├── controller/
    ├── repository/
    ├── service/
    └── BackendApplicationTests.java
```

Tests should cover:

- Business rules.
- Data validation.
- Database operations.
- API endpoints.
- Error handling.
- Authentication and authorization.

### Running tests

From the `backend/` directory:

Linux and macOS:

```bash
./mvnw test
```

Windows:

```powershell
.\mvnw.cmd test
```

To run the Maven verification lifecycle:

Linux and macOS:

```bash
./mvnw verify
```

Windows:

```powershell
.\mvnw.cmd verify
```

For detailed instructions on JUnit, Mockito, Spring Boot testing,
MockMvc, repository testing, integration testing and test configuration,
refer to the [Testing development guide](src/test/README.md).

## 10. Naming conventions

| Element | Convention | Example |
|---|---|---|
| Packages | lowercase | `repository` |
| Classes | PascalCase | `UserService` |
| Interfaces | PascalCase | `UserRepository` |
| Methods | camelCase | `findUserById()` |
| Variables | camelCase | `userId` |
| Constants | UPPER_SNAKE_CASE | `MAX_LOGIN_ATTEMPTS` |
| Enum values | UPPER_SNAKE_CASE | `STUDENT` |

Use clear and meaningful English names.

Source code comments and technical documentation should also be written in English.

## 11. Git and continuous integration

The `main` branch is protected.

Development must be performed on separate branches.

Examples:

```
feature/authentication
feature/user-management
feature/project-management
fix/login-validation
docs/backend-documentation
```

Use Conventional Commits:

```
feat: add user repository
fix: handle invalid credentials
test: add authentication service tests
docs: update backend documentation
refactor: simplify user service
chore: update backend configuration
```

Before merging a pull request:

- Review the changes.
- Ensure the branch is up to date.
- Ensure all required CI checks pass.
- Resolve any conflicts.

## 12. Empty directories and documentation

Git does not track empty directories.

A `.gitkeep` file may be used as a placeholder when a directory
does not yet contain any tracked files.

Most backend packages now contain a `README.md` file describing
their responsibilities and development conventions.

A `.gitkeep` file is no longer necessary when its directory
contains a tracked README or source file.

Development guides should be maintained as the application evolves.

Do not create unnecessary source files solely to preserve
the directory structure.

## 13. Development principles

- Keep responsibilities separated.
- Reuse existing code whenever possible.
- Prefer constructor-based dependency injection.
- Keep controllers lightweight.
- Keep business logic inside services.
- Keep database access inside repositories.
- Use DTOs for API requests and responses.
- Validate incoming data.
- Never expose sensitive information.
- Write tests for new features.
- Keep documentation up to date.

This architecture is intended to evolve progressively according to the requirements of IntraVerse.

Avoid adding unnecessary abstractions or complexity before they are needed.
