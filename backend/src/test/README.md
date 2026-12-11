
# Unit Tests, Integration Tests & Backend Testing

## 1. Overview

This directory contains the automated tests
of the IntraVerse backend.

The purpose of automated testing is to:

- Verify application behavior.
- Validate business rules.
- Detect regressions.
- Verify database operations.
- Validate REST API responses.
- Verify authentication and authorization.
- Improve application reliability.
- Facilitate collaborative development.
- Support continuous integration.

The project uses:

- Java 25.
- Spring Boot 4.2.0.
- Maven.
- PostgreSQL.
- Spring Data JPA.
- Hibernate.
- Flyway.
- Spring Security.

Testing tools include:

- JUnit Jupiter.
- Mockito.
- AssertJ.
- MockMvc.
- Spring Boot Test.
- Spring Security Test.

Testcontainers is an optional additional tool.

The Example entity used throughout this guide
is fictional and intended for educational purposes.

## 2. Directory organization

```text
src/
├── main/
│   ├── java/
│   │   └── com/intraverse/backend/
│   └── resources/
│       ├── application.properties
│       └── db/migration/
│
└── test/
    ├── README.md
    ├── java/
    │   └── com/intraverse/backend/
    │       ├── config/
    │       ├── controller/
    │       ├── dto/
    │       ├── entity/
    │       ├── enums/
    │       ├── exception/
    │       ├── repository/
    │       ├── security/
    │       ├── service/
    │       ├── integration/
    │       └── BackendApplicationTests.java
    │
    └── resources/
        ├── application-test.properties
        └── fixtures/
```

The test package structure should generally
mirror the application package structure.

## 3. Naming conventions

| Element | Convention | Example |
|---------|------------|---------|
| Unit test class | ClassNameTest | ExampleServiceTest |
| Repository test | RepositoryNameTest | ExampleRepositoryTest |
| Controller test | ControllerNameTest | ExampleControllerTest |
| Integration test | FeatureIntegrationTest | ExampleIntegrationTest |
| Test method | should + expected behavior | shouldCreateExample |
| Test configuration | NameTestConfig | DatabaseTestConfig |
| Test fixture | Descriptive name | examples.json |

Test names should describe expected behavior.

Good examples:

```java
shouldCreateExample()
shouldRejectDuplicateName()
shouldReturnNotFoundWhenExampleDoesNotExist()
shouldRejectUnauthenticatedRequest()
```

Avoid unclear names:

```java
test1()
testExample()
check()
```

## 4. Maven dependencies

Spring Boot 4 provides specialized test starters.

The existing project pom.xml includes
the following testing dependencies.

### 4.1. Spring Data JPA tests

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-jpa-test</artifactId>
    <scope>test</scope>
</dependency>
```

Used for repository and persistence tests.

### 4.2. Spring MVC tests

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webmvc-test</artifactId>
    <scope>test</scope>
</dependency>
```

Used for controller and HTTP response tests.

### 4.3. Spring Security tests

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-security-test</artifactId>
    <scope>test</scope>
</dependency>
```

Used for authentication and authorization tests.

### 4.4. OAuth2 Resource Server tests

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-security-oauth2-resource-server-test</artifactId>
    <scope>test</scope>
</dependency>
```

Used for testing secured resource server endpoints.

### 4.5. Validation tests

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-validation-test</artifactId>
    <scope>test</scope>
</dependency>
```

Used for Jakarta Bean Validation tests.

### 4.6. Flyway tests

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-flyway-test</artifactId>
    <scope>test</scope>
</dependency>
```

Used for migration-related testing.

### 4.7. Actuator tests

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-actuator-test</artifactId>
    <scope>test</scope>
</dependency>
```

Used for management and monitoring tests.

The test scope prevents these dependencies
from becoming ordinary production dependencies.

Inspect the Maven dependency tree
before adding redundant testing libraries.

## 5. Testing architecture

```text
HTTP Request
     |
     v
Security
     |
     v
Controller
     |
     v
DTO Validation
     |
     v
Service
     |
     v
Repository
     |
     v
PostgreSQL
```

Each layer can be tested independently.

| Layer | What should be tested |
|-------|-----------------------|
| Entity | Domain behavior |
| Enum | Custom enum behavior |
| DTO | Validation constraints |
| Mapper | Data conversion |
| Repository | Database queries |
| Service | Business rules |
| Controller | HTTP contract |
| Exception | Error responses |
| Security | Access control |
| Config | Configuration binding |
| Integration | Interactions between layers |

## 6. Types of tests

### 6.1. Unit tests

Test an isolated class or method.

Characteristics:

- Fast execution.
- No real database.
- No HTTP server.
- Usually no Spring application context.
- Dependencies may be mocked.

Example:

Testing whether ExampleService
rejects a duplicate name.

### 6.2. Slice tests

Load a selected part of the Spring application.

Examples:

- DataJpaTest.
- WebMvcTest.
- JsonTest.

They test framework behavior without
loading the entire application.

### 6.3. Integration tests

Verify that multiple components
work together correctly.

Examples:

- Service and repository.
- Repository and PostgreSQL.
- Controller and service.
- Flyway and Hibernate.
- Security and REST endpoints.

### 6.4. End-to-end tests

Verify a complete application workflow.

Example:

```text
User signs in
    |
    v
User creates a resource
    |
    v
Frontend sends HTTP request
    |
    v
Backend validates request
    |
    v
PostgreSQL stores resource
    |
    v
Frontend displays result
```

Browser-based end-to-end testing
is outside the scope of this backend guide.

## 7. The testing pyramid

```text
             /\
            /  \
           / E2E\
          /------\
         /        \
        /Integration\
       /------------\
      /              \
     /   Unit Tests   \
    /__________________\
```

Prefer many fast unit tests,
targeted integration tests
and selected end-to-end tests.

The appropriate distribution depends
on application complexity and risk.

## 8. JUnit Jupiter

JUnit provides the testing framework
used to execute Java tests.

Basic import:

```java
import org.junit.jupiter.api.Test;
```

Example:

```java
class ExampleTest {

    @Test
    void shouldAddTwoNumbers() {

        int result = 2 + 3;

        assertEquals(5, result);
    }
}
```

Required static import:

```java
import static org.junit.jupiter.api.Assertions.assertEquals;
```

JUnit discovers and executes
methods annotated with Test.

## 9. Test lifecycle annotations

| Annotation | Purpose |
|------------|---------|
| @Test | Declares a test |
| @BeforeEach | Runs before each test |
| @AfterEach | Runs after each test |
| @BeforeAll | Runs once before all tests |
| @AfterAll | Runs once after all tests |
| @DisplayName | Defines a readable test name |
| @Nested | Groups related tests |
| @ParameterizedTest | Runs a test with multiple inputs |
| @Disabled | Temporarily disables a test |
| @Tag | Categorizes a test |
| @Timeout | Defines a test execution timeout |

Example:

```java
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

class ExampleTest {

    private Example example;

    @BeforeEach
    void setUp() {

        example = new Example(
            "Example",
            "Description"
        );
    }

    @Test
    void shouldHaveCorrectName() {

        assertEquals(
            "Example",
            example.getName()
        );
    }
}
```

Each test should start
from a predictable state.

## 10. BeforeAll and AfterAll

```java
@BeforeAll
static void initializeResources() {

    // Initialize shared test resources.
}

@AfterAll
static void releaseResources() {

    // Release shared test resources.
}
```

These methods are normally static
with the default JUnit lifecycle.

JUnit also supports a per-class
test instance lifecycle.

Do not share mutable test data
between unrelated tests.

## 11. Arrange, Act, Assert

The AAA pattern organizes tests
into three logical sections.

### Arrange

Prepare inputs and dependencies.

### Act

Execute the behavior being tested.

### Assert

Verify the expected result.

Example:

```java
@Test
void shouldUpdateExampleName() {

    // Arrange

    Example example = new Example(
        "Original name",
        "Description"
    );

    // Act

    example.setName("Updated name");

    // Assert

    assertEquals(
        "Updated name",
        example.getName()
    );
}
```

Keep tests focused on one
logical behavior.

## 12. Given, When, Then

An alternative testing convention:

```java
@Test
void shouldUpdateExampleName() {

    // Given

    Example example = new Example(
        "Original name",
        "Description"
    );

    // When

    example.setName("Updated name");

    // Then

    assertEquals(
        "Updated name",
        example.getName()
    );
}
```

| AAA | BDD |
|-----|-----|
| Arrange | Given |
| Act | When |
| Assert | Then |

Choose a consistent convention
across the project.

## 13. JUnit assertions

Required import:

```java
import static org.junit.jupiter.api.Assertions.*;
```

### Equality

```java
assertEquals("Example", example.getName());
```

### Inequality

```java
assertNotEquals("Other", example.getName());
```

### Boolean conditions

```java
assertTrue(result);
assertFalse(result);
```

### Null values

```java
assertNull(result);
assertNotNull(result);
```

### Object identity

```java
assertSame(expectedObject, actualObject);
assertNotSame(firstObject, secondObject);
```

### Collections

```java
assertIterableEquals(
    List.of("A", "B"),
    result
);
```

### Multiple assertions

```java
assertAll(

    () -> assertEquals(
        "Example",
        example.getName()
    ),

    () -> assertEquals(
        "Description",
        example.getDescription()
    )

);
```

assertAll reports multiple assertion
failures from the same group.

## 14. Testing exceptions

JUnit provides assertThrows.

```java
@Test
void shouldRejectInvalidOperation() {

    IllegalArgumentException exception =
        assertThrows(

            IllegalArgumentException.class,

            () -> {
                throw new IllegalArgumentException(
                    "Invalid operation"
                );
            }

        );

    assertEquals(
        "Invalid operation",
        exception.getMessage()
    );
}
```

In a real test, the lambda should
invoke the application behavior
expected to throw the exception.

Do not manually throw the exception
inside the test merely to make it pass.

## 15. Testing successful execution

```java
assertDoesNotThrow(
    () -> example.setName("Valid name")
);
```

When a method returns a value,
prefer verifying the returned value
or resulting state as well.

## 16. AssertJ

AssertJ provides fluent assertions.

Required import:

```java
import static org.assertj.core.api.Assertions.assertThat;
```

Examples:

```java
assertThat(example.getName())
    .isEqualTo("Example");
```

```java
assertThat(example.getDescription())
    .isNotNull()
    .isNotBlank();
```

```java
assertThat(results)
    .hasSize(2)
    .contains("Example A");
```

```java
assertThat(results)
    .extracting(Example::getName)
    .containsExactly(
        "Example A",
        "Example B"
    );
```

AssertJ can improve readability
when testing objects and collections.

## 17. AssertJ exception assertions

Required import:

```java
import static org.assertj.core.api.Assertions.assertThatThrownBy;
```

Example:

```java
assertThatThrownBy(
    () -> exampleService.findById(999L)
)
    .isInstanceOf(
        NoSuchElementException.class
    )
    .hasMessageContaining("999");
```

Use the actual exception type
defined by the final application.

## 18. DisplayName

```java
import org.junit.jupiter.api.DisplayName;
```

Example:

```java
@Test
@DisplayName("An example name can be updated")
void shouldUpdateExampleName() {

    // Test implementation.
}
```

DisplayName improves test report
readability.

## 19. Parameterized tests

Parameterized tests execute the same
behavior with multiple input values.

Required imports:

```java
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
```

Example:

```java
@ParameterizedTest
@ValueSource(strings = {
    "Example A",
    "Example B",
    "Example C"
})
void shouldAcceptDifferentNames(String name) {

    Example example = new Example(
        name,
        "Description"
    );

    assertEquals(
        name,
        example.getName()
    );
}
```

Each supplied value produces
a separate test invocation.

## 20. CSV source

Required import:

```java
import org.junit.jupiter.params.provider.CsvSource;
```

Example:

```java
@ParameterizedTest
@CsvSource({
    "2, 3, 5",
    "5, 5, 10",
    "10, 20, 30"
})
void shouldAddNumbers(
    int first,
    int second,
    int expected
) {

    assertEquals(
        expected,
        first + second
    );
}
```

CsvSource is useful for testing
multiple input and output combinations.

## 21. Null and empty inputs

Required imports:

```java
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;
```

Example:

```java
@ParameterizedTest
@NullAndEmptySource
@ValueSource(strings = {
    " ",
    "   "
})
void shouldRejectBlankNames(String name) {

    ExampleCreateRequest request =
        new ExampleCreateRequest(
            name,
            "Description"
        );

    assertThat(validator.validate(request))
        .anyMatch(violation ->
            violation.getPropertyPath()
                .toString()
                .equals("name")
        );
}
```

This example assumes the Validator
setup described in section 27.

## 22. Enum source

Required import:

```java
import org.junit.jupiter.params.provider.EnumSource;
```

Example:

```java
@ParameterizedTest
@EnumSource(ExampleStatus.class)
void shouldConvertStatusToString(
    ExampleStatus status
) {

    assertEquals(

        status,

        ExampleStatus.valueOf(
            status.name()
        )

    );
}
```

This demonstrates EnumSource.

In practice, prioritize testing
custom enum methods and business behavior
rather than Java's built-in enum operations.

## 23. Nested tests

Required import:

```java
import org.junit.jupiter.api.Nested;
```

Example:

```java
class ExampleServiceTest {

    @Nested
    class CreationTests {

        @Test
        void shouldCreateExample() {

            // Test implementation.
        }

        @Test
        void shouldRejectDuplicateName() {

            // Test implementation.
        }
    }

    @Nested
    class DeletionTests {

        @Test
        void shouldDeleteExistingExample() {

            // Test implementation.
        }

        @Test
        void shouldRejectMissingExample() {

            // Test implementation.
        }
    }
}
```

Nested tests help organize
large test classes by feature.

## 24. Entity tests

File:

`entity/ExampleTest.java`

```java
package com.intraverse.backend.entity;

import org.junit.jupiter.api.Test;

import com.intraverse.backend.enums.ExampleStatus;

import static org.junit.jupiter.api.Assertions.*;

class ExampleTest {

    @Test
    void shouldCreateExampleWithDraftStatus() {

        Example example = new Example(
            "Example",
            "Description"
        );

        assertAll(

            () -> assertEquals(
                "Example",
                example.getName()
            ),

            () -> assertEquals(
                "Description",
                example.getDescription()
            ),

            () -> assertEquals(
                ExampleStatus.DRAFT,
                example.getStatus()
            )

        );
    }

    @Test
    void shouldUpdateName() {

        Example example = new Example(
            "Original name",
            "Description"
        );

        example.setName("Updated name");

        assertEquals(
            "Updated name",
            example.getName()
        );
    }
}
```

These tests do not require Spring,
Hibernate or PostgreSQL.

They assume the fictional Example
constructor initializes the DRAFT status.

## 25. DTO tests

DTO tests verify validation rules
and data conversion.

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

Important:

Creating a DTO directly with new
does not automatically execute
Jakarta Bean Validation.

Validation must be triggered
explicitly or by framework integration.

## 26. Jakarta Validator

Required imports:

```java
import jakarta.validation.Validation;
import jakarta.validation.Validator;
import jakarta.validation.ValidatorFactory;
import jakarta.validation.ConstraintViolation;
```

Example:

```java
ValidatorFactory factory =
    Validation.buildDefaultValidatorFactory();

Validator validator =
    factory.getValidator();
```

Validate an object:

```java
Set<ConstraintViolation<ExampleCreateRequest>>
    violations = validator.validate(request);
```

Required additional import:

```java
import java.util.Set;
```

An empty set means that
no validation violations were found.

Close the ValidatorFactory
when it is no longer needed.

## 27. Complete DTO validation test

File:

`dto/ExampleCreateRequestTest.java`

```java
package com.intraverse.backend.dto;

import jakarta.validation.Validation;
import jakarta.validation.Validator;
import jakarta.validation.ValidatorFactory;

import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.Test;

import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;

import com.intraverse.backend.dto.example.ExampleCreateRequest;

import static org.assertj.core.api.Assertions.assertThat;

class ExampleCreateRequestTest {

    private static ValidatorFactory factory;

    private static Validator validator;

    @BeforeAll
    static void setUp() {

        factory =
            Validation.buildDefaultValidatorFactory();

        validator = factory.getValidator();
    }

    @AfterAll
    static void tearDown() {

        factory.close();
    }

    @Test
    void shouldAcceptValidRequest() {

        ExampleCreateRequest request =
            new ExampleCreateRequest(
                "Example",
                "Description"
            );

        assertThat(
            validator.validate(request)
        ).isEmpty();
    }

    @ParameterizedTest
    @NullAndEmptySource
    @ValueSource(strings = {" ", "   "})
    void shouldRejectBlankName(String name) {

        ExampleCreateRequest request =
            new ExampleCreateRequest(
                name,
                "Description"
            );

        assertThat(
            validator.validate(request)
        ).anyMatch(violation ->
            violation.getPropertyPath()
                .toString()
                .equals("name")
        );
    }

    @Test
    void shouldRejectNameLongerThan100Characters() {

        ExampleCreateRequest request =
            new ExampleCreateRequest(
                "A".repeat(101),
                "Description"
            );

        assertThat(
            validator.validate(request)
        ).anyMatch(violation ->
            violation.getPropertyPath()
                .toString()
                .equals("name")
        );
    }

    @Test
    void shouldAcceptNameWith100Characters() {

        ExampleCreateRequest request =
            new ExampleCreateRequest(
                "A".repeat(100),
                "Description"
            );

        assertThat(
            validator.validate(request)
        ).isEmpty();
    }

    @Test
    void shouldRejectDescriptionLongerThan500Characters() {

        ExampleCreateRequest request =
            new ExampleCreateRequest(
                "Example",
                "A".repeat(501)
            );

        assertThat(
            validator.validate(request)
        ).anyMatch(violation ->
            violation.getPropertyPath()
                .toString()
                .equals("description")
        );
    }

    @Test
    void shouldAcceptNullDescription() {

        ExampleCreateRequest request =
            new ExampleCreateRequest(
                "Example",
                null
            );

        assertThat(
            validator.validate(request)
        ).isEmpty();
    }
}
```

## 28. Boundary value testing

Boundary tests verify values
around a validation limit.

For a name limited to 100 characters:

| Input | Expected result |
|-------|-----------------|
| null | Invalid |
| Empty string | Invalid |
| Whitespace | Invalid |
| 1 character | Valid |
| 99 characters | Valid |
| 100 characters | Valid |
| 101 characters | Invalid |

For an optional description
limited to 500 characters:

| Input | Expected result |
|-------|-----------------|
| null | Valid |
| Empty string | Valid |
| 499 characters | Valid |
| 500 characters | Valid |
| 501 characters | Invalid |

Test both accepted and rejected
boundary values.

## 29. Mapper tests

File:

`dto/ExampleMapperTest.java`

```java
package com.intraverse.backend.dto;

import org.junit.jupiter.api.Test;

import com.intraverse.backend.dto.example.ExampleCreateRequest;
import com.intraverse.backend.dto.example.ExampleResponse;
import com.intraverse.backend.dto.example.ExampleMapper;
import com.intraverse.backend.entity.Example;
import com.intraverse.backend.enums.ExampleStatus;

import static org.assertj.core.api.Assertions.assertThat;

class ExampleMapperTest {

    @Test
    void shouldMapRequestToEntity() {

        ExampleCreateRequest request =
            new ExampleCreateRequest(
                "Example",
                "Description"
            );

        Example result =
            ExampleMapper.toEntity(request);

        assertThat(result.getName())
            .isEqualTo("Example");

        assertThat(result.getDescription())
            .isEqualTo("Description");

        assertThat(result.getStatus())
            .isEqualTo(ExampleStatus.DRAFT);
    }

    @Test
    void shouldMapEntityToResponse() {

        Example example = new Example(
            "Example",
            "Description"
        );

        ExampleResponse response =
            ExampleMapper.toResponse(example);

        assertThat(response.name())
            .isEqualTo("Example");

        assertThat(response.description())
            .isEqualTo("Description");

        assertThat(response.status())
            .isEqualTo(ExampleStatus.DRAFT);
    }
}
```

Mapper tests should also verify
that sensitive entity fields
are not exposed through response DTOs.

## 30. Mockito

Mockito creates test doubles
for application dependencies.

Example production architecture:

```text
ExampleService
      |
      v
ExampleRepository
      |
      v
PostgreSQL
```

Unit test architecture:

```text
ExampleService
      |
      v
Mock ExampleRepository
```

The service is real.

The repository is simulated.

No database connection is required.

## 31. Types of test doubles

| Type | Description |
|------|-------------|
| Dummy | Object passed but not used |
| Stub | Returns predefined results |
| Mock | Simulates behavior and supports interaction verification |
| Spy | Wraps an object and can observe or override behavior |
| Fake | Simplified working implementation |

Mockito mocks can be used
both for stubbing responses
and verifying interactions.

## 32. Mockito annotations

| Annotation | Purpose |
|------------|---------|
| @Mock | Creates a mock |
| @InjectMocks | Creates an object and injects available mocks |
| @Spy | Creates a spy |
| @Captor | Captures method arguments |
| @ExtendWith | Registers a JUnit extension |
| @MockitoBean | Overrides or creates a bean in a Spring test context |

MockitoBean belongs to Spring Test,
not to the core Mockito annotation package.

## 33. MockitoExtension

Required imports:

```java
import org.junit.jupiter.api.extension.ExtendWith;

import org.mockito.Mock;
import org.mockito.InjectMocks;
import org.mockito.junit.jupiter.MockitoExtension;
```

Example:

```java
@ExtendWith(MockitoExtension.class)
class ExampleServiceTest {

    @Mock
    private ExampleRepository exampleRepository;

    @InjectMocks
    private ExampleService exampleService;
}
```

Mockito initializes the mock
and injects it into the service.

Spring is not started.

## 34. Manual mock creation

Required import:

```java
import static org.mockito.Mockito.mock;
```

Example:

```java
ExampleRepository repository =
    mock(ExampleRepository.class);

ExampleService service =
    new ExampleService(repository);
```

Manual constructor injection
is also a valid testing approach.

It makes dependency construction explicit.

## 35. Stubbing repository behavior

Required import:

```java
import static org.mockito.Mockito.when;
```

Example:

```java
Example example = new Example(
    "Example",
    "Description"
);

when(
    exampleRepository.findById(1L)
)
    .thenReturn(
        Optional.of(example)
    );
```

When the service calls findById(1L),
Mockito returns the configured result.

## 36. Simulating missing data

```java
when(
    exampleRepository.findById(999L)
)
    .thenReturn(
        Optional.empty()
    );
```

This allows the service test
to verify missing-resource behavior
without querying PostgreSQL.

## 37. Argument matchers

Required imports:

```java
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
```

Examples:

```java
when(
    exampleRepository.findById(anyLong())
)
    .thenReturn(Optional.empty());
```

```java
when(
    exampleRepository.existsByName(anyString())
)
    .thenReturn(false);
```

```java
when(
    exampleRepository.existsByNameAndIdNot(
        eq("Example"),
        anyLong()
    )
)
    .thenReturn(false);
```

When using argument matchers,
all arguments of the same invocation
must use compatible matchers.

Avoid overly broad matchers
when exact argument values matter.

## 38. Returning the saved entity

Example:

```java
when(
    exampleRepository.save(
        any(Example.class)
    )
)
    .thenAnswer(
        invocation -> invocation.getArgument(0)
    );
```

Mockito returns the entity
passed to the save method.

This does not simulate:

- Database-generated identifiers.
- Database constraints.
- Hibernate lifecycle callbacks.
- Transaction behavior.

Those require persistence
or integration tests.

## 39. Verifying method calls

Required import:

```java
import static org.mockito.Mockito.verify;
```

Example:

```java
verify(exampleRepository)
    .findById(1L);
```

Verify the number of calls:

```java
verify(exampleRepository, times(1))
    .findById(1L);
```

Verify that a method was not called:

```java
verify(exampleRepository, never())
    .save(any(Example.class));
```

Required additional imports:

```java
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.never;
```

Interaction verification is useful
when the interaction itself matters.

Avoid verifying every internal
implementation detail unnecessarily.

## 40. Simulating exceptions

```java
when(
    exampleRepository.findById(1L)
)
    .thenThrow(
        new IllegalStateException(
            "Simulated repository failure"
        )
    );
```

For void methods:

```java
doThrow(
    new IllegalStateException(
        "Simulated deletion failure"
    )
)
    .when(exampleRepository)
    .delete(any(Example.class));
```

Required import:

```java
import static org.mockito.Mockito.doThrow;
```

Use realistic exception types
for the dependency being tested.

## 41. ArgumentCaptor

ArgumentCaptor captures values
passed to a mocked dependency.

Required import:

```java
import org.mockito.ArgumentCaptor;
```

Example:

```java
ArgumentCaptor<Example> captor =
    ArgumentCaptor.forClass(
        Example.class
    );

verify(exampleRepository)
    .save(captor.capture());

Example savedExample =
    captor.getValue();

assertThat(savedExample.getName())
    .isEqualTo("Example");
```

This verifies the entity created
by the service before persistence.

## 42. Service unit tests

Service tests verify business logic.

Typical scenarios:

- Successful creation.
- Duplicate name.
- Resource found.
- Resource not found.
- Empty resource list.
- Successful update.
- Invalid update.
- Successful deletion.
- Invalid status transition.
- Authorization-related business rules.

Do not use SpringBootTest
when an isolated Mockito test
is sufficient.

## 43. Complete service test class

File:

`service/ExampleServiceTest.java`

```java
package com.intraverse.backend.service;

import java.util.List;
import java.util.Optional;
import java.util.NoSuchElementException;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;

import org.mockito.Mock;
import org.mockito.InjectMocks;
import org.mockito.ArgumentCaptor;
import org.mockito.junit.jupiter.MockitoExtension;

import com.intraverse.backend.entity.Example;
import com.intraverse.backend.enums.ExampleStatus;
import com.intraverse.backend.repository.ExampleRepository;

import com.intraverse.backend.dto.example.ExampleCreateRequest;
import com.intraverse.backend.dto.example.ExampleUpdateRequest;
import com.intraverse.backend.dto.example.ExampleResponse;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.Mockito.*;
import static org.mockito.ArgumentMatchers.any;

@ExtendWith(MockitoExtension.class)
class ExampleServiceTest {

    @Mock
    private ExampleRepository exampleRepository;

    @InjectMocks
    private ExampleService exampleService;

    @Test
    void shouldCreateExample() {

        // Arrange

        ExampleCreateRequest request =
            new ExampleCreateRequest(
                "Example",
                "Description"
            );

        when(
            exampleRepository.existsByName(
                "Example"
            )
        ).thenReturn(false);

        when(
            exampleRepository.save(
                any(Example.class)
            )
        ).thenAnswer(
            invocation -> invocation.getArgument(0)
        );

        // Act

        ExampleResponse response =
            exampleService.create(request);

        // Assert

        assertThat(response.name())
            .isEqualTo("Example");

        assertThat(response.description())
            .isEqualTo("Description");

        assertThat(response.status())
            .isEqualTo(ExampleStatus.DRAFT);

        verify(exampleRepository)
            .save(any(Example.class));
    }

    @Test
    void shouldRejectDuplicateName() {

        ExampleCreateRequest request =
            new ExampleCreateRequest(
                "Example",
                "Description"
            );

        when(
            exampleRepository.existsByName(
                "Example"
            )
        ).thenReturn(true);

        assertThatThrownBy(
            () -> exampleService.create(request)
        )
            .isInstanceOf(
                IllegalArgumentException.class
            )
            .hasMessageContaining(
                "already exists"
            );

        verify(exampleRepository, never())
            .save(any(Example.class));
    }

    @Test
    void shouldFindExampleById() {

        Example example = new Example(
            "Example",
            "Description"
        );

        when(
            exampleRepository.findById(1L)
        ).thenReturn(
            Optional.of(example)
        );

        ExampleResponse response =
            exampleService.findById(1L);

        assertThat(response.name())
            .isEqualTo("Example");
    }

    @Test
    void shouldRejectMissingExample() {

        when(
            exampleRepository.findById(999L)
        ).thenReturn(
            Optional.empty()
        );

        assertThatThrownBy(
            () -> exampleService.findById(999L)
        )
            .isInstanceOf(
                NoSuchElementException.class
            )
            .hasMessageContaining("999");
    }

    @Test
    void shouldReturnAllExamples() {

        when(
            exampleRepository.findAll()
        ).thenReturn(

            List.of(

                new Example(
                    "Example A",
                    "Description A"
                ),

                new Example(
                    "Example B",
                    "Description B"
                )

            )
        );

        List<ExampleResponse> responses =
            exampleService.findAll();

        assertThat(responses)
            .hasSize(2)
            .extracting(ExampleResponse::name)
            .containsExactly(
                "Example A",
                "Example B"
            );
    }

    @Test
    void shouldReturnEmptyList() {

        when(
            exampleRepository.findAll()
        ).thenReturn(
            List.of()
        );

        assertThat(
            exampleService.findAll()
        ).isEmpty();
    }

    @Test
    void shouldUpdateExample() {

        Example example = new Example(
            "Original name",
            "Original description"
        );

        ExampleUpdateRequest request =
            new ExampleUpdateRequest(
                "Updated name",
                "Updated description"
            );

        when(
            exampleRepository.findById(1L)
        ).thenReturn(
            Optional.of(example)
        );

        when(
            exampleRepository.existsByNameAndIdNot(
                "Updated name",
                1L
            )
        ).thenReturn(false);

        ExampleResponse response =
            exampleService.update(
                1L,
                request
            );

        assertThat(response.name())
            .isEqualTo("Updated name");

        assertThat(response.description())
            .isEqualTo("Updated description");

        assertThat(example.getName())
            .isEqualTo("Updated name");
    }

    @Test
    void shouldRejectDuplicateNameDuringUpdate() {

        Example example = new Example(
            "Original name",
            "Description"
        );

        ExampleUpdateRequest request =
            new ExampleUpdateRequest(
                "Existing name",
                "Description"
            );

        when(
            exampleRepository.findById(1L)
        ).thenReturn(
            Optional.of(example)
        );

        when(
            exampleRepository.existsByNameAndIdNot(
                "Existing name",
                1L
            )
        ).thenReturn(true);

        assertThatThrownBy(
            () -> exampleService.update(
                1L,
                request
            )
        ).isInstanceOf(
            IllegalArgumentException.class
        );

        assertThat(example.getName())
            .isEqualTo("Original name");
    }

    @Test
    void shouldDeleteExistingExample() {

        Example example = new Example(
            "Example",
            "Description"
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

    @Test
    void shouldRejectDeletionOfMissingExample() {

        when(
            exampleRepository.findById(999L)
        ).thenReturn(
            Optional.empty()
        );

        assertThatThrownBy(
            () -> exampleService.delete(999L)
        ).isInstanceOf(
            NoSuchElementException.class
        );

        verify(exampleRepository, never())
            .delete(any(Example.class));
    }

    @Test
    void shouldSaveCorrectEntity() {

        ExampleCreateRequest request =
            new ExampleCreateRequest(
                "Example",
                "Description"
            );

        when(
            exampleRepository.existsByName(
                "Example"
            )
        ).thenReturn(false);

        when(
            exampleRepository.save(
                any(Example.class)
            )
        ).thenAnswer(
            invocation -> invocation.getArgument(0)
        );

        exampleService.create(request);

        ArgumentCaptor<Example> captor =
            ArgumentCaptor.forClass(
                Example.class
            );

        verify(exampleRepository)
            .save(captor.capture());

        assertThat(
            captor.getValue().getName()
        ).isEqualTo("Example");
    }
}
```

This test class follows the fictional
service introduced in the service guide.

The exception types must be updated
if the final implementation uses
custom application exceptions.

## 44. Testing status transitions

Example business rules:

```text
DRAFT --> ACTIVE --> ARCHIVED
```

Test a valid transition:

```java
@Test
void shouldActivateDraftExample() {

    Example example = new Example(
        "Example",
        "Description"
    );

    example.setStatus(
        ExampleStatus.DRAFT
    );

    when(
        exampleRepository.findById(1L)
    ).thenReturn(
        Optional.of(example)
    );

    ExampleResponse response =
        exampleService.activate(1L);

    assertThat(response.status())
        .isEqualTo(ExampleStatus.ACTIVE);
}
```

Test an invalid transition:

```java
@Test
void shouldRejectActivationOfArchivedExample() {

    Example example = new Example(
        "Example",
        "Description"
    );

    example.setStatus(
        ExampleStatus.ARCHIVED
    );

    when(
        exampleRepository.findById(1L)
    ).thenReturn(
        Optional.of(example)
    );

    assertThatThrownBy(
        () -> exampleService.activate(1L)
    ).isInstanceOf(
        IllegalStateException.class
    );

    assertThat(example.getStatus())
        .isEqualTo(ExampleStatus.ARCHIVED);
}
```

These status rules are fictional.

The actual IntraVerse status transitions
must follow approved business requirements.

## 45. Testing transactional behavior

A Mockito unit test does not
activate Spring transaction proxies.

It cannot prove that:

- A transaction starts.
- A transaction commits.
- A transaction rolls back.
- Hibernate dirty checking persists changes.
- Database constraints are enforced.

These behaviors require integration tests
with a real persistence context.

## 46. Repository tests

Repository tests verify:

- Entity persistence.
- Entity retrieval.
- Derived queries.
- JPQL queries.
- Native SQL queries.
- Pagination.
- Sorting.
- Database constraints.
- Entity relationships.

Spring Boot provides DataJpaTest
for JPA-focused testing.

Spring Boot 4 import:

```java
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
```

DataJpaTest loads the relevant
persistence components.

It does not normally load
all application services and controllers.

## 47. Test database strategy

Possible approaches:

| Approach | Advantages | Limitations |
|----------|------------|-------------|
| H2 | Fast and lightweight | PostgreSQL differences |
| Dedicated PostgreSQL database | Real database behavior | Manual infrastructure |
| PostgreSQL Testcontainers | Isolated and reproducible | Requires Docker |

IntraVerse uses PostgreSQL.

PostgreSQL-based tests are recommended
for persistence behavior and Flyway migrations.

H2 should not be considered
a complete PostgreSQL substitute.

Differences may include:

- SQL syntax.
- Database-specific types.
- Constraints.
- Indexes.
- Functions.
- Transaction behavior.

## 48. Test environment configuration

File:

`src/test/resources/application-test.properties`

Illustrative configuration:

```properties
spring.datasource.url=${TEST_DB_URL}
spring.datasource.username=${TEST_DB_USERNAME}
spring.datasource.password=${TEST_DB_PASSWORD}

spring.jpa.hibernate.ddl-auto=validate
spring.jpa.open-in-view=false

spring.flyway.enabled=true
spring.flyway.locations=classpath:db/migration
spring.flyway.clean-disabled=true

logging.level.root=WARN
```

Activate the test profile:

```java
@ActiveProfiles("test")
```

Required import:

```java
import org.springframework.test.context.ActiveProfiles;
```

The test database must be isolated
from development and production databases.

## 49. Preventing database replacement

Required import:

```java
import org.springframework.boot.jdbc.test.autoconfigure.AutoConfigureTestDatabase;
```

Example:

```java
@DataJpaTest
@ActiveProfiles("test")
@AutoConfigureTestDatabase(
    replace = AutoConfigureTestDatabase.Replace.NONE
)
class ExampleRepositoryTest {

}
```

This explicitly prevents
automatic replacement of the
configured test DataSource.

Ensure that the configured database
is safe for automated testing.

## 50. Complete repository test

File:

`repository/ExampleRepositoryTest.java`

```java
package com.intraverse.backend.repository;

import java.util.List;
import java.util.Optional;

import org.junit.jupiter.api.Test;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.boot.jdbc.test.autoconfigure.AutoConfigureTestDatabase;
import org.springframework.test.context.ActiveProfiles;

import com.intraverse.backend.entity.Example;

import static org.assertj.core.api.Assertions.assertThat;

@DataJpaTest
@ActiveProfiles("test")
@AutoConfigureTestDatabase(
    replace = AutoConfigureTestDatabase.Replace.NONE
)
class ExampleRepositoryTest {

    @Autowired
    private ExampleRepository exampleRepository;

    @Test
    void shouldPersistExample() {

        Example example = new Example(
            "Repository example",
            "Description"
        );

        Example saved =
            exampleRepository.saveAndFlush(
                example
            );

        assertThat(saved.getId())
            .isNotNull();

        assertThat(saved.getName())
            .isEqualTo("Repository example");
    }

    @Test
    void shouldFindExampleById() {

        Example saved =
            exampleRepository.saveAndFlush(

                new Example(
                    "Find example",
                    "Description"
                )

            );

        Optional<Example> result =
            exampleRepository.findById(
                saved.getId()
            );

        assertThat(result)
            .isPresent();

        assertThat(
            result.orElseThrow().getName()
        ).isEqualTo("Find example");
    }

    @Test
    void shouldDetectExistingName() {

        exampleRepository.saveAndFlush(

            new Example(
                "Existing example",
                "Description"
            )

        );

        assertThat(
            exampleRepository.existsByName(
                "Existing example"
            )
        ).isTrue();
    }

    @Test
    void shouldReturnFalseForMissingName() {

        assertThat(
            exampleRepository.existsByName(
                "Nonexistent example"
            )
        ).isFalse();
    }

    @Test
    void shouldDeleteExample() {

        Example saved =
            exampleRepository.saveAndFlush(

                new Example(
                    "Delete example",
                    "Description"
                )

            );

        Long id = saved.getId();

        exampleRepository.delete(saved);

        exampleRepository.flush();

        assertThat(
            exampleRepository.findById(id)
        ).isEmpty();
    }
}
```

This example requires the fictional
Example table and its Flyway migration.

It also requires a JpaRepository-based
ExampleRepository.

## 51. Flush and persistence context

Hibernate may delay SQL execution
until a flush occurs.

Example:

```java
exampleRepository.save(example);
```

This does not always guarantee
that every pending SQL operation
has already been executed.

Explicit flush:

```java
exampleRepository.flush();
```

Or:

```java
exampleRepository.saveAndFlush(example);
```

A persistence context can also
return an already-managed entity
without reloading it from PostgreSQL.

To verify a database reload:

```java
@Autowired
private EntityManager entityManager;
```

```java
Example saved =
    exampleRepository.saveAndFlush(example);

Long id = saved.getId();

entityManager.clear();

Example reloaded =
    exampleRepository.findById(id)
        .orElseThrow();

assertThat(reloaded.getName())
    .isEqualTo(example.getName());
```

Required import:

```java
import jakarta.persistence.EntityManager;
```

Flushing and clearing help
avoid false-positive persistence tests.

## 52. Testing database constraints

Example unique name constraint:

```java
@Test
void shouldRejectDuplicateDatabaseName() {

    exampleRepository.saveAndFlush(

        new Example(
            "Unique example",
            "First description"
        )

    );

    assertThatThrownBy(
        () -> exampleRepository.saveAndFlush(

            new Example(
                "Unique example",
                "Second description"
            )

        )
    ).isInstanceOf(
        DataIntegrityViolationException.class
    );
}
```

Required imports:

```java
import org.springframework.dao.DataIntegrityViolationException;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
```

This assumes that the database
contains the appropriate UNIQUE constraint.

After a database constraint violation,
the transaction may be unusable.

Do not continue normal database
operations inside that failed transaction.

## 53. Testing pagination

Required imports:

```java
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
```

Example:

```java
@Test
void shouldReturnPaginatedExamples() {

    exampleRepository.saveAllAndFlush(

        List.of(

            new Example(
                "Page A",
                "Description"
            ),

            new Example(
                "Page B",
                "Description"
            ),

            new Example(
                "Page C",
                "Description"
            )

        )

    );

    Page<Example> result =
        exampleRepository.findAll(

            PageRequest.of(
                0,
                2,
                Sort.by("name").ascending()
            )

        );

    assertThat(result.getContent())
        .hasSize(2);

    assertThat(result.getTotalElements())
        .isEqualTo(3);

    assertThat(result.getTotalPages())
        .isEqualTo(2);

    assertThat(result.hasNext())
        .isTrue();
}
```

This example assumes an isolated
test table without additional seed data.

## 54. Testing derived queries

Example repository method:

```java
Page<Example> findByNameContainingIgnoreCase(
    String name,
    Pageable pageable
);
```

Test:

```java
@Test
void shouldSearchNamesIgnoringCase() {

    exampleRepository.saveAllAndFlush(

        List.of(

            new Example(
                "Search Alpha",
                "Description"
            ),

            new Example(
                "Search Beta",
                "Description"
            ),

            new Example(
                "Other",
                "Description"
            )

        )

    );

    Page<Example> result =
        exampleRepository
            .findByNameContainingIgnoreCase(

                "SEARCH",

                PageRequest.of(0, 10)

            );

    assertThat(result.getContent())
        .extracting(Example::getName)
        .containsExactlyInAnyOrder(
            "Search Alpha",
            "Search Beta"
        );
}
```

Test query behavior using
representative database records.

## 55. Transaction rollback in repository tests

DataJpaTest normally executes
test methods within transactions
that are rolled back afterward.

Conceptual flow:

```text
Begin test transaction
        |
        v
Insert test records
        |
        v
Execute repository query
        |
        v
Verify results
        |
        v
Rollback transaction
```

This helps maintain test isolation.

However:

- Database sequences may still advance.
- Separate transactions may commit.
- External side effects are not rolled back.
- Real HTTP server transactions are separate.

Do not assume every test side effect
is automatically reversed.

## 56. Controller tests

Controller tests verify the HTTP contract.

Typical checks:

- Request mappings.
- HTTP methods.
- Path variables.
- Query parameters.
- JSON request deserialization.
- DTO validation.
- HTTP status codes.
- Response headers.
- JSON response serialization.
- Exception handling.

Spring Boot provides WebMvcTest
for focused MVC tests.

Spring Boot 4 import:

```java
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
```

## 57. MockMvc

MockMvc simulates HTTP requests
through Spring MVC infrastructure.

Example:

```java
mockMvc.perform(
    get("/api/examples/1")
)
    .andExpect(
        status().isOk()
    );
```

MockMvc does not require
a real listening HTTP server.

It can execute controllers,
validation, exception handlers
and configured servlet filters.

## 58. MockitoBean

Required import:

```java
import org.springframework.test.context.bean.override.mockito.MockitoBean;
```

Example:

```java
@WebMvcTest(ExampleController.class)
class ExampleControllerTest {

    @MockitoBean
    private ExampleService exampleService;
}
```

MockitoBean replaces or creates
the corresponding Spring bean
inside the test application context.

Use MockitoBean for Spring-based tests.

Use Mock for isolated Mockito unit tests.

Older Spring Boot tutorials may use
the deprecated MockBean annotation.

For Spring Boot 4, prefer MockitoBean.

## 59. MockMvc request builders

Required static import:

```java
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
```

Examples:

```java
get("/api/examples");
```

```java
get("/api/examples/{id}", 1L);
```

```java
post("/api/examples");
```

```java
put("/api/examples/{id}", 1L);
```

```java
patch("/api/examples/{id}/activate", 1L);
```

```java
delete("/api/examples/{id}", 1L);
```

Query parameters:

```java
get("/api/examples")
    .param("page", "0")
    .param("size", "20");
```

Headers:

```java
get("/api/examples")
    .header("Accept", "application/json");
```

## 60. Testing HTTP status codes

Required static import:

```java
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;
```

Common assertions:

```java
status().isOk();
status().isCreated();
status().isNoContent();
status().isBadRequest();
status().isUnauthorized();
status().isForbidden();
status().isNotFound();
status().isConflict();
status().isInternalServerError();
```

| Assertion | HTTP code |
|-----------|-----------|
| isOk() | 200 |
| isCreated() | 201 |
| isNoContent() | 204 |
| isBadRequest() | 400 |
| isUnauthorized() | 401 |
| isForbidden() | 403 |
| isNotFound() | 404 |
| isMethodNotAllowed() | 405 |
| isConflict() | 409 |
| isUnsupportedMediaType() | 415 |
| isInternalServerError() | 500 |

## 61. Using HttpStatus constants

Required import:

```java
import org.springframework.http.HttpStatus;
```

Instead of writing:

```java
.andExpect(
    status().is(404)
);
```

Use:

```java
.andExpect(

    status().is(
        HttpStatus.NOT_FOUND.value()
    )

);
```

Or the dedicated matcher:

```java
.andExpect(
    status().isNotFound()
);
```

Both approaches avoid
unexplained numeric constants.

Examples:

```java
HttpStatus.OK.value();
HttpStatus.CREATED.value();
HttpStatus.BAD_REQUEST.value();
HttpStatus.UNAUTHORIZED.value();
HttpStatus.FORBIDDEN.value();
HttpStatus.NOT_FOUND.value();
HttpStatus.CONFLICT.value();
```

The value method returns
the numeric HTTP status code.

## 62. JSONPath assertions

Required static import:

```java
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
```

Example JSON response:

```json
{
    "id": 1,
    "name": "Example",
    "description": "Description",
    "status": "DRAFT"
}
```

Assertions:

```java
.andExpect(
    jsonPath("$.id").value(1)
)
.andExpect(
    jsonPath("$.name").value("Example")
)
.andExpect(
    jsonPath("$.status").value("DRAFT")
);
```

JSONPath examples:

| Expression | Meaning |
|------------|---------|
| $ | Root JSON value |
| $.id | id property |
| $.name | name property |
| $[0] | First array element |
| $[0].name | Name of first array element |
| $.content[0].id | First paginated resource identifier |
| $.totalElements | Total resource count |

## 63. Testing response headers

Required static import:

```java
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
```

Example:

```java
.andExpect(

    header().string(
        "Location",
        "http://localhost/api/examples/1"
    )

);
```

Use the expected Location format
defined by the controller contract.

## 64. Testing response content type

Required imports:

```java
import org.springframework.http.MediaType;

import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
```

Example:

```java
.andExpect(

    content().contentTypeCompatibleWith(
        MediaType.APPLICATION_JSON
    )

);
```

Use compatible content type matching
when optional charset parameters
are not part of the tested contract.

## 65. Sending JSON request bodies

Example:

```java
mockMvc.perform(

    post("/api/examples")

        .contentType(
            MediaType.APPLICATION_JSON
        )

        .content("""
            {
                "name": "Example",
                "description": "Description"
            }
            """)

)
    .andExpect(
        status().isCreated()
    );
```

Java text blocks make
JSON test requests readable.

An ObjectMapper or JsonMapper
can also serialize Java DTOs.

Spring Boot 4 primarily uses Jackson 3.

Check imports before copying
Jackson 2 examples from older tutorials.

## 66. Complete controller test class

File:

`controller/ExampleControllerTest.java`

```java
package com.intraverse.backend.controller;

import java.util.List;

import org.junit.jupiter.api.Test;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.test.context.bean.override.mockito.MockitoBean;

import org.springframework.test.web.servlet.MockMvc;
import org.springframework.http.MediaType;

import com.intraverse.backend.service.ExampleService;
import com.intraverse.backend.enums.ExampleStatus;

import com.intraverse.backend.dto.example.ExampleCreateRequest;
import com.intraverse.backend.dto.example.ExampleUpdateRequest;
import com.intraverse.backend.dto.example.ExampleResponse;

import static org.mockito.Mockito.*;
import static org.mockito.ArgumentMatchers.*;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(ExampleController.class)
@AutoConfigureMockMvc(addFilters = false)
class ExampleControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private ExampleService exampleService;

    @Test
    void shouldReturnExampleById() throws Exception {

        ExampleResponse response =
            new ExampleResponse(
                1L,
                "Example",
                "Description",
                ExampleStatus.DRAFT
            );

        when(
            exampleService.findById(1L)
        ).thenReturn(response);

        mockMvc.perform(

            get("/api/examples/{id}", 1L)

        )
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.id").value(1))
            .andExpect(
                jsonPath("$.name").value("Example")
            )
            .andExpect(
                jsonPath("$.status").value("DRAFT")
            );
    }

    @Test
    void shouldReturnAllExamples() throws Exception {

        when(
            exampleService.findAll()
        ).thenReturn(

            List.of(

                new ExampleResponse(
                    1L,
                    "Example A",
                    "Description A",
                    ExampleStatus.DRAFT
                ),

                new ExampleResponse(
                    2L,
                    "Example B",
                    "Description B",
                    ExampleStatus.ACTIVE
                )

            )
        );

        mockMvc.perform(

            get("/api/examples")

        )
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.length()").value(2))
            .andExpect(
                jsonPath("$[0].name").value("Example A")
            );
    }

    @Test
    void shouldCreateExample() throws Exception {

        ExampleResponse response =
            new ExampleResponse(
                1L,
                "Example",
                "Description",
                ExampleStatus.DRAFT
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
                        "name": "Example",
                        "description": "Description"
                    }
                    """)

        )
            .andExpect(status().isCreated())
            .andExpect(header().exists("Location"))
            .andExpect(jsonPath("$.id").value(1))
            .andExpect(
                jsonPath("$.name").value("Example")
            );
    }

    @Test
    void shouldRejectBlankName() throws Exception {

        mockMvc.perform(

            post("/api/examples")

                .contentType(
                    MediaType.APPLICATION_JSON
                )

                .content("""
                    {
                        "name": "",
                        "description": "Description"
                    }
                    """)

        )
            .andExpect(status().isBadRequest());

        verify(exampleService, never())
            .create(any(ExampleCreateRequest.class));
    }

    @Test
    void shouldRejectMalformedJson() throws Exception {

        mockMvc.perform(

            post("/api/examples")

                .contentType(
                    MediaType.APPLICATION_JSON
                )

                .content("{ invalid json }")

        )
            .andExpect(status().isBadRequest());

        verify(exampleService, never())
            .create(any(ExampleCreateRequest.class));
    }

    @Test
    void shouldUpdateExample() throws Exception {

        ExampleResponse response =
            new ExampleResponse(
                1L,
                "Updated name",
                "Updated description",
                ExampleStatus.DRAFT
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
                        "name": "Updated name",
                        "description": "Updated description"
                    }
                    """)

        )
            .andExpect(status().isOk())
            .andExpect(
                jsonPath("$.name").value("Updated name")
            );
    }

    @Test
    void shouldDeleteExample() throws Exception {

        mockMvc.perform(

            delete("/api/examples/{id}", 1L)

        )
            .andExpect(status().isNoContent())
            .andExpect(content().string(""));

        verify(exampleService)
            .delete(1L);
    }
}
```

This example assumes the non-paginated
controller introduced in the controller guide.

If pagination is selected,
adapt the list endpoint tests
to the PageResponse structure.

Important:

addFilters = false disables servlet
filters for these isolated MVC tests.

These tests do not verify authentication,
authorization or other filter behavior.

Security must be tested separately
with the actual filters enabled.

## 67. Testing exception handling

The global exception handler
translates application exceptions
into HTTP responses.

Conceptual flow:

```text
Controller
    |
    v
Service
    |
    v
Application exception
    |
    v
GlobalExceptionHandler
    |
    v
HTTP error response
```

Example:

```java
@Test
void shouldReturnNotFound() throws Exception {

    when(
        exampleService.findById(999L)
    ).thenThrow(

        new NoSuchElementException(
            "Example not found: 999"
        )

    );

    mockMvc.perform(

        get("/api/examples/{id}", 999L)

    )
        .andExpect(status().isNotFound());
}
```

This requires the global exception handler
to map NoSuchElementException to HTTP 404.

Otherwise, adapt the exception type
to the approved exception architecture.

If the handler is not automatically
included in the MVC test context,
import it explicitly.

```java
@Import(GlobalExceptionHandler.class)
```

Required import:

```java
import org.springframework.context.annotation.Import;
```

## 68. Testing conflict responses

Example:

```java
@Test
void shouldReturnConflictForDuplicateName()
    throws Exception {

    when(
        exampleService.create(
            any(ExampleCreateRequest.class)
        )
    ).thenThrow(

        new IllegalArgumentException(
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
                    "name": "Example",
                    "description": "Description"
                }
                """)

    )
        .andExpect(status().isConflict());
}
```

This is only valid if the configured
exception handler maps this specific
duplicate-name error to HTTP 409.

Prefer a dedicated conflict exception
in the final implementation.

Do not map every IllegalArgumentException
to HTTP 409.

## 69. Testing structured error responses

If the application uses ProblemDetail,
a possible response is:

```json
{
    "type": "about:blank",
    "title": "Not Found",
    "status": 404,
    "detail": "Example not found: 999",
    "instance": "/api/examples/999"
}
```

Example assertions:

```java
.andExpect(
    status().isNotFound()
)
.andExpect(
    content().contentTypeCompatibleWith(
        MediaType.APPLICATION_PROBLEM_JSON
    )
)
.andExpect(
    jsonPath("$.status")
        .value(HttpStatus.NOT_FOUND.value())
)
.andExpect(
    jsonPath("$.title")
        .value("Not Found")
);
```

If the project uses a custom ErrorResponse DTO,
adapt the assertions to that contract.

The frontend and backend must agree
on the error response structure.

## 70. Testing validation errors

Possible validation response:

```json
{
    "status": 400,
    "title": "Bad Request",
    "errors": {
        "name": "Name is required"
    }
}
```

Example assertions:

```java
.andExpect(status().isBadRequest())
.andExpect(
    jsonPath("$.errors.name").exists()
);
```

The errors field is a proposed
custom response extension.

It is not automatically generated
in this exact format by Spring.

## 71. Testing internal errors

Unexpected application failures
should not expose:

- Stack traces.
- SQL statements.
- Database credentials.
- Internal file paths.
- JWT signing keys.
- Sensitive implementation details.

Example assertions:

```java
.andExpect(
    status().isInternalServerError()
)
.andExpect(
    jsonPath("$.trace").doesNotExist()
)
.andExpect(
    jsonPath("$.exception").doesNotExist()
);
```

The application must provide
an appropriate error handler
for the tested failure scenario.

## 72. Security testing

Security tests verify:

- Public endpoints.
- Protected endpoints.
- Missing authentication.
- Invalid authentication.
- Expired tokens.
- Insufficient permissions.
- Role-based authorization.
- Resource ownership.
- Cross-user access restrictions.

Authentication verifies identity.

Authorization verifies permissions.

Both require dedicated tests.

## 73. Security test matrix

Illustrative access rules:

| Request | Identity | Expected |
|---------|----------|----------|
| GET /api/examples | Anonymous | 401 |
| GET /api/examples | Authorized user | 200 |
| POST /api/examples | Authorized editor | 201 |
| DELETE /api/examples/1 | Insufficient permissions | 403 |
| DELETE /api/examples/1 | Authorized administrator | 204 |
| GET /api/examples/999 | Authorized user | 404 |

These are fictional access rules.

The final security tests must follow
the approved IntraVerse permission matrix.

## 74. WithMockUser

Required import:

```java
import org.springframework.security.test.context.support.WithMockUser;
```

Example:

```java
@Test
@WithMockUser(
    username = "student@example.com",
    roles = {"STUDENT"}
)
void shouldAccessAuthorizedResource()
    throws Exception {

    mockMvc.perform(
        get("/api/examples")
    )
        .andExpect(status().isOk());
}
```

WithMockUser creates
a simulated authenticated user.

It does not validate:

- A real password.
- A real JWT signature.
- Token expiration.
- An external identity provider.

It is useful for testing
authorization rules based on
the SecurityContext.

For JWT resource servers,
JWT-specific request post-processors
may be more appropriate.

## 75. JWT request testing

Required static import:

```java
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.jwt;
```

Example:

```java
mockMvc.perform(

    get("/api/examples")

        .with(jwt())

)
    .andExpect(status().isOk());
```

The jwt post-processor creates
a simulated authenticated JWT principal.

It does not decode or cryptographically
validate a real token.

## 76. Testing JWT claims

```java
mockMvc.perform(

    get("/api/examples")

        .with(

            jwt().jwt(token ->

                token.subject("user-123")

                    .claim(
                        "email",
                        "student@example.com"
                    )

            )

        )

)
    .andExpect(status().isOk());
```

Claims should reflect
the actual token structure
used by the application.

## 77. Testing JWT authorities

Required import:

```java
import org.springframework.security.core.authority.SimpleGrantedAuthority;
```

Example:

```java
mockMvc.perform(

    delete("/api/examples/{id}", 1L)

        .with(

            jwt().authorities(

                new SimpleGrantedAuthority(
                    "ROLE_ADMIN"
                )

            )

        )

)
    .andExpect(status().isNoContent());
```

Spring Security distinguishes
roles and authorities.

hasRole("ADMIN") normally checks
for the ROLE_ADMIN authority.

The exact authority mapping
must match the application's
JWT conversion configuration.

## 78. Complete security test example

File:

`security/ExampleSecurityTest.java`

```java
package com.intraverse.backend.security;

import java.util.List;

import org.junit.jupiter.api.Test;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.oauth2.jwt.JwtDecoder;

import com.intraverse.backend.controller.ExampleController;
import com.intraverse.backend.service.ExampleService;

import static org.mockito.Mockito.*;

import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.jwt;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(ExampleController.class)
@Import(SecurityConfig.class)
class ExampleSecurityTest {

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private ExampleService exampleService;

    @MockitoBean
    private JwtDecoder jwtDecoder;

    @Test
    void shouldRejectUnauthenticatedRequest()
        throws Exception {

        mockMvc.perform(

            get("/api/examples")

        )
            .andExpect(
                status().isUnauthorized()
            );

        verifyNoInteractions(exampleService);
    }

    @Test
    void shouldAllowAuthenticatedStudent()
        throws Exception {

        when(
            exampleService.findAll()
        ).thenReturn(List.of());

        mockMvc.perform(

            get("/api/examples")

                .with(

                    jwt().authorities(

                        new SimpleGrantedAuthority(
                            "ROLE_STUDENT"
                        )

                    )

                )

        )
            .andExpect(status().isOk());
    }

    @Test
    void shouldRejectUnauthorizedDeletion()
        throws Exception {

        mockMvc.perform(

            delete("/api/examples/{id}", 1L)

                .with(

                    jwt().authorities(

                        new SimpleGrantedAuthority(
                            "ROLE_STUDENT"
                        )

                    )

                )

        )
            .andExpect(status().isForbidden());

        verifyNoInteractions(exampleService);
    }

    @Test
    void shouldAllowAdministratorDeletion()
        throws Exception {

        mockMvc.perform(

            delete("/api/examples/{id}", 1L)

                .with(

                    jwt().authorities(

                        new SimpleGrantedAuthority(
                            "ROLE_ADMIN"
                        )

                    )

                )

        )
            .andExpect(status().isNoContent());

        verify(exampleService)
            .delete(1L);
    }
}
```

This example assumes:

- A SecurityConfig class exists.
- JWT resource server authentication is configured.
- GET requests allow STUDENT.
- DELETE requests require ADMIN.
- CSRF is disabled for this stateless bearer-token API.
- Any additional security dependencies are available.

Adapt these assumptions to
the final security implementation.

Do not disable filters
in authorization tests.

## 79. Testing CSRF

If CSRF protection is enabled,
state-changing requests may require
a CSRF token.

Required static import:

```java
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
```

Example:

```java
mockMvc.perform(

    post("/api/examples")

        .with(csrf())

        .contentType(
            MediaType.APPLICATION_JSON
        )

        .content("""
            {
                "name": "Example"
            }
            """)

);
```

Test CSRF according to the actual
authentication architecture.

Cookie-based authentication
and bearer-token authentication
have different security considerations.

Do not disable CSRF merely
to make tests pass.

## 80. Testing invalid and expired JWTs

The jwt request post-processor
does not test real token decoding.

To verify actual JWT validation:

- Use a real JwtDecoder.
- Configure dedicated test signing keys.
- Generate valid test tokens.
- Generate expired test tokens.
- Generate incorrectly signed test tokens.
- Send actual Authorization headers.

Example:

```java
mockMvc.perform(

    get("/api/examples")

        .header(
            "Authorization",
            "Bearer " + expiredToken
        )

)
    .andExpect(status().isUnauthorized());
```

The expiredToken variable must
contain a real test token.

Test token scenarios:

| Token | Expected |
|-------|----------|
| Missing | 401 |
| Malformed | 401 |
| Expired | 401 |
| Invalid signature | 401 |
| Incorrect issuer | 401 |
| Incorrect audience | 401 if audience validation is configured |
| Valid without required permission | 403 |
| Valid with required permission | Successful response |

Never use production signing keys
inside automated tests.

## 81. Testing resource ownership

Role-based authorization alone
may not be sufficient.

Example business rule:

A student may access their own
submission but not another
student's private submission.

Test scenarios:

| Scenario | Expected behavior |
|----------|-------------------|
| Student accesses own submission | Allowed |
| Student accesses another student's submission | Denied |
| Authorized trainer accesses assigned submission | Allowed |
| Unassigned trainer accesses restricted submission | Denied |
| Authorized administrator accesses submission | According to policy |

These scenarios must be adapted
to approved IntraVerse requirements.

A mocked service cannot prove
that real service-level ownership
checks are correctly implemented.

Use service and integration tests
for resource-level authorization.

## 82. Application context tests

File:

`BackendApplicationTests.java`

```java
package com.intraverse.backend;

import org.junit.jupiter.api.Test;

import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

@SpringBootTest
@ActiveProfiles("test")
class BackendApplicationTests {

    @Test
    void contextLoads() {

    }
}
```

This verifies that the application
context can initialize successfully.

It can detect:

- Missing dependencies.
- Invalid configuration.
- Bean initialization errors.
- Database connection problems.
- Migration failures.
- Hibernate schema validation failures.

The required test infrastructure
must be available.

## 83. SpringBootTest

Required import:

```java
import org.springframework.boot.test.context.SpringBootTest;
```

SpringBootTest loads
the application context.

Available web environments:

| Environment | Behavior |
|-------------|----------|
| MOCK | Mock web environment |
| RANDOM_PORT | Real server on a random port |
| DEFINED_PORT | Real server on a configured port |
| NONE | No web environment |

Example:

```java
@SpringBootTest(
    webEnvironment =
        SpringBootTest.WebEnvironment.RANDOM_PORT
)
class ExampleIntegrationTest {

}
```

A real HTTP server is not required
for every integration test.

## 84. SpringBootTest with MockMvc

```java
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class ExampleIntegrationTest {

    @Autowired
    private MockMvc mockMvc;
}
```

This combines:

- The full application context.
- Real application services.
- Real repositories.
- The configured test database.
- MVC request processing.
- Security filters.

MockMvc still does not start
a real listening HTTP server.

## 85. Testcontainers

Testcontainers manages temporary
Docker containers for automated tests.

Conceptual architecture:

```text
JUnit
  |
  v
Spring Boot Test
  |
  v
Testcontainers
  |
  v
Docker
  |
  v
Temporary PostgreSQL database
```

Benefits:

- Real PostgreSQL behavior.
- Isolated database instances.
- Reproducible test environments.
- Flyway migration verification.
- Reduced manual database setup.
- CI/CD compatibility.

Docker must be available
to the test execution environment.

## 86. Testcontainers dependencies

These are proposed additional dependencies.

For Testcontainers 2.x:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-testcontainers</artifactId>
    <scope>test</scope>
</dependency>

<dependency>
    <groupId>org.testcontainers</groupId>
    <artifactId>testcontainers-postgresql</artifactId>
    <scope>test</scope>
</dependency>
```

For JUnit extension-based containers,
also consider:

```xml
<dependency>
    <groupId>org.testcontainers</groupId>
    <artifactId>testcontainers-junit-jupiter</artifactId>
    <scope>test</scope>
</dependency>
```

Testcontainers 1.x uses different
artifact names and some different imports.

Check the versions managed
by the Spring Boot Maven parent.

Do not modify pom.xml until
the team approves Testcontainers.

## 87. PostgreSQL test configuration

A Spring-managed container
can be shared with integration tests.

File:

`config/PostgreSQLTestConfig.java`

```java
package com.intraverse.backend.config;

import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.testcontainers.service.connection.ServiceConnection;

import org.springframework.context.annotation.Bean;

import org.testcontainers.postgresql.PostgreSQLContainer;

@TestConfiguration(proxyBeanMethods = false)
public class PostgreSQLTestConfig {

    @Bean
    @ServiceConnection
    PostgreSQLContainer postgresContainer() {

        return new PostgreSQLContainer(
            "postgres:17"
        );
    }
}
```

This example uses Testcontainers 2.x.

The PostgreSQL image version
is illustrative.

Use the same PostgreSQL major version
as the target application environment.

Spring manages the container lifecycle
with the application context.

ServiceConnection supplies connection
details to compatible auto-configuration.

## 88. Using the test container

```java
@SpringBootTest
@ActiveProfiles("test")
@Import(PostgreSQLTestConfig.class)
class ExampleIntegrationTest {

}
```

For repository tests:

```java
@DataJpaTest
@ActiveProfiles("test")
@Import(PostgreSQLTestConfig.class)
@AutoConfigureTestDatabase(
    replace = AutoConfigureTestDatabase.Replace.NONE
)
class ExampleRepositoryTest {

}
```

When using ServiceConnection,
avoid unnecessary mandatory
database environment placeholders
in the test configuration.

The test container supplies
the database connection details.

Other required application settings,
including security configuration,
must still be provided.

## 89. Testcontainers lifecycle

Conceptual process:

```text
Start test application context
          |
          v
Start PostgreSQL container
          |
          v
Configure database connection
          |
          v
Run Flyway migrations
          |
          v
Validate Hibernate mappings
          |
          v
Execute tests
          |
          v
Close application context
          |
          v
Stop container
```

The container may be reused
by tests sharing a cached
Spring application context.

Test data must still be isolated
between individual test methods.

## 90. DynamicPropertySource alternative

Required imports:

```java
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
```

For a container managed
through the JUnit extension:

```java
@Testcontainers
@SpringBootTest
class ExampleIntegrationTest {

    @Container
    static PostgreSQLContainer postgres =
        new PostgreSQLContainer(
            "postgres:17"
        );

    @DynamicPropertySource
    static void databaseProperties(
        DynamicPropertyRegistry registry
    ) {

        registry.add(
            "spring.datasource.url",
            postgres::getJdbcUrl
        );

        registry.add(
            "spring.datasource.username",
            postgres::getUsername
        );

        registry.add(
            "spring.datasource.password",
            postgres::getPassword
        );
    }
}
```

Additional imports:

```java
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.postgresql.PostgreSQLContainer;
```

Choose a consistent container strategy.

Spring-managed containers are preferable
when container lifetime must follow
the cached application context.

## 91. Testing Flyway migrations

Flyway tests should verify:

- Migration execution on an empty database.
- Migration validation.
- Schema compatibility.
- Required tables and columns.
- Required constraints.
- Upgrade paths from supported older schemas.

A successful application startup
with Flyway enabled and Hibernate
schema validation provides a useful
initial integration check.

It does not prove that every
business constraint is correct.

## 92. Flyway migration validation test

Required import:

```java
import org.flywaydb.core.Flyway;
```

Example:

```java
@SpringBootTest
@ActiveProfiles("test")
@Import(PostgreSQLTestConfig.class)
class FlywayMigrationTest {

    @Autowired
    private Flyway flyway;

    @Test
    void shouldValidateMigrations() {

        assertDoesNotThrow(
            () -> flyway.validate()
        );
    }
}
```

Required static import:

```java
import static org.junit.jupiter.api.Assertions.assertDoesNotThrow;
```

This verifies migration validation
for the configured database.

Additional migration tests should
verify actual schema behavior.

Never execute Flyway clean
against a development or
production database.

## 93. Complete backend integration test

File:

`integration/ExampleIntegrationTest.java`

```java
package com.intraverse.backend.integration;

import org.junit.jupiter.api.Test;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import org.springframework.http.MediaType;
import org.springframework.security.core.authority.SimpleGrantedAuthority;

import org.springframework.transaction.annotation.Transactional;

import com.intraverse.backend.config.PostgreSQLTestConfig;
import com.intraverse.backend.repository.ExampleRepository;

import static org.assertj.core.api.Assertions.assertThat;

import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.jwt;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(PostgreSQLTestConfig.class)
@Transactional
class ExampleIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ExampleRepository exampleRepository;

    @Test
    void shouldCreateAndPersistExample()
        throws Exception {

        mockMvc.perform(

            post("/api/examples")

                .with(

                    jwt().authorities(

                        new SimpleGrantedAuthority(
                            "ROLE_ADMIN"
                        )

                    )

                )

                .contentType(
                    MediaType.APPLICATION_JSON
                )

                .content("""
                    {
                        "name": "Integration example",
                        "description": "Created through API"
                    }
                    """)

        )
            .andExpect(status().isCreated())
            .andExpect(
                jsonPath("$.name")
                    .value("Integration example")
            )
            .andExpect(
                jsonPath("$.id").isNumber()
            );

        exampleRepository.flush();

        assertThat(
            exampleRepository.existsByName(
                "Integration example"
            )
        ).isTrue();
    }
}
```

This test verifies the interaction
between MVC, the real service,
the repository and PostgreSQL.

The JWT principal is simulated.

Real token signature verification
requires a separate test.

The application must provide
a working test security configuration,
including a JwtDecoder when required.

The transaction normally rolls back
after this synchronous MockMvc test.

This does not prove behavior
after an actual transaction commit.

## 94. Testing a complete CRUD workflow

An integration scenario may verify:

```text
POST /api/examples
        |
        v
201 Created
        |
        v
GET /api/examples/{id}
        |
        v
200 OK
        |
        v
PUT /api/examples/{id}
        |
        v
200 OK
        |
        v
DELETE /api/examples/{id}
        |
        v
204 No Content
        |
        v
GET /api/examples/{id}
        |
        v
404 Not Found
```

Use the identifier returned
by the creation endpoint.

Do not assume that generated
database identifiers always start at 1.

A complete workflow test complements
individual endpoint tests.

## 95. Testing configuration properties

Example:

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
    void shouldBindValidProperties() {

        contextRunner

            .withPropertyValues(
                "app.example.enabled=true",
                "app.example.max-items=100",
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

                assertThat(properties.maxItems())
                    .isEqualTo(100);

            });
    }
}
```

Required imports:

```java
import org.springframework.boot.test.context.runner.ApplicationContextRunner;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Configuration;
```

Use the properties class
defined in the configuration guide.

## 96. Testing time-dependent behavior

Avoid tests that depend
on the current system time.

Inject a Clock into
time-dependent services.

Example:

```java
Clock fixedClock = Clock.fixed(

    Instant.parse(
        "2026-12-11T10:00:00Z"
    ),

    ZoneOffset.UTC

);
```

Required imports:

```java
import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
```

Example assertion:

```java
assertThat(
    Instant.now(fixedClock)
).isEqualTo(

    Instant.parse(
        "2026-12-11T10:00:00Z"
    )

);
```

This is particularly useful
for application features involving:

- Attendance timestamps.
- Project deadlines.
- Session dates.
- Token expiration.
- Warning dates.
- Submission dates.

Test the actual time-dependent
business service using the fixed clock.

## 97. Test fixtures

A fixture is predictable test data.

Example:

```java
public final class ExampleFixtures {

    private ExampleFixtures() {

    }

    public static Example createDraftExample() {

        return new Example(
            "Example",
            "Description"
        );
    }

    public static Example createActiveExample() {

        Example example =
            createDraftExample();

        example.setStatus(
            ExampleStatus.ACTIVE
        );

        return example;
    }
}
```

Fixtures reduce repeated
test data construction.

Return fresh objects
to avoid shared mutable state.

## 98. JSON fixtures

Possible directory:

```text
src/test/resources/fixtures/
└── example/
    ├── create-valid.json
    ├── create-invalid.json
    └── update-valid.json
```

Example create-valid.json:

```json
{
    "name": "Example",
    "description": "Description"
}
```

Read a fixture:

```java
ClassPathResource resource =
    new ClassPathResource(
        "fixtures/example/create-valid.json"
    );

String json =
    resource.getContentAsString(
        StandardCharsets.UTF_8
    );
```

Required imports:

```java
import org.springframework.core.io.ClassPathResource;
import java.nio.charset.StandardCharsets;
```

Use fixtures when they improve
test readability.

Small JSON requests can remain
directly inside the test class.

## 99. SQL test fixtures

Spring Test provides Sql.

Required import:

```java
import org.springframework.test.context.jdbc.Sql;
```

Example:

```java
@Sql("/fixtures/example/test-data.sql")
@Test
void shouldFindExistingExamples() {

    // Test implementation.
}
```

SQL fixtures should:

- Match the actual schema.
- Use fictional data.
- Respect database constraints.
- Remain isolated from production data.
- Be cleaned up or rolled back.

Do not duplicate production
schema migrations inside test fixtures.

## 100. Test isolation

Tests should not depend on:

- Execution order.
- Previous test methods.
- Production records.
- Current date and time.
- External network availability.
- Shared mutable objects.
- Hard-coded generated identifiers.

Incorrect:

```java
@Test
void shouldCreateExample() {

    // Creates data required by another test.
}

@Test
void shouldFindPreviouslyCreatedExample() {

    // Depends on the previous test.
}
```

Better:

Each test prepares its own data
or uses an explicitly managed fixture.

## 101. Test tags

Required import:

```java
import org.junit.jupiter.api.Tag;
```

Examples:

```java
@Tag("unit")
class ExampleServiceTest {

}
```

```java
@Tag("integration")
class ExampleIntegrationTest {

}
```

```java
@Tag("security")
class ExampleSecurityTest {

}
```

Tags can be used to configure
different test execution groups.

Maven Surefire and Failsafe
can filter JUnit tags.

The team must define
a consistent execution strategy.

## 102. Maven Surefire

Maven Surefire normally runs tests
during the Maven test phase.

Typical default test class patterns:

```text
Test*.java
*Test.java
*Tests.java
*TestCase.java
```

Run tests:

```bash
./mvnw test
```

Windows:

```powershell
.\mvnw.cmd test
```

A class named ExampleIntegrationTest
matches the default Surefire pattern.

It will normally run during test
unless the Maven configuration
explicitly excludes it.

## 103. Maven Failsafe

Failsafe can separate integration tests
from ordinary unit test execution.

Typical default naming patterns:

```text
IT*.java
*IT.java
*ITCase.java
```

Example:

```text
ExampleServiceTest.java
ExampleControllerTest.java
ExampleRepositoryIT.java
ExampleIntegrationIT.java
```

Optional Maven configuration:

```xml
<plugin>
    <groupId>org.apache.maven.plugins</groupId>
    <artifactId>maven-failsafe-plugin</artifactId>

    <executions>
        <execution>
            <goals>
                <goal>integration-test</goal>
                <goal>verify</goal>
            </goals>
        </execution>
    </executions>
</plugin>
```

Run the complete lifecycle:

```bash
./mvnw verify
```

Failsafe must be configured
for this separation to work.

Do not assume that changing
a test filename alone
activates Failsafe.

## 104. Running all tests

From the backend directory:

Linux and macOS:

```bash
./mvnw test
```

Windows PowerShell:

```powershell
.\mvnw.cmd test
```

With an installed Maven executable:

```bash
mvn test
```

Prefer the Maven Wrapper
when available.

It helps maintain a consistent
Maven version across the team.

## 105. Running a specific test class

Linux and macOS:

```bash
./mvnw -Dtest=ExampleServiceTest test
```

Windows:

```powershell
.\mvnw.cmd "-Dtest=ExampleServiceTest" test
```

Run several classes:

```bash
./mvnw -Dtest=ExampleServiceTest,ExampleMapperTest test
```

Quote Maven arguments when required
by the operating system shell.

## 106. Running a specific test method

```bash
./mvnw "-Dtest=ExampleServiceTest#shouldCreateExample" test
```

Windows:

```powershell
.\mvnw.cmd "-Dtest=ExampleServiceTest#shouldCreateExample" test
```

This is useful when developing
or debugging an individual behavior.

## 107. Running tests by tag

With compatible Surefire configuration:

```bash
./mvnw -Dgroups=unit test
```

Exclude integration tests:

```bash
./mvnw -DexcludedGroups=integration test
```

Tags must be present
on the relevant tests.

Do not exclude important tests
from the CI pipeline unintentionally.

## 108. Maven lifecycle

Simplified Maven lifecycle:

```text
validate
    |
    v
compile
    |
    v
test
    |
    v
package
    |
    v
integration-test
    |
    v
verify
    |
    v
install
    |
    v
deploy
```

Calling verify executes
the preceding lifecycle phases.

Integration tests run in their
intended phase only when the
appropriate plugin is configured.

## 109. Maven testing commands

| Command | Purpose |
|---------|---------|
| mvn test | Run Surefire tests |
| mvn clean test | Clean and run tests |
| mvn package | Run preceding phases and package |
| mvn verify | Run verification lifecycle |
| mvn clean verify | Clean and verify |
| mvn dependency:tree | Inspect dependencies |

Avoid routinely skipping tests.

A successful build without tests
does not demonstrate application correctness.

## 110. Skipping tests

Maven supports:

```bash
./mvnw package -DskipTests
```

This normally skips test execution
but still compiles test sources.

Another option:

```bash
./mvnw package -Dmaven.test.skip=true
```

This can skip test compilation
as well as execution.

Use these options only
for justified temporary situations.

They should not be used
to hide failing tests.

## 111. Reading test reports

Example terminal output:

```text
Tests run: 42
Failures: 0
Errors: 0
Skipped: 0

BUILD SUCCESS
```

| Result | Meaning |
|--------|---------|
| Tests run | Number of executed test cases |
| Failures | Assertion failures |
| Errors | Unexpected execution errors |
| Skipped | Tests not executed |
| BUILD SUCCESS | Maven completed successfully |
| BUILD FAILURE | Maven encountered a failure |

Typical report directories:

```text
target/
├── surefire-reports/
└── failsafe-reports/
```

The Failsafe directory exists
when integration tests are configured
and executed through Failsafe.

## 112. Understanding assertion failures

Example:

```text
expected: "Updated name"
 but was: "Original name"
```

Interpretation:

- Expected value: defined by the test.
- Actual value: returned by the application.

Investigate:

- Incorrect business logic.
- Incorrect input data.
- Incorrect mock configuration.
- Incorrect test expectation.

Do not automatically change
the expected value to match
an incorrect implementation.

## 113. MockMvc debugging

Required static import:

```java
import static org.springframework.test.web.servlet.result.MockMvcResultHandlers.print;
```

Example:

```java
mockMvc.perform(

    get("/api/examples/1")

)
    .andDo(print())
    .andExpect(status().isOk());
```

The output may include:

- Request method.
- Request URI.
- Headers.
- Request parameters.
- Selected controller.
- Resolved exception.
- Response status.
- Response body.

Avoid printing sensitive tokens
or personal data in shared CI logs.

## 114. Code coverage

Code coverage measures
which application code was executed
during automated testing.

Common metrics:

| Metric | Description |
|--------|-------------|
| Line coverage | Executed source lines |
| Branch coverage | Executed decision branches |
| Method coverage | Executed methods |
| Class coverage | Executed classes |
| Instruction coverage | Executed bytecode instructions |

High coverage does not guarantee
correct application behavior.

Tests must contain meaningful assertions.

## 115. JaCoCo

JaCoCo is a Java code coverage tool.

It can integrate with Maven
through jacoco-maven-plugin.

Illustrative plugin configuration:

```xml
<plugin>
    <groupId>org.jacoco</groupId>
    <artifactId>jacoco-maven-plugin</artifactId>
    <version>${jacoco.version}</version>

    <executions>

        <execution>
            <id>prepare-agent</id>

            <goals>
                <goal>prepare-agent</goal>
            </goals>
        </execution>

        <execution>
            <id>coverage-report</id>
            <phase>verify</phase>

            <goals>
                <goal>report</goal>
            </goals>
        </execution>

    </executions>
</plugin>
```

Define jacoco.version using
an approved JaCoCo release
that supports Java 25 bytecode.

This is an optional proposed plugin.

Do not add it to the project
without reviewing the Maven configuration.

## 116. Generating coverage reports

After JaCoCo is configured:

```bash
./mvnw clean verify
```

Typical HTML report:

```text
target/site/jacoco/index.html
```

The report can display:

- Covered lines.
- Uncovered lines.
- Covered branches.
- Uncovered branches.
- Package-level coverage.
- Class-level coverage.

Integration test coverage may require
additional configuration when tests
run in separate Maven processes.

## 117. Branch coverage example

Production code:

```java
public String getAccessLabel(
    boolean authorized
) {

    if (authorized) {

        return "Allowed";
    }

    return "Denied";
}
```

First test:

```java
@Test
void shouldReturnAllowed() {

    assertEquals(
        "Allowed",
        service.getAccessLabel(true)
    );
}
```

Second test:

```java
@Test
void shouldReturnDenied() {

    assertEquals(
        "Denied",
        service.getAccessLabel(false)
    );
}
```

Both branches must be tested
to cover the decision.

The boolean parameter is Java logic,
not a database column.

## 118. Test-driven development

TDD follows a repeating cycle:

```text
RED
Write a failing test
        |
        v
GREEN
Implement the required behavior
        |
        v
REFACTOR
Improve the implementation
        |
        v
Repeat
```

Example requirement:

Duplicate resource names
must be rejected.

First:

Write a test that expects
the duplicate-name exception.

Second:

Implement the service check.

Third:

Refactor while keeping tests successful.

TDD is a development technique,
not a requirement to test
every trivial implementation detail.

## 119. Regression testing

A regression occurs when
previously working behavior breaks.

Recommended workflow:

1. Reproduce the reported problem.
2. Write a test that fails.
3. Identify the cause.
4. Correct the implementation.
5. Verify that the new test passes.
6. Run related existing tests.
7. Run the complete test suite.
8. Commit the fix and regression test.

Regression tests help prevent
the same defect from returning.

## 120. CI/CD integration

Automated tests should run
during continuous integration.

Example workflow:

```text
Developer commits changes
          |
          v
Push or pull request
          |
          v
GitHub Actions
          |
          v
Configure Java
          |
          v
Compile application
          |
          v
Execute automated tests
          |
          v
Generate reports
          |
          v
Accept or reject build
```

A failing test should prevent
an unverified application artifact
from being deployed.

## 121. GitHub Actions example

Possible workflow:

`.github/workflows/backend-tests.yml`

```yaml
name: Backend Tests

on:
  push:
    branches:
      - main

  pull_request:
    branches:
      - main

jobs:

  backend-tests:

    runs-on: ubuntu-24.04

    defaults:
      run:
        working-directory: backend

    steps:

      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Configure Java
        uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: '25'
          cache: maven
          cache-dependency-path: backend/pom.xml

      - name: Verify Docker availability
        run: docker info

      - name: Make Maven Wrapper executable
        run: chmod +x mvnw

      - name: Run backend verification
        run: ./mvnw --batch-mode clean verify

      - name: Upload test reports
        if: always()
        uses: actions/upload-artifact@v4
        with:
          name: backend-test-reports
          path: |
            backend/target/surefire-reports/
            backend/target/failsafe-reports/
            backend/target/site/jacoco/
          if-no-files-found: warn
```

This example assumes:

- The Maven Wrapper is available.
- Java 25 is supported by the selected setup.
- Docker is available.
- Testcontainers or equivalent test infrastructure is configured.
- Required test application properties are supplied.

The action versions are illustrative.

Review supported action versions
and security pinning requirements
before implementing the workflow.

## 122. CI/CD database alternatives

If Testcontainers is not selected,
GitHub Actions can provide
a PostgreSQL service container.

Illustrative job configuration:

```yaml
services:

  postgres:

    image: postgres:17

    env:
      POSTGRES_DB: intraverse_test
      POSTGRES_USER: test_user
      POSTGRES_PASSWORD: test_password

    ports:
      - 5432:5432

    options: >-
      --health-cmd "pg_isready -U test_user -d intraverse_test"
      --health-interval 10s
      --health-timeout 5s
      --health-retries 5
```

Test step:

```yaml
- name: Run backend tests

  env:
    SPRING_PROFILES_ACTIVE: test

    TEST_DB_URL: jdbc:postgresql://localhost:5432/intraverse_test

    TEST_DB_USERNAME: test_user

    TEST_DB_PASSWORD: test_password

  run: ./mvnw clean verify
```

These credentials are fictional
and intended for an isolated
temporary CI database.

Never use production credentials
for ordinary automated tests.

## 123. Testing collaborative development

Before completing a feature:

1. Write tests for the expected behavior.
2. Implement the feature.
3. Run the feature's unit tests.
4. Run related repository tests.
5. Run related controller tests.
6. Verify authorization rules.
7. Run integration tests.
8. Run the complete test suite.
9. Review the Git diff.
10. Commit the implementation and tests.
11. Open a pull request.
12. Verify CI results.

Each developer is responsible
for testing the features
they implement.

## 124. Definition of Done

A backend feature may be considered
ready for review when:

| Requirement | Expected result |
|-------------|-----------------|
| Business rules | Implemented and tested |
| DTO validation | Verified |
| Repository queries | Verified |
| Database constraints | Verified |
| REST responses | Verified |
| Error handling | Verified |
| Authentication | Verified when applicable |
| Authorization | Verified when applicable |
| Integration tests | Successful |
| Regression tests | Successful |
| Documentation | Updated |
| CI pipeline | Successful |

This is a proposed project checklist.

The team must approve
the final Definition of Done.

## 125. Common testing errors

### 125.1. NullPointerException in unit tests

Possible causes:

- Mock not initialized.
- Missing MockitoExtension.
- Incorrect dependency injection.
- Missing stubbing.

Check the test setup.

### 125.2. UnnecessaryStubbingException

A configured mock response
was not used by the test.

Remove unnecessary stubbing
or correct the tested scenario.

Avoid disabling strict stubbing globally
to hide incorrect test setup.

### 125.3. Wanted but not invoked

Mockito expected a method call
that did not occur.

Check:

- Business logic.
- Input data.
- Conditional branches.
- Expected method arguments.

### 125.4. Failed to load ApplicationContext

Possible causes:

- Missing configuration.
- Missing Spring bean.
- Invalid environment variable.
- Database connection failure.
- Migration failure.
- Invalid security configuration.

Read the underlying cause,
not only the final exception message.

### 125.5. Database connection refused

Possible causes:

- PostgreSQL is not running.
- Docker is unavailable.
- Incorrect database host.
- Incorrect database port.
- Container startup failure.

Verify the test infrastructure.

### 125.6. Expected 200 but received 401

Possible cause:

The request is not authenticated.

Check the test authentication setup.

### 125.7. Expected 200 but received 403

Possible causes:

- Missing authority.
- Incorrect role mapping.
- CSRF protection.
- Resource ownership restriction.

Check the security configuration.

### 125.8. Expected 404 but received 500

Possible causes:

- Missing exception handler.
- Incorrect exception type.
- Incorrect exception mapping.

Verify the global error handler.

### 125.9. Expected 400 but received 201

Possible causes:

- Missing Valid annotation.
- Missing validation dependency.
- Incorrect DTO constraints.
- Incorrect controller request binding.

Verify the validation configuration.

### 125.10. Tests pass individually but fail together

Possible causes:

- Shared mutable state.
- Database records not isolated.
- Execution order dependency.
- Cached context configuration.
- Stopped shared test container.

Make tests independent.

## 126. Testing best practices

- Prefer isolated unit tests when possible.
- Use meaningful test names.
- Follow Arrange, Act, Assert.
- Test successful and unsuccessful scenarios.
- Test boundary values.
- Test authorization failures.
- Use fictional test data.
- Keep production credentials out of tests.
- Do not depend on test execution order.
- Avoid unnecessary mocks.
- Avoid testing implementation details.
- Use real PostgreSQL for database-specific behavior.
- Verify database constraints independently.
- Test Flyway migrations.
- Test the actual HTTP response contract.
- Keep security filters enabled in security tests.
- Verify resource ownership.
- Use deterministic time sources.
- Add regression tests when fixing defects.
- Run automated tests in CI/CD.
- Treat code coverage as an indicator, not a guarantee.

## 127. Symfony equivalents

Spring Boot and Symfony provide
similar testing concepts.

### 127.1. Unit test

Symfony / PHPUnit:

```php
use PHPUnit\Framework\TestCase;

final class ExampleTest extends TestCase
{
    public function testShouldUpdateName(): void
    {
        $example = new Example(
            'Original name',
            'Description'
        );

        $example->setName('Updated name');

        self::assertSame(
            'Updated name',
            $example->getName()
        );
    }
}
```

Java / JUnit:

```java
class ExampleTest {

    @Test
    void shouldUpdateName() {

        Example example = new Example(
            "Original name",
            "Description"
        );

        example.setName("Updated name");

        assertEquals(
            "Updated name",
            example.getName()
        );
    }
}
```

### 127.2. Creating a mock

Symfony / PHPUnit:

```php
$repository = $this->createMock(
    ExampleRepository::class
);
```

Java / Mockito:

```java
ExampleRepository repository =
    mock(ExampleRepository.class);
```

### 127.3. Stubbing a repository

Symfony / PHPUnit:

```php
$repository
    ->method('find')
    ->with(1)
    ->willReturn($example);
```

Java / Mockito:

```java
when(
    repository.findById(1L)
).thenReturn(
    Optional.of(example)
);
```

### 127.4. Verifying interactions

Symfony / PHPUnit:

```php
$repository
    ->expects(self::once())
    ->method('save')
    ->with($example);
```

Java / Mockito:

```java
verify(repository, times(1))
    .save(example);
```

### 127.5. Testing exceptions

Symfony / PHPUnit:

```php
$this->expectException(
    InvalidArgumentException::class
);

$service->create($request);
```

Java / JUnit:

```java
assertThrows(

    IllegalArgumentException.class,

    () -> service.create(request)

);
```

### 127.6. Testing HTTP endpoints

Symfony:

```php
use Symfony\Bundle\FrameworkBundle\Test\WebTestCase;

final class ExampleControllerTest
    extends WebTestCase
{
    public function testGetExample(): void
    {
        $client = static::createClient();

        $client->request(
            'GET',
            '/api/examples/1'
        );

        self::assertResponseIsSuccessful();
    }
}
```

Java:

```java
mockMvc.perform(

    get("/api/examples/1")

)
    .andExpect(status().isOk());
```

Both examples require
the appropriate application data
and authentication setup.

### 127.7. Testing HTTP status constants

Symfony:

```php
use Symfony\Component\HttpFoundation\Response;

self::assertResponseStatusCodeSame(
    Response::HTTP_NOT_FOUND
);
```

Java:

```java
import org.springframework.http.HttpStatus;
```

```java
.andExpect(

    status().is(
        HttpStatus.NOT_FOUND.value()
    )

);
```

Or:

```java
.andExpect(status().isNotFound());
```

### 127.8. Testing JSON responses

Symfony:

```php
$data = json_decode(
    $client->getResponse()->getContent(),
    true
);

self::assertSame(
    'Example',
    $data['name']
);
```

Java:

```java
.andExpect(
    jsonPath("$.name").value("Example")
);
```

### 127.9. Testing validation

Symfony:

```php
$violations = $validator->validate($dto);

self::assertCount(
    0,
    $violations
);
```

Java:

```java
assertThat(
    validator.validate(dto)
).isEmpty();
```

### 127.10. Running tests

Symfony:

```bash
php bin/phpunit
```

Java:

```bash
./mvnw test
```

### 127.11. Framework comparison

| Java / Spring Boot | PHP / Symfony |
|--------------------|---------------|
| JUnit | PHPUnit |
| Mockito | PHPUnit mocks |
| @Test | Test method / Test attribute |
| @BeforeEach | setUp() |
| @AfterEach | tearDown() |
| @BeforeAll | setUpBeforeClass() |
| @AfterAll | tearDownAfterClass() |
| @ParameterizedTest | Data providers |
| assertEquals | assertEquals |
| assertThrows | expectException |
| @SpringBootTest | KernelTestCase, conceptually |
| @WebMvcTest | Focused controller testing |
| MockMvc | Symfony test client |
| @DataJpaTest | Doctrine persistence tests |
| @ActiveProfiles("test") | APP_ENV=test |
| application-test.properties | Test environment configuration |
| Testcontainers | Container-based test infrastructure |
| JaCoCo | PHPUnit coverage with Xdebug or PCOV |
| Maven Surefire | PHPUnit test runner |

These are conceptual equivalents.

The implementation and lifecycle
of each framework differ.

## 128. C++ equivalents

C++ commonly uses external
testing frameworks.

Examples:

- GoogleTest.
- GoogleMock.
- Catch2.
- Boost.Test.

### 128.1. Basic test

C++ / GoogleTest:

```cpp
#include <gtest/gtest.h>

TEST(ExampleTest, ShouldAddNumbers) {

    int result = 2 + 3;

    EXPECT_EQ(5, result);
}
```

Java / JUnit:

```java
@Test
void shouldAddNumbers() {

    int result = 2 + 3;

    assertEquals(5, result);
}
```

### 128.2. Testing exceptions

C++:

```cpp
EXPECT_THROW(
    service.create(request),
    std::invalid_argument
);
```

Java:

```java
assertThrows(

    IllegalArgumentException.class,

    () -> service.create(request)

);
```

### 128.3. Test fixtures

C++:

```cpp
class ExampleTest : public testing::Test {

protected:

    void SetUp() override {

        // Prepare test data.
    }

    void TearDown() override {

        // Release resources.
    }
};
```

Java:

```java
class ExampleTest {

    @BeforeEach
    void setUp() {

        // Prepare test data.
    }

    @AfterEach
    void tearDown() {

        // Release resources.
    }
}
```

### 128.4. Mock expectations

C++ / GoogleMock:

```cpp
EXPECT_CALL(
    repository,
    findById(1)
)
    .WillOnce(
        testing::Return(example)
    );
```

Java / Mockito:

```java
when(
    repository.findById(1L)
).thenReturn(
    Optional.of(example)
);
```

```java
verify(repository)
    .findById(1L);
```

The C++ example assumes a compatible
mock repository and return type.

### 128.5. Running tests

C++ / CMake:

```bash
ctest --output-on-failure
```

Java / Maven:

```bash
./mvnw test
```

### 128.6. Framework comparison

| Java | C++ |
|------|-----|
| JUnit | GoogleTest |
| Mockito | GoogleMock |
| @Test | TEST / TEST_F |
| @BeforeEach | SetUp |
| @AfterEach | TearDown |
| assertEquals | EXPECT_EQ / ASSERT_EQ |
| assertTrue | EXPECT_TRUE |
| assertThrows | EXPECT_THROW |
| @ParameterizedTest | TEST_P |
| Maven | CMake / build tools |
| Maven Surefire | CTest / test runner |
| JaCoCo | gcov / llvm-cov |
| Spring Test | Framework-specific integration tools |

C++ assertion behavior differs
between EXPECT and ASSERT.

EXPECT generally records a non-fatal failure.

ASSERT generally stops the current
test function after a fatal failure.

## 129. Official documentation

### Spring Boot

- [Spring Boot Testing](https://docs.spring.io/spring-boot/reference/testing/index.html)
- [Testing Spring Boot Applications](https://docs.spring.io/spring-boot/reference/testing/spring-boot-applications.html)
- [Spring Boot Testcontainers](https://docs.spring.io/spring-boot/reference/testing/testcontainers.html)

### Spring Framework

- [Spring Testing](https://docs.spring.io/spring-framework/reference/testing.html)
- [MockMvc](https://docs.spring.io/spring-framework/reference/testing/mockmvc.html)
- [MockitoBean and MockitoSpyBean](https://docs.spring.io/spring-framework/reference/testing/annotations/integration-spring/annotation-mockitobean.html)

### Spring Security

- [Spring Security Testing](https://docs.spring.io/spring-security/reference/servlet/test/index.html)
- [OAuth2 Testing](https://docs.spring.io/spring-security/reference/servlet/test/mockmvc/oauth2.html)

### Testing libraries

- [JUnit](https://junit.org/)
- [Mockito](https://site.mockito.org/)
- [AssertJ](https://assertj.github.io/doc/)
- [Testcontainers for Java](https://java.testcontainers.org/)
- [Testcontainers PostgreSQL](https://java.testcontainers.org/modules/databases/postgres/)
- [JaCoCo](https://www.jacoco.org/jacoco/)

### Maven

- [Maven Surefire](https://maven.apache.org/surefire/maven-surefire-plugin/)
- [Maven Failsafe](https://maven.apache.org/surefire/maven-failsafe-plugin/)
- [Maven Build Lifecycle](https://maven.apache.org/guides/introduction/introduction-to-the-lifecycle.html)

### Database

- [PostgreSQL](https://www.postgresql.org/docs/)
- [Flyway](https://documentation.red-gate.com/flyway)

### CI/CD

- [GitHub Actions](https://docs.github.com/en/actions)

### Symfony

- [Symfony Testing](https://symfony.com/doc/current/testing.html)
- [PHPUnit](https://phpunit.de/documentation.html)

### C++

- [GoogleTest](https://google.github.io/googletest/)
- [GoogleMock](https://google.github.io/googletest/gmock_for_dummies.html)
- [Catch2](https://github.com/catchorg/Catch2)
- [CTest](https://cmake.org/cmake/help/latest/manual/ctest.1.html)
