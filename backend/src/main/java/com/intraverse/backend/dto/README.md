
# Data Transfer Objects (DTOs)

## 1. Overview

This directory contains the Data Transfer Objects
used in the IntraVerse backend.

DTOs define the data exchanged between the
REST API and its clients.

They provide a separation between:

- Database entities.
- Incoming HTTP requests.
- Outgoing HTTP responses.
- Internal application data.

The project uses:

- Java records.
- Jakarta Bean Validation.
- Jackson JSON serialization.
- Spring MVC.

## 2. Responsibilities

DTOs are responsible for:

- Defining API request structures.
- Defining API response structures.
- Validating incoming data.
- Controlling exposed information.
- Preventing direct entity exposure.
- Supporting stable API contracts.
- Transferring data between application layers.

DTOs should not be responsible for:

- Database persistence.
- Executing SQL queries.
- Implementing business workflows.
- Managing transactions.
- Making authorization decisions.
- Handling HTTP requests directly.

## 3. Maven dependencies

The following dependencies are already
declared in the project pom.xml.

### 3.1. Bean Validation

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

Provides Jakarta Bean Validation support.

### 3.2. Spring MVC

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webmvc</artifactId>
</dependency>
```

Provides REST request and response handling
and JSON conversion support.

### 3.3. Validation testing

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-validation-test</artifactId>
    <scope>test</scope>
</dependency>
```

Provides validation-related testing support.

No additional dependency is required for
standard Java records and manual DTO mapping.

## 4. Directory organization

DTOs may be organized by functional module.

Suggested structure:

```text
dto/
├── README.md
├── example/
│   ├── ExampleCreateRequest.java
│   ├── ExampleUpdateRequest.java
│   ├── ExampleResponse.java
│   └── ExampleSummaryResponse.java
└── common/
    └── PageResponse.java
```

This structure is a proposal.

The final organization must be coordinated
with the development team.

The Example module is fictional and used
for educational purposes only.

## 5. Naming conventions

| Element | Convention | Example |
|---------|------------|---------|
| DTO type | PascalCase | ExampleResponse |
| File | Type name + .java | ExampleResponse.java |
| Request DTO | Request suffix | ExampleCreateRequest |
| Response DTO | Response suffix | ExampleResponse |
| Attribute | camelCase | createdAt |
| Package | lowercase | dto.example |

Use names that describe the purpose
of the transferred data.

Avoid using a single generic DTO for
all operations when their requirements differ.

## 6. Entity versus DTO

| Entity | DTO |
|--------|-----|
| Represents persistent data | Represents transferred data |
| Uses JPA annotations | Uses validation or JSON annotations |
| Managed by Hibernate | Not managed by Hibernate |
| May contain relationships | Contains selected data |
| May contain sensitive information | Exposes only required information |
| Matches persistence requirements | Matches API requirements |

Entities should not be returned directly
from REST controllers.

## 7. Java records

Java records provide a concise way
to define data-oriented types.

Records are particularly suitable
for immutable DTO structures.

### 7.1. Traditional Java class

```java
public final class ExampleResponse {

    private final Long id;
    private final String name;

    public ExampleResponse(
        Long id,
        String name
    ) {
        this.id = id;
        this.name = name;
    }

    public Long getId() {
        return id;
    }

    public String getName() {
        return name;
    }
}
```

### 7.2. Equivalent Java record

```java
public record ExampleResponse(
    Long id,
    String name
) {
}
```

Java automatically generates:

- A canonical constructor.
- Component accessor methods.
- equals().
- hashCode().
- toString().

### 7.3. Creating a record instance

```java
ExampleResponse response =
    new ExampleResponse(
        1L,
        "Example name"
    );
```

### 7.4. Accessing record components

```java
Long id = response.id();

String name = response.name();
```

Record accessors do not use the
traditional get prefix.

### 7.5. Record immutability

Record components cannot be reassigned
after construction.

Records provide shallow immutability.

Mutable objects stored inside a record,
such as lists, may still be modified.

Use defensive copies when necessary.

```java
public record ExampleListResponse(
    List<ExampleResponse> items
) {
    public ExampleListResponse {
        items = List.copyOf(items);
    }
}
```

Required import:

```java
import java.util.List;
```

Records do not replace standard JPA entities.

## 8. Request DTOs

Request DTOs define the data accepted
by the REST API.

Different operations may require
different request structures.

Examples:

- Create request.
- Update request.
- Search request.
- Filter request.
- Authentication request.

Request DTOs should contain only fields
that the client is allowed to provide.

## 9. Create request

File: `dto/example/ExampleCreateRequest.java`

```java
package com.intraverse.backend.dto.example;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record ExampleCreateRequest(

    @NotBlank
    @Size(max = 100)
    String name,

    @Size(max = 500)
    String description

) {
}
```

### 9.1. Package declaration

```java
package com.intraverse.backend.dto.example;
```

Defines the package containing the DTO.

### 9.2. Validation imports

```java
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
```

Imports Jakarta Bean Validation constraints.

### 9.3. Required attribute

```java
@NotBlank
@Size(max = 100)
String name
```

The name:

- Must not be null.
- Must not be empty.
- Must not contain only whitespace.
- Must not exceed 100 characters.

### 9.4. Optional attribute

```java
@Size(max = 500)
String description
```

The description may be null.

If provided, it must not exceed
500 characters.

### 9.5. Expected JSON request

```json
{
    "name": "Example name",
    "description": "Example description"
}
```

### 9.6. Server-managed attributes

A create request should generally
not contain server-managed attributes.

Examples:

- Generated identifiers.
- Creation timestamps.
- Modification timestamps.
- Internal permissions.
- Internal audit information.

These values should be managed by
the backend according to business rules.

## 10. Update request

File: `dto/example/ExampleUpdateRequest.java`

```java
package com.intraverse.backend.dto.example;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record ExampleUpdateRequest(

    @NotBlank
    @Size(max = 100)
    String name,

    @Size(max = 500)
    String description

) {
}
```

Example JSON:

```json
{
    "name": "Updated name",
    "description": "Updated description"
}
```

Separate create and update DTOs allow
their validation rules to evolve independently.

## 11. PUT versus PATCH

| HTTP method | Purpose |
|-------------|---------|
| POST | Creates a resource |
| PUT | Replaces the target resource representation |
| PATCH | Applies partial modifications |

### 11.1. PUT request

```json
{
    "name": "Updated name",
    "description": "Updated description"
}
```

A PUT request generally provides all
required writable fields.

### 11.2. PATCH request

```json
{
    "description": "Updated description"
}
```

A PATCH request modifies selected fields.

Partial updates must distinguish between:

- An omitted attribute.
- An attribute explicitly set to null.
- An attribute containing a new value.

A simple nullable Java record does not
automatically distinguish all these cases.

The team must define the PATCH strategy
before implementing partial updates.

## 12. Response DTOs

Response DTOs define the data returned
to the API client.

They should expose only information
required by the corresponding use case.

File: `dto/example/ExampleResponse.java`

```java
package com.intraverse.backend.dto.example;

import com.intraverse.backend.enums.ExampleStatus;

public record ExampleResponse(

    Long id,

    String name,

    String description,

    ExampleStatus status

) {
}
```

Expected JSON response:

```json
{
    "id": 1,
    "name": "Example name",
    "description": "Example description",
    "status": "ACTIVE"
}
```

The status example assumes that the
corresponding enum and entity attribute exist.

## 13. Summary response

Some endpoints do not require the
complete resource representation.

File: `dto/example/ExampleSummaryResponse.java`

```java
package com.intraverse.backend.dto.example;

public record ExampleSummaryResponse(

    Long id,

    String name

) {
}
```

Example JSON:

```json
{
    "id": 1,
    "name": "Example name"
}
```

Summary responses are useful for:

- Dropdown lists.
- Search results.
- Resource selection.
- Related resource references.
- Lightweight lists.

## 14. Jakarta Bean Validation

Validation constraints define rules
for incoming data.

Required imports are available in:

```java
import jakarta.validation.constraints.*;
```

Prefer explicit imports in project files.

### 14.1. Common validation annotations

| Annotation | Purpose |
|------------|---------|
| @NotNull | Rejects null values |
| @NotEmpty | Rejects null and empty values |
| @NotBlank | Rejects null, empty and whitespace-only strings |
| @Size | Validates length or collection size |
| @Email | Validates email format |
| @Pattern | Validates a regular expression |
| @Min | Defines a minimum integer value |
| @Max | Defines a maximum integer value |
| @DecimalMin | Defines a minimum decimal value |
| @DecimalMax | Defines a maximum decimal value |
| @Positive | Requires a value greater than zero |
| @PositiveOrZero | Requires a non-negative value |
| @Negative | Requires a value below zero |
| @Digits | Validates integer and fractional digits |
| @Past | Requires a past date |
| @PastOrPresent | Requires a past or present date |
| @Future | Requires a future date |
| @FutureOrPresent | Requires a future or present date |
| @AssertTrue | Requires a true value |
| @AssertFalse | Requires a false value |

Most constraints accept null values.

Combine them with @NotNull or @NotBlank
when the attribute is mandatory.

## 15. Required string validation

### 15.1. NotNull

```java
@NotNull
String name
```

Rejects null values.

Accepts empty and whitespace-only strings.

### 15.2. NotEmpty

```java
@NotEmpty
String name
```

Rejects null and empty strings.

Accepts whitespace-only strings.

### 15.3. NotBlank

```java
@NotBlank
String name
```

Rejects null, empty and whitespace-only
strings.

### 15.4. Comparison

| Value | @NotNull | @NotEmpty | @NotBlank |
|-------|----------|-----------|-----------|
| null | Invalid | Invalid | Invalid |
| "" | Valid | Invalid | Invalid |
| "   " | Valid | Valid | Invalid |
| "Example" | Valid | Valid | Valid |

## 16. String length validation

```java
@NotBlank
@Size(min = 2, max = 100)
String name
```

The name must contain between
2 and 100 characters.

The maximum length should be consistent
with the corresponding database column.

DTO validation does not replace
database constraints.

## 17. Email validation

```java
@NotBlank
@Email
@Size(max = 254)
String email
```

This validates the email format
and maximum length.

It does not verify:

- Whether the mailbox exists.
- Whether the email is unique.
- Whether the user owns the address.
- Whether the domain is authorized.

These requirements need additional
business rules or verification mechanisms.

## 18. Regular expression validation

```java
@NotBlank
@Pattern(
    regexp = "^[A-Z0-9_-]+$",
    message = "Invalid code format"
)
String code
```

Accepted examples:

```text
EXAMPLE
EXAMPLE_01
EXAMPLE-2026
```

Rejected examples:

```text
example
Example 01
Example@
```

This regular expression is educational
and does not define an IntraVerse
business code convention.

## 19. Numeric validation

### 19.1. Integer range

```java
@NotNull
@Min(1)
@Max(100)
Integer quantity
```

### 19.2. Positive identifier

```java
@NotNull
@Positive
Long categoryId
```

### 19.3. Decimal value

```java
@NotNull
@DecimalMin("0.00")
@Digits(integer = 8, fraction = 2)
BigDecimal amount
```

Required import:

```java
import java.math.BigDecimal;
```

Use wrapper types such as Integer
and Long when missing values must
be distinguished from zero.

## 20. Date validation

```java
@NotNull
@FutureOrPresent
LocalDate startDate
```

Required import:

```java
import java.time.LocalDate;
```

Example JSON:

```json
{
    "startDate": "2027-01-15"
}
```

The appropriate Java date type depends
on the meaning of the attribute.

| Java type | Purpose |
|-----------|---------|
| LocalDate | Date without time |
| LocalTime | Time without date |
| LocalDateTime | Date and time without timezone |
| OffsetDateTime | Date and time with UTC offset |
| Instant | Absolute point on the timeline |

Timezone and timestamp conventions
must be coordinated with the team.

## 21. Enum validation

```java
@NotNull
ExampleStatus status
```

Required import:

```java
import com.intraverse.backend.enums.ExampleStatus;
```

Example JSON:

```json
{
    "status": "ACTIVE"
}
```

By default, Jackson maps enum names
to their corresponding Java constants.

An unknown enum value generally causes
a JSON deserialization error before
Bean Validation is executed.

Such errors should be handled by
the global exception mechanism.

## 22. Collection validation

```java
@NotEmpty
@Size(max = 20)
List<@NotNull @Positive Long> categoryIds
```

Required import:

```java
import java.util.List;
```

This validates:

- The collection is not null.
- The collection is not empty.
- The collection contains at most 20 items.
- Every identifier is non-null and positive.

It does not verify that the identifiers
exist in the database.

That verification belongs in the
service layer.

## 23. Nested DTO validation

File: `ExampleDetailRequest.java`

```java
package com.intraverse.backend.dto.example;

import jakarta.validation.constraints.NotBlank;

public record ExampleDetailRequest(

    @NotBlank
    String label

) {
}
```

Parent request:

```java
package com.intraverse.backend.dto.example;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

public record ExampleWithDetailRequest(

    @NotBlank
    String name,

    @NotNull
    @Valid
    ExampleDetailRequest detail

) {
}
```

Example JSON:

```json
{
    "name": "Example name",
    "detail": {
        "label": "Example detail"
    }
}
```

The @Valid annotation enables validation
of the nested DTO.

@NotNull is required when the nested
object itself is mandatory.

## 24. Custom validation messages

Validation annotations support
custom error messages.

```java
@NotBlank(
    message = "Name is required"
)
@Size(
    max = 100,
    message = "Name must not exceed 100 characters"
)
String name
```

Messages can also be externalized
into resource files.

Example:

```java
@NotBlank(
    message = "{example.name.required}"
)
String name
```

File:

```text
src/main/resources/ValidationMessages.properties
```

Example content:

```properties
example.name.required=Name is required
```

The final language and error message
strategy must be agreed upon by the team.

## 25. Cross-field validation

Some validation rules depend on
multiple attributes.

Example:

```java
package com.intraverse.backend.dto.example;

import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.NotNull;

import java.time.LocalDate;

public record ExamplePeriodRequest(

    @NotNull
    LocalDate startDate,

    @NotNull
    LocalDate endDate

) {

    @AssertTrue(
        message = "End date must not precede start date"
    )
    public boolean isPeriodValid() {

        if (startDate == null || endDate == null) {
            return true;
        }

        return !endDate.isBefore(startDate);
    }
}
```

Null values are handled separately
by the @NotNull constraints.

More complex reusable validation rules
can use custom constraint annotations
and ConstraintValidator implementations.

Avoid database access inside simple
DTO validation rules.

## 26. Validation in REST controllers

Validation is triggered using @Valid.

Required imports:

```java
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.RequestBody;
```

Example controller method:

```java
@PostMapping
public ResponseEntity<ExampleResponse> create(

    @Valid
    @RequestBody
    ExampleCreateRequest request

) {

    ExampleResponse response =
        exampleService.create(request);

    return ResponseEntity
        .status(HttpStatus.CREATED)
        .body(response);
}
```

Additional imports:

```java
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
```

This example assumes that ExampleService
has already been implemented and injected.

### 26.1. Request processing

1. The client sends JSON data.
2. Jackson deserializes the JSON.
3. Spring creates the request DTO.
4. Bean Validation checks its constraints.
5. Invalid requests are rejected.
6. Valid requests reach the controller.
7. The controller delegates to the service.

### 26.2. Invalid request

```json
{
    "name": "",
    "description": "Example description"
}
```

The @NotBlank constraint rejects
the empty name.

Spring MVC generally returns HTTP 400
for request body validation failures.

The final error response format belongs
to the global exception handling strategy.

## 27. Validation responsibilities

Validation should be distributed
across appropriate application layers.

| Layer | Responsibility |
|-------|----------------|
| DTO | Input structure and format |
| Controller | HTTP request validation |
| Service | Business rules |
| Security | Authentication and authorization |
| Repository | Data access and existence checks |
| Database | Data integrity constraints |

Example:

```java
@NotBlank
@Size(max = 100)
String name
```

The DTO validates the name format.

The service may verify uniqueness:

```java
if (exampleRepository.existsByName(
    request.name()
)) {
    throw new IllegalArgumentException(
        "Name already exists"
    );
}
```

This exception is educational.

The actual exception type and response
must follow the shared error strategy.

The database must enforce uniqueness
through a UNIQUE constraint when required.

An existence check alone cannot guarantee
uniqueness under concurrent requests.

## 28. DTO mapping

Mapping converts data between DTOs
and entities.

Common mapping directions:

```text
Request DTO -> Entity

Entity -> Response DTO

Entity -> Summary Response DTO
```

Mapping prevents direct exposure
of persistence objects.

The project can use manual mapping
without adding external dependencies.

## 29. Request DTO to entity

Example service code:

```java
Example example = new Example(
    request.name(),
    request.description()
);
```

This assumes that the Example entity
provides the corresponding constructor.

The service can then persist the entity:

```java
Example savedExample =
    exampleRepository.save(example);
```

The returned entity can be converted
into a response DTO.

## 30. Entity to response DTO

```java
ExampleResponse response =
    new ExampleResponse(

        example.getId(),

        example.getName(),

        example.getDescription(),

        example.getStatus()

    );
```

The response contains only explicitly
selected attributes.

Additional entity attributes are not
automatically exposed.

## 31. Mapping inside a service

A private mapping method can be used
for simple modules.

```java
private ExampleResponse toResponse(
    Example example
) {

    return new ExampleResponse(
        example.getId(),
        example.getName(),
        example.getDescription(),
        example.getStatus()
    );
}
```

Usage:

```java
Example savedExample =
    exampleRepository.save(example);

return toResponse(savedExample);
```

For larger modules, a dedicated mapper
class may improve maintainability.

## 32. Dedicated mapper

Suggested file:

```text
dto/example/ExampleMapper.java
```

Example:

```java
package com.intraverse.backend.dto.example;

import com.intraverse.backend.entity.Example;

public final class ExampleMapper {

    private ExampleMapper() {
    }

    public static Example toEntity(
        ExampleCreateRequest request
    ) {

        return new Example(
            request.name(),
            request.description()
        );
    }

    public static ExampleResponse toResponse(
        Example example
    ) {

        return new ExampleResponse(
            example.getId(),
            example.getName(),
            example.getDescription(),
            example.getStatus()
        );
    }

    public static ExampleSummaryResponse toSummary(
        Example example
    ) {

        return new ExampleSummaryResponse(
            example.getId(),
            example.getName()
        );
    }
}
```

Usage:

```java
Example example =
    ExampleMapper.toEntity(request);

Example savedExample =
    exampleRepository.save(example);

return ExampleMapper.toResponse(savedExample);
```

The mapper should not:

- Execute database queries.
- Manage transactions.
- Implement authorization rules.
- Contain application workflows.

The mapper location is a proposal.

A dedicated mapper package may be
introduced if the team agrees.

## 33. Mapping an update request

The service retrieves the existing entity.

```java
Example example =
    exampleRepository.findById(id)
        .orElseThrow();
```

The request data is applied explicitly:

```java
example.setName(request.name());

example.setDescription(
    request.description()
);
```

The service then returns a response:

```java
return ExampleMapper.toResponse(example);
```

When executed within an active transaction,
Hibernate can persist the modifications
through dirty checking.

The service must verify that the
operation is permitted.

## 34. Mapping collections

Repository result:

```java
List<Example> examples =
    exampleRepository.findAll();
```

Convert entities to response DTOs:

```java
List<ExampleResponse> responses =
    examples.stream()
        .map(ExampleMapper::toResponse)
        .toList();
```

Required import:

```java
import java.util.List;
```

### 34.1. Lambda expression

```java
.map(example ->
    ExampleMapper.toResponse(example)
)
```

### 34.2. Method reference

```java
.map(ExampleMapper::toResponse)
```

Both expressions perform the same
mapping operation in this example.

## 35. Mapping paginated results

Spring Data Page supports mapping.

```java
Page<Example> page =
    exampleRepository.findAll(pageable);
```

Convert the page:

```java
Page<ExampleResponse> responsePage =
    page.map(ExampleMapper::toResponse);
```

Required import:

```java
import org.springframework.data.domain.Page;
```

Pagination metadata is preserved.

Avoid exposing the internal Page
serialization format as a permanent
API contract.

A dedicated pagination response DTO
provides greater control.

## 36. Generic pagination response

Suggested file:

```text
dto/common/PageResponse.java
```

```java
package com.intraverse.backend.dto.common;

import org.springframework.data.domain.Page;

import java.util.List;

public record PageResponse<T>(

    List<T> content,

    int page,

    int size,

    long totalElements,

    int totalPages,

    boolean hasNext,

    boolean hasPrevious

) {

    public static <T> PageResponse<T> from(
        Page<T> result
    ) {

        return new PageResponse<>(
            List.copyOf(result.getContent()),
            result.getNumber(),
            result.getSize(),
            result.getTotalElements(),
            result.getTotalPages(),
            result.hasNext(),
            result.hasPrevious()
        );
    }
}
```

Usage:

```java
PageResponse<ExampleResponse> response =
    PageResponse.from(responsePage);
```

Example JSON:

```json
{
    "content": [
        {
            "id": 1,
            "name": "Example A",
            "description": "Description A",
            "status": "ACTIVE"
        }
    ],
    "page": 0,
    "size": 10,
    "totalElements": 1,
    "totalPages": 1,
    "hasNext": false,
    "hasPrevious": false
}
```

The pagination structure is a proposal
and should be coordinated with
the frontend development team.

The boolean fields in this DTO represent
computed API metadata, not database columns.

## 37. Relationships in response DTOs

Avoid exposing complete entity
relationships automatically.

For a ManyToOne relationship,
a response can contain only the
related identifier.

```java
public record ExampleResponse(

    Long id,

    String name,

    Long categoryId

) {
}
```

Example JSON:

```json
{
    "id": 1,
    "name": "Example name",
    "categoryId": 2
}
```

Alternatively, a nested summary DTO
can be used.

```java
public record ExampleCategorySummary(

    Long id,

    String name

) {
}
```

```java
public record ExampleResponse(

    Long id,

    String name,

    ExampleCategorySummary category

) {
}
```

Example JSON:

```json
{
    "id": 1,
    "name": "Example name",
    "category": {
        "id": 2,
        "name": "Category name"
    }
}
```

These are alternative response structures.

Do not declare multiple Java records
with the same name in the same package.

Choose the structure according to
the endpoint requirements.

## 38. Lazy relationships and mapping

The project uses:

```properties
spring.jpa.open-in-view=false
```

Lazy entity relationships should
be accessed and mapped inside an
appropriate transaction.

Example:

```java
@Transactional(readOnly = true)
public ExampleResponse findById(Long id) {

    Example example =
        exampleRepository.findById(id)
            .orElseThrow();

    return ExampleMapper.toResponse(example);
}
```

Required import:

```java
import org.springframework.transaction.annotation.Transactional;
```

The repository query should load
the relationships required by the mapper.

Fetch joins and entity graphs can help
avoid unnecessary database queries.

Do not enable Open Session in View
only to hide incorrect fetch strategies.

## 39. Jackson JSON annotations

Jackson supports annotations that
control JSON serialization and
deserialization.

| Annotation | Purpose |
|------------|---------|
| @JsonProperty | Defines a JSON property name or access mode |
| @JsonIgnore | Excludes a property |
| @JsonInclude | Controls property inclusion |
| @JsonFormat | Controls value formatting |
| @JsonAlias | Accepts alternative input names |
| @JsonIgnoreProperties | Configures ignored properties |

Use annotations only when required
by the API contract.

### 39.1. Custom JSON property name

```java
import com.fasterxml.jackson.annotation.JsonProperty;

public record ExampleResponse(

    Long id,

    @JsonProperty("displayName")
    String name

) {
}
```

Expected JSON:

```json
{
    "id": 1,
    "displayName": "Example name"
}
```

### 39.2. Excluding null properties

```java
import com.fasterxml.jackson.annotation.JsonInclude;

@JsonInclude(JsonInclude.Include.NON_NULL)
public record ExampleResponse(

    Long id,

    String name,

    String description

) {
}
```

If description is null:

```json
{
    "id": 1,
    "name": "Example name"
}
```

Null handling must remain consistent
across the API.

## 40. Sensitive data protection

Response DTOs must never expose
unnecessary sensitive information.

Examples:

- Plaintext passwords.
- Password hashes.
- Private cryptographic keys.
- Internal authentication secrets.
- Password reset secrets.
- Unnecessary personal information.

Authentication endpoints may return
tokens specifically intended for
the authenticated client.

Such tokens must not be included
in unrelated API responses.

Example of a fictional request:

```java
public record AccountCreateRequest(

    String email,

    String password

) {
}
```

Corresponding response:

```java
public record AccountResponse(

    Long id,

    String email

) {
}
```

These simplified examples do not define
the actual IntraVerse authentication module.

A request DTO containing a password
must not be logged directly.

Java records automatically generate
toString(), which can expose their
component values in logs.

DTOs containing sensitive data require
appropriate logging and redaction rules.

## 41. Mass assignment prevention

Clients should not be able to modify
internal entity attributes by submitting
additional JSON properties.

Avoid directly binding request bodies
to persistence entities.

Incorrect approach:

```java
public void create(
    @RequestBody Example example
) {
    exampleRepository.save(example);
}
```

Preferred approach:

```java
public void create(
    @Valid
    @RequestBody
    ExampleCreateRequest request
) {
    exampleService.create(request);
}
```

Explicit mapping ensures that only
approved request attributes are applied.

DTOs do not replace authorization checks.

The service must still verify that
the authenticated user is allowed
to perform the requested operation.

## 42. Mapping libraries

Several approaches are available
for DTO mapping.

| Approach | Description |
|----------|-------------|
| Manual mapping | Explicit Java code |
| MapStruct | Compile-time generated mapping |
| ModelMapper | Runtime object mapping |

Manual mapping is suitable for
simple CRUD modules.

Advantages:

- No additional dependency.
- Explicit attribute selection.
- Easy debugging.
- Easy understanding.
- Greater control over sensitive data.

MapStruct may be useful for larger
applications with repetitive mappings.

No external mapping library should
be introduced without team agreement.

## 43. DTO validation testing

Validation rules can be tested
without starting the entire application.

Example test:

```java
package com.intraverse.backend.dto.example;

import jakarta.validation.Validation;
import jakarta.validation.Validator;
import jakarta.validation.ValidatorFactory;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.junit.jupiter.api.Assertions.assertFalse;

class ExampleCreateRequestTest {

    @Test
    void shouldAcceptValidRequest() {

        try (
            ValidatorFactory factory =
                Validation.buildDefaultValidatorFactory()
        ) {

            Validator validator =
                factory.getValidator();

            ExampleCreateRequest request =
                new ExampleCreateRequest(
                    "Example name",
                    "Example description"
                );

            assertTrue(
                validator.validate(request).isEmpty()
            );
        }
    }

    @Test
    void shouldRejectBlankName() {

        try (
            ValidatorFactory factory =
                Validation.buildDefaultValidatorFactory()
        ) {

            Validator validator =
                factory.getValidator();

            ExampleCreateRequest request =
                new ExampleCreateRequest(
                    "",
                    "Example description"
                );

            assertFalse(
                validator.validate(request).isEmpty()
            );
        }
    }
}
```

DTO validation tests should verify:

- Valid requests.
- Missing required attributes.
- Empty strings.
- Whitespace-only strings.
- Minimum and maximum lengths.
- Invalid numeric values.
- Invalid date values.
- Nested validation.
- Cross-field validation.

## 44. Mapper testing

Example test:

```java
@Test
void shouldMapEntityToResponse() {

    Example example = new Example(
        "Example name",
        "Example description"
    );

    ExampleResponse response =
        ExampleMapper.toResponse(example);

    assertEquals(
        "Example name",
        response.name()
    );

    assertEquals(
        "Example description",
        response.description()
    );
}
```

Required import:

```java
import static org.junit.jupiter.api.Assertions.assertEquals;
```

Mapper tests should verify that:

- Expected attributes are transferred.
- Nested data is mapped correctly.
- Null values are handled correctly.
- Sensitive information is not exposed.
- Server-managed attributes are not
  overwritten by request mapping.

## 45. Development workflow

1. Identify the endpoint requirements.
2. Identify accepted input attributes.
3. Identify exposed output attributes.
4. Create the request DTO.
5. Add validation constraints.
6. Create the response DTO.
7. Define relationship representations.
8. Implement entity mapping.
9. Add DTO validation tests.
10. Add mapper tests.
11. Integrate DTOs into the service.
12. Enable controller validation.
13. Verify the JSON contract.
14. Execute tests.
15. Commit the changes.

## 46. Best practices

- Separate request and response DTOs.
- Prefer records for simple data structures.
- Keep DTOs independent of JPA entities.
- Validate incoming request data.
- Match validation rules to database constraints.
- Do not expose persistence entities directly.
- Do not expose sensitive information.
- Avoid logging sensitive request DTOs.
- Use explicit mapping.
- Keep business rules in services.
- Keep authorization checks in appropriate layers.
- Use dedicated summary responses when necessary.
- Avoid unnecessary nested data.
- Map lazy relationships inside transactions.
- Maintain consistent naming conventions.
- Coordinate API contracts with frontend developers.
- Test validation and mapping.
- Do not introduce dependencies without agreement.

## 47. Symfony equivalents

Symfony supports DTOs through standard
PHP classes, readonly classes,
the Serializer and Validator components.

### 47.1. Symfony request DTO

```php
<?php

namespace App\Dto;

use Symfony\Component\Validator\Constraints as Assert;

final readonly class ExampleCreateRequest
{
    public function __construct(

        #[Assert\NotBlank]
        #[Assert\Length(max: 100)]
        public string $name,

        #[Assert\Length(max: 500)]
        public ?string $description = null,

    ) {
    }
}
```

### 47.2. Spring Boot equivalent

```java
package com.intraverse.backend.dto.example;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record ExampleCreateRequest(

    @NotBlank
    @Size(max = 100)
    String name,

    @Size(max = 500)
    String description

) {
}
```

### 47.3. Symfony response DTO

```php
<?php

namespace App\Dto;

final readonly class ExampleResponse
{
    public function __construct(

        public int $id,

        public string $name,

    ) {
    }
}
```

### 47.4. Java response DTO

```java
public record ExampleResponse(

    Long id,

    String name

) {
}
```

### 47.5. Validation comparison

| Spring Boot / Jakarta | Symfony |
|-----------------------|---------|
| @NotNull | #[Assert\NotNull] |
| @NotBlank | #[Assert\NotBlank] |
| @Size | #[Assert\Length] or #[Assert\Count] |
| @Email | #[Assert\Email] |
| @Pattern | #[Assert\Regex] |
| @Positive | #[Assert\Positive] |
| @Min / @Max | #[Assert\Range] |
| @Valid | #[Assert\Valid] for nested validation |
| Validator | ValidatorInterface |

The exact behavior of equivalent
constraints may differ.

### 47.6. Controller request mapping

Symfony:

```php
#[Route('/examples', methods: ['POST'])]
public function create(
    #[MapRequestPayload]
    ExampleCreateRequest $request
): JsonResponse {

    $response = $this->exampleService
        ->create($request);

    return $this->json(
        $response,
        201
    );
}
```

Spring Boot:

```java
@PostMapping
public ResponseEntity<ExampleResponse> create(

    @Valid
    @RequestBody
    ExampleCreateRequest request

) {

    ExampleResponse response =
        exampleService.create(request);

    return ResponseEntity
        .status(HttpStatus.CREATED)
        .body(response);
}
```

Symfony MapRequestPayload performs
request mapping and validation.

Spring MVC combines @RequestBody
and @Valid for similar purposes.

Default error status codes and error
formats may differ between frameworks.

### 47.7. Framework comparison

| Spring Boot | Symfony |
|-------------|---------|
| dto/ | src/Dto/ |
| Java record | PHP readonly class |
| Jackson | Symfony Serializer |
| Jakarta Bean Validation | Symfony Validator |
| @RequestBody + @Valid | #[MapRequestPayload] |
| Manual mapper | Manual mapper |
| MapStruct | ObjectMapper component or mapping libraries |
| List<T> | array |
| ResponseEntity<T> | JsonResponse |

## 48. C++ equivalents

C++ does not provide a standard
DTO framework equivalent to
Spring Boot.

DTOs can be implemented using
structures or classes.

### 48.1. Request DTO

```cpp
#include <optional>
#include <string>

struct ExampleCreateRequest {

    std::string name;

    std::optional<std::string> description;

};
```

### 48.2. Response DTO

```cpp
#include <cstdint>
#include <string>

struct ExampleResponse {

    std::int64_t id;

    std::string name;

};
```

### 48.3. Creating a DTO

```cpp
ExampleResponse response{
    1,
    "Example name"
};
```

### 48.4. Accessing attributes

```cpp
response.id;

response.name;
```

Unlike Java records, these structures
are mutable by default.

### 48.5. Manual validation

```cpp
#include <stdexcept>

void validate(
    const ExampleCreateRequest& request
) {

    if (
        request.name.find_first_not_of(
            " \t\r\n"
        ) == std::string::npos
    ) {
        throw std::invalid_argument(
            "Name is required"
        );
    }

    if (request.name.size() > 100) {
        throw std::invalid_argument(
            "Name is too long"
        );
    }

    if (
        request.description.has_value()
        && request.description->size() > 500
    ) {
        throw std::invalid_argument(
            "Description is too long"
        );
    }
}
```

This is a simplified validation example.

std::string::size() counts bytes,
not Unicode characters.

### 48.6. JSON serialization

External libraries can provide
JSON serialization support.

Examples:

- nlohmann/json.
- Boost.JSON.

Example using nlohmann/json:

```cpp
#include <nlohmann/json.hpp>

void to_json(
    nlohmann::json& json,
    const ExampleResponse& response
) {

    json = nlohmann::json{
        {"id", response.id},
        {"name", response.name}
    };
}
```

Usage:

```cpp
ExampleResponse response{
    1,
    "Example name"
};

nlohmann::json json = response;
```

### 48.7. Language comparison

| Java / Spring Boot | C++ |
|--------------------|-----|
| record | struct or class |
| String | std::string |
| Long | std::int64_t or optional equivalent |
| Optional<T> | std::optional<T> |
| List<T> | std::vector<T> |
| Jakarta Bean Validation | Manual validation or external library |
| Jackson | nlohmann/json or Boost.JSON |
| Mapper class | Mapping functions or classes |
| Spring MVC | External HTTP framework |

C++ DTO implementations depend on
the selected libraries and architecture.

## 49. Official documentation

- [Java Records](https://docs.oracle.com/en/java/javase/25/language/records.html)
- [Jakarta Bean Validation](https://jakarta.ee/specifications/validation/)
- [Hibernate Validator](https://hibernate.org/validator/documentation/)
- [Spring MVC Validation](https://docs.spring.io/spring-framework/reference/web/webmvc/mvc-controller/ann-validation.html)
- [Spring MVC RequestBody](https://docs.spring.io/spring-framework/reference/web/webmvc/mvc-controller/ann-methods/requestbody.html)
- [Jackson](https://github.com/FasterXML/jackson)
- [Spring Data JPA](https://docs.spring.io/spring-data/jpa/reference/)
- [MapStruct](https://mapstruct.org/documentation/)
- [Symfony Validator](https://symfony.com/doc/current/validation.html)
- [Symfony Serializer](https://symfony.com/doc/current/serializer.html)
- [Symfony Controller](https://symfony.com/doc/current/controller.html)
- [C++ Reference](https://en.cppreference.com/)
- [nlohmann/json](https://json.nlohmann.me/)
- [Boost.JSON](https://www.boost.org/libs/json/)
