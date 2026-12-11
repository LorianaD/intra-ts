
# Services & Business Logic

## 1. Overview

This directory contains the service layer
of the IntraVerse backend.

Services implement application workflows
and business rules.

They coordinate interactions between:

- Controllers.
- Data Transfer Objects.
- Entities.
- Repositories.
- Other services.
- Security components.

The project uses:

- Java 25.
- Spring Boot.
- Spring Data JPA.
- Hibernate.
- PostgreSQL.
- Spring Transaction Management.

## 2. Responsibilities

Services are responsible for:

- Implementing business rules.
- Coordinating CRUD operations.
- Managing transactions.
- Verifying resource existence.
- Validating business constraints.
- Managing entity relationships.
- Coordinating multiple repositories.
- Mapping entities and DTOs.
- Enforcing business-level permissions.
- Throwing appropriate business exceptions.

Services should not be responsible for:

- Defining HTTP routes.
- Reading HTTP request bodies directly.
- Returning HTTP status codes.
- Generating HTTP responses.
- Managing database schema migrations.
- Formatting global API error responses.

## 3. Maven dependencies

The required dependencies are already
declared in the project pom.xml.

### 3.1. Spring Data JPA

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

Provides:

- Spring Data repositories.
- JPA persistence support.
- Hibernate integration.
- Transaction management.

### 3.2. Spring MVC

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webmvc</artifactId>
</dependency>
```

Provides the Spring application
infrastructure used by the REST API.

### 3.3. Testing

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-jpa-test</artifactId>
    <scope>test</scope>
</dependency>
```

The existing test dependencies provide
testing infrastructure for persistence
and application components.

No additional dependency is required
for standard service implementations.

## 4. Directory organization

A simple organization is:

```text
service/
├── README.md
├── ExampleService.java
└── ExampleCategoryService.java
```

For larger applications, services
may be organized by functional module.

```text
service/
├── README.md
├── example/
│   └── ExampleService.java
└── category/
    └── ExampleCategoryService.java
```

Both structures are possible.

The final organization must be
coordinated with the development team.

The Example module used throughout
this guide is fictional.

It does not define the actual
IntraVerse database schema.

## 5. Naming conventions

| Element | Convention | Example |
|---------|------------|---------|
| Class | PascalCase | ExampleService |
| File | Class name + .java | ExampleService.java |
| Method | camelCase | findById |
| Attribute | camelCase | exampleRepository |
| Package | lowercase | service.example |
| Constant | UPPER_SNAKE_CASE | MAX_RESULTS |

Service method names should describe
the operation or business action.

Common CRUD methods:

- create()
- findAll()
- findById()
- update()
- delete()

Business-specific methods:

- activate()
- archive()
- assign()
- approve()
- reject()

Prefer meaningful business method names
when an operation represents more than
a generic database update.

## 6. Creating a service

File: `service/ExampleService.java`

```java
package com.intraverse.backend.service;

import org.springframework.stereotype.Service;

@Service
public class ExampleService {

}
```

### 6.1. Package declaration

```java
package com.intraverse.backend.service;
```

Defines the Java package containing
the service class.

### 6.2. Service annotation

```java
@Service
```

Identifies the class as a Spring-managed
service component.

Spring discovers the component through
component scanning.

The service can then be injected into
other Spring-managed components.

### 6.3. Class declaration

```java
public class ExampleService {
}
```

Defines a public Java class containing
business operations.

## 7. Dependency injection

Services frequently depend on repositories
or other application components.

Spring manages these dependencies
through dependency injection.

### 7.1. Constructor injection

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

### 7.2. Dependency declaration

```java
private final ExampleRepository exampleRepository;
```

- private restricts direct external access.
- final prevents dependency reassignment.
- ExampleRepository defines the dependency type.
- exampleRepository is the attribute name.

### 7.3. Constructor

```java
public ExampleService(
    ExampleRepository exampleRepository
) {
    this.exampleRepository = exampleRepository;
}
```

Spring provides the repository instance
when creating the service.

When a Spring component has a single
constructor, @Autowired is not required
on that constructor.

### 7.4. Multiple dependencies

```java
private final ExampleRepository exampleRepository;

private final ExampleCategoryRepository categoryRepository;

public ExampleService(
    ExampleRepository exampleRepository,
    ExampleCategoryRepository categoryRepository
) {
    this.exampleRepository = exampleRepository;
    this.categoryRepository = categoryRepository;
}
```

Constructor injection makes dependencies
explicit and simplifies unit testing.

## 8. Injection approaches

### 8.1. Field injection

```java
@Autowired
private ExampleRepository exampleRepository;
```

Although supported, field injection
makes dependencies less explicit
and complicates isolated testing.

### 8.2. Constructor injection

```java
private final ExampleRepository exampleRepository;

public ExampleService(
    ExampleRepository exampleRepository
) {
    this.exampleRepository = exampleRepository;
}
```

Constructor injection is preferred
for this development guide.

### 8.3. Manual instantiation

Avoid manually creating Spring-managed
dependencies inside services.

Incorrect:

```java
private final OtherService otherService =
    new OtherService();
```

Preferred:

```java
private final OtherService otherService;

public ExampleService(
    OtherService otherService
) {
    this.otherService = otherService;
}
```

Spring-managed services may require
transaction or security proxies.

Manual instantiation can bypass
these mechanisms.

## 9. Service lifecycle

Spring services use singleton scope
by default.

A single service instance may handle
multiple concurrent requests.

Do not store request-specific mutable
data in service attributes.

Incorrect:

```java
@Service
public class ExampleService {

    private Long currentUserId;

}
```

Preferred:

```java
public void process(Long currentUserId) {

    // Request-specific local variable.

}
```

Keep services stateless whenever possible.

## 10. Transactions

Transactions group database operations
into a consistent unit of work.

Required import:

```java
import org.springframework.transaction.annotation.Transactional;
```

### 10.1. Write transaction

```java
@Transactional
public ExampleResponse create(
    ExampleCreateRequest request
) {

    // Business operations.

}
```

The transaction is normally committed
when the method completes successfully.

### 10.2. Read-only transaction

```java
@Transactional(readOnly = true)
public ExampleResponse findById(Long id) {

    // Read operations.

}
```

Read-only transactions express
the intention to read data.

They may enable persistence optimizations.

They are not a security mechanism
and should not be treated as an
absolute prohibition against writes.

### 10.3. Class-level transactions

```java
@Service
@Transactional(readOnly = true)
public class ExampleService {

    @Transactional
    public void create() {

        // Write operation.

    }
}
```

Method-level configuration can override
class-level configuration.

## 11. Transaction properties

Database transactions follow
the ACID principles.

| Principle | Description |
|-----------|-------------|
| Atomicity | Operations succeed or fail together |
| Consistency | Database integrity is preserved |
| Isolation | Concurrent transactions are controlled |
| Durability | Committed changes survive failures |

Example workflow:

```text
BEGIN TRANSACTION

    Insert parent resource.

    Insert related resource.

    Update associated resource.

COMMIT
```

If an operation fails and the
transaction is rolled back:

```text
BEGIN TRANSACTION

    Insert parent resource.

    Insert related resource.

    Error detected.

ROLLBACK
```

The database changes performed
inside the transaction are reverted.

External effects such as emails
or HTTP requests are not automatically
reverted by a database rollback.

## 12. Transaction rollback

By default, Spring transactions
normally roll back when an unchecked
exception or Error escapes the
transactional method.

Example:

```java
@Transactional
public void process() {

    exampleRepository.save(example);

    throw new IllegalStateException(
        "Operation failed"
    );
}
```

The database changes are rolled back
under the default transaction rules.

Checked exceptions do not automatically
trigger rollback under the standard
default configuration.

An explicit rule can be defined:

```java
@Transactional(rollbackFor = Exception.class)
public void process() throws Exception {

    // Business operations.

}
```

Use explicit rollback rules only
when required.

Do not catch and silently ignore
exceptions that should cause rollback.

## 13. Transaction proxy limitations

Spring commonly applies transactions
through proxy-based interception.

Example:

```java
public void process() {

    create();

}

@Transactional
public void create() {

    // Database operation.

}
```

A direct call from one method to another
method of the same instance does not
normally pass through the Spring proxy.

Therefore, the annotation on create()
may not start a new transaction.

Prefer transaction boundaries on
public service entry points.

Alternatively, move the transactional
operation to another Spring-managed
service when appropriate.

## 14. Transaction propagation

Spring supports different transaction
propagation behaviors.

| Propagation | Purpose |
|-------------|---------|
| REQUIRED | Join an existing transaction or create one |
| REQUIRES_NEW | Start an independent transaction |
| SUPPORTS | Use an existing transaction if available |
| MANDATORY | Require an existing transaction |
| NOT_SUPPORTED | Execute without a transaction |
| NEVER | Reject an existing transaction |
| NESTED | Use a nested transaction when supported |

The default propagation is REQUIRED.

Example:

```java
@Transactional
public void process() {

    otherService.execute();

}
```

If execute() uses REQUIRED, both
operations normally participate
in the same transaction.

Advanced propagation should only
be introduced when the business
workflow requires it.

## 15. CRUD operations

CRUD represents the four basic
persistent data operations.

| Operation | Service method | Repository method |
|-----------|----------------|-------------------|
| Create | create() | save() |
| Read | findById() | findById() |
| Read | findAll() | findAll() |
| Update | update() | Dirty checking or save() |
| Delete | delete() | delete() |

Service methods coordinate these
repository operations with business
rules and DTO mapping.

## 16. Example prerequisites

The following examples assume
that the fictional Example module
contains:

```text
entity/
└── Example.java

enums/
└── ExampleStatus.java

repository/
└── ExampleRepository.java

dto/example/
├── ExampleCreateRequest.java
├── ExampleUpdateRequest.java
├── ExampleResponse.java
└── ExampleMapper.java

service/
└── ExampleService.java
```

The entity is assumed to provide:

- Long id.
- String name.
- String description.
- ExampleStatus status.
- A constructor accepting name and description.
- Getters and appropriate setters.

The repository is assumed to provide:

```java
public interface ExampleRepository
    extends JpaRepository<Example, Long> {

    boolean existsByName(String name);

    boolean existsByNameAndIdNot(
        String name,
        Long id
    );
}
```

The examples assume that names
must be unique.

This is an educational business rule,
not an approved IntraVerse requirement.

The database must also enforce
the corresponding UNIQUE constraint.

## 17. Create operation

```java
@Transactional
public ExampleResponse create(
    ExampleCreateRequest request
) {

    if (
        exampleRepository.existsByName(
            request.name()
        )
    ) {
        throw new IllegalArgumentException(
            "Example name already exists"
        );
    }

    Example example =
        ExampleMapper.toEntity(request);

    Example savedExample =
        exampleRepository.save(example);

    return ExampleMapper.toResponse(
        savedExample
    );
}
```

### 17.1. Receive the request DTO

```java
ExampleCreateRequest request
```

Contains the data accepted by the API.

The controller normally validates
its structural constraints before
calling the service.

### 17.2. Verify business rules

```java
exampleRepository.existsByName(
    request.name()
)
```

Checks whether the name is already
used by another resource.

### 17.3. Create the entity

```java
Example example =
    ExampleMapper.toEntity(request);
```

Converts the incoming DTO into
a persistence entity.

### 17.4. Persist the entity

```java
Example savedExample =
    exampleRepository.save(example);
```

Registers the entity for persistence.

The actual SQL execution timing
depends on the persistence context,
identifier strategy and flush behavior.

### 17.5. Return the response

```java
return ExampleMapper.toResponse(
    savedExample
);
```

Converts the entity into the API
response representation.

## 18. Read all resources

```java
@Transactional(readOnly = true)
public List<ExampleResponse> findAll() {

    return exampleRepository.findAll()
        .stream()
        .map(ExampleMapper::toResponse)
        .toList();
}
```

Required import:

```java
import java.util.List;
```

### 18.1. Retrieve entities

```java
exampleRepository.findAll()
```

Returns the available entities.

### 18.2. Create a stream

```java
.stream()
```

Creates a stream from the collection.

### 18.3. Convert each entity

```java
.map(ExampleMapper::toResponse)
```

Applies the mapping function
to each entity.

### 18.4. Collect results

```java
.toList()
```

Returns the mapped elements
as an unmodifiable list.

For large datasets, use pagination
instead of loading all resources.

## 19. Read a resource by identifier

```java
@Transactional(readOnly = true)
public ExampleResponse findById(Long id) {

    Example example =
        exampleRepository.findById(id)
            .orElseThrow(() ->
                new NoSuchElementException(
                    "Example not found: " + id
                )
            );

    return ExampleMapper.toResponse(example);
}
```

Required import:

```java
import java.util.NoSuchElementException;
```

### 19.1. Optional

The repository method:

```java
exampleRepository.findById(id)
```

Returns:

```java
Optional<Example>
```

The Optional may contain an entity
or be empty.

### 19.2. Resource not found

```java
.orElseThrow(() ->
    new NoSuchElementException(
        "Example not found: " + id
    )
)
```

Throws an exception when the
requested entity does not exist.

The global exception handler
should translate the final project
exception type into HTTP 404.

NoSuchElementException does not
automatically guarantee an HTTP 404
response.

## 20. Reusable resource lookup

Repeated resource retrieval can be
extracted into a private method.

```java
private Example getRequiredExample(
    Long id
) {

    return exampleRepository.findById(id)
        .orElseThrow(() ->
            new NoSuchElementException(
                "Example not found: " + id
            )
        );
}
```

Usage:

```java
@Transactional(readOnly = true)
public ExampleResponse findById(Long id) {

    Example example =
        getRequiredExample(id);

    return ExampleMapper.toResponse(example);
}
```

This avoids duplicating the same
resource existence check.

## 21. Update operation

```java
@Transactional
public ExampleResponse update(
    Long id,
    ExampleUpdateRequest request
) {

    Example example =
        getRequiredExample(id);

    if (
        exampleRepository.existsByNameAndIdNot(
            request.name(),
            id
        )
    ) {
        throw new IllegalArgumentException(
            "Example name already exists"
        );
    }

    example.setName(
        request.name()
    );

    example.setDescription(
        request.description()
    );

    return ExampleMapper.toResponse(example);
}
```

### 21.1. Retrieve the existing entity

```java
Example example =
    getRequiredExample(id);
```

The entity must exist before
it can be updated.

### 21.2. Verify uniqueness

```java
exampleRepository.existsByNameAndIdNot(
    request.name(),
    id
)
```

Checks whether another resource
already uses the requested name.

The current resource is excluded
from the uniqueness check.

### 21.3. Modify allowed attributes

```java
example.setName(request.name());

example.setDescription(
    request.description()
);
```

Only explicitly authorized
attributes are modified.

### 21.4. Return the updated resource

```java
return ExampleMapper.toResponse(example);
```

Returns the updated representation.

The managed entity changes are
normally synchronized with the
database during transaction flush.

## 22. Hibernate dirty checking

Hibernate tracks changes made to
managed entities.

Example:

```java
@Transactional
public void rename(
    Long id,
    String name
) {

    Example example =
        getRequiredExample(id);

    example.setName(name);
}
```

Hibernate detects the modification
and normally generates the necessary
UPDATE statement during flush.

Conceptual SQL:

```sql
UPDATE example
SET name = 'Updated name'
WHERE id = 1;
```

The actual generated SQL may include
additional mapped columns.

An explicit repository save() call
is generally unnecessary when
modifying a managed entity inside
an active transaction.

Dirty checking does not apply
in the same way to detached entities.

## 23. Delete operation

```java
@Transactional
public void delete(Long id) {

    Example example =
        getRequiredExample(id);

    exampleRepository.delete(example);
}
```

The service first verifies that
the resource exists.

Additional business rules may
prevent deletion.

Examples:

- The resource is referenced by
  another active resource.
- The resource must be archived.
- The authenticated user does not
  have sufficient permissions.
- Historical records must be retained.

The database foreign key constraints
remain responsible for enforcing
referential integrity.

## 24. Physical deletion versus archiving

### 24.1. Physical deletion

```java
exampleRepository.delete(example);
```

Conceptual SQL:

```sql
DELETE FROM example
WHERE id = 1;
```

The database row is removed.

### 24.2. Archiving

```java
example.setStatus(
    ExampleStatus.ARCHIVED
);
```

Conceptual SQL:

```sql
UPDATE example
SET status = 'ARCHIVED'
WHERE id = 1;
```

The database row remains available
for historical purposes.

### 24.3. Business decision

| Physical deletion | Archiving |
|-------------------|-----------|
| Removes the row | Preserves the row |
| May affect relationships | Retains historical references |
| Requires deletion rules | Requires status management |
| May be irreversible | May support restoration |

The correct strategy depends on
the functional requirements.

Do not introduce a generic deleted
boolean or archived status without
agreement on the database model.

## 25. Complete CRUD service

File: `service/ExampleService.java`

```java
package com.intraverse.backend.service;

import com.intraverse.backend.dto.example.ExampleCreateRequest;
import com.intraverse.backend.dto.example.ExampleUpdateRequest;
import com.intraverse.backend.dto.example.ExampleResponse;
import com.intraverse.backend.dto.example.ExampleMapper;

import com.intraverse.backend.entity.Example;

import com.intraverse.backend.repository.ExampleRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.NoSuchElementException;

@Service
@Transactional(readOnly = true)
public class ExampleService {

    private final ExampleRepository exampleRepository;

    public ExampleService(
        ExampleRepository exampleRepository
    ) {
        this.exampleRepository = exampleRepository;
    }

    @Transactional
    public ExampleResponse create(
        ExampleCreateRequest request
    ) {

        if (
            exampleRepository.existsByName(
                request.name()
            )
        ) {
            throw new IllegalArgumentException(
                "Example name already exists"
            );
        }

        Example example =
            ExampleMapper.toEntity(request);

        Example savedExample =
            exampleRepository.save(example);

        return ExampleMapper.toResponse(
            savedExample
        );
    }

    public List<ExampleResponse> findAll() {

        return exampleRepository.findAll()
            .stream()
            .map(ExampleMapper::toResponse)
            .toList();
    }

    public ExampleResponse findById(Long id) {

        Example example =
            getRequiredExample(id);

        return ExampleMapper.toResponse(example);
    }

    @Transactional
    public ExampleResponse update(
        Long id,
        ExampleUpdateRequest request
    ) {

        Example example =
            getRequiredExample(id);

        if (
            exampleRepository.existsByNameAndIdNot(
                request.name(),
                id
            )
        ) {
            throw new IllegalArgumentException(
                "Example name already exists"
            );
        }

        example.setName(
            request.name()
        );

        example.setDescription(
            request.description()
        );

        return ExampleMapper.toResponse(example);
    }

    @Transactional
    public void delete(Long id) {

        Example example =
            getRequiredExample(id);

        exampleRepository.delete(example);
    }

    private Example getRequiredExample(
        Long id
    ) {

        return exampleRepository.findById(id)
            .orElseThrow(() ->
                new NoSuchElementException(
                    "Example not found: " + id
                )
            );
    }
}
```

This example provides a complete
basic service structure.

It assumes that all referenced
entities, repositories, DTOs and
mappers have been implemented.

The exception types are temporary
educational examples.

Replace them with the agreed
IntraVerse business exceptions
before implementing production modules.

## 26. Pagination

Repositories support paginated queries.

Required imports:

```java
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
```

Example:

```java
@Transactional(readOnly = true)
public Page<ExampleResponse> findAll(
    Pageable pageable
) {

    return exampleRepository.findAll(pageable)
        .map(ExampleMapper::toResponse);
}
```

The Page object contains:

- Current page content.
- Current page number.
- Page size.
- Total number of elements.
- Total number of pages.

### 26.1. Custom pagination response

Using the PageResponse DTO described
in the DTO development guide:

```java
@Transactional(readOnly = true)
public PageResponse<ExampleResponse> findAll(
    Pageable pageable
) {

    Page<ExampleResponse> result =
        exampleRepository.findAll(pageable)
            .map(ExampleMapper::toResponse);

    return PageResponse.from(result);
}
```

Required import:

```java
import com.intraverse.backend.dto.common.PageResponse;
```

The final pagination contract must
be coordinated with the frontend.

## 27. Searching resources

Example repository method:

```java
Page<Example> findByNameContainingIgnoreCase(
    String name,
    Pageable pageable
);
```

Service method:

```java
@Transactional(readOnly = true)
public PageResponse<ExampleResponse> search(
    String name,
    Pageable pageable
) {

    Page<ExampleResponse> result =
        exampleRepository
            .findByNameContainingIgnoreCase(
                name,
                pageable
            )
            .map(ExampleMapper::toResponse);

    return PageResponse.from(result);
}
```

The service can normalize or validate
search parameters before delegating
to the repository.

Search behavior should follow
the functional requirements.

## 28. Managing relationships

Services coordinate relationships
between entities.

Consider a fictional relationship:

```text
ExampleCategory 1 ---- N Example
```

Each Example belongs to a category.

A request DTO may provide:

```java
public record ExampleCreateRequest(

    @NotBlank
    String name,

    @NotNull
    @Positive
    Long categoryId

) {
}
```

The service must verify that
the category exists.

```java
ExampleCategory category =
    categoryRepository
        .findById(request.categoryId())
        .orElseThrow(() ->
            new NoSuchElementException(
                "Category not found"
            )
        );
```

Then associate the entity:

```java
Example example = new Example(
    request.name()
);

example.setCategory(category);

Example savedExample =
    exampleRepository.save(example);
```

This is an alternative entity and DTO
structure for educational purposes.

It must not be copied directly into
the previous CRUD example without
adapting the corresponding classes.

## 29. Coordinating multiple repositories

A service may depend on several
repositories.

```java
@Service
public class ExampleService {

    private final ExampleRepository exampleRepository;

    private final ExampleCategoryRepository categoryRepository;

    public ExampleService(
        ExampleRepository exampleRepository,
        ExampleCategoryRepository categoryRepository
    ) {
        this.exampleRepository = exampleRepository;
        this.categoryRepository = categoryRepository;
    }
}
```

A single business operation may:

1. Retrieve a related resource.
2. Verify business constraints.
3. Create a new entity.
4. Associate the related resource.
5. Persist the new entity.
6. Return the response DTO.

All database operations that must
succeed together should participate
in the same transaction.

## 30. Coordinating multiple services

Services can delegate business
operations to other services.

```java
@Service
public class ExampleService {

    private final ExampleRepository exampleRepository;

    private final ExampleCategoryService categoryService;

    public ExampleService(
        ExampleRepository exampleRepository,
        ExampleCategoryService categoryService
    ) {
        this.exampleRepository = exampleRepository;
        this.categoryService = categoryService;
    }
}
```

Example:

```java
categoryService.verifyAvailability(
    request.categoryId()
);
```

This method is hypothetical.

The actual service interface must
be defined by the responsible module.

Avoid duplicating another module's
business rules.

Avoid circular service dependencies.

Incorrect architecture:

```text
ExampleService
    -> CategoryService
        -> ExampleService
```

Prefer clearly defined module
responsibilities and dependencies.

## 31. Business validation

DTO validation verifies the structure
and format of incoming data.

Service validation verifies whether
the requested operation is valid
in the application context.

| Rule | Responsible layer |
|------|-------------------|
| Required name | DTO |
| Maximum string length | DTO and database |
| Valid email format | DTO |
| Resource exists | Service |
| Related resource exists | Service and database |
| Name is unique | Service and database |
| Operation is permitted | Security and service |
| Valid status transition | Service |
| Foreign key integrity | Database |

Example:

```java
if (
    exampleRepository.existsByName(
        request.name()
    )
) {
    throw new IllegalArgumentException(
        "Example name already exists"
    );
}
```

The database must enforce uniqueness
when required by the business model.

Service-level existence checks alone
cannot prevent concurrent duplicates.

## 32. Business status transitions

Business operations may change
an entity's status.

Example fictional enum:

```java
public enum ExampleStatus {

    DRAFT,
    ACTIVE,
    ARCHIVED

}
```

Possible educational transitions:

```text
DRAFT -> ACTIVE -> ARCHIVED
```

Service method:

```java
@Transactional
public ExampleResponse activate(Long id) {

    Example example =
        getRequiredExample(id);

    if (
        example.getStatus()
            != ExampleStatus.DRAFT
    ) {
        throw new IllegalStateException(
            "Only draft resources can be activated"
        );
    }

    example.setStatus(
        ExampleStatus.ACTIVE
    );

    return ExampleMapper.toResponse(example);
}
```

Required import:

```java
import com.intraverse.backend.enums.ExampleStatus;
```

The service verifies the transition
before modifying the entity.

These status values are fictional.

Actual IntraVerse transitions must
follow the agreed business rules.

## 33. Authorization

Authentication identifies the user.

Authorization determines which
operations the user may perform.

The service may need to enforce
resource-specific business permissions.

Examples:

- Whether a user owns a resource.
- Whether a user belongs to a group.
- Whether a user can modify a project.
- Whether a user can access a promotion.

Do not trust a user identifier
provided in the request body as
proof of the caller's identity.

The authenticated identity must
come from the trusted security context.

### 33.1. Method security

Spring Security supports annotations
such as:

```java
@PreAuthorize("hasRole('ADMIN')")
```

Required import:

```java
import org.springframework.security.access.prepost.PreAuthorize;
```

Method security must be enabled
for this annotation to be effective.

Example configuration:

```java
@EnableMethodSecurity
```

The actual role names, authorities,
identity representation and access
rules must be defined by the
IntraVerse security module.

ADMIN is only an illustrative role.

### 33.2. Resource-level permissions

A general role check may not be
sufficient.

For example, a user may have
permission to edit one resource
but not another resource.

Such checks must use the authenticated
identity and the actual resource
relationships.

The implementation must follow
the shared security strategy.

## 34. Exception handling

Services should throw exceptions
when business operations cannot
be completed.

They should not construct HTTP
error responses directly.

Example:

```java
throw new NoSuchElementException(
    "Example not found"
);
```

The global exception handler
is responsible for translating
application exceptions into
consistent API responses.

Possible exception categories:

| Category | Typical HTTP status |
|----------|---------------------|
| Invalid request | 400 |
| Authentication required | 401 |
| Access denied | 403 |
| Resource not found | 404 |
| Business conflict | 409 |
| Unexpected error | 500 |

These mappings are illustrative.

The final exception hierarchy,
error codes and response format
must follow the shared IntraVerse
exception handling strategy.

Do not assume that standard Java
exceptions automatically produce
the desired HTTP status.

## 35. Database constraint violations

The database may reject an operation
because of an integrity constraint.

Examples:

- Duplicate unique value.
- Invalid foreign key.
- Missing mandatory attribute.
- Invalid CHECK constraint value.

Spring may translate persistence
exceptions into exceptions such as:

```java
DataIntegrityViolationException
```

Required import:

```java
import org.springframework.dao.DataIntegrityViolationException;
```

Constraint violations may occur
during flush or transaction commit,
not necessarily during save().

Do not expose raw database errors
or SQL statements to API clients.

The global exception strategy
should define how known constraint
violations are translated.

## 36. Concurrent operations

Consider two simultaneous requests
creating the same unique name.

```text
Request A: Name does not exist.

Request B: Name does not exist.

Request A: Insert name.

Request B: Insert name.
```

Both service-level checks may succeed.

The database UNIQUE constraint
must prevent duplicate records.

For concurrent updates, JPA supports
optimistic locking using:

```java
@Version
private Long version;
```

Required import:

```java
import jakarta.persistence.Version;
```

This requires a corresponding
database column and migration.

Do not add version columns without
agreement on the database model.

Pessimistic locking may be useful
for specific workflows, but should
not be introduced unnecessarily.

## 37. Lazy loading and transactions

The project uses:

```properties
spring.jpa.open-in-view=false
```

This disables the Open EntityManager
in View mechanism.

Lazy relationships should therefore
be accessed and mapped inside an
appropriate transaction.

Example:

```java
@Transactional(readOnly = true)
public ExampleResponse findById(Long id) {

    Example example =
        getRequiredExample(id);

    return ExampleMapper.toResponse(example);
}
```

The mapper must access required
relationships while they are
available in the persistence context.

Repositories should use appropriate
fetch strategies to avoid unnecessary
queries and N+1 query problems.

Do not change all relationships
to EAGER merely to avoid lazy
initialization errors.

## 38. Logging

Spring Boot provides logging support.

Example using SLF4J:

```java
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
```

Logger declaration:

```java
private static final Logger LOGGER =
    LoggerFactory.getLogger(
        ExampleService.class
    );
```

Example usage:

```java
LOGGER.debug(
    "Retrieving example with id {}",
    id
);
```

### 38.1. Logging levels

| Level | Purpose |
|-------|---------|
| TRACE | Detailed diagnostic information |
| DEBUG | Development and debugging information |
| INFO | Significant application events |
| WARN | Potential problems |
| ERROR | Application failures |

### 38.2. Sensitive information

Never log unnecessary sensitive data.

Examples:

- Passwords.
- Authentication tokens.
- Password reset secrets.
- Private keys.
- Complete sensitive request DTOs.

Avoid logging the same exception
at every application layer.

The final logging strategy should
be coordinated with the team.

## 39. Service interfaces

Spring does not require every service
to have a separate Java interface.

### 39.1. Direct service implementation

```java
@Service
public class ExampleService {

    public ExampleResponse findById(
        Long id
    ) {

        // Implementation.

    }
}
```

Suitable for straightforward
application services.

### 39.2. Interface-based service

```java
public interface ExampleService {

    ExampleResponse findById(Long id);

}
```

Implementation:

```java
@Service
public class ExampleServiceImpl
    implements ExampleService {

    @Override
    public ExampleResponse findById(
        Long id
    ) {

        // Implementation.

    }
}
```

Interfaces may be useful when:

- Multiple implementations exist.
- A stable module contract is required.
- External infrastructure must be abstracted.
- The architecture explicitly separates
  contracts and implementations.

Do not create interfaces solely
because a class is a service.

The final convention must be agreed
upon by the development team.

## 40. Unit testing

Services can be tested independently
from PostgreSQL.

Mockito can replace repository
dependencies with mock objects.

Unit tests verify business logic,
not actual database behavior.

Suggested test location:

```text
src/test/java/com/intraverse/backend/
└── service/
    └── ExampleServiceTest.java
```

## 41. Test class structure

```java
package com.intraverse.backend.service;

import com.intraverse.backend.entity.Example;
import com.intraverse.backend.repository.ExampleRepository;

import com.intraverse.backend.dto.example.ExampleCreateRequest;
import com.intraverse.backend.dto.example.ExampleResponse;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import org.junit.jupiter.api.extension.ExtendWith;

import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Optional;
import java.util.NoSuchElementException;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;
import static org.mockito.ArgumentMatchers.any;

@ExtendWith(MockitoExtension.class)
class ExampleServiceTest {

    @Mock
    private ExampleRepository exampleRepository;

    private ExampleService exampleService;

    @BeforeEach
    void setUp() {

        exampleService =
            new ExampleService(
                exampleRepository
            );
    }

}
```

### 41.1. MockitoExtension

```java
@ExtendWith(MockitoExtension.class)
```

Integrates Mockito with JUnit Jupiter.

### 41.2. Mock dependency

```java
@Mock
private ExampleRepository exampleRepository;
```

Creates a mock repository.

No real PostgreSQL connection
is required for these unit tests.

### 41.3. Service initialization

```java
@BeforeEach
void setUp() {

    exampleService =
        new ExampleService(
            exampleRepository
        );
}
```

Creates a new service instance
before each test.

## 42. Testing a successful read

```java
@Test
void shouldReturnExistingExample() {

    Example example = new Example(
        "Example name",
        "Example description"
    );

    when(
        exampleRepository.findById(1L)
    ).thenReturn(
        Optional.of(example)
    );

    ExampleResponse response =
        exampleService.findById(1L);

    assertEquals(
        "Example name",
        response.name()
    );

    assertEquals(
        "Example description",
        response.description()
    );

    verify(exampleRepository)
        .findById(1L);
}
```

### 42.1. Arrange

```java
when(
    exampleRepository.findById(1L)
).thenReturn(
    Optional.of(example)
);
```

Defines the mock repository behavior.

### 42.2. Act

```java
ExampleResponse response =
    exampleService.findById(1L);
```

Executes the service operation.

### 42.3. Assert

```java
assertEquals(
    "Example name",
    response.name()
);
```

Verifies the returned result.

### 42.4. Verify

```java
verify(exampleRepository)
    .findById(1L);
```

Verifies that the expected repository
method was called.

## 43. Testing a missing resource

```java
@Test
void shouldRejectMissingExample() {

    when(
        exampleRepository.findById(99L)
    ).thenReturn(
        Optional.empty()
    );

    assertThrows(
        NoSuchElementException.class,
        () -> exampleService.findById(99L)
    );

    verify(exampleRepository)
        .findById(99L);
}
```

The test verifies that the service
rejects an unknown identifier.

## 44. Testing resource creation

```java
@Test
void shouldCreateExample() {

    ExampleCreateRequest request =
        new ExampleCreateRequest(
            "Example name",
            "Example description"
        );

    when(
        exampleRepository.existsByName(
            request.name()
        )
    ).thenReturn(false);

    when(
        exampleRepository.save(
            any(Example.class)
        )
    ).thenAnswer(
        invocation -> invocation.getArgument(0)
    );

    ExampleResponse response =
        exampleService.create(request);

    assertEquals(
        request.name(),
        response.name()
    );

    verify(exampleRepository)
        .save(any(Example.class));
}
```

This mock returns the entity
provided to save().

It does not simulate database-generated
identifiers or database constraints.

## 45. Testing duplicate resources

```java
@Test
void shouldRejectDuplicateName() {

    ExampleCreateRequest request =
        new ExampleCreateRequest(
            "Existing name",
            "Example description"
        );

    when(
        exampleRepository.existsByName(
            request.name()
        )
    ).thenReturn(true);

    assertThrows(
        IllegalArgumentException.class,
        () -> exampleService.create(request)
    );

    verify(
        exampleRepository,
        never()
    ).save(any(Example.class));
}
```

The test verifies that:

- The duplicate name is rejected.
- The entity is not saved.

## 46. Testing resource updates

```java
@Test
void shouldUpdateExample() {

    Example example = new Example(
        "Old name",
        "Old description"
    );

    ExampleUpdateRequest request =
        new ExampleUpdateRequest(
            "New name",
            "New description"
        );

    when(
        exampleRepository.findById(1L)
    ).thenReturn(
        Optional.of(example)
    );

    when(
        exampleRepository.existsByNameAndIdNot(
            request.name(),
            1L
        )
    ).thenReturn(false);

    ExampleResponse response =
        exampleService.update(
            1L,
            request
        );

    assertEquals(
        "New name",
        response.name()
    );

    assertEquals(
        "New description",
        example.getDescription()
    );
}
```

Additional import:

```java
import com.intraverse.backend.dto.example.ExampleUpdateRequest;
```

This test verifies in-memory
entity modifications.

It does not verify Hibernate
dirty checking or transaction commit.

## 47. Testing resource deletion

```java
@Test
void shouldDeleteExistingExample() {

    Example example = new Example(
        "Example name",
        "Example description"
    );

    when(
        exampleRepository.findById(1L)
    ).thenReturn(
        Optional.of(example)
    );

    exampleService.delete(1L);

    verify(exampleRepository)
        .delete(example);
}
```

Additional tests should verify
deletion restrictions defined
by the business requirements.

## 48. Unit test checklist

| Operation | Expected scenario |
|-----------|-------------------|
| Create | Valid resource |
| Create | Duplicate resource |
| Read | Existing resource |
| Read | Missing resource |
| Read all | Non-empty collection |
| Read all | Empty collection |
| Update | Valid modifications |
| Update | Missing resource |
| Update | Business conflict |
| Delete | Existing resource |
| Delete | Missing resource |
| Delete | Forbidden deletion |
| Relationship | Related resource exists |
| Relationship | Related resource missing |
| Status | Allowed transition |
| Status | Forbidden transition |

Only implement tests relevant
to the actual module.

## 49. Integration testing

Unit tests do not verify:

- Flyway migrations.
- PostgreSQL constraints.
- Hibernate SQL generation.
- Transaction rollback.
- Dirty checking.
- Lazy loading behavior.
- Concurrent database operations.
- Spring transaction proxies.

These behaviors require appropriate
integration tests.

Spring Boot provides:

```java
@SpringBootTest
```

Required import:

```java
import org.springframework.boot.test.context.SpringBootTest;
```

Integration tests should use an
isolated test environment.

PostgreSQL-specific behavior should
be tested against PostgreSQL.

Never execute destructive tests
against a production database.

The test environment strategy will
be documented separately.

## 50. Development workflow

For each functional module:

1. Identify business requirements.
2. Review the approved MCD and MLD.
3. Identify database dependencies.
4. Create Flyway migrations.
5. Create required enums.
6. Create JPA entities.
7. Create repositories.
8. Create request and response DTOs.
9. Implement DTO mapping.
10. Create the service.
11. Implement business validation.
12. Define transaction boundaries.
13. Integrate authorization rules.
14. Integrate shared exceptions.
15. Write unit tests.
16. Write integration tests.
17. Create REST controllers.
18. Verify the complete API workflow.
19. Commit the changes.

The exact sequence may be iterative.

Database migrations must respect
foreign key dependencies and
the agreed migration versioning.

## 51. Module collaboration

Developers may work on separate
functional modules while sharing
the same application architecture.

Example:

```text
Developer A
    Migration
    Entity
    Repository
    DTO
    Service
    Controller
    Tests

Developer B
    Migration
    Entity
    Repository
    DTO
    Service
    Controller
    Tests
```

Shared components require coordination.

Examples:

- Authentication.
- Authorization.
- User identity.
- Exception handling.
- Database migration versions.
- API response conventions.
- Shared DTOs.
- Application configuration.

A module should not redefine another
module's responsibilities.

Dependencies between modules should
be explicitly identified.

This organization is a proposal
and must be validated by the team.

## 52. Best practices

- Keep controllers lightweight.
- Keep business rules in services.
- Prefer constructor injection.
- Keep services stateless.
- Define clear transaction boundaries.
- Use read-only transactions for reads.
- Verify resource existence.
- Validate business constraints.
- Protect resource-level permissions.
- Use explicit DTO mapping.
- Avoid exposing entities directly.
- Avoid returning HTTP responses.
- Avoid duplicating business rules.
- Avoid circular dependencies.
- Respect database constraints.
- Coordinate shared exceptions.
- Test success and failure scenarios.
- Use pagination for large datasets.
- Avoid unnecessary dependencies.
- Document cross-module contracts.

## 53. Symfony equivalents

Spring Boot and Symfony both support
service-oriented application layers.

### 53.1. Symfony service

```php
<?php

namespace App\Service;

use App\Entity\Example;
use App\Repository\ExampleRepository;
use Doctrine\ORM\EntityManagerInterface;

class ExampleService
{
    public function __construct(

        private readonly ExampleRepository $repository,

        private readonly EntityManagerInterface $entityManager,

    ) {
    }
}
```

### 53.2. Spring Boot service

```java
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

Both use constructor injection.

Symfony commonly uses autowiring
through its service container.

Spring uses component scanning
and dependency injection.

### 53.3. Symfony create operation

```php
public function create(
    ExampleCreateRequest $request
): ExampleResponse {

    $example = new Example();

    $example->setName(
        $request->name
    );

    $example->setDescription(
        $request->description
    );

    $this->entityManager->persist(
        $example
    );

    $this->entityManager->flush();

    return new ExampleResponse(
        $example->getId(),
        $example->getName()
    );
}
```

### 53.4. Spring Boot create operation

```java
@Transactional
public ExampleResponse create(
    ExampleCreateRequest request
) {

    Example example =
        ExampleMapper.toEntity(request);

    Example savedExample =
        exampleRepository.save(example);

    return ExampleMapper.toResponse(
        savedExample
    );
}
```

The examples demonstrate similar
persistence workflows.

Their exact DTO constructors
depend on the application.

### 53.5. Symfony update operation

```php
public function rename(
    int $id,
    string $name
): void {

    $example = $this->repository->find($id);

    if ($example === null) {
        throw new \RuntimeException(
            'Example not found'
        );
    }

    $example->setName($name);

    $this->entityManager->flush();
}
```

### 53.6. Spring Boot update operation

```java
@Transactional
public void rename(
    Long id,
    String name
) {

    Example example =
        getRequiredExample(id);

    example.setName(name);
}
```

Both Doctrine and Hibernate track
changes to managed entities.

Doctrine commonly requires an
explicit flush() call.

Spring-managed JPA transactions
normally flush automatically
when committing.

### 53.7. Symfony transactions

```php
$this->entityManager->wrapInTransaction(
    function ($entityManager) {

        // Database operations.

    }
);
```

### 53.8. Spring Boot transactions

```java
@Transactional
public void process() {

    // Database operations.

}
```

Both approaches define a database
transaction boundary.

### 53.9. Framework comparison

| Spring Boot | Symfony |
|-------------|---------|
| service/ | src/Service/ |
| @Service | Service container registration |
| Constructor injection | Constructor injection |
| ApplicationContext | Service container |
| Spring Data JPA | Doctrine ORM repositories |
| Hibernate | Doctrine ORM |
| EntityManager | EntityManagerInterface |
| repository.save() | persist() or merge-related workflows |
| Transaction commit / flush | flush() |
| @Transactional | wrapInTransaction() |
| Optional<T> | Nullable value |
| Java exceptions | PHP exceptions |
| SLF4J Logger | PSR LoggerInterface |
| JUnit | PHPUnit |
| Mockito | PHPUnit mocks |

The persistence methods are
conceptually related, but they
do not have identical semantics.

## 54. C++ equivalents

C++ does not provide a standard
application service framework
equivalent to Spring Boot.

Service classes can be implemented
using standard C++ classes.

### 54.1. Repository interface

```cpp
#include <cstdint>
#include <optional>
#include <string>

struct Example {

    std::int64_t id;

    std::string name;

};

class ExampleRepository {

public:

    virtual ~ExampleRepository() = default;

    virtual std::optional<Example> findById(
        std::int64_t id
    ) = 0;

};
```

### 54.2. Service class

```cpp
#include <stdexcept>

class ExampleService {

private:

    ExampleRepository& repository;

public:

    explicit ExampleService(
        ExampleRepository& repository
    )
        : repository(repository)
    {
    }

    Example findById(
        std::int64_t id
    ) {

        auto example =
            repository.findById(id);

        if (!example.has_value()) {

            throw std::runtime_error(
                "Example not found"
            );
        }

        return example.value();
    }

};
```

The repository is injected
through the constructor.

The referenced repository must
remain valid for the lifetime
of the service.

### 54.3. Dependency injection comparison

Java:

```java
private final ExampleRepository repository;

public ExampleService(
    ExampleRepository repository
) {
    this.repository = repository;
}
```

C++:

```cpp
ExampleRepository& repository;

explicit ExampleService(
    ExampleRepository& repository
)
    : repository(repository)
{
}
```

Both approaches receive a dependency
from outside the service.

Spring can resolve dependencies
automatically through its container.

Standard C++ requires explicit
dependency management or an
external dependency injection library.

### 54.4. Transactions with PostgreSQL

External libraries can provide
PostgreSQL transaction support.

Example using libpqxx:

```cpp
#include <pqxx/pqxx>

void process(pqxx::connection& connection) {

    pqxx::work transaction(connection);

    transaction.exec(
        "UPDATE example SET status = 'ACTIVE' "
        "WHERE id = 1"
    );

    transaction.commit();
}
```

If the transaction object is destroyed
without committing, its uncommitted
database transaction is aborted.

This approach uses RAII
(Resource Acquisition Is Initialization).

Use parameterized SQL for values
received from external inputs.

The SQL above contains fixed
educational values only.

### 54.5. Exception handling

Java:

```java
throw new IllegalStateException(
    "Invalid operation"
);
```

C++:

```cpp
throw std::runtime_error(
    "Invalid operation"
);
```

### 54.6. Language comparison

| Java / Spring Boot | C++ |
|--------------------|-----|
| @Service | Standard service class |
| Spring container | Manual or library-based DI |
| Constructor injection | Constructor injection |
| Interface | Abstract base class |
| Optional<T> | std::optional<T> |
| List<T> | std::vector<T> |
| @Transactional | Database transaction / RAII |
| Hibernate | External ORM or database library |
| PostgreSQL JDBC | libpq or libpqxx |
| Java exceptions | C++ exceptions |
| JUnit | GoogleTest or Catch2 |
| Mockito | GoogleMock |

C++ implementations depend on
the selected database, HTTP and
dependency management libraries.

## 55. Official documentation

- [Spring Framework](https://docs.spring.io/spring-framework/reference/)
- [Spring Dependency Injection](https://docs.spring.io/spring-framework/reference/core/beans/dependencies/factory-collaborators.html)
- [Spring Transaction Management](https://docs.spring.io/spring-framework/reference/data-access/transaction.html)
- [Spring Data JPA](https://docs.spring.io/spring-data/jpa/reference/)
- [Hibernate ORM](https://hibernate.org/orm/documentation/)
- [Spring Security](https://docs.spring.io/spring-security/reference/)
- [Java 25 API](https://docs.oracle.com/en/java/javase/25/docs/api/)
- [PostgreSQL Transactions](https://www.postgresql.org/docs/current/tutorial-transactions.html)
- [JUnit](https://docs.junit.org/)
- [Mockito](https://site.mockito.org/)
- [SLF4J](https://www.slf4j.org/)
- [Symfony Service Container](https://symfony.com/doc/current/service_container.html)
- [Doctrine ORM](https://www.doctrine-project.org/projects/orm.html)
- [C++ Reference](https://en.cppreference.com/)
- [libpqxx](https://pqxx.org/)
- [GoogleTest](https://google.github.io/googletest/)
