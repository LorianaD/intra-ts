
# Enums

## 1. Overview

This directory contains the Java enumerations used
in the IntraVerse backend.

An enumeration defines a fixed set of allowed values.

Enums provide type safety and improve code readability
by replacing arbitrary strings and numeric constants
with explicitly defined values.

## 2. Responsibilities

Enums are used to represent:

- Statuses.
- Types.
- Categories with fixed values.
- Permission levels.
- Workflow states.
- Application constants with a defined set of values.

Enums should not replace database entities when
values must be dynamically managed by users.

## 3. Dependencies

Enums are a native Java language feature.

No additional Maven dependency is required.

Jakarta Persistence provides annotations for
mapping enums to database columns.

## 4. File naming conventions

Enum names use PascalCase.

Enum constants use UPPER_SNAKE_CASE.

Examples:

```text
enums/
├── ExampleStatus.java
├── ExampleType.java
└── ExampleLevel.java
```

| Element | Convention | Example |
|---------|------------|---------|
| Enum name | PascalCase | ExampleStatus |
| File name | Enum name + .java | ExampleStatus.java |
| Constant | UPPER_SNAKE_CASE | IN_PROGRESS |
| Attribute | camelCase | status |
| Package | lowercase | enums |

These examples do not define the final
IntraVerse business model.

## 5. Basic enum structure

File: `ExampleStatus.java`

```java
package com.intraverse.backend.enums;

public enum ExampleStatus {

    DRAFT,
    ACTIVE,
    ARCHIVED
}
```

The `enum` keyword declares an enumeration.

Each constant represents an allowed value.

## 6. Using an enum

### 6.1. Declaring a variable

```java
ExampleStatus status = ExampleStatus.DRAFT;
```

### 6.2. Comparing values

```java
if (status == ExampleStatus.DRAFT) {
    System.out.println("Draft example");
}
```

Enum constants can be compared using `==`.

### 6.3. Using a switch expression

```java
String message = switch (status) {
    case DRAFT -> "Draft example";
    case ACTIVE -> "Active example";
    case ARCHIVED -> "Archived example";
};
```

A switch expression allows different behavior
depending on the enum value.

## 7. Built-in enum methods

Java enums provide several useful methods.

### 7.1. values()

Returns all declared enum constants.

```java
for (ExampleStatus status : ExampleStatus.values()) {
    System.out.println(status);
}
```

Output:

```text
DRAFT
ACTIVE
ARCHIVED
```

### 7.2. name()

Returns the declared name of an enum constant.

```java
String name = ExampleStatus.ACTIVE.name();
```

Result:

```text
ACTIVE
```

### 7.3. valueOf()

Converts a string into an enum constant.

```java
ExampleStatus status =
    ExampleStatus.valueOf("ACTIVE");
```

The value is case-sensitive.

An invalid value throws an
`IllegalArgumentException`.

### 7.4. ordinal()

Returns the position of an enum constant,
starting from zero.

```java
int position = ExampleStatus.ACTIVE.ordinal();
```

Result:

```text
1
```

Do not use ordinal values as stable business
identifiers.

Changing the order of constants changes
their ordinal values.

## 8. Enums with attributes and methods

Java enums can contain:

- Attributes.
- Constructors.
- Methods.
- Business behavior.

File: `ExampleStatus.java`

```java
package com.intraverse.backend.enums;

public enum ExampleStatus {

    DRAFT("Draft"),
    ACTIVE("Active"),
    ARCHIVED("Archived");

    private final String label;

    ExampleStatus(String label) {
        this.label = label;
    }

    public String getLabel() {
        return label;
    }

    public boolean isActive() {
        return this == ACTIVE;
    }
}
```

Usage:

```java
ExampleStatus status = ExampleStatus.ACTIVE;

String label = status.getLabel();
boolean active = status.isActive();
```

Results:

```text
label = "Active"
active = true
```

The enum constant remains `ACTIVE`.

The label is a separate attribute.

For multilingual applications, translated labels
should generally be managed through localization.

## 9. PostgreSQL integration

PostgreSQL provides different ways to store
a fixed set of values.

| Strategy | Description |
|----------|-------------|
| VARCHAR + CHECK | String column with allowed values |
| PostgreSQL ENUM | Native database enumeration type |
| Reference table | Dedicated table with a foreign key |

The appropriate strategy must follow the
approved database model.

### 9.1. VARCHAR with CHECK constraint

The following example extends the fictional
`example` table used in the migration guide.

```sql
ALTER TABLE example
ADD COLUMN status VARCHAR(20)
    NOT NULL DEFAULT 'DRAFT';

ALTER TABLE example
ADD CONSTRAINT ck_example_status
CHECK (status IN (
    'DRAFT',
    'ACTIVE',
    'ARCHIVED'
));
```

| SQL instruction | Purpose |
|-----------------|---------|
| VARCHAR(20) | Stores the enum name |
| NOT NULL | Requires a status |
| DEFAULT | Defines the database default |
| CHECK | Restricts allowed values |

The SQL migration must be managed by Flyway.

### 9.2. Valid SQL operation

```sql
INSERT INTO example (name, status)
VALUES ('Example A', 'ACTIVE');
```

### 9.3. Invalid SQL operation

```sql
INSERT INTO example (name, status)
VALUES ('Example B', 'UNKNOWN');
```

PostgreSQL rejects the second operation because
`UNKNOWN` violates the CHECK constraint.

### 9.4. Native PostgreSQL ENUM

PostgreSQL also supports native enumeration types.

```sql
CREATE TYPE example_status AS ENUM (
    'DRAFT',
    'ACTIVE',
    'ARCHIVED'
);
```

Native PostgreSQL enums may require additional
Hibernate-specific mapping configuration.

They should not be confused with VARCHAR columns
mapped using `EnumType.STRING`.

## 10. JPA integration

Jakarta Persistence supports different
strategies for persisting Java enums.

### 10.1. EnumType.STRING

File: `entity/Example.java`

Add the following imports:

```java
import com.intraverse.backend.enums.ExampleStatus;
import jakarta.persistence.Column;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
```

Add the attribute to the entity:

```java
@Enumerated(EnumType.STRING)
@Column(
    name = "status",
    nullable = false,
    length = 20
)
private ExampleStatus status = ExampleStatus.DRAFT;
```

Add the getter and setter:

```java
public ExampleStatus getStatus() {
    return status;
}

public void setStatus(ExampleStatus status) {
    this.status = status;
}
```

The database stores the enum constant name.

| Java value | PostgreSQL value |
|------------|------------------|
| ExampleStatus.DRAFT | DRAFT |
| ExampleStatus.ACTIVE | ACTIVE |
| ExampleStatus.ARCHIVED | ARCHIVED |

The Java initializer and SQL DEFAULT are separate
mechanisms and should remain consistent.

### 10.2. EnumType.ORDINAL

```java
@Enumerated(EnumType.ORDINAL)
private ExampleStatus status;
```

The database stores the numeric position.

| Java value | Stored value |
|------------|--------------|
| DRAFT | 0 |
| ACTIVE | 1 |
| ARCHIVED | 2 |

This strategy requires a compatible numeric
database column.

Reordering enum constants can change the
interpretation of existing database records.

For this reason, EnumType.STRING is generally
preferred for persistent business statuses.

## 11. Mapping custom database codes

Sometimes the database stores short codes
instead of enum constant names.

For example:

| Java constant | Database code |
|---------------|---------------|
| DRAFT | D |
| ACTIVE | A |
| ARCHIVED | X |

In this situation, a JPA AttributeConverter
can provide explicit conversion.

### 11.1. Enum definition

```java
package com.intraverse.backend.enums;

public enum ExampleStatus {

    DRAFT("D"),
    ACTIVE("A"),
    ARCHIVED("X");

    private final String code;

    ExampleStatus(String code) {
        this.code = code;
    }

    public String getCode() {
        return code;
    }

    public static ExampleStatus fromCode(String code) {
        for (ExampleStatus status : values()) {
            if (status.code.equals(code)) {
                return status;
            }
        }

        throw new IllegalArgumentException(
            "Unknown status code: " + code
        );
    }
}
```

### 11.2. Attribute converter

File: `ExampleStatusConverter.java`

```java
package com.intraverse.backend.enums;

import jakarta.persistence.AttributeConverter;
import jakarta.persistence.Converter;

@Converter
public class ExampleStatusConverter
    implements AttributeConverter<ExampleStatus, String> {

    @Override
    public String convertToDatabaseColumn(
        ExampleStatus status
    ) {
        return status == null
            ? null
            : status.getCode();
    }

    @Override
    public ExampleStatus convertToEntityAttribute(
        String code
    ) {
        return code == null
            ? null
            : ExampleStatus.fromCode(code);
    }
}
```

### 11.3. Entity mapping

```java
import jakarta.persistence.Convert;
```

```java
@Convert(converter = ExampleStatusConverter.class)
@Column(name = "status", nullable = false, length = 1)
private ExampleStatus status;
```

Do not combine `@Convert` and `@Enumerated`
on the same attribute.

The SQL column and CHECK constraint must
accept the corresponding database codes.

This is an alternative to the previous
EnumType.STRING example, not an additional mapping.

## 12. Enums and DTOs

Enums can also be used in request and response DTOs.

Example:

```java
package com.intraverse.backend.dto;

import com.intraverse.backend.enums.ExampleStatus;
import jakarta.validation.constraints.NotNull;

public record UpdateExampleStatusRequest(

    @NotNull
    ExampleStatus status

) {
}
```

Valid JSON request:

```json
{
    "status": "ACTIVE"
}
```

Invalid JSON request:

```json
{
    "status": "UNKNOWN"
}
```

With the default JSON mapping configuration,
an unknown enum value generally causes
a deserialization error.

This error should be handled consistently
by the global exception handler.

The @NotNull annotation handles missing
or null values during DTO validation.

## 13. Enum or database table?

| Requirement | Recommended approach |
|-------------|----------------------|
| Fixed technical values | Enum |
| Fixed workflow states | Enum |
| Values managed by administrators | Database table |
| Values with configurable attributes | Database table |
| Values with independent relationships | Database table |
| Fixed codes with custom mappings | Enum + converter |

A database table is preferable when values
must be created, updated or deleted dynamically.

An enum is preferable when the allowed values
are defined by the application code.

## 14. Updating an enum

When an enum is persisted in the database,
changing its values may require a migration.

For example, adding a new value:

```java
public enum ExampleStatus {

    DRAFT,
    ACTIVE,
    SUSPENDED,
    ARCHIVED
}
```

The corresponding CHECK constraint must also
be updated:

```sql
ALTER TABLE example
DROP CONSTRAINT ck_example_status;

ALTER TABLE example
ADD CONSTRAINT ck_example_status
CHECK (status IN (
    'DRAFT',
    'ACTIVE',
    'SUSPENDED',
    'ARCHIVED'
));
```

This change must be introduced through
a new Flyway migration.

Removing or renaming an existing value may
require updating existing database records
before modifying the constraint.

Do not modify migrations already applied
to shared environments.

## 15. Development workflow

1. Identify the allowed business values.
2. Validate the values with the team.
3. Select the appropriate database strategy.
4. Create or update the Flyway migration.
5. Create the Java enum.
6. Configure the entity mapping.
7. Update the relevant DTOs.
8. Implement business rules in the appropriate layer.
9. Write and execute tests.
10. Commit the changes.

## 16. Best practices

- Use explicit and meaningful constant names.
- Use UPPER_SNAKE_CASE for enum constants.
- Prefer type-safe enums over arbitrary strings.
- Prefer EnumType.STRING for persistent names.
- Use AttributeConverter for custom database codes.
- Keep Java values and SQL constraints synchronized.
- Avoid relying on ordinal values.
- Avoid unnecessary enum complexity.
- Handle invalid values consistently.
- Do not use enums for dynamically managed values.
- Do not use enum values alone as authorization checks.
- Test enum conversion and persistence.
- Coordinate business values with the team.

## 17. Symfony equivalents

PHP provides native enums since PHP 8.1.

File: `src/Enum/ExampleStatus.php`

```php
<?php

namespace App\Enum;

enum ExampleStatus: string
{
    case DRAFT = 'DRAFT';
    case ACTIVE = 'ACTIVE';
    case ARCHIVED = 'ARCHIVED';
}
```

Doctrine entity mapping:

```php
#[ORM\Column(
    length: 20,
    enumType: ExampleStatus::class
)]
private ExampleStatus $status = ExampleStatus::DRAFT;
```

| Java / Spring Boot | PHP / Symfony |
|--------------------|---------------|
| enums/ | src/Enum/ |
| public enum | enum |
| Enum constant | Enum case |
| values() | cases() |
| valueOf() | from() for backed values |
| name() | name property |
| Custom code attribute | Backed enum value |
| @Enumerated | enumType |
| AttributeConverter | Custom Doctrine type |

Java and PHP enum conversion methods are
similar but not strictly equivalent.

PHP backed enums provide explicit string
or integer values.

Java enums can contain multiple attributes
and methods.

## 18. C++ equivalents

C++ provides native enumerations.

Modern C++ supports scoped enumerations
through `enum class`.

```cpp
enum class ExampleStatus {
    Draft,
    Active,
    Archived
};
```

Usage:

```cpp
ExampleStatus status = ExampleStatus::Active;
```

Comparison:

| Java | C++ |
|------|-----|
| enum | enum class |
| ExampleStatus.ACTIVE | ExampleStatus::Active |
| values() | No standard equivalent |
| name() | No direct standard equivalent |
| JPA mapping | Depends on the persistence library |

C++ enum classes do not provide automatic
database persistence.

Database conversion must be implemented
using the selected ORM or SQL library.

## 19. Official documentation

- [Java Enum API](https://docs.oracle.com/en/java/javase/25/docs/api/java.base/java/lang/Enum.html)
- [Jakarta Persistence](https://jakarta.ee/specifications/persistence/)
- [Hibernate ORM](https://hibernate.org/orm/documentation/)
- [PostgreSQL Constraints](https://www.postgresql.org/docs/current/ddl-constraints.html)
- [PostgreSQL Enumerated Types](https://www.postgresql.org/docs/current/datatype-enum.html)
- [PHP Enumerations](https://www.php.net/manual/en/language.enumerations.php)
- [Doctrine ORM](https://www.doctrine-project.org/projects/orm.html)
- [C++ Enumerations](https://en.cppreference.com/w/cpp/language/enum.html)
