
# Database Migrations

## 1. Overview

This directory contains the versioned SQL migrations used
to create and update the IntraVerse PostgreSQL database.

Database migrations are managed by Flyway.

## 2. Responsibilities

Database migrations are responsible for:

- Creating database tables.
- Adding or modifying columns.
- Defining primary and foreign keys.
- Defining integrity constraints.
- Creating indexes.
- Updating the database schema.
- Applying controlled data transformations.

Hibernate is responsible for validating the database schema,
not creating or updating it.

## 3. Configuration

Flyway is configured in `application.properties`:

```properties
spring.flyway.enabled=true
spring.flyway.locations=classpath:db/migration
```

Hibernate is configured to validate the database schema:

```properties
spring.jpa.hibernate.ddl-auto=validate
spring.jpa.open-in-view=false
```

## 4. Maven dependencies

The following dependencies are declared in `pom.xml`:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-flyway</artifactId>
</dependency>

<dependency>
    <groupId>org.flywaydb</groupId>
    <artifactId>flyway-database-postgresql</artifactId>
</dependency>

<dependency>
    <groupId>org.postgresql</groupId>
    <artifactId>postgresql</artifactId>
    <scope>runtime</scope>
</dependency>
```

## 5. File naming convention

Versioned migrations follow this naming convention:

```text
V<version>__<description>.sql
```

Examples:

```text
V1__create_example_table.sql
V2__add_example_column.sql
V3__create_example_index.sql
```

| Element | Description |
|---------|-------------|
| V | Versioned migration prefix |
| 1, 2, 3 | Migration version |
| __ | Double underscore separator |
| description | Purpose of the migration |
| .sql | SQL file extension |

Migration versions must be unique.

## 6. Migration structure

The following examples are for educational purposes only.
They do not represent the IntraVerse database model.

### 6.1. Creating a table

File: `V1__create_example_table.sql`

```sql
CREATE TABLE example (
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    name VARCHAR(100) NOT NULL,

    CONSTRAINT pk_example PRIMARY KEY (id),
    CONSTRAINT uk_example_name UNIQUE (name)
);
```

| SQL instruction | Purpose |
|-----------------|---------|
| CREATE TABLE | Creates a new table |
| BIGINT | Defines a large integer |
| GENERATED ALWAYS AS IDENTITY | Generates identifiers |
| VARCHAR(100) | Defines a variable-length string |
| NOT NULL | Requires a value |
| PRIMARY KEY | Identifies each record |
| UNIQUE | Prevents duplicate values |

### 6.2. Adding a column

File: `V2__add_example_column.sql`

```sql
ALTER TABLE example
ADD COLUMN description TEXT;
```

### 6.3. Creating an index

File: `V3__create_example_index.sql`

```sql
CREATE INDEX idx_example_description
ON example (description);
```

## 7. Running migrations

Flyway automatically executes pending migrations when
the Spring Boot application starts, provided that
Flyway is enabled and PostgreSQL is available.

From the backend directory:

Windows:

```bash
mvnw.cmd spring-boot:run
```

Linux / macOS:

```bash
./mvnw spring-boot:run
```

## 8. Migration history

Flyway maintains a database table named:

```text
flyway_schema_history
```

This table records information about applied migrations:

- Migration version.
- Description.
- Script name.
- Checksum.
- Installation date.
- Execution time.
- Execution status.

The migration history can be inspected with:

```sql
SELECT *
FROM flyway_schema_history
ORDER BY installed_rank;
```

## 9. Development workflow

1. Validate the database model.
2. Agree on the migration version with the team.
3. Create a new SQL migration.
4. Write the SQL instructions.
5. Start the Spring Boot application.
6. Verify the migration history.
7. Verify the database schema.
8. Implement or update the corresponding Java entities.
9. Write and execute tests.
10. Commit the changes.

## 10. Best practices

- Use unique migration versions.
- Respect foreign key dependencies.
- Use explicit constraint names.
- Test migrations before merging.
- Never store credentials in migration files.
- Do not modify migrations already applied to shared
  environments.
- Create a new migration to correct or extend an
  existing database schema.
- Coordinate migration versions with other developers.

## 11. Framework equivalents

| Spring Boot | Symfony |
|-------------|---------|
| Flyway | Doctrine Migrations |
| db/migration/ | migrations/ |
| V1__description.sql | VersionYYYYMMDDHHMMSS.php |
| flyway_schema_history | doctrine_migration_versions |
| Hibernate ORM | Doctrine ORM |
| JPA Entity | Doctrine Entity |

C++ does not provide a standard migration system.
The implementation depends on the selected framework
and database tools.

## 12. Official documentation

- [Flyway](https://documentation.red-gate.com/flyway)
- [Spring Boot](https://docs.spring.io/spring-boot/)
- [PostgreSQL](https://www.postgresql.org/docs/)
- [Doctrine Migrations](https://www.doctrine-project.org/projects/migrations.html)
