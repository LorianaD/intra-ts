
# REST Controllers & API Endpoints

## 1. Overview

This directory contains the REST controllers
of the IntraVerse backend.

Controllers expose application functionality
through HTTP endpoints.

They connect the frontend application
to the service layer.

The project uses:

- Java 25.
- Spring Boot.
- Spring Web MVC.
- Spring Data JPA.
- Jakarta Bean Validation.
- Jackson JSON serialization.
- Spring Security.

## 2. Responsibilities

Controllers are responsible for:

- Defining API endpoints.
- Handling HTTP requests.
- Receiving request DTOs.
- Validating incoming data.
- Reading path variables.
- Reading query parameters.
- Reading request headers.
- Calling application services.
- Returning response DTOs.
- Defining HTTP response status codes.
- Defining response headers.

Controllers should not be responsible for:

- Implementing business logic.
- Executing SQL queries.
- Accessing repositories directly.
- Managing database transactions.
- Manipulating persistence entities directly.
- Managing database migrations.
- Duplicating global exception handling.

## 3. Maven dependencies

The required dependencies are already
declared in the project pom.xml.

### 3.1. Spring Web MVC

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webmvc</artifactId>
</dependency>
```

Provides:

- REST controllers.
- HTTP request handling.
- Request mapping.
- JSON serialization.
- JSON deserialization.
- ResponseEntity.
- Spring MVC infrastructure.

### 3.2. Validation

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-validation</artifactId>
</dependency>
```

Provides Jakarta Bean Validation
and its integration with Spring.

### 3.3. Security

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-security</artifactId>
</dependency>
```

Provides authentication and authorization
infrastructure.

### 3.4. Controller testing

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webmvc-test</artifactId>
    <scope>test</scope>
</dependency>
```

Provides Spring MVC testing support.

The project also includes dedicated
Spring Security test dependencies.

## 4. Directory organization

A simple organization is:

```text
controller/
├── README.md
├── ExampleController.java
└── ExampleCategoryController.java
```

For larger applications:

```text
controller/
├── README.md
├── example/
│   └── ExampleController.java
└── category/
    └── ExampleCategoryController.java
```

The final organization must be
coordinated with the development team.

The Example module used in this guide
is fictional.

It does not define the actual
IntraVerse database schema.

## 5. Naming conventions

| Element | Convention | Example |
|---------|------------|---------|
| Class | PascalCase | ExampleController |
| File | Class name + .java | ExampleController.java |
| Method | camelCase | findById |
| Package | lowercase | controller.example |
| URL | lowercase | /api/examples |
| Resource | Plural noun | examples |
| Multi-word URL | kebab-case | example-categories |

Prefer resource-oriented endpoints.

Recommended:

```text
GET /api/examples
GET /api/examples/1
POST /api/examples
DELETE /api/examples/1
```

Avoid unnecessary action names:

```text
GET /api/getExamples
POST /api/createExample
POST /api/deleteExample
```

HTTP methods already describe
standard CRUD operations.

## 6. REST API architecture

REST stands for Representational
State Transfer.

A REST API exposes resources
through standardized HTTP operations.

Example resource:

```text
/api/examples
```

Example resource representation:

```json
{
    "id": 1,
    "name": "Example A",
    "description": "Example description"
}
```

The JSON representation is not
necessarily identical to the
database entity.

Response DTOs define the public
API representation.

## 7. HTTP methods

| Method | Purpose | Typical success status |
|--------|---------|------------------------|
| GET | Retrieve resources | 200 |
| POST | Create a resource | 201 |
| PUT | Replace a resource representation | 200 or 204 |
| PATCH | Partially update a resource | 200 or 204 |
| DELETE | Remove a resource | 204 |
| HEAD | Retrieve response headers | 200 |
| OPTIONS | Retrieve communication options | 200 or 204 |

GET must not perform intentional
business state modifications.

PUT and DELETE are expected
to be idempotent.

POST is not inherently idempotent.

PATCH may be idempotent depending
on its implementation.

## 8. HTTP status codes

### 8.1. Successful responses

| Status | Meaning |
|--------|---------|
| 200 OK | Operation completed successfully |
| 201 Created | Resource created |
| 202 Accepted | Processing accepted but not completed |
| 204 No Content | Successful operation without response body |

### 8.2. Client errors

| Status | Meaning |
|--------|---------|
| 400 Bad Request | Invalid request |
| 401 Unauthorized | Authentication required or invalid |
| 403 Forbidden | Insufficient permissions |
| 404 Not Found | Resource not found |
| 405 Method Not Allowed | Unsupported HTTP method |
| 409 Conflict | Conflict with current resource state |
| 415 Unsupported Media Type | Unsupported request content type |
| 422 Unprocessable Content | Valid syntax but unprocessable instructions |
| 429 Too Many Requests | Request rate exceeded |

### 8.3. Server errors

| Status | Meaning |
|--------|---------|
| 500 Internal Server Error | Unexpected server failure |
| 502 Bad Gateway | Invalid upstream response |
| 503 Service Unavailable | Service temporarily unavailable |
| 504 Gateway Timeout | Upstream response timeout |

The final API error conventions
must be coordinated with the
IntraVerse exception handling strategy.


### 8.4. HttpStatus enumeration

Spring provides the HttpStatus enumeration
to represent standard HTTP status codes.

Required import:

```java
import org.springframework.http.HttpStatus;
```

Prefer named HTTP status codes over
hard-coded numeric values.

```java
HttpStatus.OK;
HttpStatus.CREATED;
HttpStatus.NO_CONTENT;
HttpStatus.BAD_REQUEST;
HttpStatus.UNAUTHORIZED;
HttpStatus.FORBIDDEN;
HttpStatus.NOT_FOUND;
HttpStatus.CONFLICT;
HttpStatus.INTERNAL_SERVER_ERROR;
```

#### Retrieving status information

```java
HttpStatus status = HttpStatus.NOT_FOUND;

status.value();           // 404
status.name();            // NOT_FOUND
status.getReasonPhrase(); // Not Found
```

#### Checking status categories

```java
status.is1xxInformational();
status.is2xxSuccessful();
status.is3xxRedirection();
status.is4xxClientError();
status.is5xxServerError();
status.isError();
```

#### Converting a numeric status

```java
HttpStatus status = HttpStatus.valueOf(404);
```

For a numeric code that may not correspond
to a known HttpStatus constant:

```java
HttpStatus status = HttpStatus.resolve(404);
```

The resolve method returns null when
the status code is not recognized.

The valueOf method throws an
IllegalArgumentException for an
unrecognized numeric status.

#### Using HttpStatus with ResponseEntity

```java
return ResponseEntity
    .status(HttpStatus.CREATED)
    .body(response);
```

Avoid hard-coded numeric status codes:

```java
return ResponseEntity
    .status(201)
    .body(response);
```

Prefer dedicated ResponseEntity methods
when available:

```java
ResponseEntity.ok(response);
ResponseEntity.created(location).body(response);
ResponseEntity.noContent().build();
ResponseEntity.notFound().build();
```

#### Symfony equivalent

```php
use Symfony\Component\HttpFoundation\Response;

Response::HTTP_OK;
Response::HTTP_CREATED;
Response::HTTP_NOT_FOUND;
```

Spring Boot equivalent:

```java
import org.springframework.http.HttpStatus;

HttpStatus.OK;
HttpStatus.CREATED;
HttpStatus.NOT_FOUND;
```

Symfony uses integer constants,
whereas Spring provides an enumeration
with additional methods.

#### Exception handling

Business exceptions should normally
be translated into HTTP status codes
by the global exception handler.

See:

[Global Exception Handling](../exception/README.md)

#### Official documentation

- [HttpStatus](https://docs.spring.io/spring-framework/docs/current/javadoc-api/org/springframework/http/HttpStatus.html)
- [HttpStatusCode](https://docs.spring.io/spring-framework/docs/current/javadoc-api/org/springframework/http/HttpStatusCode.html)
- [ResponseEntity](https://docs.spring.io/spring-framework/docs/current/javadoc-api/org/springframework/http/ResponseEntity.html)


## 9. Creating a REST controller

File: `controller/ExampleController.java`

```java
package com.intraverse.backend.controller;

import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.RequestMapping;

@RestController
@RequestMapping("/api/examples")
public class ExampleController {

}
```

### 9.1. Package declaration

```java
package com.intraverse.backend.controller;
```

Defines the Java package containing
the controller.

### 9.2. RestController annotation

```java
@RestController
```

Registers the class as a Spring MVC
REST controller.

It combines the behavior of:

```java
@Controller
@ResponseBody
```

Returned objects are normally
serialized into the HTTP response body.

With the configured JSON converter,
Java objects can be converted to JSON.

### 9.3. RequestMapping annotation

```java
@RequestMapping("/api/examples")
```

Defines the base path for the
controller endpoints.

Method-level mappings are combined
with this base path.

## 10. Dependency injection

Controllers receive their service
dependencies through constructor injection.

```java
package com.intraverse.backend.controller;

import com.intraverse.backend.service.ExampleService;

import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.RequestMapping;

@RestController
@RequestMapping("/api/examples")
public class ExampleController {

    private final ExampleService exampleService;

    public ExampleController(
        ExampleService exampleService
    ) {
        this.exampleService = exampleService;
    }
}
```

Spring injects the service instance
when creating the controller.

Do not manually instantiate services:

```java
// Incorrect
private final ExampleService exampleService =
    new ExampleService();
```

Do not inject repositories directly
into controllers for standard
business operations.

## 11. Request mapping annotations

Spring provides dedicated annotations
for common HTTP methods.

| Annotation | HTTP method |
|------------|-------------|
| @GetMapping | GET |
| @PostMapping | POST |
| @PutMapping | PUT |
| @PatchMapping | PATCH |
| @DeleteMapping | DELETE |
| @RequestMapping | Configurable |

Example:

```java
@GetMapping("/{id}")
```

Combined with:

```java
@RequestMapping("/api/examples")
```

Produces:

```text
GET /api/examples/{id}
```

## 12. ResponseEntity

ResponseEntity represents a complete
HTTP response.

Required import:

```java
import org.springframework.http.ResponseEntity;
```

It allows the controller to define:

- HTTP status.
- HTTP headers.
- Response body.

### 12.1. Successful response

```java
return ResponseEntity.ok(response);
```

Produces HTTP 200.

### 12.2. Created response

```java
return ResponseEntity
    .created(location)
    .body(response);
```

Produces HTTP 201 and a Location header.

### 12.3. Empty response

```java
return ResponseEntity
    .noContent()
    .build();
```

Produces HTTP 204 without a body.

### 12.4. Custom status

```java
return ResponseEntity
    .status(HttpStatus.ACCEPTED)
    .body(response);
```

Required import:

```java
import org.springframework.http.HttpStatus;
```

Prefer dedicated ResponseEntity methods
when they express the intended status.

## 13. Request data annotations

| Annotation | Source |
|------------|--------|
| @PathVariable | URL path |
| @RequestParam | Query parameters |
| @RequestBody | HTTP request body |
| @RequestHeader | HTTP request headers |
| @CookieValue | HTTP cookies |
| @RequestPart | Multipart request parts |
| @AuthenticationPrincipal | Authenticated principal |

Example request:

```http
POST /api/examples?notify=true HTTP/1.1
Content-Type: application/json
Authorization: Bearer <token>

{
    "name": "Example A",
    "description": "Description A"
}
```

Each annotation extracts data
from a specific part of the request.

## 14. Path variables

Path variables identify a resource
or a related resource.

Example endpoint:

```text
GET /api/examples/42
```

Controller method:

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

Required import:

```java
import org.springframework.web.bind.annotation.PathVariable;
```

Spring converts the path value
into the declared Java type.

In this example:

```text
"42" -> Long 42
```

An invalid numeric value normally
produces a request conversion error.

## 15. Query parameters

Query parameters provide optional
or required request information.

Common use cases:

- Search.
- Filtering.
- Sorting.
- Pagination.

Example:

```text
GET /api/examples?name=example
```

Controller method:

```java
@GetMapping("/search")
public ResponseEntity<List<ExampleResponse>> search(
    @RequestParam("name") String name
) {

    return ResponseEntity.ok(
        exampleService.searchByName(name)
    );
}
```

This example assumes that the service
provides a matching searchByName method.

Required import:

```java
import org.springframework.web.bind.annotation.RequestParam;
```

### 15.1. Optional parameter

```java
@RequestParam(
    name = "name",
    required = false
)
String name
```

The value may be null when
the parameter is absent.

### 15.2. Default value

```java
@RequestParam(
    name = "page",
    defaultValue = "0"
)
int page
```

### 15.3. Multiple parameters

```java
@GetMapping("/search")
public ResponseEntity<?> search(

    @RequestParam("name")
    String name,

    @RequestParam(
        name = "page",
        defaultValue = "0"
    )
    int page,

    @RequestParam(
        name = "size",
        defaultValue = "20"
    )
    int size

) {

    // Validate parameters and call the service.

    return ResponseEntity.ok().build();
}
```

This is a structural example only.

Use a concrete response DTO
in the actual implementation.

## 16. Request body

The request body contains data
submitted by the client.

Example JSON:

```json
{
    "name": "Example A",
    "description": "Description A"
}
```

Controller method:

```java
@PostMapping
public ResponseEntity<ExampleResponse> create(
    @RequestBody ExampleCreateRequest request
) {

    ExampleResponse response =
        exampleService.create(request);

    return ResponseEntity
        .status(HttpStatus.CREATED)
        .body(response);
}
```

Required import:

```java
import org.springframework.web.bind.annotation.RequestBody;
```

Spring uses an HTTP message converter
to deserialize JSON into the DTO.

Conceptual conversion:

```text
JSON request
    -> ExampleCreateRequest
    -> Service
```

## 17. Request validation

Use Jakarta Bean Validation
to validate request DTOs.

Required import:

```java
import jakarta.validation.Valid;
```

Example:

```java
@PostMapping
public ResponseEntity<ExampleResponse> create(
    @Valid @RequestBody ExampleCreateRequest request
) {

    ExampleResponse response =
        exampleService.create(request);

    return ResponseEntity
        .status(HttpStatus.CREATED)
        .body(response);
}
```

The request DTO may define:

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

Required validation imports:

```java
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
```

The @Valid annotation triggers
validation of the request object.

Invalid request bodies normally
produce HTTP 400.

The final error representation
must be handled consistently by
the global exception strategy.

## 18. Validation layers

| Validation | Responsible layer |
|------------|-------------------|
| JSON syntax | HTTP message converter |
| Required request fields | DTO |
| String length | DTO and database |
| Data format | DTO |
| Resource existence | Service |
| Business constraints | Service |
| Authorization | Security and service |
| Referential integrity | Database |
| Unique constraints | Database |

Controller validation does not replace
business or database validation.

## 19. Example prerequisites

The following CRUD examples assume
that the fictional module provides:

```text
entity/
└── Example.java

repository/
└── ExampleRepository.java

dto/example/
├── ExampleCreateRequest.java
├── ExampleUpdateRequest.java
├── ExampleResponse.java
└── ExampleMapper.java

service/
└── ExampleService.java

controller/
└── ExampleController.java
```

The service provides:

```java
ExampleResponse create(
    ExampleCreateRequest request
);

List<ExampleResponse> findAll();

ExampleResponse findById(Long id);

ExampleResponse update(
    Long id,
    ExampleUpdateRequest request
);

void delete(Long id);
```

These are the method signatures
described in the service guide.

## 20. GET — Retrieve all resources

Endpoint:

```http
GET /api/examples
```

Controller:

```java
@GetMapping
public ResponseEntity<List<ExampleResponse>> findAll() {

    List<ExampleResponse> response =
        exampleService.findAll();

    return ResponseEntity.ok(response);
}
```

Required import:

```java
import java.util.List;
```

Example response:

```http
HTTP/1.1 200 OK
Content-Type: application/json
```

```json
[
    {
        "id": 1,
        "name": "Example A",
        "description": "Description A"
    },
    {
        "id": 2,
        "name": "Example B",
        "description": "Description B"
    }
]
```

An empty collection should normally
return HTTP 200 with an empty array.

```json
[]
```

## 21. GET — Retrieve one resource

Endpoint:

```http
GET /api/examples/1
```

Controller:

```java
@GetMapping("/{id}")
public ResponseEntity<ExampleResponse> findById(
    @PathVariable("id") Long id
) {

    ExampleResponse response =
        exampleService.findById(id);

    return ResponseEntity.ok(response);
}
```

Example response:

```json
{
    "id": 1,
    "name": "Example A",
    "description": "Description A"
}
```

If the resource does not exist,
the service should throw an appropriate
exception.

The global exception handler
should translate that exception
into HTTP 404.

## 22. POST — Create a resource

Endpoint:

```http
POST /api/examples
Content-Type: application/json
```

Request body:

```json
{
    "name": "Example C",
    "description": "Description C"
}
```

Controller:

```java
@PostMapping
public ResponseEntity<ExampleResponse> create(
    @Valid @RequestBody ExampleCreateRequest request
) {

    ExampleResponse response =
        exampleService.create(request);

    URI location =
        ServletUriComponentsBuilder
            .fromCurrentRequestUri()
            .path("/{id}")
            .buildAndExpand(response.id())
            .toUri();

    return ResponseEntity
        .created(location)
        .body(response);
}
```

Required imports:

```java
import java.net.URI;

import org.springframework.web.servlet.support.ServletUriComponentsBuilder;
```

Example response:

```http
HTTP/1.1 201 Created
Location: http://localhost:8080/api/examples/3
Content-Type: application/json
```

```json
{
    "id": 3,
    "name": "Example C",
    "description": "Description C"
}
```

The Location header identifies
the newly created resource.

When deployed behind a reverse proxy,
forwarded header handling must be
configured appropriately.

## 23. PUT — Replace resource data

Endpoint:

```http
PUT /api/examples/1
Content-Type: application/json
```

Request body:

```json
{
    "name": "Updated example",
    "description": "Updated description"
}
```

Controller:

```java
@PutMapping("/{id}")
public ResponseEntity<ExampleResponse> update(

    @PathVariable("id")
    Long id,

    @Valid @RequestBody
    ExampleUpdateRequest request

) {

    ExampleResponse response =
        exampleService.update(id, request);

    return ResponseEntity.ok(response);
}
```

PUT represents replacement of the
resource's client-writable representation.

The identifier is obtained from
the URL rather than the request body.

Server-managed attributes may include:

- Identifier.
- Creation date.
- Modification date.
- Internal security attributes.

The fictional CRUD service updates
an existing resource.

It does not implement creation
through PUT when the resource
does not exist.

## 24. PATCH — Partial updates

PATCH modifies selected resource
attributes.

Example:

```http
PATCH /api/examples/1
Content-Type: application/merge-patch+json
```

```json
{
    "description": "New description"
}
```

The name remains unchanged.

### 24.1. Missing values versus null

A missing attribute and an explicit
null value may have different meanings.

Missing description:

```json
{
    "name": "New name"
}
```

Explicit null description:

```json
{
    "description": null
}
```

For JSON Merge Patch, null represents
removal of the corresponding member.

The application must determine how
this maps to nullable domain attributes.

### 24.2. Controller structure

```java
@PatchMapping(
    path = "/{id}",
    consumes = "application/merge-patch+json"
)
public ResponseEntity<ExampleResponse> patch(

    @PathVariable("id")
    Long id,

    @RequestBody
    JsonNode patch

) {

    return ResponseEntity.ok(
        exampleService.patch(id, patch)
    );
}
```

For Spring Boot's Jackson 3 setup:

```java
import tools.jackson.databind.JsonNode;
```

This example requires a dedicated
patch method in the service.

It is not part of the basic CRUD
implementation described previously.

The implementation must:

- Validate allowed attributes.
- Distinguish missing and null values.
- Reject unauthorized modifications.
- Validate the resulting resource.
- Preserve database constraints.

The team must agree on the PATCH
format before implementing it.

Do not expose unrestricted entity
property modification.

## 25. DELETE — Remove a resource

Endpoint:

```http
DELETE /api/examples/1
```

Controller:

```java
@DeleteMapping("/{id}")
public ResponseEntity<Void> delete(
    @PathVariable("id") Long id
) {

    exampleService.delete(id);

    return ResponseEntity
        .noContent()
        .build();
}
```

Example response:

```http
HTTP/1.1 204 No Content
```

HTTP 204 must not contain
a response body.

The service determines whether
physical deletion is permitted.

The actual IntraVerse deletion
and archiving rules must be agreed
with the development team.

## 26. Complete CRUD controller

File: `controller/ExampleController.java`

```java
package com.intraverse.backend.controller;

import com.intraverse.backend.dto.example.ExampleCreateRequest;
import com.intraverse.backend.dto.example.ExampleUpdateRequest;
import com.intraverse.backend.dto.example.ExampleResponse;

import com.intraverse.backend.service.ExampleService;

import jakarta.validation.Valid;

import org.springframework.http.ResponseEntity;

import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;

import org.springframework.web.servlet.support.ServletUriComponentsBuilder;

import java.net.URI;
import java.util.List;

@RestController
@RequestMapping("/api/examples")
public class ExampleController {

    private final ExampleService exampleService;

    public ExampleController(
        ExampleService exampleService
    ) {
        this.exampleService = exampleService;
    }

    @GetMapping
    public ResponseEntity<List<ExampleResponse>> findAll() {

        return ResponseEntity.ok(
            exampleService.findAll()
        );
    }

    @GetMapping("/{id}")
    public ResponseEntity<ExampleResponse> findById(
        @PathVariable("id") Long id
    ) {

        return ResponseEntity.ok(
            exampleService.findById(id)
        );
    }

    @PostMapping
    public ResponseEntity<ExampleResponse> create(
        @Valid @RequestBody ExampleCreateRequest request
    ) {

        ExampleResponse response =
            exampleService.create(request);

        URI location =
            ServletUriComponentsBuilder
                .fromCurrentRequestUri()
                .path("/{id}")
                .buildAndExpand(response.id())
                .toUri();

        return ResponseEntity
            .created(location)
            .body(response);
    }

    @PutMapping("/{id}")
    public ResponseEntity<ExampleResponse> update(

        @PathVariable("id")
        Long id,

        @Valid @RequestBody
        ExampleUpdateRequest request

    ) {

        return ResponseEntity.ok(
            exampleService.update(id, request)
        );
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(
        @PathVariable("id") Long id
    ) {

        exampleService.delete(id);

        return ResponseEntity
            .noContent()
            .build();
    }
}
```

This controller delegates all business
operations to ExampleService.

It does not access repositories
or persistence entities directly.

PATCH and pagination can be added
after defining the corresponding
service methods and API contracts.

## 27. Endpoint summary

| Method | Endpoint | Service method | Success |
|--------|----------|----------------|---------|
| GET | /api/examples | findAll() | 200 |
| GET | /api/examples/{id} | findById() | 200 |
| POST | /api/examples | create() | 201 |
| PUT | /api/examples/{id} | update() | 200 |
| DELETE | /api/examples/{id} | delete() | 204 |

This table describes the fictional
Example CRUD module.

Each actual functional module
should document its endpoints.

## 28. Pagination

Pagination prevents large collections
from being returned in one response.

Example:

```text
GET /api/examples?page=0&size=20
```

Spring Data provides Pageable.

Required imports:

```java
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
```

Using the custom PageResponse DTO
described in the DTO guide:

```java
@GetMapping
public ResponseEntity<PageResponse<ExampleResponse>> findAll(

    @PageableDefault(size = 20)
    Pageable pageable

) {

    return ResponseEntity.ok(
        exampleService.findAll(pageable)
    );
}
```

Required import:

```java
import com.intraverse.backend.dto.common.PageResponse;
```

This replaces the non-paginated
findAll endpoint.

Do not declare both methods with
identical request mappings.

Example response contract:

```json
{
    "content": [
        {
            "id": 1,
            "name": "Example A",
            "description": "Description A"
        }
    ],
    "page": 0,
    "size": 20,
    "totalElements": 1,
    "totalPages": 1
}
```

The exact property names must match
the implemented PageResponse DTO.

Page numbering is zero-based
in the standard Spring Data setup.

A maximum page size should be
defined in the shared configuration.

## 29. Sorting

Spring Data Pageable supports sorting.

Examples:

```text
GET /api/examples?sort=name,asc
```

```text
GET /api/examples?sort=name,desc
```

Multiple sorting criteria:

```text
GET /api/examples?sort=name,asc&sort=id,desc
```

Sorting attributes should be
restricted to supported public fields.

Do not assume that every entity
attribute should be exposed as
a client-controlled sorting option.

## 30. Searching and filtering

Example endpoint:

```text
GET /api/examples?name=example&page=0&size=20
```

Controller:

```java
@GetMapping
public ResponseEntity<PageResponse<ExampleResponse>> findAll(

    @RequestParam(
        name = "name",
        required = false
    )
    String name,

    @PageableDefault(size = 20)
    Pageable pageable

) {

    if (name == null || name.isBlank()) {

        return ResponseEntity.ok(
            exampleService.findAll(pageable)
        );
    }

    return ResponseEntity.ok(
        exampleService.search(name, pageable)
    );
}
```

This replaces the previous
collection GET mapping.

The service remains responsible
for search behavior and business rules.

For complex filters, a dedicated
filter DTO may be appropriate.

## 31. Nested resources

Nested routes can express
relationships between resources.

Example:

```text
GET /api/categories/1/examples
```

Controller structure:

```java
@RestController
@RequestMapping("/api/categories")
public class ExampleCategoryController {

    private final ExampleCategoryService categoryService;

    public ExampleCategoryController(
        ExampleCategoryService categoryService
    ) {
        this.categoryService = categoryService;
    }

    @GetMapping("/{categoryId}/examples")
    public ResponseEntity<List<ExampleResponse>> findExamples(

        @PathVariable("categoryId")
        Long categoryId

    ) {

        return ResponseEntity.ok(
            categoryService.findExamples(categoryId)
        );
    }
}
```

This assumes that the fictional
category service has been implemented.

The service must verify:

- Parent resource existence.
- Relationship validity.
- Access permissions.

Avoid excessively deep nested URLs.

## 32. Business action endpoints

Not every business operation
corresponds to basic CRUD.

Examples:

```text
POST /api/examples/1/activate
POST /api/examples/1/archive
```

Controller:

```java
@PostMapping("/{id}/activate")
public ResponseEntity<ExampleResponse> activate(
    @PathVariable("id") Long id
) {

    return ResponseEntity.ok(
        exampleService.activate(id)
    );
}
```

The service validates whether
the requested transition is allowed.

Action endpoints may be appropriate
for explicit business commands.

The actual IntraVerse business
actions must follow approved
functional requirements.

## 33. Content negotiation

HTTP clients can specify the
representation they send or expect.

### 33.1. Content-Type

```http
Content-Type: application/json
```

Describes the format of the
request or response body.

### 33.2. Accept

```http
Accept: application/json
```

Describes the response formats
accepted by the client.

### 33.3. Explicit mapping

```java
@PostMapping(
    consumes = MediaType.APPLICATION_JSON_VALUE,
    produces = MediaType.APPLICATION_JSON_VALUE
)
```

Required import:

```java
import org.springframework.http.MediaType;
```

Spring normally handles JSON
content negotiation automatically.

Explicit media types may be useful
when an endpoint supports a specific
representation.

## 34. Request headers

Request headers provide metadata
about the HTTP request.

Example:

```java
@GetMapping("/language")
public ResponseEntity<String> language(

    @RequestHeader(
        name = "Accept-Language",
        defaultValue = "en"
    )
    String language

) {

    return ResponseEntity.ok(language);
}
```

Required import:

```java
import org.springframework.web.bind.annotation.RequestHeader;
```

Headers may contain:

- Accepted content types.
- Language preferences.
- Authorization credentials.
- Correlation identifiers.
- Cache-related information.

Do not log sensitive headers.

Authentication headers should be
processed by Spring Security rather
than manually parsed in each controller.

## 35. Response headers

Controllers may add response headers
when required.

Example:

```java
return ResponseEntity
    .ok()
    .header("X-Example-Source", "IntraVerse")
    .body(response);
```

Common standard response headers:

| Header | Purpose |
|--------|---------|
| Content-Type | Response representation format |
| Location | Created resource URI |
| Cache-Control | Cache behavior |
| ETag | Representation version |
| Content-Disposition | Download behavior |

Global security headers should
normally be managed through
shared security configuration.

## 36. Authentication

Spring Security authenticates
requests before protected
controller operations are executed.

Typical request:

```http
GET /api/examples
Authorization: Bearer <access-token>
```

The controller should not manually
decode or trust an unverified JWT.

The security configuration must
validate the token and establish
the authenticated principal.

## 37. Accessing the authenticated user

For a JWT-based resource server:

```java
@GetMapping("/me")
public ResponseEntity<String> currentUser(

    @AuthenticationPrincipal
    Jwt jwt

) {

    return ResponseEntity.ok(
        jwt.getSubject()
    );
}
```

Required imports:

```java
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
```

This example assumes a successfully
authenticated JWT request.

The JWT subject is not necessarily
the database user identifier.

The identity mapping must be
defined by the security module.

Do not return the entire JWT
or sensitive token claims.

## 38. Authorization

Spring Security supports
method-level authorization.

Example:

```java
@PreAuthorize("hasRole('ADMIN')")
@DeleteMapping("/{id}")
public ResponseEntity<Void> delete(
    @PathVariable("id") Long id
) {

    exampleService.delete(id);

    return ResponseEntity
        .noContent()
        .build();
}
```

Required import:

```java
import org.springframework.security.access.prepost.PreAuthorize;
```

Method security must be enabled
for this annotation to be effective.

The ADMIN role is illustrative.

The actual role names and authority
mapping must be defined by the
IntraVerse security strategy.

Resource-level authorization may
also be required in the service.

## 39. Cross-Origin Resource Sharing

CORS controls whether browser-based
frontend applications can access
resources from another origin.

Example development origins:

```text
Frontend: http://localhost:5173
Backend:  http://localhost:8080
```

These are different origins.

Spring MVC supports:

```java
@CrossOrigin(
    origins = "http://localhost:5173"
)
```

Required import:

```java
import org.springframework.web.bind.annotation.CrossOrigin;
```

However, prefer a shared CORS
configuration rather than duplicating
annotations across controllers.

The configuration must coordinate
with Spring Security.

The actual frontend origin and
production origins must be agreed
by the development team.

CORS is not an authentication
or authorization mechanism.

## 40. Exception handling

Controllers should not duplicate
exception handling logic.

Avoid repeating:

```java
try {

    return ResponseEntity.ok(
        exampleService.findById(id)
    );

} catch (Exception exception) {

    return ResponseEntity
        .internalServerError()
        .build();
}
```

This incorrectly treats every
exception as an internal server error.

Prefer:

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

A shared exception handler should
translate known exceptions into
appropriate HTTP responses.

Spring provides:

```java
@RestControllerAdvice
```

And:

```java
@ExceptionHandler
```

The global exception handling
architecture will be documented
in the exception directory.

Authentication and authorization
failures occurring in security filters
may require separate security handlers.

## 41. Error response contract

Spring supports ProblemDetail
for structured HTTP errors.

Illustrative response:

```json
{
    "type": "about:blank",
    "title": "Not Found",
    "status": 404,
    "detail": "Example not found",
    "instance": "/api/examples/99"
}
```

This example follows the general
Problem Details structure.

The final IntraVerse error contract
must be agreed with the frontend
and security implementation.

Never expose:

- Stack traces.
- SQL statements.
- Database credentials.
- Internal file paths.
- Authentication tokens.
- Sensitive implementation details.

## 42. API versioning

API versioning may be useful
when introducing incompatible
public API changes.

Example:

```text
/api/v1/examples
/api/v2/examples
```

Other strategies include:

- Request headers.
- Query parameters.
- Media type versioning.

Do not introduce multiple API
versioning strategies unnecessarily.

The current examples use:

```text
/api/examples
```

This is a proposed convention,
not a finalized IntraVerse decision.

## 43. API documentation

Each module should document:

- HTTP method.
- Endpoint path.
- Required permissions.
- Path variables.
- Query parameters.
- Request body.
- Response body.
- Success status.
- Possible error statuses.

Example:

| Property | Value |
|----------|-------|
| Method | POST |
| Path | /api/examples |
| Authentication | According to security policy |
| Request DTO | ExampleCreateRequest |
| Response DTO | ExampleResponse |
| Success | 201 Created |
| Possible errors | 400, 401, 403, 409 |

OpenAPI may be introduced
for automated API documentation.

No OpenAPI dependency is currently
shown in the provided pom.xml.

Do not add an OpenAPI library
without checking its compatibility
with the project's Spring Boot version.

## 44. Testing endpoints manually

The following examples use curl.

The default backend port is 8080
according to application.properties.

The actual port may be overridden
through BACKEND_PORT.

### 44.1. GET all

```bash
curl -i http://localhost:8080/api/examples
```

### 44.2. GET by identifier

```bash
curl -i http://localhost:8080/api/examples/1
```

### 44.3. POST

```bash
curl -i -X POST http://localhost:8080/api/examples -H "Content-Type: application/json" -d "{\"name\":\"Example A\",\"description\":\"Description A\"}"
```

### 44.4. PUT

```bash
curl -i -X PUT http://localhost:8080/api/examples/1 -H "Content-Type: application/json" -d "{\"name\":\"Updated example\",\"description\":\"Updated description\"}"
```

### 44.5. DELETE

```bash
curl -i -X DELETE http://localhost:8080/api/examples/1
```

These JSON quoting examples
are suitable for Windows cmd.exe.

Other shells may require
different quoting conventions.

### 44.6. Authenticated request

```bash
curl -i http://localhost:8080/api/examples -H "Authorization: Bearer YOUR_ACCESS_TOKEN"
```

Protected endpoints require
valid authentication.

These examples assume that the
fictional endpoints have been
implemented and the backend is running.

## 45. Frontend integration

The frontend communicates with
controllers through HTTP requests.

Example TypeScript response type:

```typescript
interface ExampleResponse {
    id: number;
    name: string;
    description: string | null;
}
```

### 45.1. GET request

```typescript
async function findAll(): Promise<ExampleResponse[]> {

    const response = await fetch(
        "http://localhost:8080/api/examples"
    );

    if (!response.ok) {
        throw new Error(
            `HTTP error: ${response.status}`
        );
    }

    return response.json();
}
```

### 45.2. POST request

```typescript
interface ExampleCreateRequest {
    name: string;
    description: string | null;
}

async function create(
    data: ExampleCreateRequest
): Promise<ExampleResponse> {

    const response = await fetch(
        "http://localhost:8080/api/examples",
        {
            method: "POST",
            headers: {
                "Content-Type": "application/json"
            },
            body: JSON.stringify(data)
        }
    );

    if (!response.ok) {
        throw new Error(
            `HTTP error: ${response.status}`
        );
    }

    return response.json();
}
```

### 45.3. DELETE request

```typescript
async function remove(
    id: number
): Promise<void> {

    const response = await fetch(
        `http://localhost:8080/api/examples/${id}`,
        {
            method: "DELETE"
        }
    );

    if (!response.ok) {
        throw new Error(
            `HTTP error: ${response.status}`
        );
    }
}
```

Do not call response.json() for
a successful HTTP 204 response.

These examples omit authentication
for simplicity.

Protected endpoints require the
agreed authentication mechanism.

The API base URL should be
centralized in frontend configuration.

## 46. Controller testing

Controller tests verify the HTTP
contract independently from the
actual business implementation.

Typical assertions:

- Request mapping.
- HTTP status.
- Response body.
- JSON property names.
- Validation behavior.
- Response headers.
- Service delegation.

Spring provides MockMvc for
testing Spring MVC endpoints.

## 47. Test directory organization

```text
src/test/java/com/intraverse/backend/
└── controller/
    └── ExampleControllerTest.java
```

The test package should correspond
to the controller package.

## 48. WebMvcTest

Spring Boot provides a focused
MVC test configuration.

For Spring Boot 4:

```java
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
```

Example:

```java
@WebMvcTest(ExampleController.class)
class ExampleControllerTest {

}
```

WebMvcTest loads a focused
Spring MVC application context.

It does not normally load
the complete service and
persistence layers.

Required controller dependencies
must be provided or mocked.

## 49. MockMvc and MockitoBean

Required imports:

```java
import org.springframework.beans.factory.annotation.Autowired;

import org.springframework.test.context.bean.override.mockito.MockitoBean;

import org.springframework.test.web.servlet.MockMvc;
```

Example:

```java
@Autowired
private MockMvc mockMvc;

@MockitoBean
private ExampleService exampleService;
```

MockMvc performs simulated
HTTP requests through Spring MVC.

MockitoBean replaces or provides
a mocked Spring bean in the
test application context.

Use MockitoBean rather than
the legacy Spring Boot MockBean
annotation for this project setup.

## 50. Controller contract test setup

```java
package com.intraverse.backend.controller;

import com.intraverse.backend.service.ExampleService;

import com.intraverse.backend.dto.example.ExampleCreateRequest;
import com.intraverse.backend.dto.example.ExampleUpdateRequest;
import com.intraverse.backend.dto.example.ExampleResponse;

import org.junit.jupiter.api.Test;

import org.springframework.beans.factory.annotation.Autowired;

import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;

import org.springframework.test.context.bean.override.mockito.MockitoBean;

import org.springframework.test.web.servlet.MockMvc;

import org.springframework.http.MediaType;

import java.util.List;

import static org.mockito.Mockito.*;
import static org.mockito.ArgumentMatchers.any;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;

import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(ExampleController.class)
@AutoConfigureMockMvc(addFilters = false)
class ExampleControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private ExampleService exampleService;

}
```

The addFilters = false configuration
disables filter execution for these
isolated controller contract tests.

It does not verify authentication
or authorization.

Dedicated security tests must
be implemented separately.

Depending on the final security
configuration, additional test
configuration may be required.

The following test examples assume
that ExampleResponse provides
id, name and description fields.

Adapt its constructor if the
implemented DTO contains
additional attributes.

## 51. Testing GET all

```java
@Test
void shouldReturnAllExamples() throws Exception {

    List<ExampleResponse> examples = List.of(

        new ExampleResponse(
            1L,
            "Example A",
            "Description A"
        ),

        new ExampleResponse(
            2L,
            "Example B",
            "Description B"
        )

    );

    when(exampleService.findAll())
        .thenReturn(examples);

    mockMvc.perform(
        get("/api/examples")
    )
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.length()").value(2))
        .andExpect(jsonPath("$[0].id").value(1))
        .andExpect(jsonPath("$[0].name").value("Example A"));

    verify(exampleService).findAll();
}
```

## 52. Testing GET by identifier

```java
@Test
void shouldReturnExampleById() throws Exception {

    ExampleResponse response =
        new ExampleResponse(
            1L,
            "Example A",
            "Description A"
        );

    when(exampleService.findById(1L))
        .thenReturn(response);

    mockMvc.perform(
        get("/api/examples/{id}", 1L)
    )
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.id").value(1))
        .andExpect(jsonPath("$.name").value("Example A"));

    verify(exampleService).findById(1L);
}
```

## 53. Testing POST

```java
@Test
void shouldCreateExample() throws Exception {

    ExampleResponse response =
        new ExampleResponse(
            1L,
            "Example A",
            "Description A"
        );

    when(
        exampleService.create(
            any(ExampleCreateRequest.class)
        )
    ).thenReturn(response);

    mockMvc.perform(

        post("/api/examples")

            .contentType(
                MediaType.APPLICATION_JSON
            )

            .content("""
                {
                    "name": "Example A",
                    "description": "Description A"
                }
                """)

    )
        .andExpect(status().isCreated())
        .andExpect(
            header().string(
                "Location",
                "http://localhost/api/examples/1"
            )
        )
        .andExpect(jsonPath("$.id").value(1))
        .andExpect(jsonPath("$.name").value("Example A"));

    verify(exampleService).create(
        any(ExampleCreateRequest.class)
    );
}
```

The Location value assumes
MockMvc's default request host.

Adapt the assertion when using
a custom request origin.

## 54. Testing invalid request data

```java
@Test
void shouldRejectInvalidRequest() throws Exception {

    mockMvc.perform(

        post("/api/examples")

            .contentType(
                MediaType.APPLICATION_JSON
            )

            .content("""
                {
                    "name": "",
                    "description": "Description A"
                }
                """)

    )
        .andExpect(status().isBadRequest());

    verifyNoInteractions(exampleService);
}
```

This test assumes that name
has a @NotBlank constraint.

The service should not be called
when request validation fails.

## 55. Testing PUT

```java
@Test
void shouldUpdateExample() throws Exception {

    ExampleResponse response =
        new ExampleResponse(
            1L,
            "Updated example",
            "Updated description"
        );

    when(
        exampleService.update(
            eq(1L),
            any(ExampleUpdateRequest.class)
        )
    ).thenReturn(response);

    mockMvc.perform(

        put("/api/examples/{id}", 1L)

            .contentType(
                MediaType.APPLICATION_JSON
            )

            .content("""
                {
                    "name": "Updated example",
                    "description": "Updated description"
                }
                """)

    )
        .andExpect(status().isOk())
        .andExpect(
            jsonPath("$.name")
                .value("Updated example")
        );

    verify(exampleService).update(
        eq(1L),
        any(ExampleUpdateRequest.class)
    );
}
```

## 56. Testing DELETE

```java
@Test
void shouldDeleteExample() throws Exception {

    mockMvc.perform(
        delete("/api/examples/{id}", 1L)
    )
        .andExpect(status().isNoContent())
        .andExpect(content().string(""));

    verify(exampleService).delete(1L);
}
```

Mockito void methods do nothing
by default unless configured otherwise.

## 57. Testing missing resources

The service guide currently uses
NoSuchElementException as a
temporary educational exception.

A controller test expecting HTTP 404
requires a corresponding exception
handler.

Example after implementing
the agreed exception mapping:

```java
@Test
void shouldReturnNotFound() throws Exception {

    when(exampleService.findById(99L))
        .thenThrow(
            new NoSuchElementException(
                "Example not found"
            )
        );

    mockMvc.perform(
        get("/api/examples/{id}", 99L)
    )
        .andExpect(status().isNotFound());
}
```

Required import:

```java
import java.util.NoSuchElementException;
```

The test will only pass if
the MVC test context includes
an appropriate exception handler.

Replace the temporary exception
with the final project exception type.

## 58. Security testing

Security tests must keep the
relevant security filters enabled.

Spring Security Test provides
request post-processors.

Example for JWT authentication:

```java
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.jwt;
```

Example request:

```java
mockMvc.perform(

    get("/api/examples")
        .with(jwt())

)
    .andExpect(status().isOk());
```

This assumes:

- A compatible security configuration.
- An authenticated JWT principal.
- Sufficient authorities.
- A configured mock service response.

The jwt() helper simulates
an authenticated JWT.

It does not verify real token
signatures or token issuance.

Dedicated tests should verify:

- Unauthenticated requests.
- Insufficient permissions.
- Authorized requests.
- Resource-level access restrictions.
- Invalid token handling.
- CSRF behavior when applicable.

The final security tests depend
on the agreed authentication model.

## 59. Controller test checklist

| Operation | Scenario | Expected status |
|-----------|----------|-----------------|
| GET all | Resources exist | 200 |
| GET all | Empty collection | 200 |
| GET one | Resource exists | 200 |
| GET one | Resource missing | 404 |
| GET one | Invalid identifier | 400 |
| POST | Valid request | 201 |
| POST | Invalid DTO | 400 |
| POST | Invalid JSON | 400 |
| POST | Duplicate resource | 409 |
| PUT | Valid request | 200 |
| PUT | Missing resource | 404 |
| PUT | Invalid DTO | 400 |
| DELETE | Valid deletion | 204 |
| DELETE | Missing resource | 404 |
| Protected endpoint | No authentication | 401 |
| Protected endpoint | Insufficient permissions | 403 |

Expected error statuses depend
on the final API error contract.

Only implement scenarios relevant
to the actual functional module.

## 60. Integration testing

MockMvc controller tests with
mocked services do not verify:

- PostgreSQL persistence.
- Flyway migrations.
- Actual business logic.
- Database transactions.
- Hibernate relationships.
- Database constraints.
- Real JWT signature validation.

Complete application tests may use:

```java
@SpringBootTest
@AutoConfigureMockMvc
```

Required imports:

```java
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
```

Integration tests should use
an isolated test environment.

The complete testing strategy
will be documented separately.

## 61. Development workflow

For each functional module:

1. Review approved functional requirements.
2. Review the approved MCD and MLD.
3. Identify database dependencies.
4. Implement Flyway migrations.
5. Implement enums when required.
6. Implement JPA entities.
7. Implement repositories.
8. Implement request and response DTOs.
9. Implement DTO mapping.
10. Implement services.
11. Define API endpoints.
12. Implement controllers.
13. Integrate exception handling.
14. Integrate security requirements.
15. Write controller tests.
16. Write integration tests.
17. Document the API contract.
18. Verify frontend integration.
19. Commit the changes.

The workflow may be iterative.

Shared API contracts must be
coordinated between developers.

## 62. Best practices

- Keep controllers lightweight.
- Use resource-oriented URLs.
- Use appropriate HTTP methods.
- Use appropriate HTTP status codes.
- Prefer constructor injection.
- Validate incoming DTOs.
- Return response DTOs.
- Do not expose entities directly.
- Delegate business logic to services.
- Do not access repositories directly.
- Centralize exception handling.
- Centralize security configuration.
- Define pagination limits.
- Validate supported sorting fields.
- Protect sensitive data.
- Document API contracts.
- Test success and error responses.
- Keep shared conventions consistent.

## 63. Symfony equivalents

Spring Boot and Symfony provide
similar controller responsibilities.

### 63.1. Symfony controller

```php
<?php

namespace App\Controller;

use App\Service\ExampleService;

use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\JsonResponse;
use Symfony\Component\Routing\Attribute\Route;

#[Route('/api/examples')]
class ExampleController extends AbstractController
{
    public function __construct(
        private readonly ExampleService $service
    ) {
    }

    #[Route('', methods: ['GET'])]
    public function findAll(): JsonResponse
    {
        return $this->json(
            $this->service->findAll()
        );
    }
}
```

### 63.2. Spring Boot controller

```java
@RestController
@RequestMapping("/api/examples")
public class ExampleController {

    private final ExampleService exampleService;

    public ExampleController(
        ExampleService exampleService
    ) {
        this.exampleService = exampleService;
    }

    @GetMapping
    public ResponseEntity<List<ExampleResponse>> findAll() {

        return ResponseEntity.ok(
            exampleService.findAll()
        );
    }
}
```

### 63.3. Symfony path variables

```php
#[Route('/{id}', methods: ['GET'])]
public function findById(int $id): JsonResponse
{
    return $this->json(
        $this->service->findById($id)
    );
}
```

### 63.4. Spring Boot path variables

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

### 63.5. Symfony request DTO

```php
use Symfony\Component\HttpKernel\Attribute\MapRequestPayload;

#[Route('', methods: ['POST'])]
public function create(
    #[MapRequestPayload]
    ExampleCreateRequest $request
): JsonResponse {

    return $this->json(
        $this->service->create($request),
        201
    );
}
```

### 63.6. Spring Boot request DTO

```java
@PostMapping
public ResponseEntity<ExampleResponse> create(
    @Valid @RequestBody ExampleCreateRequest request
) {

    return ResponseEntity
        .status(HttpStatus.CREATED)
        .body(
            exampleService.create(request)
        );
}
```

### 63.7. Framework comparison

| Spring Boot | Symfony |
|-------------|---------|
| controller/ | src/Controller/ |
| @RestController | Controller / AbstractController |
| @RequestMapping | #[Route] |
| @GetMapping | #[Route(methods: ['GET'])] |
| @PostMapping | #[Route(methods: ['POST'])] |
| @PathVariable | Route parameter |
| @RequestParam | Query parameter / MapQueryParameter |
| @RequestBody | Request payload mapping |
| @Valid | Symfony Validator integration |
| ResponseEntity | Response / JsonResponse |
| Jackson | Symfony Serializer |
| @PreAuthorize | #[IsGranted] |
| @RestControllerAdvice | Exception listener / subscriber |
| MockMvc | Symfony test client |
| @WebMvcTest | Focused HTTP test configuration |
| JUnit | PHPUnit |

The concepts are similar,
but the framework implementations
are not identical.

## 64. C++ equivalents

Standard C++ does not provide
a built-in REST controller framework.

External libraries and frameworks
may provide HTTP routing,
JSON handling and server support.

Examples include:

- Drogon.
- Crow.
- Boost.Beast.

### 64.1. Example using Crow

```cpp
#include "crow.h"

int main() {

    crow::SimpleApp app;

    CROW_ROUTE(app, "/api/examples/<int>")
        .methods(crow::HTTPMethod::GET)
    ([](int id) {

        crow::json::wvalue response;

        response["id"] = id;
        response["name"] = "Example A";

        return crow::response(
            200,
            response
        );

    });

    app.port(8080).multithreaded().run();
}
```

This is a standalone educational
routing example.

It does not implement a real
service or database connection.

Crow is not a dependency of
the IntraVerse Java backend.

### 64.2. Spring Boot equivalent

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

### 64.3. Concept comparison

| Java / Spring Boot | C++ HTTP framework |
|--------------------|--------------------|
| @RestController | Controller or route handler |
| @GetMapping | GET route registration |
| @PathVariable | Route parameter |
| @RequestBody | Parsed request body |
| ResponseEntity | HTTP response object |
| Jackson | External JSON library |
| Spring container | Manual or library-based DI |
| Spring Security | Middleware or security library |
| MockMvc | Framework-specific HTTP testing |

C++ implementation details depend
on the selected framework.

## 65. Official documentation

- [Spring Web MVC](https://docs.spring.io/spring-framework/reference/web/webmvc.html)
- [Annotated Controllers](https://docs.spring.io/spring-framework/reference/web/webmvc/mvc-controller.html)
- [Request Mapping](https://docs.spring.io/spring-framework/reference/web/webmvc/mvc-controller/ann-requestmapping.html)
- [Spring Boot](https://docs.spring.io/spring-boot/)
- [Spring Security](https://docs.spring.io/spring-security/reference/)
- [Spring MVC Testing](https://docs.spring.io/spring-framework/reference/testing/mockmvc.html)
- [Jakarta Bean Validation](https://jakarta.ee/specifications/bean-validation/)
- [Jackson](https://github.com/FasterXML/jackson)
- [HTTP Semantics — RFC 9110](https://www.rfc-editor.org/rfc/rfc9110)
- [HTTP PATCH — RFC 5789](https://www.rfc-editor.org/rfc/rfc5789)
- [JSON Merge Patch — RFC 7396](https://www.rfc-editor.org/rfc/rfc7396)
- [Problem Details — RFC 9457](https://www.rfc-editor.org/rfc/rfc9457)
- [OpenAPI Specification](https://spec.openapis.org/oas/latest.html)
- [Symfony Controllers](https://symfony.com/doc/current/controller.html)
- [Symfony Routing](https://symfony.com/doc/current/routing.html)
- [Crow C++](https://crowcpp.org/)
