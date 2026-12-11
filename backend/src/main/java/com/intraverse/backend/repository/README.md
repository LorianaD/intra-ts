
# Repositories

## 1. Overview

This directory contains the Spring Data JPA
repositories used in the IntraVerse backend.

Repositories provide access to persistent data
and abstract database operations.

The persistence layer uses:

- Spring Data JPA.
- Jakarta Persistence.
- Hibernate ORM.
- PostgreSQL.

## 2. Responsibilities

Repositories are responsible for:

- Retrieving entities.
- Persisting entities.
- Updating persistent data.
- Deleting entities.
- Searching and filtering data.
- Checking whether records exist.
- Counting records.
- Supporting pagination and sorting.
- Executing custom database queries.

Repositories should not be responsible for:

- Handling HTTP requests.
- Formatting API responses.
- Managing authentication.
- Implementing application workflows.
- Making business authorization decisions.

Business rules should be implemented in the
service layer or appropriate domain components.

## 3. Maven dependency

The following dependency is already declared
in `pom.xml`:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

No additional dependency is required to create
standard Spring Data JPA repositories.

## 4. File naming conventions

Repository names use PascalCase and end
with the Repository suffix.

Examples:

```text
repository/
├── ExampleRepository.java
├── ExampleCategoryRepository.java
└── ExampleDetailRepository.java
```

| Element | Convention | Example |
|---------|------------|---------|
| Interface | PascalCase | ExampleRepository |
| File | Interface name + .java | ExampleRepository.java |
| Method | camelCase | findByName |
| Package | lowercase | repository |

These examples are educational and do not
define the final IntraVerse database model.

## 5. Repository interfaces

Spring Data provides several repository
interfaces.

| Interface | Purpose |
|-----------|---------|
| Repository | Base marker interface |
| CrudRepository | Basic CRUD operations |
| ListCrudRepository | CRUD operations returning lists where applicable |
| PagingAndSortingRepository | Pagination and sorting |
| JpaRepository | JPA-specific operations, CRUD, pagination and sorting |

JpaRepository is commonly used for
Spring Data JPA applications.

## 6. Basic repository structure

File: `ExampleRepository.java`

```java
package com.intraverse.backend.repository;

import com.intraverse.backend.entity.Example;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ExampleRepository
    extends JpaRepository<Example, Long> {

}
```

### 6.1. Package declaration

```java
package com.intraverse.backend.repository;
```

Defines the package containing the repository.

### 6.2. Entity import

```java
import com.intraverse.backend.entity.Example;
```

Imports the entity managed by the repository.

### 6.3. JpaRepository import

```java
import org.springframework.data.jpa.repository.JpaRepository;
```

Imports the Spring Data JPA repository interface.

### 6.4. Generic parameters

```java
JpaRepository<Example, Long>
```

| Parameter | Description |
|-----------|-------------|
| Example | Managed entity type |
| Long | Primary key type |

The identifier type must match the type
declared in the entity.

For example:

```java
@Id
private Long id;
```

### 6.5. Repository implementation

Spring Data automatically creates a repository
implementation at runtime.

A concrete implementation class is not required
for standard repository operations.

The @Repository annotation is not mandatory
on standard Spring Data repository interfaces
when repository scanning is correctly configured.

## 7. Standard CRUD operations

CRUD stands for:

- Create.
- Read.
- Update.
- Delete.

JpaRepository provides built-in methods
for these operations.

| Method | Purpose |
|--------|---------|
| save(entity) | Persists or merges an entity |
| saveAll(entities) | Saves multiple entities |
| findById(id) | Retrieves an entity by its identifier |
| findAll() | Retrieves all entities |
| findAllById(ids) | Retrieves entities by identifiers |
| existsById(id) | Checks whether an identifier exists |
| count() | Counts entities |
| delete(entity) | Deletes an entity |
| deleteById(id) | Deletes by identifier |
| deleteAll() | Deletes all entities |
| flush() | Synchronizes pending changes with the database |
| saveAndFlush(entity) | Saves and immediately flushes changes |

The following usage examples belong in
service methods, not directly inside
the repository interface.

## 8. Creating an entity

### 8.1. Java example

```java
Example example = new Example(
    "Example name",
    "Example description"
);

Example savedExample =
    exampleRepository.save(example);
```

### 8.2. Equivalent SQL operation

```sql
INSERT INTO example (name, description)
VALUES ('Example name', 'Example description');
```

Hibernate generates the actual SQL.

The generated statement may differ from
this simplified illustration.

The returned entity should be used when
the saved state is required.

## 9. Reading entities

### 9.1. Retrieve all entities

```java
List<Example> examples =
    exampleRepository.findAll();
```

Required import:

```java
import java.util.List;
```

Equivalent SQL:

```sql
SELECT *
FROM example;
```

For large datasets, pagination should
be preferred over unrestricted findAll().

### 9.2. Retrieve an entity by identifier

```java
Optional<Example> example =
    exampleRepository.findById(1L);
```

Required import:

```java
import java.util.Optional;
```

Equivalent SQL:

```sql
SELECT *
FROM example
WHERE id = 1;
```

The `L` suffix identifies a Java long literal.

### 9.3. Understanding Optional

Optional represents a value that may
or may not be present.

```java
Optional<Example> result =
    exampleRepository.findById(1L);

if (result.isPresent()) {
    Example example = result.get();
    System.out.println(example.getName());
}
```

A more concise approach:

```java
exampleRepository.findById(1L)
    .ifPresent(example ->
        System.out.println(example.getName())
    );
```

### 9.4. Handling a missing entity

```java
Example example =
    exampleRepository.findById(1L)
        .orElseThrow(() ->
            new NoSuchElementException(
                "Example not found"
            )
        );
```

Required import:

```java
import java.util.NoSuchElementException;
```

This exception is used for illustration only.

Application-specific exceptions should
be defined in the exception package
and handled consistently by the API.

Avoid calling Optional.get() without
checking whether a value is present.

## 10. Updating an entity

### 10.1. Java example

The following code belongs in a
transactional service method.

```java
Example example =
    exampleRepository.findById(1L)
        .orElseThrow();

example.setName("Updated name");
example.setDescription("Updated description");
```

When the entity is managed within an active
transaction, Hibernate detects its changes.

This mechanism is called dirty checking.

An explicit save() call is not required
for an already managed entity.

### 10.2. Equivalent SQL operation

```sql
UPDATE example
SET name = 'Updated name',
    description = 'Updated description'
WHERE id = 1;
```

Changes are synchronized with the database
when the persistence context is flushed.

The transaction must commit for the changes
to become permanent.

## 11. Deleting an entity

### 11.1. Delete by identifier

```java
exampleRepository.deleteById(1L);
```

### 11.2. Delete an entity

```java
Example example =
    exampleRepository.findById(1L)
        .orElseThrow();

exampleRepository.delete(example);
```

Equivalent SQL:

```sql
DELETE FROM example
WHERE id = 1;
```

The service layer must verify whether
the deletion is permitted.

Database foreign key constraints may
prevent the deletion.

Do not assume that deleteById() will
throw an exception for a missing identifier.

If a missing entity must produce an HTTP 404,
handle that requirement explicitly.

## 12. Existence and count operations

### 12.1. Check whether an entity exists

```java
boolean exists =
    exampleRepository.existsById(1L);
```

Illustrative SQL:

```sql
SELECT EXISTS (
    SELECT 1
    FROM example
    WHERE id = 1
);
```

### 12.2. Count entities

```java
long total = exampleRepository.count();
```

Equivalent SQL:

```sql
SELECT COUNT(*)
FROM example;
```

## 13. Derived query methods

Spring Data JPA can generate queries
from repository method names.

File: `ExampleRepository.java`

```java
package com.intraverse.backend.repository;

import com.intraverse.backend.entity.Example;
import com.intraverse.backend.enums.ExampleStatus;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface ExampleRepository
    extends JpaRepository<Example, Long> {

    Optional<Example> findByName(String name);

    boolean existsByName(String name);

    List<Example> findByStatus(
        ExampleStatus status
    );

    List<Example> findByNameContainingIgnoreCase(
        String name
    );

    List<Example> findByStatusOrderByNameAsc(
        ExampleStatus status
    );

    long countByStatus(ExampleStatus status);
}
```

Spring Data interprets the method names
and creates the corresponding queries.

Method names must refer to Java entity
attributes, not SQL column names.

The status examples assume that the
ExampleStatus attribute from the enum
guide has been added to the entity.

## 14. Derived query keywords

| Keyword | Purpose | Example |
|---------|---------|---------|
| findBy | Retrieves matching entities | findByName |
| existsBy | Checks whether a match exists | existsByName |
| countBy | Counts matching entities | countByStatus |
| deleteBy | Deletes matching entities | deleteByStatus |
| And | Combines conditions | findByNameAndStatus |
| Or | Matches either condition | findByNameOrStatus |
| Not | Excludes a value | findByStatusNot |
| In | Matches a collection of values | findByStatusIn |
| IsNull | Matches null values | findByDescriptionIsNull |
| IsNotNull | Matches non-null values | findByDescriptionIsNotNull |
| Containing | Searches within a string | findByNameContaining |
| StartingWith | Matches a string prefix | findByNameStartingWith |
| EndingWith | Matches a string suffix | findByNameEndingWith |
| IgnoreCase | Performs case-insensitive matching | findByNameIgnoreCase |
| OrderBy | Sorts query results | findAllByOrderByNameAsc |
| Between | Matches a range | findByIdBetween |
| GreaterThan | Matches greater values | findByIdGreaterThan |
| LessThan | Matches smaller values | findByIdLessThan |
| First | Limits results | findFirstByOrderByIdDesc |
| Top | Limits results | findTop5ByOrderByIdDesc |

## 15. Derived query examples

### 15.1. Find by name

```java
Optional<Example> findByName(String name);
```

Illustrative SQL:

```sql
SELECT *
FROM example
WHERE name = :name;
```

Optional is appropriate when the query
is expected to return at most one result.

The fictional example table has a
UNIQUE constraint on its name column.

### 15.2. Search by partial name

```java
List<Example> findByNameContainingIgnoreCase(
    String name
);
```

Illustrative PostgreSQL query:

```sql
SELECT *
FROM example
WHERE LOWER(name) LIKE LOWER('%example%');
```

### 15.3. Filter by status

```java
List<Example> findByStatus(
    ExampleStatus status
);
```

Illustrative SQL:

```sql
SELECT *
FROM example
WHERE status = 'ACTIVE';
```

### 15.4. Combine conditions

```java
List<Example> findByNameContainingIgnoreCaseAndStatus(
    String name,
    ExampleStatus status
);
```

Illustrative SQL:

```sql
SELECT *
FROM example
WHERE LOWER(name) LIKE LOWER('%example%')
AND status = 'ACTIVE';
```

### 15.5. Filter by multiple values

```java
List<Example> findByStatusIn(
    Collection<ExampleStatus> statuses
);
```

Required import:

```java
import java.util.Collection;
```

Illustrative SQL:

```sql
SELECT *
FROM example
WHERE status IN ('DRAFT', 'ACTIVE');
```

## 16. Custom queries with JPQL

JPQL stands for Jakarta Persistence
Query Language.

JPQL operates on Java entities and their
attributes instead of database tables
and columns.

### 16.1. Required imports

```java
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
```

### 16.2. Basic JPQL query

```java
@Query("""
    SELECT e
    FROM Example e
    WHERE e.status = :status
    """)
List<Example> findExamplesByStatus(
    @Param("status") ExampleStatus status
);
```

| Element | Description |
|---------|-------------|
| @Query | Defines a custom query |
| SELECT e | Selects entity instances |
| Example | Java entity name |
| e | Entity alias |
| e.status | Java entity attribute |
| :status | Named query parameter |
| @Param | Binds a method parameter |

Java text blocks use triple double quotes
and support multiline strings.

### 16.3. Multiple conditions

```java
@Query("""
    SELECT e
    FROM Example e
    WHERE e.status = :status
    AND LOWER(e.name) LIKE
        LOWER(CONCAT('%', :name, '%'))
    ORDER BY e.name ASC
    """)
List<Example> searchExamples(
    @Param("name") String name,
    @Param("status") ExampleStatus status
);
```

Prefer derived query methods for simple
conditions and JPQL for more complex queries.

## 17. Native SQL queries

Native queries use the actual database
table names and column names.

```java
@Query(
    value = """
        SELECT *
        FROM example
        WHERE status = :status
        ORDER BY name ASC
        """,
    nativeQuery = true
)
List<Example> findByStatusNative(
    @Param("status") String status
);
```

Native queries can be useful for:

- PostgreSQL-specific functions.
- Complex database queries.
- Advanced reporting.
- Queries requiring database-specific features.

When returning entities, the selected
columns must support the entity mapping.

Prefer parameter binding instead of
concatenating user input into SQL.

Native queries reduce database portability.

## 18. JPQL versus SQL

| Element | JPQL | SQL |
|---------|------|-----|
| Data source | Java entity | Database table |
| Attribute | e.categoryName | category_name |
| Entity/table | ExampleCategory | example_category |
| Result | Entity or projection | Database result |
| Portability | Generally database-independent | Database-dependent |
| Execution | JPA provider | Database engine |

JPQL example:

```java
SELECT e
FROM Example e
WHERE e.name = :name
```

SQL example:

```sql
SELECT *
FROM example
WHERE name = :name;
```

Hibernate translates JPQL into SQL.

## 19. Sorting

Spring Data provides the Sort class.

Required import:

```java
import org.springframework.data.domain.Sort;
```

### 19.1. Ascending order

```java
List<Example> examples =
    exampleRepository.findAll(
        Sort.by("name").ascending()
    );
```

### 19.2. Descending order

```java
List<Example> examples =
    exampleRepository.findAll(
        Sort.by("name").descending()
    );
```

### 19.3. Multiple sorting criteria

```java
Sort sort = Sort.by(
    Sort.Order.asc("name"),
    Sort.Order.desc("id")
);

List<Example> examples =
    exampleRepository.findAll(sort);
```

Sorting properties refer to Java entity
attributes.

Client-provided sorting properties should
be validated against an allowed list.

## 20. Pagination

Pagination prevents loading an entire
dataset into memory.

### 20.1. Required imports

```java
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
```

### 20.2. Retrieve a page

```java
Pageable pageable = PageRequest.of(
    0,
    10,
    Sort.by("name").ascending()
        .and(Sort.by("id").ascending())
);

Page<Example> page =
    exampleRepository.findAll(pageable);
```

| Parameter | Description |
|-----------|-------------|
| 0 | Page index, starting at zero |
| 10 | Maximum number of records per page |
| Sort | Result ordering |

A stable sorting order is important
for consistent pagination.

### 20.3. Access pagination information

```java
List<Example> content = page.getContent();

long totalElements = page.getTotalElements();

int totalPages = page.getTotalPages();

int currentPage = page.getNumber();

int pageSize = page.getSize();

boolean hasNext = page.hasNext();

boolean hasPrevious = page.hasPrevious();
```

### 20.4. Pagination with filtering

Repository method:

```java
Page<Example> findByStatus(
    ExampleStatus status,
    Pageable pageable
);
```

Service usage:

```java
Pageable pageable = PageRequest.of(0, 10);

Page<Example> page =
    exampleRepository.findByStatus(
        ExampleStatus.ACTIVE,
        pageable
    );
```

Page size and page index should be
validated before executing the query.

### 20.5. Page versus Slice

| Type | Description |
|------|-------------|
| List | Collection of matching results |
| Page | Results with total count and page metadata |
| Slice | Results with next-page information |

Page may require an additional count query.

Slice can be useful when the total number
of records is not required.

## 21. Relationships and queries

The following example assumes that
Example has a ManyToOne relationship
with ExampleCategory.

```java
@ManyToOne(fetch = FetchType.LAZY)
@JoinColumn(name = "category_id")
private ExampleCategory category;
```

A repository can query related attributes.

```java
List<Example> findByCategory_Id(
    Long categoryId
);
```

The underscore explicitly separates
the nested property path.

Illustrative SQL:

```sql
SELECT *
FROM example
WHERE category_id = 1;
```

The relationship and foreign key must
exist in the corresponding entity
and database schema.

## 22. Fetch joins and N+1 queries

Accessing lazy relationships for multiple
entities may trigger additional queries.

This is commonly known as the N+1
query problem.

A JPQL fetch join can load a required
relationship in the same query.

```java
@Query("""
    SELECT e
    FROM Example e
    LEFT JOIN FETCH e.category
    WHERE e.id = :id
    """)
Optional<Example> findByIdWithCategory(
    @Param("id") Long id
);
```

Spring Data also supports entity graphs.

```java
import org.springframework.data.jpa.repository.EntityGraph;
```

```java
@EntityGraph(attributePaths = "category")
List<Example> findByStatus(
    ExampleStatus status
);
```

This declaration is an alternative to
the earlier findByStatus() declaration.

Do not duplicate the same method signature
inside a repository.

Fetch strategies must match the use case.

Be careful when combining pagination
with collection fetch joins.

## 23. Projections

Projections allow repositories to return
only the required data.

Example interface:

```java
public interface ExampleSummary {

    Long getId();

    String getName();
}
```

Repository method:

```java
List<ExampleSummary> findProjectedByStatus(
    ExampleStatus status
);
```

Projections can reduce unnecessary data
retrieval for lists and reporting.

A projection is not necessarily the
same as an API response DTO.

The location and structure of projection
types should follow team conventions.

## 24. Modifying queries

Custom JPQL update and delete queries
require the @Modifying annotation.

Required imports:

```java
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.transaction.annotation.Transactional;
```

Example:

```java
@Modifying(
    flushAutomatically = true,
    clearAutomatically = true
)
@Query("""
    UPDATE Example e
    SET e.status = :status
    WHERE e.id = :id
    """)
int updateStatus(
    @Param("id") Long id,
    @Param("status") ExampleStatus status
);
```

The returned integer represents the
number of affected entities.

The method must execute inside an
active transaction.

The transaction should generally be
defined in the service layer.

Bulk updates bypass normal entity
dirty checking and may bypass entity
lifecycle callbacks.

Use standard entity updates when
business rules or entity lifecycle
behavior must be applied.

## 25. Transactions

Transactions ensure that related database
operations succeed or fail together.

Example service method:

```java
@Transactional
public void updateExample(
    Long id,
    String name
) {
    Example example =
        exampleRepository.findById(id)
            .orElseThrow();

    example.setName(name);
}
```

Read-only service method:

```java
@Transactional(readOnly = true)
public List<Example> getExamples() {
    return exampleRepository.findAll();
}
```

Standard inherited CRUD repository methods
already have transaction configuration.

Custom query methods may require an
explicit transaction boundary.

Service-level transactions are recommended
for operations involving multiple steps
or repositories.

Read-only transactions are optimization
hints, not security restrictions.

## 26. Dependency injection

Repositories are injected into services
using constructor injection.

File: `service/ExampleService.java`

```java
package com.intraverse.backend.service;

import com.intraverse.backend.repository.ExampleRepository;

import org.springframework.stereotype.Service;

@Service
public class ExampleService {

    private final ExampleRepository exampleRepository;

    public ExampleService(
        ExampleRepository exampleRepository
    ) {
        this.exampleRepository = exampleRepository;
    }
}
```

Spring automatically injects the
repository implementation.

The @Autowired annotation is not required
when the class has a single constructor.

Do not instantiate repository interfaces
manually using the new keyword.

## 27. Database constraints and validation

Repositories can check whether a
record already exists.

```java
boolean existsByName(String name);
```

Service usage:

```java
if (exampleRepository.existsByName(name)) {
    throw new IllegalArgumentException(
        "Name already exists"
    );
}
```

An existence check improves application
error handling but does not guarantee
uniqueness under concurrent requests.

A database UNIQUE constraint remains
necessary.

Database constraints must be created
through Flyway migrations.

Persistence exceptions should be
handled consistently by the application's
exception handling mechanism.

## 28. Repository testing

The project includes the Spring Boot
Data JPA testing dependency.

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-jpa-test</artifactId>
    <scope>test</scope>
</dependency>
```

Repository tests should verify:

- Entity persistence.
- Entity retrieval.
- Entity updates.
- Entity deletion.
- Derived query methods.
- Custom queries.
- Pagination and sorting.
- Database constraints.
- Relationship mappings.

The tests should use a dedicated test
database or an isolated PostgreSQL instance.

Do not execute destructive repository
tests against development or production data.

Detailed testing configuration will be
documented in the test directory.

## 29. Development workflow

1. Validate the database model.
2. Create the Flyway migration.
3. Create the corresponding entity.
4. Create required enums.
5. Create the repository interface.
6. Extend JpaRepository with the correct types.
7. Identify required database operations.
8. Add derived query methods.
9. Add custom queries when necessary.
10. Write repository tests.
11. Inject the repository into the service.
12. Execute tests.
13. Commit the changes.

## 30. Best practices

- Use JpaRepository for standard persistence.
- Match the entity identifier type.
- Use meaningful repository method names.
- Use Optional for single optional results.
- Prefer derived queries for simple conditions.
- Use JPQL for entity-oriented custom queries.
- Use native SQL when database-specific
  features are required.
- Always bind query parameters.
- Avoid concatenating user input into queries.
- Use pagination for large datasets.
- Validate client-provided sorting fields.
- Avoid unnecessary database queries.
- Avoid N+1 query problems.
- Keep business rules in the service
  or domain layer.
- Define appropriate transaction boundaries.
- Respect database constraints.
- Avoid unrestricted deleteAll() operations.
- Test queries against PostgreSQL.
- Coordinate shared data access with the team.

## 31. Symfony equivalents

Spring Data JPA repositories are similar
to Doctrine repositories in Symfony.

### 31.1. Symfony repository example

```php
<?php

namespace App\Repository;

use App\Entity\Example;
use Doctrine\Bundle\DoctrineBundle\Repository\ServiceEntityRepository;
use Doctrine\Persistence\ManagerRegistry;

class ExampleRepository extends ServiceEntityRepository
{
    public function __construct(
        ManagerRegistry $registry
    ) {
        parent::__construct(
            $registry,
            Example::class
        );
    }
}
```

### 31.2. Spring Data JPA equivalent

```java
package com.intraverse.backend.repository;

import com.intraverse.backend.entity.Example;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ExampleRepository
    extends JpaRepository<Example, Long> {

}
```

### 31.3. Method comparison

| Spring Data JPA | Symfony / Doctrine |
|-----------------|--------------------|
| repository/ | src/Repository/ |
| JpaRepository | ServiceEntityRepository |
| findById(id) | find(id) |
| findAll() | findAll() |
| findByName(name) | findOneBy(['name' => name]) |
| findByStatus(status) | findBy(['status' => status]) |
| count() | count([]) |
| save(entity) | EntityManager persist() / flush() |
| delete(entity) | EntityManager remove() / flush() |
| @Query | DQL or QueryBuilder |
| Pageable | Pagination configuration |
| Sort | Order criteria |
| Optional | Nullable result |
| @Transactional | Transaction management |
| EntityManager | EntityManagerInterface |
| JPQL | DQL |

These operations are conceptual equivalents.

Doctrine persist() and Spring Data save()
do not have identical lifecycle semantics.

### 31.4. Custom query comparison

Spring Data JPA:

```java
List<Example> findByStatus(
    ExampleStatus status
);
```

Symfony / Doctrine:

```php
$examples = $exampleRepository->findBy([
    'status' => $status
]);
```

Symfony QueryBuilder:

```php
return $this->createQueryBuilder('e')
    ->where('e.status = :status')
    ->setParameter('status', $status)
    ->orderBy('e.name', 'ASC')
    ->getQuery()
    ->getResult();
```

Spring Data JPA:

```java
@Query("""
    SELECT e
    FROM Example e
    WHERE e.status = :status
    ORDER BY e.name ASC
    """)
List<Example> findSortedByStatus(
    @Param("status") ExampleStatus status
);
```

## 32. C++ equivalents

C++ does not provide a standard
repository framework equivalent to
Spring Data JPA.

The Repository design pattern can
be implemented using:

- Abstract classes.
- Virtual methods.
- Concrete repository implementations.
- Database access libraries.
- Object-relational mapping libraries.

Example interface:

```cpp
#include <optional>
#include <vector>

class ExampleRepository {
public:
    virtual ~ExampleRepository() = default;

    virtual std::optional<Example> findById(
        long long id
    ) = 0;

    virtual std::vector<Example> findAll() = 0;

    virtual void save(
        const Example& example
    ) = 0;

    virtual void deleteById(
        long long id
    ) = 0;
};
```

This example assumes that the Example
class has already been defined.

A concrete implementation is required
to execute database operations.

Libraries such as libpqxx provide
PostgreSQL access for C++ applications.

ODB provides ORM capabilities.

| Java / Spring Data JPA | C++ |
|------------------------|-----|
| interface | Abstract class |
| JpaRepository | Custom repository abstraction |
| Optional<T> | std::optional<T> |
| List<T> | std::vector<T> |
| Repository implementation | Concrete class |
| Dependency injection | Constructor injection or DI library |
| Hibernate ORM | ODB or another ORM |
| PostgreSQL JDBC driver | libpqxx / libpq |

## 33. Official documentation

- [Spring Data JPA](https://docs.spring.io/spring-data/jpa/reference/)
- [Spring Data JPA Query Methods](https://docs.spring.io/spring-data/jpa/reference/jpa/query-methods.html)
- [Spring Data JPA Transactions](https://docs.spring.io/spring-data/jpa/reference/jpa/transactions.html)
- [Spring Data Commons](https://docs.spring.io/spring-data/commons/reference/)
- [Jakarta Persistence](https://jakarta.ee/specifications/persistence/)
- [Hibernate ORM](https://hibernate.org/orm/documentation/)
- [PostgreSQL](https://www.postgresql.org/docs/)
- [Doctrine ORM](https://www.doctrine-project.org/projects/orm.html)
- [Symfony Doctrine](https://symfony.com/doc/current/doctrine.html)
- [Java Optional](https://docs.oracle.com/en/java/javase/25/docs/api/java.base/java/util/Optional.html)
- [libpqxx](https://pqxx.org/)
- [ODB for C++](https://www.codesynthesis.com/products/odb/)
