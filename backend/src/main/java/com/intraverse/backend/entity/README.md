
# Entities

## 1. Overview

This directory contains the JPA entities used to represent
persistent data in the IntraVerse backend.

Entities define the mapping between Java objects and
PostgreSQL database tables.

The persistence layer uses:

- Jakarta Persistence (JPA).
- Hibernate ORM.
- Spring Data JPA.
- PostgreSQL.

## 2. Responsibilities

An entity is responsible for:

- Representing persistent data.
- Mapping Java attributes to database columns.
- Defining primary keys.
- Defining relationships between entities.
- Describing persistence constraints.
- Representing the state of a domain object.

An entity should not be responsible for:

- Handling HTTP requests.
- Managing authentication.
- Executing repository queries directly.
- Formatting API responses.
- Managing application workflows.

## 3. Maven dependency

The following dependency is declared in `pom.xml`:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

Spring Data JPA provides repository abstractions and
integrates Jakarta Persistence with Hibernate.

## 4. Configuration

Hibernate is configured in `application.properties`:

```properties
spring.jpa.hibernate.ddl-auto=validate
spring.jpa.open-in-view=false
```

| Property | Description |
|----------|-------------|
| ddl-auto=validate | Validates entity mappings against the database schema |
| open-in-view=false | Disables persistence context access across the entire HTTP request |

Database schema creation and updates are managed by Flyway.

Entities must match the database schema defined by
the SQL migrations.

## 5. File naming conventions

Entity classes use PascalCase and singular names.

Examples:

```text
entity/
├── Example.java
├── ExampleCategory.java
└── ExampleDetail.java
```

| Element | Convention | Example |
|---------|------------|---------|
| Class | PascalCase | ExampleCategory |
| File | Class name + .java | ExampleCategory.java |
| Attribute | camelCase | categoryName |
| Database table | snake_case | example_category |
| Database column | snake_case | category_name |
| Package | lowercase | entity |

These examples are educational and do not define
the final IntraVerse database model.

## 6. Entity structure

An entity generally contains:

1. Package declaration.
2. Imports.
3. Class annotations.
4. Primary key.
5. Attributes.
6. Relationships, when required.
7. Constructors.
8. Getters and setters.
9. Domain methods, when required.

## 7. Basic entity example

### 7.1. SQL migration

The following table is created by Flyway:

```sql
CREATE TABLE example (
    id BIGINT GENERATED ALWAYS AS IDENTITY,
    name VARCHAR(100) NOT NULL,

    CONSTRAINT pk_example PRIMARY KEY (id),
    CONSTRAINT uk_example_name UNIQUE (name)
);
```

A subsequent migration adds the description column:

```sql
ALTER TABLE example
ADD COLUMN description TEXT;
```

### 7.2. Java entity

File: `Example.java`

```java
package com.intraverse.backend.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "example")
public class Example {

    // Primary key
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    // Attributes
    @Column(
        name = "name",
        nullable = false,
        unique = true,
        length = 100
    )
    private String name;

    @Column(
        name = "description",
        columnDefinition = "TEXT"
    )
    private String description;

    // Constructor required by JPA
    protected Example() {
    }

    // Constructor used by the application
    public Example(String name, String description) {
        this.name = name;
        this.description = description;
    }

    // Getters
    public Long getId() {
        return id;
    }

    public String getName() {
        return name;
    }

    public String getDescription() {
        return description;
    }

    // Setters
    public void setName(String name) {
        this.name = name;
    }

    public void setDescription(String description) {
        this.description = description;
    }
}
```

## 8. Understanding JPA annotations

| Annotation | Description |
|------------|-------------|
| @Entity | Declares a persistent JPA entity |
| @Table | Defines the associated database table |
| @Id | Identifies the primary key |
| @GeneratedValue | Defines the identifier generation strategy |
| @Column | Configures the mapping of an attribute to a column |
| @Transient | Excludes an attribute from persistence |
| @Enumerated | Defines how an enum is stored |
| @Version | Enables optimistic locking |

### 8.1. Column options

```java
@Column(
    name = "name",
    nullable = false,
    unique = true,
    length = 100
)
private String name;
```

| Option | Description |
|--------|-------------|
| name | Database column name |
| nullable | Indicates whether NULL is allowed |
| unique | Describes a uniqueness constraint |
| length | Defines the mapped string length |
| columnDefinition | Specifies an explicit SQL column definition |
| insertable | Includes the column in generated INSERT statements |
| updatable | Includes the column in generated UPDATE statements |

These annotations describe persistence mappings.

With `ddl-auto=validate`, Flyway remains responsible
for creating the actual database constraints.

JPA column options do not replace request validation.

## 9. PostgreSQL and Java data types

| PostgreSQL | Java |
|------------|------|
| SMALLINT | Short |
| INTEGER | Integer |
| BIGINT | Long |
| VARCHAR | String |
| TEXT | String |
| NUMERIC | BigDecimal |
| REAL | Float |
| DOUBLE PRECISION | Double |
| BOOLEAN | Boolean |
| DATE | LocalDate |
| TIME | LocalTime |
| TIMESTAMP | LocalDateTime |
| TIMESTAMP WITH TIME ZONE | OffsetDateTime / Instant |
| UUID | UUID |
| BYTEA | byte[] |

The selected Java type must be compatible with the
database column type.

Nullable database columns should use Java types that
can represent null values.

For example:

```java
private Integer quantity;
```

Unlike `Integer`, the primitive type `int` cannot
represent a null value.

The actual data types must follow the approved
IntraVerse database model.

## 10. Primary key generation

### 10.1. Identity

```java
@Id
@GeneratedValue(strategy = GenerationType.IDENTITY)
private Long id;
```

The database generates the identifier when a record
is inserted.

### 10.2. Sequence

```java
@Id
@SequenceGenerator(
    name = "example_sequence",
    sequenceName = "example_id_seq",
    allocationSize = 1
)
@GeneratedValue(
    strategy = GenerationType.SEQUENCE,
    generator = "example_sequence"
)
private Long id;
```

The database sequence must exist and be compatible
with the configured allocation size.

Required import:

```java
import jakarta.persistence.SequenceGenerator;
```

### 10.3. UUID

```java
@Id
@GeneratedValue(strategy = GenerationType.UUID)
private UUID id;
```

Required import:

```java
import java.util.UUID;
```

The identifier generation strategy must be selected
according to the approved database model.

## 11. Entity relationships

JPA supports four main relationship types.

| Annotation | Relationship |
|------------|--------------|
| @OneToOne | One-to-one |
| @OneToMany | One-to-many |
| @ManyToOne | Many-to-one |
| @ManyToMany | Many-to-many |

### 11.1. Many-to-one

Multiple examples can belong to one category.

```java
@ManyToOne(fetch = FetchType.LAZY, optional = false)
@JoinColumn(name = "category_id", nullable = false)
private ExampleCategory category;
```

Required imports:

```java
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
```

The corresponding SQL foreign key must be created
by a Flyway migration.

### 11.2. One-to-many

One category can contain multiple examples.

```java
@OneToMany(mappedBy = "category")
private List<Example> examples = new ArrayList<>();
```

Required imports:

```java
import jakarta.persistence.OneToMany;
import java.util.ArrayList;
import java.util.List;
```

The `mappedBy` value refers to the Java attribute
defined on the owning side of the relationship.

It does not refer to the database column name.

### 11.3. One-to-one

One example can have one associated detail.

```java
@OneToOne(fetch = FetchType.LAZY)
@JoinColumn(name = "detail_id", unique = true)
private ExampleDetail detail;
```

Required import:

```java
import jakarta.persistence.OneToOne;
```

The foreign key and uniqueness constraint must
exist in the database.

### 11.4. Many-to-many

Multiple examples can have multiple tags.

```java
@ManyToMany(fetch = FetchType.LAZY)
@JoinTable(
    name = "example_tag",
    joinColumns = @JoinColumn(name = "example_id"),
    inverseJoinColumns = @JoinColumn(name = "tag_id")
)
private Set<ExampleTag> tags = new HashSet<>();
```

Required imports:

```java
import jakarta.persistence.ManyToMany;
import jakarta.persistence.JoinTable;
import java.util.HashSet;
import java.util.Set;
```

When an association table contains additional
business attributes, it should generally be
represented by a dedicated entity.

These relationship examples are independent
illustrations and are not part of the approved
IntraVerse database schema.

## 12. Fetch strategies

| Strategy | Description |
|----------|-------------|
| LAZY | Related data is generally loaded when accessed |
| EAGER | Related data must be loaded eagerly |

Example:

```java
@ManyToOne(fetch = FetchType.LAZY)
private ExampleCategory category;
```

Prefer controlled data loading according to
the needs of each use case.

Because `spring.jpa.open-in-view=false` is configured,
required relationships should be loaded and mapped
within the appropriate service transaction.

Avoid unnecessary queries and N+1 query problems.

## 13. Cascade operations

| Cascade type | Description |
|--------------|-------------|
| PERSIST | Propagates persistence |
| MERGE | Propagates merge operations |
| REMOVE | Propagates entity removal |
| REFRESH | Propagates refresh operations |
| DETACH | Propagates detach operations |
| ALL | Applies all cascade operations |

Example:

```java
@OneToMany(
    mappedBy = "category",
    cascade = CascadeType.PERSIST
)
private List<Example> examples = new ArrayList<>();
```

Required import:

```java
import jakarta.persistence.CascadeType;
```

Cascade operations must be selected according to
the lifecycle of the related entities.

JPA cascade operations are different from
PostgreSQL foreign key actions such as
`ON DELETE CASCADE`.

Do not use `CascadeType.ALL` or `CascadeType.REMOVE`
without understanding their consequences.

## 14. Persistence and validation

JPA mapping:

```java
@Column(nullable = false, length = 100)
private String name;
```

Jakarta Bean Validation:

```java
@NotBlank
@Size(max = 100)
private String name;
```

Required imports:

```java
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
```

JPA annotations describe persistence mappings.

Validation annotations define validation rules.

Incoming API data should be validated using
request DTOs.

Database constraints remain necessary to ensure
data integrity.

## 15. Entity lifecycle

A JPA entity can have four main states.

| State | Description |
|-------|-------------|
| Transient | Created but not managed by the persistence context |
| Managed | Tracked by the persistence context |
| Detached | Previously managed but no longer tracked |
| Removed | Scheduled for deletion |

Example:

```java
Example example = new Example(
    "Example name",
    "Example description"
);
```

The new object is transient.

When persisted, it becomes managed.

Hibernate can automatically detect changes to
managed entities within a transaction.

This mechanism is called dirty checking.

## 16. Development workflow

1. Validate the database model.
2. Create the corresponding Flyway migration.
3. Create the Java entity.
4. Define the primary key.
5. Map the database columns.
6. Define the required relationships.
7. Add constructors.
8. Add getters and necessary setters.
9. Validate the mapping with Hibernate.
10. Create the corresponding repository.
11. Write and execute tests.
12. Commit the changes.

## 17. Best practices

- Use singular entity class names.
- Use explicit table and column names.
- Match the approved database schema.
- Keep entity attributes private.
- Provide a public or protected no-argument constructor.
- Use appropriate Java data types.
- Avoid unnecessary setters.
- Avoid exposing entities directly in API responses.
- Use DTOs for API request and response data.
- Avoid uncontrolled cascade operations.
- Load relationships according to the use case.
- Avoid logging sensitive entity attributes.
- Keep migrations and entity mappings synchronized.
- Test entity mappings against PostgreSQL.

## 18. Symfony equivalents

| Spring Boot / JPA | Symfony / Doctrine |
|-------------------|--------------------|
| entity/ | src/Entity/ |
| @Entity | #[ORM\Entity] |
| @Table | #[ORM\Table] |
| @Id | #[ORM\Id] |
| @GeneratedValue | #[ORM\GeneratedValue] |
| @Column | #[ORM\Column] |
| @OneToOne | #[ORM\OneToOne] |
| @OneToMany | #[ORM\OneToMany] |
| @ManyToOne | #[ORM\ManyToOne] |
| @ManyToMany | #[ORM\ManyToMany] |
| @JoinColumn | #[ORM\JoinColumn] |
| @JoinTable | #[ORM\JoinTable] |
| @Enumerated | enumType option |
| @Version | #[ORM\Version] |
| EntityManager | EntityManagerInterface |
| Hibernate ORM | Doctrine ORM |
| Persistence context | Unit of Work / Identity Map |

## 19. C++ equivalents

C++ does not provide a standard persistence API
equivalent to Jakarta Persistence.

Persistent objects can be represented using:

- Classes.
- Structures.
- Object-relational mapping libraries.
- Manual SQL mappings.

Libraries such as ODB provide ORM capabilities
for C++ applications.

The implementation depends on the selected
framework and persistence library.

## 20. Official documentation

- [Jakarta Persistence](https://jakarta.ee/specifications/persistence/)
- [Hibernate ORM](https://hibernate.org/orm/documentation/)
- [Spring Data JPA](https://docs.spring.io/spring-data/jpa/reference/)
- [PostgreSQL Data Types](https://www.postgresql.org/docs/current/datatype.html)
- [Doctrine ORM](https://www.doctrine-project.org/projects/orm.html)
- [ODB for C++](https://www.codesynthesis.com/products/odb/)
