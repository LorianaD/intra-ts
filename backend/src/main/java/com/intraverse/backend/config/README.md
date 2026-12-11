
# Application Configuration, Environment Variables & Spring Profiles

## 1. Overview

This directory contains the application configuration
components of the IntraVerse backend.

Its purpose is to configure the application,
register Spring beans and manage environment-specific
settings.

The project uses:

- Java 25.
- Spring Boot 4.2.0.
- Maven.
- PostgreSQL.
- Spring Data JPA.
- Hibernate.
- Flyway.
- Spring Security.
- OAuth2 Resource Server.
- Spring Boot Actuator.

The examples in this guide are educational.

The final configuration must follow the approved
technical architecture and deployment requirements.

## 2. Responsibilities

The config package is responsible for:

- Application configuration.
- Spring bean registration.
- Dependency configuration.
- Environment-specific components.
- Custom configuration properties.
- CORS configuration.
- JSON serialization configuration.
- External service configuration.
- Conditional component activation.

This package should not contain:

- Business logic.
- CRUD operations.
- Database migrations.
- REST endpoints.
- Persistence entities.
- Business validation rules.

Security-specific configuration may remain
in the security package.

## 3. Directory organization

A possible organization:

```text
config/
├── README.md
├── CorsConfig.java
├── JacksonConfig.java
├── ClockConfig.java
└── properties/
    ├── CorsProperties.java
    ├── JwtProperties.java
    └── ExampleProperties.java
```

Related configuration files:

```text
src/main/resources/
├── application.properties
├── application-dev.properties
├── application-prod.properties
└── db/
    └── migration/

src/test/resources/
└── application-test.properties
```

Project-level configuration:

```text
backend/
├── .env
├── .env.example
├── .gitignore
├── pom.xml
├── mvnw
├── mvnw.cmd
└── src/
```

These files are illustrative.

Create configuration classes only when required.

## 4. Naming conventions

| Element | Convention | Example |
|---------|------------|---------|
| Configuration class | PascalCase + Config | CorsConfig |
| Properties class | PascalCase + Properties | CorsProperties |
| Bean method | camelCase | passwordEncoder |
| Property name | kebab-case | app.example.max-items |
| Environment variable | UPPER_SNAKE_CASE | DB_PASSWORD |
| Profile | lowercase | dev |
| Profile configuration | application-profile.properties | application-dev.properties |

## 5. Maven dependencies

Application configuration is supported
by Spring Boot's existing dependencies.

### 5.1. Validation

The project already includes:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

This dependency allows configuration properties
to be validated using Jakarta Bean Validation.

### 5.2. Actuator

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-actuator</artifactId>
</dependency>
```

Provides application monitoring
and management endpoints.

### 5.3. Configuration processor

An optional dependency:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-configuration-processor</artifactId>
    <optional>true</optional>
</dependency>
```

Generates configuration metadata
for custom configuration properties.

This metadata can improve:

- IDE autocompletion.
- Property descriptions.
- Configuration discoverability.

The processor is not required
for ConfigurationProperties binding.

With recent Java versions, annotation
processing may require explicit Maven
compiler configuration.

Do not modify pom.xml until the team
has approved the additional dependency.

## 6. Application startup

The main application class is located at:

`BackendApplication.java`

```java
package com.intraverse.backend;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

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

Conceptual startup process:

```text
BackendApplication.main()
    |
    v
SpringApplication.run()
    |
    v
Load configuration properties
    |
    v
Determine active profiles
    |
    v
Create ApplicationContext
    |
    v
Discover and configure beans
    |
    v
Configure database connection
    |
    v
Run Flyway migrations
    |
    v
Initialize JPA / Hibernate
    |
    v
Initialize web and security components
    |
    v
Application ready
```

This is a simplified representation.

The actual initialization order depends
on bean dependencies and auto-configuration.

## 7. SpringBootApplication

The SpringBootApplication annotation
combines several Spring concepts:

```java
@SpringBootApplication
```

Conceptually:

```java
@SpringBootConfiguration
@EnableAutoConfiguration
@ComponentScan
```

### 7.1. SpringBootConfiguration

Identifies the primary Spring Boot
configuration class.

### 7.2. EnableAutoConfiguration

Allows Spring Boot to configure components
based on available dependencies,
properties and existing beans.

### 7.3. ComponentScan

Discovers Spring-managed components
within the configured package hierarchy.

## 8. Component scanning

The main application class belongs to:

```text
com.intraverse.backend
```

Spring can discover components
in its subpackages:

```text
com.intraverse.backend
├── config
├── controller
├── dto
├── entity
├── enums
├── exception
├── repository
├── security
└── service
```

Common component annotations:

| Annotation | Responsibility |
|------------|----------------|
| Component | Generic Spring component |
| Service | Business service |
| Repository | Persistence component |
| Controller | MVC controller |
| RestController | REST controller |
| Configuration | Configuration class |

JPA entities and Spring Data repositories
also rely on dedicated discovery mechanisms.

Keep the main application class
at the root of the application package.

## 9. ApplicationContext

ApplicationContext is Spring's
application container.

It manages:

- Bean creation.
- Dependency injection.
- Configuration.
- Component lifecycle.
- Application events.
- Environment properties.

Example:

```text
ApplicationContext
    |
    ├── ExampleController
    ├── ExampleService
    ├── ExampleRepository
    ├── DataSource
    ├── PasswordEncoder
    └── SecurityFilterChain
```

Spring manages the relationships
between these components.

## 10. Spring beans

A bean is an object managed
by the Spring container.

Beans may be registered through:

- Component scanning.
- Bean methods.
- Auto-configuration.
- Explicit registration.

Example:

```java
@Service
public class ExampleService {

}
```

Spring creates and manages
an ExampleService instance.

By default, most Spring beans
use singleton scope.

This means one bean instance
per Spring container and bean definition.

It does not mean one instance
for every application running worldwide.

## 11. Configuration annotation

Required import:

```java
import org.springframework.context.annotation.Configuration;
```

Example:

```java
package com.intraverse.backend.config;

import org.springframework.context.annotation.Configuration;

@Configuration
public class ExampleConfig {

}
```

Configuration identifies a class
that declares Spring configuration.

It can contain Bean methods
and configuration-related annotations.

## 12. Bean annotation

Required import:

```java
import org.springframework.context.annotation.Bean;
```

Example:

```java
@Configuration
public class ClockConfig {

    @Bean
    public Clock clock() {

        return Clock.systemUTC();
    }
}
```

Required additional import:

```java
import java.time.Clock;
```

Spring registers the returned Clock
as a managed bean.

Other components can receive it
through dependency injection.

## 13. Bean naming

By default, the bean name
is derived from the method name.

```java
@Bean
public Clock clock() {

    return Clock.systemUTC();
}
```

Bean name:

```text
clock
```

An explicit name can also be used:

```java
@Bean("applicationClock")
public Clock clock() {

    return Clock.systemUTC();
}
```

Explicit names are useful when
several beans have the same type.

## 14. Component vs Bean

Component scanning:

```java
@Component
public class ExampleComponent {

}
```

Explicit bean registration:

```java
@Configuration
public class ExampleConfig {

    @Bean
    public ExampleComponent exampleComponent() {

        return new ExampleComponent();
    }
}
```

| Component | Bean |
|-----------|------|
| Annotates a class | Annotates a factory method |
| Discovered through scanning | Registered through configuration |
| Suitable for application components | Suitable for explicit object construction |
| Common for services | Common for external library objects |

Do not register the same component
through both approaches unnecessarily.

## 15. Configuration proxy behavior

A configuration class can use:

```java
@Configuration(proxyBeanMethods = false)
```

This is suitable when Bean methods
do not need intercepted calls
to other Bean methods.

Example:

```java
@Configuration(proxyBeanMethods = false)
public class ClockConfig {

    @Bean
    public Clock clock() {

        return Clock.systemUTC();
    }
}
```

Prefer dependency injection
between Bean methods instead of
directly calling other factory methods.

## 16. Dependency injection

Constructor injection:

```java
@Service
public class ExampleService {

    private final Clock clock;

    public ExampleService(
        Clock clock
    ) {

        this.clock = clock;
    }
}
```

Spring resolves the required Clock bean.

A single constructor does not
normally require Autowired.

Required imports:

```java
import java.time.Clock;

import org.springframework.stereotype.Service;
```

Constructor injection makes
dependencies explicit and simplifies testing.

## 17. Injecting dependencies into Bean methods

Example:

```java
@Configuration(proxyBeanMethods = false)
public class ExampleConfig {

    @Bean
    public ExampleClient exampleClient(
        ExampleProperties properties
    ) {

        return new ExampleClient(
            properties.baseUrl()
        );
    }
}
```

Spring resolves ExampleProperties
before invoking the Bean method.

ExampleClient is a fictional class.

This example demonstrates
configuration-based object construction.

## 18. Qualifier annotation

When multiple beans have the same type,
Spring may require additional information.

Required import:

```java
import org.springframework.beans.factory.annotation.Qualifier;
```

Example configuration:

```java
@Configuration
public class ClockConfig {

    @Bean("utcClock")
    public Clock utcClock() {

        return Clock.systemUTC();
    }

    @Bean("parisClock")
    public Clock parisClock() {

        return Clock.system(
            ZoneId.of("Europe/Paris")
        );
    }
}
```

Required imports:

```java
import java.time.Clock;
import java.time.ZoneId;
```

Injection:

```java
@Service
public class ExampleService {

    private final Clock clock;

    public ExampleService(

        @Qualifier("utcClock")
        Clock clock

    ) {

        this.clock = clock;
    }
}
```

Qualifier selects a specific
bean candidate.

## 19. Primary annotation

Required import:

```java
import org.springframework.context.annotation.Primary;
```

Example:

```java
@Bean
@Primary
public Clock utcClock() {

    return Clock.systemUTC();
}
```

Primary identifies the preferred
bean when multiple candidates exist.

Qualifier can still explicitly
select another candidate.

## 20. Bean scopes

| Scope | Description |
|-------|-------------|
| singleton | One instance per container and bean definition |
| prototype | New instance for each container retrieval |
| request | One instance per HTTP request |
| session | One instance per HTTP session |
| application | One instance per ServletContext |
| websocket | One instance per WebSocket session |

Most application services
use singleton scope.

Singleton services should not store
mutable request-specific information
in instance fields.

Such information could be shared
between concurrent requests.

## 21. Externalized configuration

Externalized configuration separates
application settings from Java code.

Incorrect:

```java
String databasePassword =
    "my-secret-password";
```

Better:

```properties
spring.datasource.password=${DB_PASSWORD}
```

The password is supplied
by the execution environment.

Benefits:

- Environment separation.
- Easier deployment.
- Reduced hard-coded configuration.
- Improved secret management.
- Reusable application artifacts.

## 22. Configuration file formats

Spring Boot supports properties
and YAML configuration files.

### 22.1. Properties

```properties
spring.application.name=intraverse-backend
server.port=8080
```

### 22.2. YAML

```yaml
spring:
  application:
    name: intraverse-backend

server:
  port: 8080
```

Both represent equivalent settings.

The IntraVerse backend already uses
application.properties.

Keep a consistent configuration format.

Do not introduce YAML without
a team decision.

## 23. application.properties

Location:

```text
src/main/resources/application.properties
```

Contains common application settings.

Illustrative configuration:

```properties
# Application

spring.application.name=intraverse-backend

# Server

server.port=${SERVER_PORT:8080}

# Database

spring.datasource.url=${DB_URL}
spring.datasource.username=${DB_USERNAME}
spring.datasource.password=${DB_PASSWORD}

# Hibernate

spring.jpa.hibernate.ddl-auto=validate
spring.jpa.open-in-view=false

# Flyway

spring.flyway.enabled=true
spring.flyway.locations=classpath:db/migration
```

The DB_URL, DB_USERNAME and DB_PASSWORD
names are illustrative.

Use the actual environment variable names
already defined in the project.

## 24. Property placeholders

Syntax:

```properties
property.name=${ENVIRONMENT_VARIABLE}
```

Example:

```properties
spring.datasource.password=${DB_PASSWORD}
```

Spring resolves the value
from its available property sources.

A required unresolved placeholder
may cause application startup
or bean initialization to fail.

This is preferable to silently
using an unsafe production credential.

## 25. Default property values

Syntax:

```properties
property.name=${VARIABLE:defaultValue}
```

Example:

```properties
server.port=${SERVER_PORT:8080}
```

Behavior:

| SERVER_PORT | Effective port |
|-------------|----------------|
| Not defined | 8080 |
| 8081 | 8081 |
| 9000 | 9000 |

Defaults are suitable for
non-sensitive configuration.

Avoid unsafe credential defaults:

```properties
# Incorrect production practice

spring.datasource.password=${DB_PASSWORD:admin}
```

## 26. Environment variables

Environment variables are values
provided by the operating system
or application execution environment.

Example:

```dotenv
DB_URL=jdbc:postgresql://localhost:5432/intraverse
DB_USERNAME=intraverse
DB_PASSWORD=replace-with-local-password
SERVER_PORT=8080
SPRING_PROFILES_ACTIVE=dev
```

These values are fictional.

The application should receive
environment-specific credentials.

## 27. Direct Spring Boot environment variables

Spring Boot can bind standard
configuration properties directly
from environment variables.

Examples:

| Spring property | Environment variable |
|-----------------|----------------------|
| server.port | SERVER_PORT |
| spring.application.name | SPRING_APPLICATION_NAME |
| spring.datasource.url | SPRING_DATASOURCE_URL |
| spring.datasource.username | SPRING_DATASOURCE_USERNAME |
| spring.datasource.password | SPRING_DATASOURCE_PASSWORD |
| spring.profiles.active | SPRING_PROFILES_ACTIVE |
| spring.jpa.open-in-view | SPRING_JPA_OPENINVIEW |
| spring.flyway.enabled | SPRING_FLYWAY_ENABLED |

Environment variable conversion:

1. Replace dots with underscores.
2. Remove hyphens.
3. Convert letters to uppercase.

Custom environment variable names
such as DB_PASSWORD require
an appropriate property mapping.

## 28. The .env file

A .env file commonly contains
local environment settings.

Example:

```dotenv
DB_URL=jdbc:postgresql://localhost:5432/intraverse
DB_USERNAME=intraverse
DB_PASSWORD=local-development-password
SPRING_PROFILES_ACTIVE=dev
```

Spring Boot does not automatically
load a standard .env file.

The variables must be supplied through:

- The operating system.
- The terminal.
- IDE launch configuration.
- Docker Compose.
- An explicit configuration import.
- Another approved configuration mechanism.

Do not assume that creating .env
is sufficient to configure Spring Boot.

## 29. The .env.example file

The .env.example file documents
the required environment variables.

Example:

```dotenv
DB_URL=jdbc:postgresql://localhost:5432/intraverse
DB_USERNAME=intraverse
DB_PASSWORD=
SERVER_PORT=8080
SPRING_PROFILES_ACTIVE=dev
```

It should contain:

- Required variable names.
- Non-sensitive examples.
- Safe default values.
- Empty secret placeholders.

It must not contain actual credentials.

Unlike .env, .env.example can
normally be committed to Git.

## 30. Git ignore configuration

Example .gitignore entries:

```gitignore
.env
.env.*
!.env.example

application-local.properties
application-local.yml
application-local.yaml

*.key
*.pem
*.p12
*.jks
```

Adapt these rules to the actual project.

Some public certificates or dedicated
test keys may intentionally be versioned.

Ignoring a file does not remove it
from existing Git history.

If a secret has already been committed,
rotate or revoke it and follow
the appropriate incident procedure.

## 31. Environment variables on Linux and macOS

Using Bash or Zsh:

```bash
export DB_URL="jdbc:postgresql://localhost:5432/intraverse"

export DB_USERNAME="intraverse"

export DB_PASSWORD="local-password"

export SPRING_PROFILES_ACTIVE="dev"
```

Run the application:

```bash
./mvnw spring-boot:run
```

Display a non-sensitive variable:

```bash
echo "$SPRING_PROFILES_ACTIVE"
```

Remove a variable:

```bash
unset SPRING_PROFILES_ACTIVE
```

Variables exported in a terminal
are inherited by child processes.

Avoid typing real production secrets
into commands that may be recorded
in shell history.

## 32. Environment variables on Windows PowerShell

```powershell
$env:DB_URL = "jdbc:postgresql://localhost:5432/intraverse"

$env:DB_USERNAME = "intraverse"

$env:DB_PASSWORD = "local-password"

$env:SPRING_PROFILES_ACTIVE = "dev"
```

Run the application:

```powershell
.\mvnw.cmd spring-boot:run
```

Display a non-sensitive variable:

```powershell
$env:SPRING_PROFILES_ACTIVE
```

Remove a variable:

```powershell
Remove-Item Env:SPRING_PROFILES_ACTIVE
```

These variables apply to the current
PowerShell process and its child processes.

## 33. Environment variables in VS Code

A Java launch configuration may
supply environment variables.

Example `.vscode/launch.json`:

```json
{
    "version": "0.2.0",
    "configurations": [
        {
            "type": "java",
            "name": "IntraVerse Backend",
            "request": "launch",
            "mainClass": "com.intraverse.backend.BackendApplication",
            "envFile": "${workspaceFolder}/backend/.env",
            "env": {
                "SPRING_PROFILES_ACTIVE": "dev"
            }
        }
    ]
}
```

This example assumes that VS Code
is opened at the repository root
and that the Java debugger supports envFile.

If VS Code is opened directly
inside backend, adjust the path.

Do not store actual passwords
inside a committed launch.json file.

## 34. Environment variables with Docker Compose

Example Compose fragment:

```yaml
services:

  backend:
    build: ./backend

    environment:
      SPRING_PROFILES_ACTIVE: dev
      DB_URL: jdbc:postgresql://database:5432/intraverse
      DB_USERNAME: ${POSTGRES_USER}
      DB_PASSWORD: ${POSTGRES_PASSWORD}

    ports:
      - "8080:8080"

  database:
    image: postgres:17

    environment:
      POSTGRES_DB: intraverse
      POSTGRES_USER: ${POSTGRES_USER}
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}

    volumes:
      - postgres_data:/var/lib/postgresql/data

volumes:
  postgres_data:
```

This example assumes a backend Dockerfile.

The PostgreSQL image version
is illustrative.

Use the version approved
by the project team.

Inside Docker Compose, the backend
connects to the database service name:

```text
database
```

It should not use localhost
to reach another container.

## 35. Docker Compose .env vs env_file

Docker Compose can use a .env file
for variable interpolation.

Example:

```yaml
environment:
  DB_PASSWORD: ${POSTGRES_PASSWORD}
```

The env_file option injects
variables into a service container.

Example:

```yaml
services:
  backend:
    env_file:
      - ./backend/.env
```

These mechanisms have
different responsibilities.

A Compose .env file is not
automatically injected into every container.

Never bake production credentials
into a Docker image.

## 36. Explicit configuration imports

Spring Boot supports
additional configuration imports.

Example:

```properties
spring.config.import=optional:file:./local.properties
```

Example local.properties:

```properties
DB_URL=jdbc:postgresql://localhost:5432/intraverse
DB_USERNAME=intraverse
DB_PASSWORD=local-password
```

An extensionless file can also
be imported with a format hint:

```properties
spring.config.import=optional:file:./.env[.properties]
```

This treats the file as
Java properties configuration.

A Java properties file is not
a complete dotenv or shell parser.

Use compatible syntax.

The relative path depends
on the working directory.

## 37. Optional configuration imports

```properties
spring.config.import=optional:file:./local.properties
```

The optional prefix allows
startup to continue when
the imported file does not exist.

Without optional:

```properties
spring.config.import=file:./local.properties
```

The missing configuration file
normally causes startup failure.

Optional imports do not make
required properties optional.

## 38. Configuration precedence

When a property is defined
in several sources, Spring Boot
applies a precedence order.

Simplified order from lower
to higher priority:

```text
Packaged application.properties
    |
    v
Packaged profile-specific properties
    |
    v
External application.properties
    |
    v
External profile-specific properties
    |
    v
Operating system environment variables
    |
    v
Java system properties
    |
    v
Command-line arguments
    |
    v
Test-specific property overrides
```

This is a simplified representation.

Additional property sources exist.

Consult the official documentation
for the complete precedence rules.

## 39. Configuration precedence example

Base configuration:

```properties
server.port=8080
```

Development configuration:

```properties
server.port=8081
```

Environment variable:

```dotenv
SERVER_PORT=9000
```

Command-line argument:

```bash
--server.port=9090
```

With the dev profile active,
the effective port is 9090.

The higher-priority value
overrides the lower-priority values.

## 40. Spring profiles

Profiles allow the same application
to use different configurations.

Typical environments:

| Profile | Purpose |
|---------|---------|
| dev | Local development |
| test | Automated testing |
| staging | Pre-production validation |
| prod | Production |

These names are conventions.

Spring Boot does not automatically
create these environments.

The team defines their configuration
and activation rules.

## 41. Profile-specific configuration files

Naming convention:

```text
application-{profile}.properties
```

Example:

```text
application.properties
application-dev.properties
application-test.properties
application-prod.properties
```

When the dev profile is active,
Spring loads the common configuration
and the development-specific configuration.

Profile-specific values override
common values at the same configuration location.

## 42. Common application configuration

File: `application.properties`

```properties
spring.application.name=intraverse-backend

server.port=${SERVER_PORT:8080}

spring.datasource.url=${DB_URL}
spring.datasource.username=${DB_USERNAME}
spring.datasource.password=${DB_PASSWORD}

spring.jpa.hibernate.ddl-auto=validate
spring.jpa.open-in-view=false
spring.jpa.show-sql=false

spring.flyway.enabled=true
spring.flyway.locations=classpath:db/migration
spring.flyway.clean-disabled=true

logging.level.root=INFO
```

This example preserves the existing
Flyway and Hibernate approach.

Database schema management
remains the responsibility of Flyway.

## 43. Development configuration

File: `application-dev.properties`

```properties
logging.level.com.intraverse.backend=DEBUG

spring.jpa.show-sql=true
spring.jpa.properties.hibernate.format_sql=true

management.endpoints.web.exposure.include=health,info
```

Development configuration may enable:

- Additional diagnostic logging.
- SQL query inspection.
- Local service addresses.
- Local development origins.

Development must not automatically
disable authentication or authorization.

## 44. Test configuration

File:

```text
src/test/resources/application-test.properties
```

Example:

```properties
spring.datasource.url=${TEST_DB_URL}
spring.datasource.username=${TEST_DB_USERNAME}
spring.datasource.password=${TEST_DB_PASSWORD}

spring.jpa.hibernate.ddl-auto=validate
spring.jpa.open-in-view=false

spring.flyway.enabled=true
spring.flyway.clean-disabled=true

logging.level.root=WARN
```

Tests should use an isolated database.

Possible approaches:

- Dedicated PostgreSQL test database.
- Temporary PostgreSQL container.
- Testcontainers integration.

Testcontainers may require
additional project dependencies.

Never run destructive integration tests
against a development or production database.

## 45. Production configuration

File: `application-prod.properties`

```properties
spring.jpa.show-sql=false

logging.level.root=INFO
logging.level.com.intraverse.backend=INFO

spring.flyway.clean-disabled=true

server.error.include-message=never
server.error.include-stacktrace=never
server.error.include-binding-errors=never
server.error.include-exception=false

management.endpoints.web.exposure.include=health
management.endpoint.health.show-details=never
```

These settings are illustrative.

Production configuration must also
address authentication, HTTPS,
monitoring and secret management.

The server.error properties configure
Spring Boot's default error handling.

They do not automatically sanitize
custom exception handler responses.

## 46. Activating a profile

Through an environment variable:

```dotenv
SPRING_PROFILES_ACTIVE=dev
```

Through common application configuration:

```properties
spring.profiles.active=dev
```

Through a command-line argument:

```bash
java -jar backend.jar --spring.profiles.active=dev
```

The JAR name is illustrative.

Prefer external profile activation
when deploying the same application
artifact to different environments.

## 47. Activating profiles with Maven

Linux and macOS:

```bash
./mvnw spring-boot:run -Dspring-boot.run.profiles=dev
```

Windows PowerShell:

```powershell
.\mvnw.cmd spring-boot:run "-Dspring-boot.run.profiles=dev"
```

These commands assume that
the Spring Boot Maven plugin
and Maven Wrapper are available.

Spring profiles are different
from Maven build profiles.

## 48. Multiple active profiles

Example:

```dotenv
SPRING_PROFILES_ACTIVE=dev,local
```

Possible loaded files:

```text
application.properties
application-dev.properties
application-local.properties
```

At the same configuration location,
later profiles can override
earlier profile-specific values.

Avoid unnecessary profile combinations
that make configuration difficult to understand.

## 49. Default profile

If no active profile is specified,
Spring uses its default profile.

The default name is:

```text
default
```

A custom default can be configured:

```properties
spring.profiles.default=dev
```

This is an example,
not a recommended production default.

Production deployments should
explicitly select their intended profile.

Do not define spring.profiles.active
inside application-dev.properties
or another profile-specific document.

## 50. Profile annotation

Required import:

```java
import org.springframework.context.annotation.Profile;
```

Example:

```java
@Configuration
@Profile("dev")
public class DevelopmentConfig {

    // Development-specific beans.
}
```

The configuration is registered
when the dev profile is active.

## 51. Profile expressions

Examples:

```java
@Profile("dev")
```

Development only.

```java
@Profile("!prod")
```

Any environment where prod
is not active.

```java
@Profile("dev | test")
```

Development or test.

```java
@Profile("dev & local")
```

Both development and local.

Avoid using !prod to activate
security-sensitive test components.

An unexpected profile could
accidentally activate them.

## 52. Value annotation

Required import:

```java
import org.springframework.beans.factory.annotation.Value;
```

Example:

```java
@Component
public class ExampleSettings {

    private final String applicationName;

    public ExampleSettings(

        @Value("${spring.application.name}")
        String applicationName

    ) {

        this.applicationName = applicationName;
    }

    public String getApplicationName() {

        return applicationName;
    }
}
```

Value injects an individual
configuration property.

## 53. Value with a default

```java
@Value("${app.example.max-items:100}")
private int maxItems;
```

If the property is missing,
the value is 100.

Spring performs the required
type conversion.

Invalid values may cause
bean initialization failure.

Constructor injection is generally
preferable to field injection.

## 54. Environment interface

Required import:

```java
import org.springframework.core.env.Environment;
```

Example:

```java
@Component
public class ExampleSettings {

    private final Environment environment;

    public ExampleSettings(
        Environment environment
    ) {

        this.environment = environment;
    }

    public String getApplicationName() {

        return environment.getProperty(
            "spring.application.name"
        );
    }
}
```

Useful methods:

```java
environment.getProperty(
    "server.port",
    Integer.class,
    8080
);
```

```java
environment.getRequiredProperty(
    "app.example.base-url"
);
```

```java
environment.getActiveProfiles();
```

Use Environment when dynamic
property access is required.

## 55. ConfigurationProperties

ConfigurationProperties binds
related configuration values
to a structured Java object.

Example application.properties:

```properties
app.example.enabled=true
app.example.max-items=100
app.example.base-url=https://example.com
app.example.timeout=5s
```

Instead of injecting each property
individually, create a dedicated
configuration properties class.

## 56. Creating a properties record

File:

`config/properties/ExampleProperties.java`

```java
package com.intraverse.backend.config.properties;

import java.net.URI;
import java.time.Duration;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "app.example")
public record ExampleProperties(

    boolean enabled,

    int maxItems,

    URI baseUrl,

    Duration timeout

) {
}
```

Property mapping:

| Property | Java field | Java type |
|----------|------------|-----------|
| app.example.enabled | enabled | boolean |
| app.example.max-items | maxItems | int |
| app.example.base-url | baseUrl | URI |
| app.example.timeout | timeout | Duration |

A record provides an immutable
configuration representation.

The boolean value is application
configuration, not a database column.

## 57. Registering configuration properties

There are two common approaches.

### 57.1. ConfigurationPropertiesScan

Update the main application class:

```java
import org.springframework.boot.context.properties.ConfigurationPropertiesScan;
```

```java
@SpringBootApplication
@ConfigurationPropertiesScan
public class BackendApplication {

    public static void main(String[] args) {

        SpringApplication.run(
            BackendApplication.class,
            args
        );
    }
}
```

Spring discovers configuration
properties classes within the
configured package hierarchy.

### 57.2. EnableConfigurationProperties

```java
import org.springframework.boot.context.properties.EnableConfigurationProperties;
```

```java
@Configuration
@EnableConfigurationProperties(
    ExampleProperties.class
)
public class ExampleConfig {

}
```

This explicitly registers
the selected properties class.

Choose a consistent registration strategy.

Do not register the same properties
class unnecessarily through both approaches.

## 58. Injecting configuration properties

```java
@Service
public class ExampleService {

    private final ExampleProperties properties;

    public ExampleService(
        ExampleProperties properties
    ) {

        this.properties = properties;
    }

    public int getMaximumItems() {

        return properties.maxItems();
    }
}
```

The service receives a typed
configuration object.

This is easier to maintain than
many independent Value annotations.

## 59. Validating configuration properties

Required imports:

```java
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.NotNull;

import org.springframework.validation.annotation.Validated;
```

Example:

```java
@ConfigurationProperties(prefix = "app.example")
@Validated
public record ExampleProperties(

    boolean enabled,

    @Min(1)
    @Max(1000)
    int maxItems,

    @NotNull
    URI baseUrl,

    @NotNull
    Duration timeout

) {
}
```

Invalid configuration:

```properties
app.example.max-items=-10
```

The application should fail
during configuration initialization.

This prevents invalid settings
from reaching business operations.

Additional validation is required
if a duration must be strictly positive
or a URI must use a specific scheme.

## 60. Default configuration values

Required import:

```java
import org.springframework.boot.context.properties.bind.DefaultValue;
```

Example:

```java
@ConfigurationProperties(prefix = "app.example")
public record ExampleProperties(

    @DefaultValue("false")
    boolean enabled,

    @DefaultValue("100")
    int maxItems,

    @DefaultValue("5s")
    Duration timeout

) {
}
```

Defaults should be documented
and safe for their intended use.

Required secrets should not
have insecure fallback values.

## 61. Relaxed binding

Spring Boot supports different
representations of property names.

Recommended properties format:

```properties
app.example.max-items=100
```

Java field:

```java
int maxItems
```

Environment variable:

```dotenv
APP_EXAMPLE_MAXITEMS=100
```

Use kebab-case for configuration
property names.

Use camelCase for Java fields.

## 62. Duration properties

Spring Boot can bind
human-readable duration values.

```properties
app.example.timeout=500ms
```

```properties
app.example.timeout=5s
```

```properties
app.example.timeout=2m
```

```properties
app.example.timeout=1h
```

Java representation:

```java
Duration timeout
```

Example usage:

```java
long milliseconds =
    properties.timeout().toMillis();
```

Explicit units improve readability
and avoid ambiguous numeric values.

## 63. Data size properties

Example:

```properties
app.example.max-file-size=10MB
```

Java type:

```java
import org.springframework.util.unit.DataSize;
```

```java
DataSize maxFileSize
```

Example usage:

```java
long bytes =
    properties.maxFileSize().toBytes();
```

Supported units include:

- B.
- KB.
- MB.
- GB.
- TB.

Use the documented Spring Boot
unit semantics when configuring limits.

## 64. List properties

Example:

```properties
app.cors.allowed-origins[0]=http://localhost:5173
app.cors.allowed-origins[1]=http://localhost:3000
```

Java representation:

```java
@ConfigurationProperties(prefix = "app.cors")
public record CorsProperties(

    List<String> allowedOrigins

) {
}
```

Required import:

```java
import java.util.List;
```

When lists are overridden through
another property source, the complete
list may be replaced.

Do not assume automatic list merging.

## 65. Nested configuration properties

Example:

```properties
app.example.enabled=true
app.example.pagination.default-size=20
app.example.pagination.max-size=100
```

Java representation:

```java
@ConfigurationProperties(prefix = "app.example")
public record ExampleProperties(

    boolean enabled,

    Pagination pagination

) {

    public record Pagination(

        int defaultSize,

        int maxSize

    ) {
    }
}
```

Nested records organize related
configuration values.

Use Jakarta Valid on nested
configuration objects when
cascaded validation is required.

## 66. Value vs ConfigurationProperties

| Value | ConfigurationProperties |
|-------|-------------------------|
| Individual property | Related property group |
| Suitable for simple values | Suitable for structured configuration |
| Supports SpEL expressions | Focuses on configuration binding |
| Limited structured binding | Supports nested objects and collections |
| Less convenient for large groups | Supports configuration validation |

Prefer ConfigurationProperties
for substantial application configuration.

## 67. ConditionalOnProperty

Required import:

```java
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
```

Example:

```java
@Configuration
@ConditionalOnProperty(

    prefix = "app.example",

    name = "enabled",

    havingValue = "true",

    matchIfMissing = false

)
public class ExampleConfig {

}
```

Configuration:

```properties
app.example.enabled=true
```

The configuration is activated.

```properties
app.example.enabled=false
```

The configuration is not activated.

This mechanism is useful
for optional integrations
and application features.

## 68. ConditionalOnMissingBean

Required import:

```java
import org.springframework.boot.autoconfigure.condition.ConditionalOnMissingBean;
```

Example:

```java
@Bean
@ConditionalOnMissingBean(Clock.class)
public Clock defaultClock() {

    return Clock.systemUTC();
}
```

The bean is registered only
when the relevant bean is absent
at condition evaluation time.

This annotation is particularly
useful in auto-configuration.

Its behavior depends on which
bean definitions have already
been processed.

## 69. ConditionalOnClass

Required import:

```java
import org.springframework.boot.autoconfigure.condition.ConditionalOnClass;
```

Example:

```java
@Configuration
@ConditionalOnClass(
    name = "com.example.ExternalClient"
)
public class ExternalClientConfig {

}
```

The configuration is activated
when the specified class
is available on the classpath.

The ExternalClient class
is fictional.

## 70. Auto-configuration

Spring Boot configures many
components automatically.

Examples:

| Dependency or feature | Possible configured component |
|-----------------------|-------------------------------|
| Web MVC | DispatcherServlet and web infrastructure |
| Spring Data JPA | EntityManagerFactory |
| JDBC / PostgreSQL | DataSource |
| Flyway | Migration infrastructure |
| Spring Security | Security infrastructure |
| Actuator | Management endpoints |
| Validation | Validator |

Auto-configuration depends on:

- Available classes.
- Existing beans.
- Configuration properties.
- Conditional annotations.

Do not manually recreate components
already configured correctly
by Spring Boot.

## 71. DataSource configuration

The DataSource manages access
to database connections.

Example:

```properties
spring.datasource.url=${DB_URL}
spring.datasource.username=${DB_USERNAME}
spring.datasource.password=${DB_PASSWORD}
```

PostgreSQL JDBC URL format:

```text
jdbc:postgresql://host:port/database
```

Example local connection:

```text
jdbc:postgresql://localhost:5432/intraverse
```

Example Docker connection:

```text
jdbc:postgresql://database:5432/intraverse
```

The database name and credentials
must match the actual environment.

Spring Boot can usually determine
the JDBC driver automatically.

## 72. Connection pooling

A connection pool maintains
reusable database connections.

Spring Boot commonly uses
HikariCP with its JDBC and JPA starters.

Example:

```properties
spring.datasource.hikari.maximum-pool-size=10

spring.datasource.hikari.minimum-idle=2

spring.datasource.hikari.connection-timeout=30000
```

| Property | Purpose |
|----------|---------|
| maximum-pool-size | Maximum pooled connections |
| minimum-idle | Minimum idle connections |
| connection-timeout | Maximum wait for a connection |

These values are illustrative.

Pool sizes must account for
database capacity, application instances
and concurrent workloads.

## 73. Hibernate schema management

Property:

```properties
spring.jpa.hibernate.ddl-auto=validate
```

Possible values:

| Value | Behavior |
|-------|----------|
| none | No automatic schema action |
| validate | Validate entity/schema compatibility |
| update | Attempt schema updates |
| create | Recreate schema |
| create-drop | Create schema and drop it on shutdown |

IntraVerse uses Flyway
for schema migrations.

Keep Hibernate configured
to validate the schema.

Do not switch to update or create
to hide a migration problem.

Hibernate validation does not
verify every database constraint
or migration requirement.

## 74. Open EntityManager in View

Current configuration:

```properties
spring.jpa.open-in-view=false
```

This prevents the web request
from keeping an EntityManager
open through the entire view
or response rendering process.

Required relationships should
be loaded and mapped within
the appropriate service transaction.

Conceptual flow:

```text
Controller
    |
    v
Transactional Service
    |
    v
Repository
    |
    v
Entity loading
    |
    v
DTO mapping
    |
    v
Transaction ends
    |
    v
Controller returns DTO
```

This supports clearer transaction
boundaries and avoids relying
on lazy loading during serialization.

## 75. Flyway configuration

Current configuration:

```properties
spring.flyway.enabled=true

spring.flyway.locations=classpath:db/migration
```

Migration directory:

```text
src/main/resources/db/migration/
```

Recommended safety setting:

```properties
spring.flyway.clean-disabled=true
```

Avoid disabling migration validation
to bypass checksum or schema problems.

Do not enable baseline-on-migrate
without understanding the existing
database state.

See:

[Database Migrations](../../../../../../../resources/db/migration/README.md)

Verify the relative link against
the final repository structure.

## 76. SQL initialization

Spring Boot can also execute
SQL initialization scripts such as:

```text
schema.sql
data.sql
```

When Flyway manages the schema,
avoid introducing a competing
schema initialization mechanism.

An explicit configuration is:

```properties
spring.sql.init.mode=never
```

Test fixtures and development data
must follow the approved strategy.

Do not insert fictional business data
into production migrations unnecessarily.

## 77. SQL logging

Development configuration:

```properties
spring.jpa.show-sql=true

spring.jpa.properties.hibernate.format_sql=true
```

Alternative logging-based approach:

```properties
logging.level.org.hibernate.SQL=DEBUG
```

Hibernate parameter binding logs:

```properties
logging.level.org.hibernate.orm.jdbc.bind=TRACE
```

Parameter logging may expose
personal information or sensitive data.

Use it only in controlled
development environments.

Avoid enabling it in production.

## 78. Application logging

Spring Boot provides
logging infrastructure.

Example:

```properties
logging.level.root=INFO

logging.level.com.intraverse.backend=DEBUG

logging.level.org.springframework.security=INFO
```

Common log levels:

| Level | Purpose |
|-------|---------|
| TRACE | Highly detailed diagnostics |
| DEBUG | Development diagnostics |
| INFO | Normal application events |
| WARN | Unexpected but recoverable conditions |
| ERROR | Application failures |

Avoid excessive production logging.

Never log passwords, access tokens
or unnecessary personal information.

## 79. Logging in Java

Required imports:

```java
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
```

Example:

```java
@Service
public class ExampleService {

    private static final Logger LOGGER =
        LoggerFactory.getLogger(
            ExampleService.class
        );

    public void process(Long id) {

        LOGGER.debug(
            "Processing example with id {}",
            id
        );

        // Business operation.

        LOGGER.info(
            "Example {} processed",
            id
        );
    }
}
```

Use parameterized logging.

Do not log entire entities or DTOs
when they may contain sensitive fields.

## 80. Server configuration

Example:

```properties
server.port=${SERVER_PORT:8080}

server.shutdown=graceful

spring.lifecycle.timeout-per-shutdown-phase=30s
```

Graceful shutdown allows
ongoing requests to complete
within the configured shutdown policy.

Other server settings may include:

- Request limits.
- Connection settings.
- HTTPS.
- Reverse proxy integration.
- Compression.

Configure them according to
the deployment architecture.

## 81. Multipart upload configuration

If file uploads are required:

```properties
spring.servlet.multipart.enabled=true

spring.servlet.multipart.max-file-size=10MB

spring.servlet.multipart.max-request-size=12MB
```

| Property | Purpose |
|----------|---------|
| enabled | Enables multipart processing |
| max-file-size | Maximum individual file size |
| max-request-size | Maximum multipart request size |

These limits are illustrative.

File uploads also require:

- File type validation.
- Authorization.
- Safe file naming.
- Secure storage.
- Content inspection when appropriate.

Configuration limits alone
do not make file uploads secure.

## 82. CORS configuration properties

Example:

```properties
app.cors.allowed-origins[0]=http://localhost:5173

app.cors.allowed-methods[0]=GET
app.cors.allowed-methods[1]=POST
app.cors.allowed-methods[2]=PUT
app.cors.allowed-methods[3]=PATCH
app.cors.allowed-methods[4]=DELETE
app.cors.allowed-methods[5]=OPTIONS

app.cors.allow-credentials=false
app.cors.max-age=1h
```

These are custom application properties.

Spring Boot does not automatically
apply them to the CORS configuration.

They must be bound and used
by an appropriate configuration class.

## 83. CorsProperties

File:

`config/properties/CorsProperties.java`

```java
package com.intraverse.backend.config.properties;

import java.time.Duration;
import java.util.List;

import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@ConfigurationProperties(prefix = "app.cors")
@Validated
public record CorsProperties(

    @NotEmpty
    List<String> allowedOrigins,

    @NotEmpty
    List<String> allowedMethods,

    boolean allowCredentials,

    @NotNull
    Duration maxAge

) {
}
```

The properties class must
be registered using the selected
configuration properties strategy.

## 84. CorsConfig

File: `config/CorsConfig.java`

```java
package com.intraverse.backend.config;

import java.util.List;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

import com.intraverse.backend.config.properties.CorsProperties;

@Configuration(proxyBeanMethods = false)
public class CorsConfig {

    @Bean
    public CorsConfigurationSource corsConfigurationSource(
        CorsProperties properties
    ) {

        CorsConfiguration configuration =
            new CorsConfiguration();

        configuration.setAllowedOrigins(
            properties.allowedOrigins()
        );

        configuration.setAllowedMethods(
            properties.allowedMethods()
        );

        configuration.setAllowedHeaders(
            List.of(
                "Authorization",
                "Content-Type",
                "Accept"
            )
        );

        configuration.setExposedHeaders(
            List.of("Location")
        );

        configuration.setAllowCredentials(
            properties.allowCredentials()
        );

        configuration.setMaxAge(
            properties.maxAge().toSeconds()
        );

        UrlBasedCorsConfigurationSource source =
            new UrlBasedCorsConfigurationSource();

        source.registerCorsConfiguration(
            "/api/**",
            configuration
        );

        return source;
    }
}
```

This configuration externalizes
the allowed frontend origins
and HTTP methods.

Spring Security must also
integrate the CORS configuration.

See:

[Security](../security/README.md)

## 85. Environment-specific CORS

Development:

```properties
app.cors.allowed-origins[0]=http://localhost:5173
```

Production:

```properties
app.cors.allowed-origins[0]=${FRONTEND_ORIGIN}
```

Example production variable:

```dotenv
FRONTEND_ORIGIN=https://intraverse.example.com
```

The domain is fictional.

Do not allow arbitrary origins
in production without justification.

Wildcard origins cannot be combined
with credentialed requests using
setAllowedOrigins.

## 86. JWT resource server configuration

If an external identity provider
is selected:

```properties
spring.security.oauth2.resourceserver.jwt.issuer-uri=${JWT_ISSUER_URI}

spring.security.oauth2.resourceserver.jwt.audiences=${JWT_AUDIENCE}
```

Example:

```dotenv
JWT_ISSUER_URI=https://identity.example.com
JWT_AUDIENCE=intraverse-api
```

These are standard Spring Boot
resource server properties.

They configure token validation,
not token issuance.

Do not activate this configuration
until the identity provider strategy
has been selected.

## 87. Custom JWT properties

If local token issuance is selected,
additional configuration may be needed.

Example:

```properties
app.security.jwt.issuer=${JWT_ISSUER}

app.security.jwt.audience=${JWT_AUDIENCE}

app.security.jwt.access-token-lifetime=15m
```

File:

`config/properties/JwtProperties.java`

```java
package com.intraverse.backend.config.properties;

import java.time.Duration;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@ConfigurationProperties(prefix = "app.security.jwt")
@Validated
public record JwtProperties(

    @NotBlank
    String issuer,

    @NotBlank
    String audience,

    @NotNull
    Duration accessTokenLifetime

) {
}
```

These are custom properties.

A token issuance service must
explicitly use them.

The token lifetime is illustrative.

Signing keys require separate
secure configuration.

## 88. JSON serialization configuration

Spring Boot configures JSON
serialization automatically.

JSON configuration may control:

- Date and time representation.
- Property naming.
- Null value handling.
- Serialization behavior.

Example:

```properties
spring.jackson.default-property-inclusion=non_null
```

This may omit null-valued properties
from JSON responses.

Do not enable it globally without
reviewing the API response contract.

An omitted field and an explicit
null value may have different meanings.

Spring Boot 4 uses Jackson 3
as its primary JSON implementation.

Older Jackson 2 configuration examples
may require adaptation.

## 89. Clock configuration

File: `config/ClockConfig.java`

```java
package com.intraverse.backend.config;

import java.time.Clock;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration(proxyBeanMethods = false)
public class ClockConfig {

    @Bean
    public Clock clock() {

        return Clock.systemUTC();
    }
}
```

Injecting Clock makes
time-dependent behavior testable.

Example service:

```java
@Service
public class ExampleService {

    private final Clock clock;

    public ExampleService(
        Clock clock
    ) {

        this.clock = clock;
    }

    public Instant getCurrentTime() {

        return Instant.now(clock);
    }
}
```

Required imports:

```java
import java.time.Clock;
import java.time.Instant;
```

A fixed Clock can be supplied
during automated testing.

## 90. Time zone configuration

Time zone handling is important
for application timestamps.

Possible Java types:

| Type | Meaning |
|------|---------|
| Instant | Absolute point in time |
| LocalDate | Date without time zone |
| LocalTime | Time without date or time zone |
| LocalDateTime | Date and time without time zone |
| OffsetDateTime | Date and time with UTC offset |
| ZonedDateTime | Date and time with a named time zone |

Possible Hibernate setting:

```properties
spring.jpa.properties.hibernate.jdbc.time_zone=UTC
```

The final database and API timestamp
strategy must be agreed upon.

For scheduling, a named time zone
may be required to preserve local
calendar times and daylight-saving behavior.

Do not convert every date-only value
into a UTC timestamp.

## 91. Spring Boot Actuator

Actuator provides operational
information about the application.

Examples:

| Endpoint | Purpose |
|----------|---------|
| /actuator/health | Application health |
| /actuator/info | Application information |
| /actuator/metrics | Application metrics |
| /actuator/env | Environment information |
| /actuator/configprops | Configuration properties |
| /actuator/loggers | Logging configuration |
| /actuator/mappings | Request mappings |

Endpoint availability depends
on application configuration,
dependencies and security.

## 92. Actuator endpoint exposure

Example:

```properties
management.endpoints.web.exposure.include=health,info
```

This exposes the selected
available endpoints over HTTP.

Avoid:

```properties
management.endpoints.web.exposure.include=*
```

in an uncontrolled production environment.

Exposure does not automatically
grant authorization.

Spring Security must enforce
the intended access policy.

## 93. Health endpoint

Example request:

```http
GET /actuator/health
```

Possible response:

```json
{
    "status": "UP"
}
```

Possible health statuses include:

- UP.
- DOWN.
- OUT_OF_SERVICE.
- UNKNOWN.

Production configuration:

```properties
management.endpoint.health.show-details=never
```

Detailed health information
may expose infrastructure details.

## 94. Application information

Example:

```properties
info.app.name=IntraVerse
info.app.description=IntraVerse backend API

management.info.env.enabled=true
management.endpoints.web.exposure.include=health,info
```

Possible response:

```json
{
    "app": {
        "name": "IntraVerse",
        "description": "IntraVerse backend API"
    }
}
```

Do not include sensitive
deployment or infrastructure details.

## 95. Securing Actuator

An existing custom SecurityFilterChain
must account for Actuator endpoints.

Illustrative authorization rules:

```java
.requestMatchers("/actuator/health")
.permitAll()

.requestMatchers("/actuator/**")
.hasRole("ADMIN")
```

These rules must be placed
before a general denyAll rule.

The ADMIN role is illustrative.

Public health access should
be explicitly approved.

Administrative monitoring endpoints
must remain protected.

## 96. Actuator and configuration debugging

The env and configprops endpoints
may help investigate configuration.

However, they can expose
sensitive operational information.

Do not publicly expose them.

Keep diagnostic endpoints restricted
to approved administrative environments.

Prefer inspecting non-sensitive
effective properties during development.

## 97. Secret management

Sensitive configuration includes:

- Database passwords.
- JWT signing keys.
- OAuth2 client secrets.
- External API keys.
- Email service credentials.
- Private certificates.

Possible storage mechanisms:

- Local ignored configuration files.
- Deployment environment variables.
- Docker secrets.
- Dedicated secret managers.
- Mounted secret files.

The selected mechanism depends
on the deployment architecture.

Environment variables are convenient,
but they are not automatically
a complete secret management solution.

## 98. Configuration trees

Spring Boot can import configuration
from a directory of mounted files.

Example:

```properties
spring.config.import=configtree:/run/secrets/
```

Example mounted files:

```text
/run/secrets/
├── db.username
└── db.password
```

Property references:

```properties
spring.datasource.username=${db.username}

spring.datasource.password=${db.password}
```

Each file supplies a property value.

This approach may be useful
with container secret mechanisms.

Do not commit mounted secret contents.

## 99. Configuration in CI/CD

A CI/CD pipeline may provide
environment variables at runtime.

Example GitHub Actions fragment:

```yaml
- name: Run backend tests

  working-directory: backend

  env:
    SPRING_PROFILES_ACTIVE: test

    TEST_DB_URL: ${{ secrets.TEST_DB_URL }}

    TEST_DB_USERNAME: ${{ secrets.TEST_DB_USERNAME }}

    TEST_DB_PASSWORD: ${{ secrets.TEST_DB_PASSWORD }}

  run: ./mvnw verify
```

This example assumes that
a test database is available
and the required secrets exist.

CI should use isolated test resources.

Do not provide production credentials
to ordinary test jobs.

Secrets may not be available
to workflows from untrusted forks.

## 100. Building the application

Linux and macOS:

```bash
./mvnw clean package
```

Windows PowerShell:

```powershell
.\mvnw.cmd clean package
```

The generated JAR is normally
located inside:

```text
target/
```

The exact filename depends on
the Maven project configuration.

The same application artifact
can be deployed with different
runtime properties.

## 101. Running the packaged application

Example:

```bash
java -jar target/backend.jar
```

With an explicit profile:

```bash
java -jar target/backend.jar --spring.profiles.active=prod
```

With a port override:

```bash
java -jar target/backend.jar --server.port=9090
```

Replace backend.jar with
the actual generated filename.

Supply required environment variables
before starting the application.

## 102. Testing configuration properties

Example using ApplicationContextRunner:

```java
import org.junit.jupiter.api.Test;

import org.springframework.boot.test.context.runner.ApplicationContextRunner;

import org.springframework.boot.context.properties.EnableConfigurationProperties;

import org.springframework.context.annotation.Configuration;

import static org.assertj.core.api.Assertions.assertThat;
```

```java
class ExamplePropertiesTest {

    private final ApplicationContextRunner contextRunner =
        new ApplicationContextRunner()

            .withUserConfiguration(
                TestConfig.class
            );

    @Configuration(proxyBeanMethods = false)
    @EnableConfigurationProperties(
        ExampleProperties.class
    )
    static class TestConfig {

    }

    @Test
    void shouldBindConfigurationProperties() {

        contextRunner

            .withPropertyValues(
                "app.example.enabled=true",
                "app.example.max-items=50",
                "app.example.base-url=https://example.com",
                "app.example.timeout=5s"
            )

            .run(context -> {

                assertThat(context)
                    .hasNotFailed();

                ExampleProperties properties =
                    context.getBean(
                        ExampleProperties.class
                    );

                assertThat(properties.enabled())
                    .isTrue();

                assertThat(properties.maxItems())
                    .isEqualTo(50);

            });
    }
}
```

This test assumes the
ExampleProperties record defined
in section 56.

## 103. Testing invalid configuration

Using the validated properties
record from section 59:

```java
@Test
void shouldRejectInvalidConfiguration() {

    contextRunner

        .withPropertyValues(
            "app.example.enabled=true",
            "app.example.max-items=-1",
            "app.example.base-url=https://example.com",
            "app.example.timeout=5s"
        )

        .run(context -> {

            assertThat(context)
                .hasFailed();

        });
}
```

This test verifies that
invalid configuration prevents
successful context initialization.

## 104. ActiveProfiles

Required import:

```java
import org.springframework.test.context.ActiveProfiles;
```

Example:

```java
@SpringBootTest
@ActiveProfiles("test")
class BackendApplicationTest {

    @Test
    void contextLoads() {

    }
}
```

Required imports:

```java
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
```

This activates the test profile
for the test application context.

All required test dependencies
and infrastructure must be available.

## 105. TestPropertySource

Required import:

```java
import org.springframework.test.context.TestPropertySource;
```

Example:

```java
@SpringBootTest
@ActiveProfiles("test")
@TestPropertySource(
    properties = {
        "app.example.enabled=true",
        "app.example.max-items=10"
    }
)
class ExampleIntegrationTest {

}
```

This provides test-specific
configuration overrides.

Do not modify production configuration
to satisfy an individual test.

## 106. DynamicPropertySource

Required imports:

```java
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
```

Example:

```java
@DynamicPropertySource
static void configureProperties(
    DynamicPropertyRegistry registry
) {

    registry.add(
        "spring.datasource.url",
        () -> testDatabase.getJdbcUrl()
    );

    registry.add(
        "spring.datasource.username",
        () -> testDatabase.getUsername()
    );

    registry.add(
        "spring.datasource.password",
        () -> testDatabase.getPassword()
    );
}
```

The testDatabase variable represents
a managed test database resource.

Dynamic properties are useful
when database ports or credentials
are determined at test runtime.

This is particularly useful
with Testcontainers.

## 107. Testing with a fixed Clock

Example:

```java
import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
```

```java
Clock fixedClock =
    Clock.fixed(

        Instant.parse(
            "2026-12-11T10:00:00Z"
        ),

        ZoneOffset.UTC

    );
```

Usage:

```java
ExampleService service =
    new ExampleService(fixedClock);
```

Assertion:

```java
assertEquals(

    Instant.parse(
        "2026-12-11T10:00:00Z"
    ),

    service.getCurrentTime()

);
```

This test does not depend
on the actual system time.

## 108. Common configuration errors

### 108.1. Missing environment variable

Possible cause:

```text
Could not resolve placeholder 'DB_PASSWORD'
```

Check:

- Environment variable name.
- IDE launch configuration.
- Terminal environment.
- Docker environment.
- Configuration import.

### 108.2. Port already in use

Possible cause:

```text
Port 8080 was already in use
```

Check the process using the port
or select another development port.

```properties
server.port=8081
```

### 108.3. Database connection refused

Possible causes:

- PostgreSQL is not running.
- Incorrect host.
- Incorrect port.
- Docker networking issue.
- Firewall restrictions.

Verify the connection settings.

### 108.4. Database authentication failure

Possible causes:

- Incorrect username.
- Incorrect password.
- Incorrect database authentication policy.

Do not expose credentials
when reporting the error.

### 108.5. Hibernate schema validation failure

Possible causes:

- Missing migration.
- Entity/table mismatch.
- Column type mismatch.
- Incorrect database schema.

Review the entity and Flyway migration.

Do not disable validation
as a permanent workaround.

### 108.6. Flyway validation failure

Possible causes:

- Modified applied migration.
- Checksum mismatch.
- Missing migration.
- Inconsistent migration history.

Review Flyway migration history
before taking corrective action.

### 108.7. NoSuchBeanDefinitionException

Possible causes:

- Missing component annotation.
- Incorrect package scanning.
- Inactive profile.
- Unregistered configuration properties.
- Unsatisfied conditional configuration.

### 108.8. NoUniqueBeanDefinitionException

Possible cause:

Several beans match the required type.

Possible solutions:

- Qualifier.
- Primary.
- Removing unnecessary duplicate beans.

### 108.9. Configuration binding failure

Possible causes:

- Invalid property type.
- Invalid duration.
- Missing required property.
- Validation constraint violation.
- Incorrect property prefix.

Review the configuration
and its Java representation.

## 109. Debugging application startup

Spring Boot supports
additional startup diagnostics.

Example:

```bash
./mvnw spring-boot:run -Dspring-boot.run.arguments=--debug
```

Or:

```bash
java -jar backend.jar --debug
```

Debug mode can provide
additional auto-configuration
diagnostic information.

Use it in a controlled environment.

Do not publish complete startup logs
without reviewing sensitive information.

## 110. Development workflow

When adding a configuration feature:

1. Identify the configuration requirement.
2. Determine whether Spring Boot already supports it.
3. Check the existing project configuration.
4. Choose standard or custom properties.
5. Define safe default values.
6. Identify required environment variables.
7. Create a properties class when appropriate.
8. Add configuration validation.
9. Register the properties class.
10. Create required Bean definitions.
11. Define environment-specific values.
12. Update .env.example when necessary.
13. Review secret handling.
14. Write configuration tests.
15. Update the documentation.
16. Verify application startup.

## 111. Configuration checklist

| Verification | Expected result |
|--------------|-----------------|
| Required properties | Available |
| Environment variables | Correctly supplied |
| Active profile | Correct environment |
| Database connection | Successful |
| Flyway migrations | Valid and applied |
| Hibernate schema | Valid |
| CORS origins | Restricted |
| Authentication settings | Valid |
| Production secrets | Not committed |
| Actuator endpoints | Restricted |
| Logging | Appropriate |
| Test database | Isolated |
| Configuration tests | Successful |

## 112. Best practices

- Prefer Spring Boot auto-configuration.
- Use constructor dependency injection.
- Keep configuration separate from business logic.
- Use typed configuration properties.
- Validate required configuration.
- Use explicit environment profiles.
- Avoid hard-coded secrets.
- Document required environment variables.
- Keep .env.example up to date.
- Use Flyway for database schema management.
- Keep Hibernate schema validation enabled.
- Keep production monitoring endpoints restricted.
- Avoid development-only security bypasses.
- Use isolated test environments.
- Keep configuration consistent across the team.
- Test configuration changes before deployment.

## 113. Symfony equivalents

Spring Boot and Symfony both
provide dependency injection
and environment-specific configuration.

### 113.1. Application configuration

Symfony:

```yaml
# config/packages/framework.yaml

framework:
    secret: '%env(APP_SECRET)%'
```

Spring Boot:

```properties
app.secret=${APP_SECRET}
```

The Spring property is custom
and must be explicitly consumed.

It is not a direct equivalent
of Symfony's framework secret.

### 113.2. Database configuration

Symfony:

```dotenv
DATABASE_URL=postgresql://user:password@localhost:5432/intraverse
```

Spring Boot:

```properties
spring.datasource.url=${DB_URL}

spring.datasource.username=${DB_USERNAME}

spring.datasource.password=${DB_PASSWORD}
```

Both externalize database
connection information.

Their URL formats and
configuration mechanisms differ.

### 113.3. Environment selection

Symfony:

```dotenv
APP_ENV=dev
```

Spring Boot:

```dotenv
SPRING_PROFILES_ACTIVE=dev
```

Symfony environments and Spring
profiles serve related purposes.

Spring supports multiple
simultaneously active profiles.

### 113.4. Environment-specific configuration

Symfony:

```text
config/packages/
├── framework.yaml
├── dev/
├── test/
└── prod/
```

Spring Boot:

```text
resources/
├── application.properties
├── application-dev.properties
├── application-test.properties
└── application-prod.properties
```

### 113.5. Service registration

Symfony:

```yaml
services:
    App\Service\ExampleService:
        autowire: true
```

Spring Boot:

```java
@Service
public class ExampleService {

}
```

Both frameworks support
automatic dependency resolution.

### 113.6. Explicit service configuration

Symfony:

```yaml
services:
    App\Service\ExampleClient:
        arguments:
            $baseUrl: '%env(EXAMPLE_BASE_URL)%'
```

Spring Boot:

```java
@Bean
public ExampleClient exampleClient(
    ExampleProperties properties
) {

    return new ExampleClient(
        properties.baseUrl()
    );
}
```

### 113.7. Injecting a configuration value

Symfony:

```php
use Symfony\Component\DependencyInjection\Attribute\Autowire;

public function __construct(

    #[Autowire('%env(EXAMPLE_BASE_URL)%')]
    private string $baseUrl

) {
}
```

Spring Boot:

```java
public ExampleClient(

    @Value("${app.example.base-url}")
    String baseUrl

) {

    this.baseUrl = baseUrl;
}
```

### 113.8. Logging

Symfony:

```php
$this->logger->info(
    'Example processed',
    ['id' => $id]
);
```

Spring Boot:

```java
LOGGER.info(
    "Example {} processed",
    id
);
```

### 113.9. Framework comparison

| Spring Boot | Symfony |
|-------------|---------|
| application.properties | config/packages configuration |
| Spring profiles | APP_ENV |
| Configuration | Service configuration classes/files |
| Bean | Service definition |
| ComponentScan | Automatic service discovery |
| ApplicationContext | Service container |
| Constructor injection | Constructor injection |
| Value | Autowire attribute / parameters |
| ConfigurationProperties | Typed configuration services / configuration trees |
| Profile | Environment-specific configuration |
| Qualifier | Explicit service selection |
| DataSource | Doctrine DBAL connection |
| Hibernate | Doctrine ORM |
| Flyway | Doctrine Migrations |
| SLF4J / Logback | PSR-3 / Monolog |
| Actuator | Monitoring and diagnostic integrations |

These are conceptual equivalents.

The implementation details differ
between the frameworks.

## 114. C++ equivalents

Standard C++ does not provide
a Spring-style application container.

Configuration loading and dependency
injection are commonly implemented
explicitly or through external libraries.

### 114.1. Environment variables

C++:

```cpp
#include <cstdlib>
#include <stdexcept>
#include <string>

std::string requireEnvironmentVariable(
    const char* name
) {

    const char* value =
        std::getenv(name);

    if (value == nullptr) {

        throw std::runtime_error(
            "Missing environment variable"
        );
    }

    return std::string(value);
}
```

Java:

```java
String value =
    environment.getRequiredProperty(
        "DB_URL"
    );
```

### 114.2. Typed configuration

C++:

```cpp
#include <string>

struct ExampleProperties {

    bool enabled;

    int maxItems;

    std::string baseUrl;

};
```

Java:

```java
@ConfigurationProperties(prefix = "app.example")
public record ExampleProperties(

    boolean enabled,

    int maxItems,

    URI baseUrl

) {
}
```

Spring Boot performs
configuration binding automatically.

The C++ structure requires
an explicit configuration loader.

### 114.3. Constructor dependency injection

C++:

```cpp
class ExampleService {

private:

    ExampleRepository& repository;

public:

    explicit ExampleService(
        ExampleRepository& repository
    )
        : repository(repository) {
    }

};
```

Java:

```java
@Service
public class ExampleService {

    private final ExampleRepository repository;

    public ExampleService(
        ExampleRepository repository
    ) {

        this.repository = repository;
    }
}
```

Both approaches make dependencies
explicit through constructors.

Spring manages Java component
creation and dependency resolution.

The C++ example requires the caller
to manage object lifetime.

### 114.4. Explicit object creation

C++:

```cpp
ExampleRepository repository;

ExampleService service(repository);
```

Spring Boot:

```java
@Bean
public ExampleService exampleService(
    ExampleRepository repository
) {

    return new ExampleService(
        repository
    );
}
```

Spring resolves the repository
and manages the resulting service.

### 114.5. Conditional configuration

C++:

```cpp
if (properties.enabled) {

    // Initialize optional component.

}
```

Spring Boot:

```java
@ConditionalOnProperty(
    prefix = "app.example",
    name = "enabled",
    havingValue = "true"
)
```

### 114.6. Framework comparison

| Java / Spring Boot | C++ |
|--------------------|-----|
| ApplicationContext | Dependency container or explicit composition |
| Configuration | Configuration module |
| Bean | Managed or explicitly constructed object |
| ConfigurationProperties | Struct with configuration loader |
| Value | Explicit property retrieval |
| Spring profiles | Runtime environment configuration |
| Environment | Environment/configuration abstraction |
| ConditionalOnProperty | Conditional initialization |
| Constructor injection | Constructor injection |
| Jakarta Validation | Explicit validation or validation library |
| SLF4J | Logging library abstraction |

Possible external C++ libraries:

- Boost.Program_options.
- nlohmann/json.
- yaml-cpp.
- spdlog.

These are not dependencies
of the IntraVerse Java backend.

## 115. Official documentation

### Spring Boot

- [Spring Boot Reference](https://docs.spring.io/spring-boot/reference/)
- [Externalized Configuration](https://docs.spring.io/spring-boot/reference/features/external-config.html)
- [Spring Profiles](https://docs.spring.io/spring-boot/reference/features/profiles.html)
- [Application Properties](https://docs.spring.io/spring-boot/appendix/application-properties/index.html)
- [Logging](https://docs.spring.io/spring-boot/reference/features/logging.html)
- [SQL Databases](https://docs.spring.io/spring-boot/reference/data/sql.html)
- [Database Initialization](https://docs.spring.io/spring-boot/how-to/data-initialization.html)
- [Actuator Endpoints](https://docs.spring.io/spring-boot/reference/actuator/endpoints.html)
- [Spring Boot Testing](https://docs.spring.io/spring-boot/reference/testing/index.html)

### Spring Framework

- [Spring IoC Container](https://docs.spring.io/spring-framework/reference/core/beans.html)
- [Java-based Container Configuration](https://docs.spring.io/spring-framework/reference/core/beans/java.html)
- [Bean Scopes](https://docs.spring.io/spring-framework/reference/core/beans/factory-scopes.html)
- [Spring MVC CORS](https://docs.spring.io/spring-framework/reference/web/webmvc-cors.html)

### Java

- [Java Documentation](https://docs.oracle.com/en/java/)
- [Java 25 API](https://docs.oracle.com/en/java/javase/25/docs/api/)
- [Java Time API](https://docs.oracle.com/en/java/javase/25/docs/api/java.base/java/time/package-summary.html)

### Database

- [PostgreSQL JDBC Driver](https://jdbc.postgresql.org/documentation/)
- [Hibernate ORM](https://hibernate.org/orm/documentation/)
- [Flyway Documentation](https://documentation.red-gate.com/flyway)

### Docker

- [Docker Compose Environment Variables](https://docs.docker.com/compose/how-tos/environment-variables/)
- [Docker Compose Secrets](https://docs.docker.com/compose/how-tos/use-secrets/)

### Symfony

- [Symfony Configuration](https://symfony.com/doc/current/configuration.html)
- [Symfony Service Container](https://symfony.com/doc/current/service_container.html)
- [Symfony Logging](https://symfony.com/doc/current/logging.html)

### C++

- [C++ Environment Variables](https://en.cppreference.com/w/cpp/utility/program/getenv)
- [Boost.Program_options](https://www.boost.org/libs/program_options/)
- [JSON for Modern C++](https://json.nlohmann.me/)
- [yaml-cpp](https://github.com/jbeder/yaml-cpp)
- [spdlog](https://github.com/gabime/spdlog)
