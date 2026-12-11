
# Global Exception Handling & API Errors

## 1. Overview

This directory contains the exception handling
components of the IntraVerse backend.

Its purpose is to centralize application errors
and provide consistent HTTP error responses
to the frontend.

The project uses:

- Java 25.
- Spring Boot.
- Spring Web MVC.
- Spring Security.
- Jakarta Bean Validation.
- Spring Data JPA.
- PostgreSQL.

The examples in this guide use a fictional
Example module.

The final exception architecture and error
response contract must be coordinated with
the development team and the functional
error management documentation.

## 2. Responsibilities

The exception package is responsible for:

- Defining custom application exceptions.
- Defining business exceptions.
- Handling application exceptions.
- Mapping exceptions to HTTP status codes.
- Structuring HTTP error responses.
- Handling request validation errors.
- Handling database integrity errors.
- Preventing sensitive information exposure.
- Providing consistent error messages.

This package should not be responsible for:

- Implementing business operations.
- Executing database queries.
- Authenticating users.
- Defining access permissions.
- Implementing CRUD operations.
- Managing database migrations.

Authentication and authorization errors
may require dedicated Spring Security handlers.

## 3. Maven dependencies

No additional dependency is required
for basic Java exception handling.

The following dependencies are already
declared in the project pom.xml.

### 3.1. Spring Web MVC

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webmvc</artifactId>
</dependency>
```

Provides:

- HttpStatus.
- HttpStatusCode.
- ResponseEntity.
- ProblemDetail.
- ErrorResponse.
- ResponseStatusException.
- ExceptionHandler.
- RestControllerAdvice.
- ResponseEntityExceptionHandler.

### 3.2. Validation

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

Provides Jakarta Bean Validation
and Spring validation integration.

### 3.3. Spring Data JPA

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>
```

Provides persistence-related
exception translation.

### 3.4. Spring Security

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-security</artifactId>
</dependency>
```

Provides authentication and
authorization exception handling.

## 4. Directory organization

A possible simple organization:

```text
exception/
├── README.md
├── GlobalExceptionHandler.java
├── ResourceNotFoundException.java
├── ResourceAlreadyExistsException.java
└── BusinessRuleException.java
```

For larger applications:

```text
exception/
├── README.md
├── handler/
│   └── GlobalExceptionHandler.java
├── business/
│   └── BusinessRuleException.java
├── resource/
│   ├── ResourceNotFoundException.java
│   └── ResourceAlreadyExistsException.java
└── validation/
    └── InvalidOperationException.java
```

Optional shared components:

```text
enums/
└── ErrorCode.java

dto/
└── error/
    ├── ApiErrorResponse.java
    └── FieldErrorResponse.java
```

These structures are proposals.

Do not create all these classes automatically.

The final organization depends on
the agreed exception handling strategy.

## 5. Naming conventions

| Element | Convention | Example |
|---------|------------|---------|
| Exception class | PascalCase + Exception | ResourceNotFoundException |
| Handler class | PascalCase + Handler | GlobalExceptionHandler |
| Handler method | camelCase | handleResourceNotFound |
| Error enum | PascalCase | ErrorCode |
| Enum constant | UPPER_SNAKE_CASE | RESOURCE_NOT_FOUND |
| Package | lowercase | exception.resource |

Exception names should describe
the reason for the failure.

## 6. Java exception hierarchy

Java exceptions belong to the
Throwable hierarchy.

```text
Throwable
├── Error
└── Exception
    ├── Checked exceptions
    │   ├── IOException
    │   └── SQLException
    └── RuntimeException
        ├── IllegalArgumentException
        ├── IllegalStateException
        ├── NullPointerException
        └── Custom runtime exceptions
```

### 6.1. Checked exceptions

Checked exceptions must normally
be caught or declared.

Example:

```java
import java.io.IOException;

public void readFile() throws IOException {

    // File operation.
}
```

### 6.2. Unchecked exceptions

RuntimeException and its subclasses
are unchecked exceptions.

They do not require a throws
declaration.

```java
throw new IllegalArgumentException(
    "Invalid identifier"
);
```

Custom business exceptions commonly
extend RuntimeException.

### 6.3. Java Error

Error represents serious JVM
or runtime failures.

Examples:

- OutOfMemoryError.
- StackOverflowError.

Do not normally catch Throwable
or Error in application handlers.

## 7. throw and throws

### 7.1. throw

The throw keyword raises an exception.

```java
throw new IllegalArgumentException(
    "Invalid value"
);
```

### 7.2. throws

The throws keyword declares that
a method may propagate an exception.

```java
public void readFile() throws IOException {

    // File operation.
}
```

### 7.3. Difference

| Keyword | Purpose |
|---------|---------|
| throw | Raises an exception |
| throws | Declares possible exceptions |

## 8. Try, catch and finally

Java provides local exception handling.

```java
try {

    int value = Integer.parseInt("abc");

} catch (NumberFormatException exception) {

    System.out.println(
        exception.getMessage()
    );

} finally {

    System.out.println(
        "Operation completed"
    );
}
```

- try contains the attempted operation.
- catch handles a matching exception.
- finally normally executes after the operation.

Use local exception handling when
the application can recover from
a failure or add useful context.

Do not repeat HTTP error handling
in every controller.

## 9. Creating a custom exception

File: `exception/ResourceNotFoundException.java`

```java
package com.intraverse.backend.exception;

public class ResourceNotFoundException
        extends RuntimeException {

    public ResourceNotFoundException(
        String message
    ) {
        super(message);
    }
}
```

### 9.1. extends RuntimeException

```java
extends RuntimeException
```

Defines an unchecked application
exception.

### 9.2. Constructor

```java
public ResourceNotFoundException(
    String message
)
```

Receives the error message.

### 9.3. super

```java
super(message);
```

Passes the message to the
parent exception class.

The message can later be retrieved:

```java
exception.getMessage();
```

## 10. Preserving an exception cause

Exceptions may wrap another exception.

```java
public class ExternalServiceException
        extends RuntimeException {

    public ExternalServiceException(
        String message,
        Throwable cause
    ) {
        super(message, cause);
    }
}
```

Example:

```java
try {

    // External operation.

} catch (IOException exception) {

    throw new ExternalServiceException(
        "External operation failed",
        exception
    );
}
```

Preserving the cause helps
with internal debugging.

Do not expose the original exception
cause directly to the frontend.

## 11. Common application exceptions

### 11.1. ResourceNotFoundException

Used when a requested resource
does not exist.

```java
throw new ResourceNotFoundException(
    "Example not found"
);
```

Typical HTTP status:

```java
HttpStatus.NOT_FOUND
```

### 11.2. ResourceAlreadyExistsException

Used when a resource conflicts
with an existing resource.

```java
package com.intraverse.backend.exception;

public class ResourceAlreadyExistsException
        extends RuntimeException {

    public ResourceAlreadyExistsException(
        String message
    ) {
        super(message);
    }
}
```

Typical HTTP status:

```java
HttpStatus.CONFLICT
```

### 11.3. BusinessRuleException

Used when an operation violates
an application business rule.

```java
package com.intraverse.backend.exception;

public class BusinessRuleException
        extends RuntimeException {

    public BusinessRuleException(
        String message
    ) {
        super(message);
    }
}
```

The HTTP status depends on the
nature of the business rule.

Possible statuses include:

```java
HttpStatus.BAD_REQUEST
HttpStatus.CONFLICT
HttpStatus.UNPROCESSABLE_CONTENT
```

Do not automatically assign the same
status to every business exception.

## 12. HttpStatus enumeration

Spring provides a native enumeration
for standard HTTP status codes.

Required import:

```java
import org.springframework.http.HttpStatus;
```

Do not create a duplicate enumeration
for standard HTTP status codes.

### 12.1. Informational responses

| Code | HttpStatus |
|------|------------|
| 100 | CONTINUE |
| 101 | SWITCHING_PROTOCOLS |
| 103 | EARLY_HINTS |

### 12.2. Successful responses

| Code | HttpStatus |
|------|------------|
| 200 | OK |
| 201 | CREATED |
| 202 | ACCEPTED |
| 204 | NO_CONTENT |
| 206 | PARTIAL_CONTENT |

### 12.3. Redirection responses

| Code | HttpStatus |
|------|------------|
| 301 | MOVED_PERMANENTLY |
| 302 | FOUND |
| 303 | SEE_OTHER |
| 304 | NOT_MODIFIED |
| 307 | TEMPORARY_REDIRECT |
| 308 | PERMANENT_REDIRECT |

### 12.4. Client errors

| Code | HttpStatus |
|------|------------|
| 400 | BAD_REQUEST |
| 401 | UNAUTHORIZED |
| 403 | FORBIDDEN |
| 404 | NOT_FOUND |
| 405 | METHOD_NOT_ALLOWED |
| 406 | NOT_ACCEPTABLE |
| 408 | REQUEST_TIMEOUT |
| 409 | CONFLICT |
| 410 | GONE |
| 412 | PRECONDITION_FAILED |
| 413 | CONTENT_TOO_LARGE |
| 414 | URI_TOO_LONG |
| 415 | UNSUPPORTED_MEDIA_TYPE |
| 422 | UNPROCESSABLE_CONTENT |
| 429 | TOO_MANY_REQUESTS |

Some older Spring versions use
PAYLOAD_TOO_LARGE for HTTP 413
and UNPROCESSABLE_ENTITY for HTTP 422.

### 12.5. Server errors

| Code | HttpStatus |
|------|------------|
| 500 | INTERNAL_SERVER_ERROR |
| 501 | NOT_IMPLEMENTED |
| 502 | BAD_GATEWAY |
| 503 | SERVICE_UNAVAILABLE |
| 504 | GATEWAY_TIMEOUT |

### 12.6. Retrieving status information

```java
HttpStatus status = HttpStatus.NOT_FOUND;

int code = status.value();

String name = status.name();

String reason = status.getReasonPhrase();
```

Results:

```text
code   = 404
name   = NOT_FOUND
reason = Not Found
```

### 12.7. Checking status categories

```java
status.is1xxInformational();
status.is2xxSuccessful();
status.is3xxRedirection();
status.is4xxClientError();
status.is5xxServerError();
status.isError();
```

### 12.8. Converting numeric codes

```java
HttpStatus status = HttpStatus.valueOf(404);
```

For an unknown status code:

```java
HttpStatus status = HttpStatus.resolve(404);
```

valueOf throws an IllegalArgumentException
when the code is not recognized.

resolve returns null when the
code is not recognized.

## 13. HttpStatusCode

Spring also provides the
HttpStatusCode interface.

```java
import org.springframework.http.HttpStatusCode;
```

HttpStatus implements HttpStatusCode.

Example:

```java
HttpStatusCode status =
    HttpStatus.NOT_FOUND;

int code = status.value();
```

HttpStatusCode can also represent
three-digit status codes that are
not declared in the HttpStatus enum.

```java
HttpStatusCode status =
    HttpStatusCode.valueOf(499);
```

Prefer HttpStatus for standard
HTTP status constants.

## 14. Choosing the appropriate HTTP status

| Situation | HTTP status |
|-----------|-------------|
| Invalid JSON | 400 BAD_REQUEST |
| Invalid request parameters | 400 BAD_REQUEST |
| Invalid request DTO | 400 BAD_REQUEST |
| Missing authentication | 401 UNAUTHORIZED |
| Invalid or expired token | 401 UNAUTHORIZED |
| Insufficient permissions | 403 FORBIDDEN |
| Resource does not exist | 404 NOT_FOUND |
| Unsupported HTTP method | 405 METHOD_NOT_ALLOWED |
| Duplicate resource | 409 CONFLICT |
| Conflicting resource state | 409 CONFLICT |
| Unsupported content type | 415 UNSUPPORTED_MEDIA_TYPE |
| Unprocessable instructions | 422 UNPROCESSABLE_CONTENT |
| Request rate exceeded | 429 TOO_MANY_REQUESTS |
| Unexpected application failure | 500 INTERNAL_SERVER_ERROR |
| Temporary service failure | 503 SERVICE_UNAVAILABLE |

The final mapping must follow
the approved functional requirements.

## 15. Exceptions in repositories

Repositories are responsible
for persistence operations.

Example:

```java
Optional<Example> example =
    exampleRepository.findById(id);
```

A missing resource normally
produces Optional.empty().

The repository does not need
to decide which HTTP status
should be returned.

The service interprets the result
according to the business operation.

## 16. Exceptions in services

Services are responsible for
business validation.

### 16.1. Resource existence

```java
public ExampleResponse findById(Long id) {

    Example example = exampleRepository
        .findById(id)
        .orElseThrow(() ->
            new ResourceNotFoundException(
                "Example not found"
            )
        );

    return ExampleMapper.toResponse(example);
}
```

### 16.2. Duplicate resource

```java
if (
    exampleRepository.existsByName(
        request.name()
    )
) {

    throw new ResourceAlreadyExistsException(
        "Example name already exists"
    );
}
```

This example assumes that
existsByName is declared
in the repository.

A database unique constraint
is still required to prevent
concurrent duplicate insertions.

### 16.3. Business rules

```java
if (!operationAllowed) {

    throw new BusinessRuleException(
        "Operation is not allowed"
    );
}
```

The operationAllowed variable
represents a fictional business rule.

## 17. Exceptions in controllers

Controllers should delegate
business operations to services.

```java
@GetMapping("/{id}")
public ResponseEntity<ExampleResponse> findById(
    @PathVariable("id") Long id
) {

    return ResponseEntity.ok(
        exampleService.findById(id)
    );
}
```

If the service throws an exception,
Spring MVC can forward it to an
appropriate exception handler.

Avoid duplicating the same
try/catch blocks in every controller.

## 18. ResponseStatus annotation

Spring provides the ResponseStatus
annotation.

Required imports:

```java
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.ResponseStatus;
```

Example:

```java
@ResponseStatus(HttpStatus.NOT_FOUND)
public class ResourceNotFoundException
        extends RuntimeException {

    public ResourceNotFoundException(
        String message
    ) {
        super(message);
    }
}
```

Spring can translate this exception
into an HTTP 404 response.

Advantages:

- Simple implementation.
- Direct HTTP status mapping.

Limitations:

- Couples the exception to HTTP.
- Provides less control over the response.
- Does not by itself define a shared
  JSON error contract.

For centralized handling, prefer
mapping business exceptions inside
the global exception handler.

## 19. ResponseStatusException

Spring provides a built-in
HTTP-oriented exception.

Required import:

```java
import org.springframework.web.server.ResponseStatusException;
```

Example:

```java
throw new ResponseStatusException(
    HttpStatus.NOT_FOUND,
    "Example not found"
);
```

Other examples:

```java
throw new ResponseStatusException(
    HttpStatus.BAD_REQUEST,
    "Invalid request"
);
```

```java
throw new ResponseStatusException(
    HttpStatus.CONFLICT,
    "Resource already exists"
);
```

ResponseStatusException is useful
for HTTP-oriented application logic.

However, using custom business
exceptions keeps services independent
from the HTTP transport layer.

The final strategy must be
consistent across modules.

## 20. RestControllerAdvice

Spring provides centralized
exception handling through:

```java
@RestControllerAdvice
```

Required import:

```java
import org.springframework.web.bind.annotation.RestControllerAdvice;
```

Example:

```java
package com.intraverse.backend.exception;

import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class GlobalExceptionHandler {

}
```

RestControllerAdvice combines
ControllerAdvice and ResponseBody
behavior.

It allows shared exception handling
for REST controllers.

## 21. ExceptionHandler annotation

Required import:

```java
import org.springframework.web.bind.annotation.ExceptionHandler;
```

Example:

```java
@ExceptionHandler(
    ResourceNotFoundException.class
)
```

This annotation identifies the
exception handled by the method.

A handler may receive the exception
as a method parameter.

```java
@ExceptionHandler(
    ResourceNotFoundException.class
)
public ResponseEntity<String> handleNotFound(
    ResourceNotFoundException exception
) {

    return ResponseEntity
        .status(HttpStatus.NOT_FOUND)
        .body(exception.getMessage());
}
```

This is a minimal educational example.

A structured JSON response is
preferable for a REST API.

## 22. Error response strategies

Two possible strategies are:

1. A custom error response DTO.
2. Spring's native ProblemDetail.

Both can provide structured
JSON error responses.

The project should select one
consistent public error contract.

Do not introduce multiple incompatible
error response formats.

## 23. Custom error response DTO

File: `dto/error/ApiErrorResponse.java`

```java
package com.intraverse.backend.dto.error;

import java.time.Instant;

public record ApiErrorResponse(

    Instant timestamp,

    int status,

    String error,

    String message,

    String path

) {
}
```

Example JSON:

```json
{
    "timestamp": "2026-12-11T14:00:00Z",
    "status": 404,
    "error": "Not Found",
    "message": "Example not found",
    "path": "/api/examples/99"
}
```

Example handler:

```java
@ExceptionHandler(
    ResourceNotFoundException.class
)
public ResponseEntity<ApiErrorResponse> handleNotFound(

    ResourceNotFoundException exception,

    HttpServletRequest request

) {

    HttpStatus status =
        HttpStatus.NOT_FOUND;

    ApiErrorResponse response =
        new ApiErrorResponse(
            Instant.now(),
            status.value(),
            status.getReasonPhrase(),
            exception.getMessage(),
            request.getRequestURI()
        );

    return ResponseEntity
        .status(status)
        .body(response);
}
```

Required imports:

```java
import java.time.Instant;

import jakarta.servlet.http.HttpServletRequest;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
```

This is an alternative to ProblemDetail.

It is not a mandatory project DTO.

## 24. ProblemDetail

Spring provides native support
for Problem Details for HTTP APIs.

The current standard is RFC 9457.

Required import:

```java
import org.springframework.http.ProblemDetail;
```

Example:

```java
ProblemDetail problem =
    ProblemDetail.forStatus(
        HttpStatus.NOT_FOUND
    );
```

Adding a description:

```java
ProblemDetail problem =
    ProblemDetail.forStatusAndDetail(
        HttpStatus.NOT_FOUND,
        "Example not found"
    );
```

### 24.1. Standard properties

| Property | Purpose |
|----------|---------|
| type | URI identifying the problem type |
| title | Short human-readable summary |
| status | HTTP status code |
| detail | Explanation of this occurrence |
| instance | URI identifying this occurrence |

### 24.2. Example response

```json
{
    "type": "about:blank",
    "title": "Not Found",
    "status": 404,
    "detail": "Example not found",
    "instance": "/api/examples/99"
}
```

Typical content type:

```http
Content-Type: application/problem+json
```

Spring MVC can populate the instance
property from the request path.

### 24.3. Custom properties

ProblemDetail supports additional
application-specific properties.

```java
problem.setProperty(
    "code",
    "RESOURCE_NOT_FOUND"
);
```

```java
problem.setProperty(
    "timestamp",
    Instant.now()
);
```

Example:

```json
{
    "type": "about:blank",
    "title": "Not Found",
    "status": 404,
    "detail": "Example not found",
    "instance": "/api/examples/99",
    "code": "RESOURCE_NOT_FOUND",
    "timestamp": "2026-12-11T14:00:00Z"
}
```

Custom properties must follow
the agreed API contract.

## 25. Application-specific error codes

HTTP status codes describe
the HTTP outcome.

Application error codes identify
a specific business failure.

For example, multiple errors
may use HTTP 409:

```text
RESOURCE_ALREADY_EXISTS
RESOURCE_STATE_CONFLICT
OPERATION_ALREADY_COMPLETED
```

These are fictional error codes.

An optional enumeration may
centralize these identifiers.

File: `enums/ErrorCode.java`

```java
package com.intraverse.backend.enums;

public enum ErrorCode {

    RESOURCE_NOT_FOUND,

    RESOURCE_ALREADY_EXISTS,

    BUSINESS_RULE_VIOLATION,

    VALIDATION_FAILED,

    INTERNAL_ERROR

}
```

Usage:

```java
problem.setProperty(
    "code",
    ErrorCode.RESOURCE_NOT_FOUND.name()
);
```

Do not duplicate HttpStatus
inside this enumeration.

Application error codes should
be defined from the approved
functional error documentation.

See:

[Enums](../enums/README.md)

## 26. Global exception handler

The following example uses
ProblemDetail as the error format.

File: `exception/GlobalExceptionHandler.java`

```java
package com.intraverse.backend.exception;

import org.springframework.http.HttpStatus;
import org.springframework.http.ProblemDetail;

import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(
        ResourceNotFoundException.class
    )
    public ProblemDetail handleNotFound(
        ResourceNotFoundException exception
    ) {

        return ProblemDetail
            .forStatusAndDetail(
                HttpStatus.NOT_FOUND,
                exception.getMessage()
            );
    }

    @ExceptionHandler(
        ResourceAlreadyExistsException.class
    )
    public ProblemDetail handleConflict(
        ResourceAlreadyExistsException exception
    ) {

        return ProblemDetail
            .forStatusAndDetail(
                HttpStatus.CONFLICT,
                exception.getMessage()
            );
    }
}
```

The exception classes do not
need HTTP-specific annotations.

The handler defines the mapping
between exceptions and HTTP statuses.

Exception messages returned to clients
must be safe for public exposure.

## 27. ResponseEntity with ProblemDetail

A handler can also return
ResponseEntity<ProblemDetail>.

```java
@ExceptionHandler(
    ResourceNotFoundException.class
)
public ResponseEntity<ProblemDetail> handleNotFound(
    ResourceNotFoundException exception
) {

    ProblemDetail problem =
        ProblemDetail.forStatusAndDetail(
            HttpStatus.NOT_FOUND,
            exception.getMessage()
        );

    return ResponseEntity
        .status(HttpStatus.NOT_FOUND)
        .body(problem);
}
```

ResponseEntity provides additional
control over response headers.

When no additional control is
required, returning ProblemDetail
directly is sufficient.

Keep the HTTP response status
consistent with the problem status.

## 28. Request validation errors

DTO validation is triggered
through the Valid annotation.

```java
@PostMapping
public ResponseEntity<ExampleResponse> create(

    @Valid @RequestBody
    ExampleCreateRequest request

) {

    return ResponseEntity
        .status(HttpStatus.CREATED)
        .body(
            exampleService.create(request)
        );
}
```

Example DTO:

```java
public record ExampleCreateRequest(

    @NotBlank
    @Size(max = 100)
    String name,

    @Size(max = 500)
    String description

) {
}
```

Invalid input may produce
MethodArgumentNotValidException.

## 29. Field validation errors

An optional DTO can describe
individual field errors.

File: `dto/error/FieldErrorResponse.java`

```java
package com.intraverse.backend.dto.error;

public record FieldErrorResponse(

    String field,

    String message

) {
}
```

Example response:

```json
{
    "title": "Validation failed",
    "status": 400,
    "detail": "One or more fields are invalid",
    "errors": [
        {
            "field": "name",
            "message": "must not be blank"
        }
    ]
}
```

Avoid returning rejected values
when they may contain passwords,
tokens or personal information.

## 30. Handling DTO validation errors

Required imports:

```java
import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.http.ProblemDetail;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;

import com.intraverse.backend.dto.error.FieldErrorResponse;
```

Example handler:

```java
@ExceptionHandler(
    MethodArgumentNotValidException.class
)
public ProblemDetail handleValidation(
    MethodArgumentNotValidException exception
) {

    List<FieldErrorResponse> errors =
        exception
            .getBindingResult()
            .getFieldErrors()
            .stream()
            .map(error ->
                new FieldErrorResponse(
                    error.getField(),
                    error.getDefaultMessage()
                )
            )
            .toList();

    ProblemDetail problem =
        ProblemDetail.forStatusAndDetail(
            HttpStatus.BAD_REQUEST,
            "One or more fields are invalid"
        );

    problem.setTitle(
        "Validation failed"
    );

    problem.setProperty(
        "errors",
        errors
    );

    return problem;
}
```

This example handles field-level
DTO validation errors.

Object-level validation errors
may require additional handling.

## 31. Other validation exceptions

Depending on the validation
mechanism, Spring may produce:

| Exception | Typical origin |
|-----------|----------------|
| MethodArgumentNotValidException | Request DTO validation |
| HandlerMethodValidationException | MVC method validation |
| ConstraintViolationException | Jakarta method or entity validation |
| MethodArgumentTypeMismatchException | Invalid parameter conversion |
| MissingServletRequestParameterException | Missing query parameter |

Do not assume that every validation
exception represents invalid client input.

For example, an invalid server-generated
return value may indicate a server error.

## 32. Invalid JSON requests

Malformed JSON may produce:

```java
HttpMessageNotReadableException
```

Required import:

```java
import org.springframework.http.converter.HttpMessageNotReadableException;
```

Example handler:

```java
@ExceptionHandler(
    HttpMessageNotReadableException.class
)
public ProblemDetail handleInvalidJson(
    HttpMessageNotReadableException exception
) {

    return ProblemDetail
        .forStatusAndDetail(
            HttpStatus.BAD_REQUEST,
            "Invalid request body"
        );
}
```

Do not expose raw parser messages.

They may reveal internal Java
class names or sensitive values.

## 33. Invalid path or query parameters

Example invalid request:

```http
GET /api/examples/abc
```

The controller expects a Long:

```java
@PathVariable("id") Long id
```

Spring may throw:

```java
MethodArgumentTypeMismatchException
```

Required import:

```java
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
```

Example:

```java
@ExceptionHandler(
    MethodArgumentTypeMismatchException.class
)
public ProblemDetail handleTypeMismatch(
    MethodArgumentTypeMismatchException exception
) {

    return ProblemDetail
        .forStatusAndDetail(
            HttpStatus.BAD_REQUEST,
            "Invalid request parameter"
        );
}
```

## 34. Database integrity exceptions

PostgreSQL enforces database constraints.

Examples:

- NOT NULL.
- UNIQUE.
- PRIMARY KEY.
- FOREIGN KEY.
- CHECK.

Spring may translate database
constraint failures into:

```java
DataIntegrityViolationException
```

Required import:

```java
import org.springframework.dao.DataIntegrityViolationException;
```

A database integrity exception
does not always represent a conflict
caused by the client.

Known client-related conflicts
may be translated into HTTP 409.

Unexpected integrity failures
should normally be treated as
internal server errors.

Never return raw SQL errors
to the frontend.

## 35. PostgreSQL SQLSTATE codes

PostgreSQL provides standardized
SQLSTATE error codes.

| SQLSTATE | Meaning |
|----------|---------|
| 23502 | Not-null violation |
| 23503 | Foreign-key violation |
| 23505 | Unique violation |
| 23514 | Check violation |
| 23P01 | Exclusion violation |
| 40001 | Serialization failure |
| 40P01 | Deadlock detected |

These are database error codes.

They are not HTTP status codes.

They may help identify known
persistence errors internally.

Do not automatically expose
SQLSTATE values to API clients.

## 36. Database constraint example

Suppose the fictional Example table
contains a unique name constraint.

```sql
CREATE TABLE examples (

    id BIGINT GENERATED BY DEFAULT
        AS IDENTITY PRIMARY KEY,

    name VARCHAR(100) NOT NULL,

    CONSTRAINT uk_examples_name
        UNIQUE (name)

);
```

The service may first verify
whether the name already exists.

```java
if (
    exampleRepository.existsByName(
        request.name()
    )
) {

    throw new ResourceAlreadyExistsException(
        "Example name already exists"
    );
}
```

However, two concurrent requests
may both pass this check.

The database constraint remains
the final protection.

A known violation of uk_examples_name
may be translated into the same
business conflict response.

Other constraint violations must
be classified independently.

This SQL example is fictional
and is not an IntraVerse migration.

## 37. Transactions and exceptions

Spring provides transaction management.

```java
import org.springframework.transaction.annotation.Transactional;
```

Example:

```java
@Transactional
public ExampleResponse create(
    ExampleCreateRequest request
) {

    // Validate business rules.

    // Persist the entity.

    // Return the response DTO.
}
```

By default, Spring rolls back
transactions for RuntimeException
and Error.

Checked exceptions do not normally
trigger rollback by default.

Rollback behavior can be configured.

```java
@Transactional(
    rollbackFor = IOException.class
)
```

Avoid catching and silently ignoring
exceptions inside transactional methods.

Persistence failures may occur
during flush or transaction commit,
not only during repository.save().

## 38. ResponseEntityExceptionHandler

Spring provides a base class
for handling standard MVC exceptions.

Required import:

```java
import org.springframework.web.servlet.mvc.method.annotation.ResponseEntityExceptionHandler;
```

Example:

```java
@RestControllerAdvice
public class GlobalExceptionHandler
        extends ResponseEntityExceptionHandler {

    // Custom business exception handlers.
}
```

This class provides built-in handling
for many standard MVC exceptions.

It can be customized by overriding
its protected handler methods.

## 39. Customizing validation handling

When extending ResponseEntityExceptionHandler,
override the corresponding method
instead of declaring a competing
ExceptionHandler for the same exception.

Example:

```java
@Override
protected ResponseEntity<Object>
handleMethodArgumentNotValid(

    MethodArgumentNotValidException exception,

    HttpHeaders headers,

    HttpStatusCode status,

    WebRequest request

) {

    ProblemDetail problem =
        ProblemDetail.forStatusAndDetail(
            status,
            "One or more fields are invalid"
        );

    List<FieldErrorResponse> errors =
        exception
            .getBindingResult()
            .getFieldErrors()
            .stream()
            .map(error ->
                new FieldErrorResponse(
                    error.getField(),
                    error.getDefaultMessage()
                )
            )
            .toList();

    problem.setProperty(
        "errors",
        errors
    );

    return handleExceptionInternal(
        exception,
        problem,
        headers,
        status,
        request
    );
}
```

Additional imports:

```java
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatusCode;
import org.springframework.http.ResponseEntity;

import org.springframework.web.context.request.WebRequest;
```

Choose a consistent handler strategy.

Do not combine overlapping
exception mappings without
checking their resolution behavior.

## 40. Spring Boot Problem Details configuration

Spring Boot supports Problem Details
for standard MVC errors.

Possible application.properties setting:

```properties
spring.mvc.problemdetails.enabled=true
```

This can enable native Problem Details
handling for supported MVC exceptions.

Custom business exceptions still
require an appropriate mapping.

Security filter errors may require
separate configuration.

Review the project's existing
configuration before adding
or modifying this property.

## 41. Unexpected application errors

Unexpected exceptions should
not expose internal details.

Example public response:

```json
{
    "title": "Internal Server Error",
    "status": 500,
    "detail": "An unexpected error occurred"
}
```

An optional fallback handler:

```java
@ExceptionHandler(Exception.class)
public ProblemDetail handleUnexpected(
    Exception exception
) {

    logger.error(
        "Unexpected application error",
        exception
    );

    return ProblemDetail
        .forStatusAndDetail(
            HttpStatus.INTERNAL_SERVER_ERROR,
            "An unexpected error occurred"
        );
}
```

This example assumes that logger
has been declared.

A broad fallback handler must
not incorrectly convert known
MVC or security exceptions into
HTTP 500 responses.

Coordinate it with the standard
exception handling strategy.

## 42. Logging exceptions

Spring Boot normally provides
SLF4J logging infrastructure.

Required imports:

```java
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
```

Logger declaration:

```java
private static final Logger logger =
    LoggerFactory.getLogger(
        GlobalExceptionHandler.class
    );
```

Example:

```java
logger.error(
    "Unexpected application error",
    exception
);
```

### 42.1. Logging levels

| Level | Purpose |
|-------|---------|
| TRACE | Very detailed diagnostics |
| DEBUG | Development diagnostics |
| INFO | Normal application events |
| WARN | Potential problems |
| ERROR | Significant failures |

Expected client errors do not
normally require full stack traces.

Unexpected server errors should
be logged for investigation.

### 42.2. Sensitive information

Never intentionally log:

- Passwords.
- Authentication tokens.
- Authorization headers.
- Database credentials.
- Sensitive request bodies.
- Unnecessary personal information.

Logging configuration must also
prevent accidental exposure through
exception messages and stack traces.

## 43. Authentication errors

Authentication errors occur when
the application cannot establish
a valid user identity.

Examples:

- Missing authentication credentials.
- Invalid access token.
- Expired access token.

Typical HTTP status:

```java
HttpStatus.UNAUTHORIZED
```

HTTP 401 responses must include
an appropriate authentication challenge
when required by the authentication scheme.

Spring Security provides:

```java
AuthenticationEntryPoint
```

Required import:

```java
import org.springframework.security.web.AuthenticationEntryPoint;
```

Authentication failures occurring
in security filters are not normally
handled by RestControllerAdvice.

For OAuth2 resource servers,
preserve the appropriate Bearer
authentication challenge.

The implementation belongs to
the shared security strategy.

## 44. Authorization errors

Authorization errors occur when
an authenticated user does not
have sufficient permissions.

Typical HTTP status:

```java
HttpStatus.FORBIDDEN
```

Spring Security provides:

```java
AccessDeniedHandler
```

Required import:

```java
import org.springframework.security.web.access.AccessDeniedHandler;
```

The security module should define
how these failures are returned
to the frontend.

Some protected resources may use
HTTP 404 instead of HTTP 403 to
avoid disclosing their existence.

This behavior must follow
the approved security policy.

## 45. Security exception integration

Conceptual request flow:

```text
HTTP request
    |
    v
Spring Security filters
    |
    +-- Authentication failure
    |       -> AuthenticationEntryPoint
    |       -> HTTP 401
    |
    +-- Authorization failure
    |       -> AccessDeniedHandler
    |       -> HTTP 403
    |
    v
REST Controller
    |
    v
Service
    |
    +-- Business exception
    |       -> GlobalExceptionHandler
    |
    v
Repository
    |
    v
PostgreSQL
```

Method-level authorization may
also occur within application methods.

The exception handling strategy
must account for both filter-level
and method-level security.

See:

[Security and Authentication](../security/README.md)

## 46. Error message internationalization

Error messages may be translated
using Spring MessageSource.

Required import:

```java
import org.springframework.context.MessageSource;
```

Possible resource organization:

```text
src/main/resources/
├── messages.properties
├── messages_en.properties
└── messages_fr.properties
```

Example English message:

```properties
error.resource.not-found=Resource not found
```

Example French message:

```properties
error.resource.not-found=Ressource introuvable
```

The application may use
Accept-Language to select a locale.

Alternatively, the frontend may
translate stable application error codes.

The team should agree on
the internationalization strategy.

## 47. Frontend error contract

The frontend should receive
a consistent error structure.

Example TypeScript interface:

```typescript
interface ApiProblem {

    type?: string;

    title?: string;

    status?: number;

    detail?: string;

    instance?: string;

    code?: string;

    errors?: FieldError[];

}

interface FieldError {

    field: string;

    message: string;

}
```

The optional fields represent
possible Problem Details properties
and application extensions.

The final interface must match
the agreed backend contract.

## 48. Frontend error class

A TypeScript error class can
preserve the HTTP response status
and structured error information.

```typescript
export class ApiError extends Error {

    constructor(
        public readonly status: number,
        public readonly problem: ApiProblem
    ) {

        super(
            problem.detail ??
            problem.title ??
            `HTTP error ${status}`
        );

        this.name = "ApiError";
    }
}
```

This is an illustrative frontend
implementation.

## 49. Handling errors with fetch

```typescript
async function findExample(
    id: number
): Promise<ExampleResponse> {

    const response = await fetch(
        `/api/examples/${id}`
    );

    if (!response.ok) {

        const problem: ApiProblem =
            await response.json().catch(() => ({
                title: "Request failed",
                status: response.status
            }));

        throw new ApiError(
            response.status,
            problem
        );
    }

    return response.json();
}
```

fetch does not automatically reject
its promise for HTTP 400 or 500 responses.

The response.ok property must
be checked.

Network failures and invalid response
formats require separate handling.

Production code should validate
the received error structure.

## 50. Handling errors in the frontend

```typescript
try {

    const example = await findExample(99);

    console.log(example);

} catch (error) {

    if (error instanceof ApiError) {

        switch (error.status) {

            case 400:
                // Display request errors.
                break;

            case 401:
                // Apply authentication strategy.
                break;

            case 403:
                // Display access denied.
                break;

            case 404:
                // Display resource not found.
                break;

            case 409:
                // Display conflict.
                break;

            default:
                // Display a generic error.
        }

    } else {

        // Handle network or unexpected errors.
    }
}
```

The frontend should not rely
on human-readable messages to
identify business errors.

Prefer stable error codes
when available.

## 51. Frontend HTTP status constants

TypeScript does not automatically
share Java's HttpStatus enumeration.

An optional frontend constant object:

```typescript
export const HttpStatus = {

    OK: 200,

    CREATED: 201,

    NO_CONTENT: 204,

    BAD_REQUEST: 400,

    UNAUTHORIZED: 401,

    FORBIDDEN: 403,

    NOT_FOUND: 404,

    CONFLICT: 409,

    INTERNAL_SERVER_ERROR: 500

} as const;
```

Usage:

```typescript
if (error.status === HttpStatus.NOT_FOUND) {

    // Display resource not found.
}
```

This is a frontend convention.

It is not imported from Spring.

The team may also use an existing
HTTP status library if appropriate.

## 52. Testing custom exceptions

JUnit provides assertThrows.

Required imports:

```java
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;
```

Example:

```java
@Test
void shouldPreserveExceptionMessage() {

    ResourceNotFoundException exception =
        assertThrows(
            ResourceNotFoundException.class,
            () -> {

                throw new ResourceNotFoundException(
                    "Example not found"
                );
            }
        );

    assertEquals(
        "Example not found",
        exception.getMessage()
    );
}
```

For simple exception classes,
service and handler tests usually
provide more useful coverage.

## 53. Testing service exceptions

Example Mockito service test:

```java
@Test
void shouldThrowWhenExampleDoesNotExist() {

    when(
        exampleRepository.findById(99L)
    ).thenReturn(
        Optional.empty()
    );

    ResourceNotFoundException exception =
        assertThrows(

            ResourceNotFoundException.class,

            () -> exampleService.findById(99L)

        );

    assertEquals(
        "Example not found",
        exception.getMessage()
    );

    verify(exampleRepository)
        .findById(99L);
}
```

This example assumes that
the service and repository mocks
have already been initialized.

## 54. Testing exception handlers directly

Example unit test:

```java
@Test
void shouldMapNotFoundException() {

    GlobalExceptionHandler handler =
        new GlobalExceptionHandler();

    ResourceNotFoundException exception =
        new ResourceNotFoundException(
            "Example not found"
        );

    ProblemDetail problem =
        handler.handleNotFound(exception);

    assertEquals(
        HttpStatus.NOT_FOUND.value(),
        problem.getStatus()
    );

    assertEquals(
        "Example not found",
        problem.getDetail()
    );
}
```

This test verifies the Java
exception mapping.

It does not verify HTTP serialization
or the complete MVC behavior.

## 55. Testing HTTP error responses

MockMvc can verify the actual
HTTP error contract.

Example:

```java
@Test
void shouldReturnNotFoundResponse()
        throws Exception {

    when(
        exampleService.findById(99L)
    ).thenThrow(

        new ResourceNotFoundException(
            "Example not found"
        )

    );

    mockMvc.perform(

        get("/api/examples/{id}", 99L)

    )
        .andExpect(status().isNotFound())

        .andExpect(
            content().contentTypeCompatibleWith(
                MediaType.APPLICATION_PROBLEM_JSON
            )
        )

        .andExpect(
            jsonPath("$.status")
                .value(
                    HttpStatus.NOT_FOUND.value()
                )
        )

        .andExpect(
            jsonPath("$.detail")
                .value("Example not found")
        );
}
```

The MVC test context must include
the relevant exception handler.

The request must also satisfy
the security requirements,
or use an isolated MVC test setup.

## 56. Testing validation errors

```java
@Test
void shouldReturnValidationErrors()
        throws Exception {

    mockMvc.perform(

        post("/api/examples")

            .contentType(
                MediaType.APPLICATION_JSON
            )

            .content("""
                {
                    "name": "",
                    "description": "Example"
                }
                """)

    )
        .andExpect(
            status().isBadRequest()
        )

        .andExpect(
            jsonPath("$.status").value(400)
        )

        .andExpect(
            jsonPath("$.errors[0].field")
                .value("name")
        );

    verifyNoInteractions(exampleService);
}
```

This test assumes the previously
illustrated field error contract.

## 57. Testing duplicate resources

```java
@Test
void shouldReturnConflict()
        throws Exception {

    when(

        exampleService.create(
            any(ExampleCreateRequest.class)
        )

    ).thenThrow(

        new ResourceAlreadyExistsException(
            "Example name already exists"
        )

    );

    mockMvc.perform(

        post("/api/examples")

            .contentType(
                MediaType.APPLICATION_JSON
            )

            .content("""
                {
                    "name": "Example A"
                }
                """)

    )
        .andExpect(
            status().isConflict()
        )

        .andExpect(
            jsonPath("$.status")
                .value(
                    HttpStatus.CONFLICT.value()
                )
        );
}
```

## 58. Exception testing checklist

| Scenario | Expected status |
|----------|-----------------|
| Invalid JSON | 400 |
| Missing required field | 400 |
| Invalid field format | 400 |
| Invalid identifier type | 400 |
| Missing authentication | 401 |
| Expired authentication token | 401 |
| Insufficient permissions | 403 |
| Missing resource | 404 |
| Unsupported HTTP method | 405 |
| Duplicate resource | 409 |
| Conflicting resource state | 409 |
| Unsupported content type | 415 |
| Unprocessable instructions | 422 |
| Unexpected server failure | 500 |

Additional checks:

- Response structure is consistent.
- Error messages are safe.
- Sensitive information is absent.
- HTTP status matches the response body.
- Field validation errors are correct.
- Authentication headers are preserved.
- Transactions roll back when required.
- Database constraints remain enforced.

The expected status codes must
follow the approved API contract.

## 59. Functional error documentation

Each functional module should
document its expected errors.

Suggested documentation structure:

| Property | Description |
|----------|-------------|
| Use Case | Related functional scenario |
| Operation | Requested action |
| Condition | Reason for the failure |
| Exception | Java exception class |
| HTTP status | HTTP response status |
| Error code | Optional business identifier |
| Message | Safe user-facing explanation |
| Frontend behavior | Expected UI reaction |
| Test | Associated test scenario |

Example:

| Operation | Condition | Exception | HTTP status |
|-----------|-----------|-----------|-------------|
| Read example | Resource missing | ResourceNotFoundException | 404 |
| Create example | Duplicate name | ResourceAlreadyExistsException | 409 |
| Create example | Invalid DTO | MethodArgumentNotValidException | 400 |

This table uses fictional examples.

The actual IntraVerse errors must
be derived from the approved
Use Cases and business rules.

## 60. Development workflow

For each functional module:

1. Review the functional requirements.
2. Identify possible failure scenarios.
3. Review the shared error documentation.
4. Identify existing reusable exceptions.
5. Define additional exceptions if required.
6. Implement request validation.
7. Implement business validation.
8. Verify database constraints.
9. Integrate the global exception handler.
10. Integrate security error handling.
11. Document HTTP error responses.
12. Write service exception tests.
13. Write controller error tests.
14. Write database integration tests.
15. Verify frontend error handling.

Avoid creating duplicate exception
classes for equivalent situations.

## 61. Best practices

- Prefer explicit exception names.
- Reuse shared application exceptions.
- Prefer HttpStatus over numeric literals.
- Keep business exceptions independent
  from HTTP when practical.
- Centralize HTTP exception mapping.
- Use one consistent error contract.
- Validate request DTOs.
- Validate business rules in services.
- Preserve database constraints.
- Preserve exception causes internally.
- Do not expose stack traces.
- Do not expose raw SQL errors.
- Do not expose credentials or tokens.
- Distinguish authentication from authorization.
- Preserve required HTTP headers.
- Test success and failure scenarios.
- Coordinate shared error conventions.

## 62. Symfony equivalents

Spring Boot and Symfony provide
similar exception handling concepts.

### 62.1. HTTP status constants

Symfony:

```php
use Symfony\Component\HttpFoundation\Response;

Response::HTTP_BAD_REQUEST;
Response::HTTP_UNAUTHORIZED;
Response::HTTP_FORBIDDEN;
Response::HTTP_NOT_FOUND;
Response::HTTP_CONFLICT;
Response::HTTP_INTERNAL_SERVER_ERROR;
```

Spring Boot:

```java
import org.springframework.http.HttpStatus;

HttpStatus.BAD_REQUEST;
HttpStatus.UNAUTHORIZED;
HttpStatus.FORBIDDEN;
HttpStatus.NOT_FOUND;
HttpStatus.CONFLICT;
HttpStatus.INTERNAL_SERVER_ERROR;
```

### 62.2. HTTP-oriented exceptions

Symfony:

```php
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;

throw new NotFoundHttpException(
    'Example not found'
);
```

Spring Boot:

```java
throw new ResponseStatusException(
    HttpStatus.NOT_FOUND,
    "Example not found"
);
```

### 62.3. Custom business exceptions

Symfony / PHP:

```php
namespace App\Exception;

class ResourceNotFoundException
    extends \RuntimeException
{
}
```

Spring Boot / Java:

```java
package com.intraverse.backend.exception;

public class ResourceNotFoundException
        extends RuntimeException {

    public ResourceNotFoundException(
        String message
    ) {
        super(message);
    }
}
```

### 62.4. Global exception handling

Symfony event listener example:

```php
namespace App\EventListener;

use App\Exception\ResourceNotFoundException;

use Symfony\Component\EventDispatcher\Attribute\AsEventListener;
use Symfony\Component\HttpFoundation\JsonResponse;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpKernel\Event\ExceptionEvent;
use Symfony\Component\HttpKernel\KernelEvents;

#[AsEventListener(
    event: KernelEvents::EXCEPTION
)]
class ExceptionListener
{
    public function __invoke(
        ExceptionEvent $event
    ): void {

        $exception = $event->getThrowable();

        if (
            !$exception instanceof
                ResourceNotFoundException
        ) {
            return;
        }

        $event->setResponse(
            new JsonResponse(
                [
                    'status' =>
                        Response::HTTP_NOT_FOUND,

                    'detail' =>
                        $exception->getMessage()
                ],
                Response::HTTP_NOT_FOUND
            )
        );
    }
}
```

Spring Boot equivalent:

```java
@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(
        ResourceNotFoundException.class
    )
    public ProblemDetail handleNotFound(
        ResourceNotFoundException exception
    ) {

        return ProblemDetail
            .forStatusAndDetail(
                HttpStatus.NOT_FOUND,
                exception.getMessage()
            );
    }
}
```

### 62.5. Framework comparison

| Spring Boot | Symfony |
|-------------|---------|
| RuntimeException | RuntimeException |
| HttpStatus | Response::HTTP_* |
| ResponseStatusException | HttpException |
| RestControllerAdvice | Global exception listener |
| ExceptionHandler | Exception event handling |
| ResponseEntity | Response / JsonResponse |
| ProblemDetail | Problem Details response / custom DTO |
| Jakarta Bean Validation | Symfony Validator |
| DataIntegrityViolationException | Doctrine DBAL integrity exceptions |
| AuthenticationEntryPoint | Authentication entry point |
| AccessDeniedHandler | Access denied handler |
| MessageSource | Translator |
| SLF4J | PSR-3 / Monolog |
| JUnit | PHPUnit |
| Mockito | PHPUnit mocks |
| MockMvc | Symfony test client |

The concepts are similar,
but their implementations differ.

## 63. C++ equivalents

C++ provides native exception
handling through:

- try.
- catch.
- throw.
- std::exception.
- std::runtime_error.

Standard C++ does not provide
a native REST exception handler
or HTTP status enumeration.

HTTP frameworks may provide
these additional features.

### 63.1. Custom C++ exception

```cpp
#include <stdexcept>
#include <string>

class ResourceNotFoundException
    : public std::runtime_error {

public:

    explicit ResourceNotFoundException(
        const std::string& message
    )
        : std::runtime_error(message) {
    }
};
```

### 63.2. Throwing an exception

```cpp
throw ResourceNotFoundException(
    "Example not found"
);
```

### 63.3. Catching an exception

```cpp
try {

    throw ResourceNotFoundException(
        "Example not found"
    );

} catch (
    const ResourceNotFoundException& exception
) {

    std::cerr << exception.what();
}
```

The example requires:

```cpp
#include <iostream>
```

### 63.4. HTTP status with Boost.Beast

```cpp
#include <boost/beast/http.hpp>

namespace http = boost::beast::http;

http::status status =
    http::status::not_found;
```

Spring Boot equivalent:

```java
HttpStatus status =
    HttpStatus.NOT_FOUND;
```

### 63.5. Framework comparison

| Java / Spring Boot | C++ |
|--------------------|-----|
| RuntimeException | std::runtime_error |
| Exception | std::exception |
| throw | throw |
| try / catch | try / catch |
| finally | RAII / scope guards |
| getMessage() | what() |
| HttpStatus | HTTP library status enum |
| RestControllerAdvice | Framework-specific exception handler |
| ProblemDetail | Custom or library-based JSON response |
| JUnit | GoogleTest / Catch2 |

C++ uses RAII for deterministic
resource cleanup.

The exact HTTP exception handling
implementation depends on the
selected C++ framework.

C++ libraries are not dependencies
of the IntraVerse Java backend.

## 64. Official documentation

### Java

- [Java Exceptions](https://dev.java/learn/exceptions/)
- [Java 25 API](https://docs.oracle.com/en/java/javase/25/docs/api/)

### Spring

- [Spring Framework](https://docs.spring.io/spring-framework/reference/)
- [Spring MVC Exceptions](https://docs.spring.io/spring-framework/reference/web/webmvc/mvc-controller/ann-exceptionhandler.html)
- [Spring MVC Error Responses](https://docs.spring.io/spring-framework/reference/web/webmvc/mvc-ann-rest-exceptions.html)
- [HttpStatus](https://docs.spring.io/spring-framework/docs/current/javadoc-api/org/springframework/http/HttpStatus.html)
- [HttpStatusCode](https://docs.spring.io/spring-framework/docs/current/javadoc-api/org/springframework/http/HttpStatusCode.html)
- [ProblemDetail](https://docs.spring.io/spring-framework/docs/current/javadoc-api/org/springframework/http/ProblemDetail.html)
- [Spring Boot](https://docs.spring.io/spring-boot/)
- [Spring Security](https://docs.spring.io/spring-security/reference/)
- [Spring MVC Testing](https://docs.spring.io/spring-framework/reference/testing/mockmvc.html)

### HTTP standards

- [HTTP Semantics — RFC 9110](https://www.rfc-editor.org/rfc/rfc9110)
- [Problem Details — RFC 9457](https://www.rfc-editor.org/rfc/rfc9457)
- [Bearer Token Usage — RFC 6750](https://www.rfc-editor.org/rfc/rfc6750)

### PostgreSQL

- [PostgreSQL Error Codes](https://www.postgresql.org/docs/current/errcodes-appendix.html)
- [PostgreSQL Constraints](https://www.postgresql.org/docs/current/ddl-constraints.html)

### Symfony

- [Symfony HttpFoundation](https://symfony.com/doc/current/components/http_foundation.html)
- [Symfony HttpKernel](https://symfony.com/doc/current/components/http_kernel.html)
- [Symfony Events](https://symfony.com/doc/current/event_dispatcher.html)
- [Symfony Validation](https://symfony.com/doc/current/validation.html)

### C++

- [C++ Exceptions](https://en.cppreference.com/w/cpp/language/exceptions.html)
- [Boost.Beast](https://www.boost.org/libs/beast/)
