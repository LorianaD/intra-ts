
# Security, Authentication & Authorization

## 1. Overview

This directory contains the security components
of the IntraVerse backend.

Its purpose is to protect application resources,
authenticate users and enforce access permissions.

The project uses:

- Java 25.
- Spring Boot.
- Spring Security.
- OAuth2 Resource Server.
- JSON Web Tokens (JWT).
- Spring Data JPA.
- PostgreSQL.

The examples in this guide are educational.

The final authentication strategy, roles,
permissions and token management must follow
the approved functional and technical requirements.

## 2. Responsibilities

The security package is responsible for:

- User authentication.
- User authorization.
- Password encoding.
- Access token validation.
- Security context management.
- Role and permission enforcement.
- HTTP endpoint protection.
- Method-level security.
- Authentication error handling.
- Authorization error handling.
- Integration with authentication providers.

This package should not be responsible for:

- General CRUD operations.
- Database migrations.
- Unrelated business operations.
- General API exception handling.
- Frontend interface rendering.

Business-specific access rules may require
coordination with the service layer.

## 3. Maven dependencies

The following dependencies are already
declared in the project pom.xml.

### 3.1. Spring Security

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-security</artifactId>
</dependency>
```

Provides:

- Authentication.
- Authorization.
- SecurityFilterChain.
- PasswordEncoder.
- SecurityContext.
- Security annotations.
- Security filters.

### 3.2. OAuth2 Resource Server

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>
        spring-boot-starter-security-oauth2-resource-server
    </artifactId>
</dependency>
```

Provides resource server integration,
including support for JWT authentication.

JWT verification relies on Spring Security's
OAuth2 JOSE support.

This dependency does not automatically
create a login endpoint or an authorization server.

### 3.3. Security testing

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-security-test</artifactId>
    <scope>test</scope>
</dependency>
```

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>
        spring-boot-starter-security-oauth2-resource-server-test
    </artifactId>
    <scope>test</scope>
</dependency>
```

These dependencies provide tools
for testing protected endpoints
and authentication behavior.

## 4. Directory organization

A possible organization:

```text
security/
├── README.md
├── SecurityConfig.java
├── authentication/
│   ├── CustomUserDetailsService.java
│   └── CustomUserDetails.java
├── jwt/
│   ├── JwtService.java
│   └── JwtAuthoritiesConverter.java
├── authorization/
│   └── ExampleAuthorizationService.java
└── handler/
    ├── CustomAuthenticationEntryPoint.java
    └── CustomAccessDeniedHandler.java
```

Related packages may contain:

```text
config/
└── CorsConfig.java

controller/
└── AuthController.java

dto/
└── auth/
    ├── LoginRequest.java
    └── LoginResponse.java

service/
└── AuthService.java

enums/
└── Role.java

repository/
└── UserRepository.java
```

These files are illustrative.

An external identity provider may eliminate
the need for local password authentication
and custom token generation.

Do not create all these files automatically.

## 5. Naming conventions

| Element | Convention | Example |
|---------|------------|---------|
| Configuration | PascalCase + Config | SecurityConfig |
| Security service | PascalCase + Service | JwtService |
| Filter | PascalCase + Filter | AuthenticationFilter |
| Converter | PascalCase + Converter | JwtAuthoritiesConverter |
| Handler | PascalCase + Handler | CustomAccessDeniedHandler |
| Role enum | PascalCase | Role |
| Role constant | UPPER_SNAKE_CASE | ADMIN |
| Permission | Consistent string identifier | example:read |

## 6. Authentication vs authorization

### 6.1. Authentication

Authentication answers:

Who is the user?

Examples:

- Email and password.
- OAuth2 access token.
- OpenID Connect identity.
- Multi-factor authentication.

### 6.2. Authorization

Authorization answers:

What is the user allowed to do?

Examples:

- Read a resource.
- Create a resource.
- Update a resource.
- Delete a resource.
- Access an administration area.

### 6.3. Difference

| Authentication | Authorization |
|----------------|---------------|
| Verifies identity | Verifies permissions |
| Who are you? | What can you do? |
| Login or token validation | Roles and access rules |
| Usually HTTP 401 on failure | Usually HTTP 403 on failure |

Authentication does not automatically
grant access to every resource.

## 7. Authentication strategies

Several authentication architectures
are possible.

### 7.1. Session-based authentication

The server maintains authentication
information in an HTTP session.

```text
Client
    |
    | Login credentials
    v
Server
    |
    | Session cookie
    v
Client
```

Subsequent requests contain
the session cookie.

### 7.2. Token-based authentication

The client receives an access token
after successful authentication.

```text
Client
    |
    | Authentication
    v
Authentication provider
    |
    | Access token
    v
Client
    |
    | Authorization: Bearer token
    v
Protected API
```

The API validates the token
before processing protected requests.

### 7.3. External identity provider

An external provider may handle:

- User authentication.
- Password management.
- Multi-factor authentication.
- Token issuance.
- Identity federation.
- Single Sign-On.

The backend validates the access tokens
and enforces application permissions.

### 7.4. Architecture comparison

| Feature | Session | JWT access token |
|---------|---------|------------------|
| Authentication state | Server session | Token claims |
| Credential transport | Usually cookie | Usually Bearer header |
| Server-side revocation | Session invalidation | Additional strategy |
| Expiration | Session policy | Token expiration |
| CSRF considerations | Usually required | Depends on transport |

The final strategy must be
approved before implementation.

## 8. Spring Security architecture

Spring Security integrates with
the servlet filter chain.

```text
HTTP request
    |
    v
SecurityFilterChain
    |
    v
Authentication
    |
    v
SecurityContext
    |
    v
Authorization
    |
    v
REST Controller
    |
    v
Service
    |
    v
Repository
```

A rejected request may never
reach the controller.

Security is therefore not limited
to controller annotations.

## 9. SecurityFilterChain

SecurityFilterChain defines
the HTTP security configuration.

Required imports:

```java
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;

import org.springframework.security.web.SecurityFilterChain;
```

Minimal example:

```java
@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(
        HttpSecurity http
    ) throws Exception {

        http.authorizeHttpRequests(auth -> auth

            .anyRequest()
            .authenticated()

        );

        http.oauth2ResourceServer(oauth2 -> oauth2

            .jwt(Customizer.withDefaults())

        );

        return http.build();
    }
}
```

This example requires a valid
JWT decoder configuration.

It does not implement user login.

## 10. Configuration annotations

### 10.1. Configuration

```java
@Configuration
```

Identifies a Spring configuration class.

### 10.2. Bean

```java
@Bean
```

Registers an object in the
Spring application context.

### 10.3. EnableWebSecurity

```java
@EnableWebSecurity
```

Enables Spring Security's web
security configuration.

### 10.4. EnableMethodSecurity

```java
@EnableMethodSecurity
```

Enables method-level authorization.

Required import:

```java
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
```

Method security must be enabled
when using annotations such as PreAuthorize.

## 11. HTTP endpoint authorization

Endpoint authorization is configured
using authorizeHttpRequests.

```java
http.authorizeHttpRequests(auth -> auth

    .requestMatchers("/api/public/**")
    .permitAll()

    .requestMatchers("/api/admin/**")
    .hasRole("ADMIN")

    .requestMatchers("/api/examples/**")
    .authenticated()

    .anyRequest()
    .denyAll()

);
```

### 11.1. permitAll

```java
.permitAll()
```

Allows access without requiring
an authenticated user.

Other security filters may still apply.

### 11.2. authenticated

```java
.authenticated()
```

Requires successful authentication.

### 11.3. hasRole

```java
.hasRole("ADMIN")
```

Requires the ROLE_ADMIN authority
with the default role prefix.

### 11.4. hasAnyRole

```java
.hasAnyRole("ADMIN", "EDITOR")
```

Requires at least one of the
specified roles.

### 11.5. hasAuthority

```java
.hasAuthority("example:read")
```

Requires the exact authority.

### 11.6. denyAll

```java
.denyAll()
```

Rejects access to matching requests.

A deny-by-default strategy helps
prevent accidental endpoint exposure.

## 12. Request matcher ordering

Authorization rules are evaluated
according to their configured order.

Place specific rules before
more general rules.

Correct example:

```java
http.authorizeHttpRequests(auth -> auth

    .requestMatchers("/api/examples/admin/**")
    .hasRole("ADMIN")

    .requestMatchers("/api/examples/**")
    .authenticated()

    .anyRequest()
    .denyAll()

);
```

A broad rule placed first
may prevent a more restrictive
rule from being applied.

## 13. Authorization by HTTP method

Required import:

```java
import org.springframework.http.HttpMethod;
```

Example:

```java
http.authorizeHttpRequests(auth -> auth

    .requestMatchers(
        HttpMethod.GET,
        "/api/examples/**"
    )
    .hasAuthority("example:read")

    .requestMatchers(
        HttpMethod.POST,
        "/api/examples/**"
    )
    .hasAuthority("example:create")

    .requestMatchers(
        HttpMethod.PUT,
        "/api/examples/**"
    )
    .hasAuthority("example:update")

    .requestMatchers(
        HttpMethod.PATCH,
        "/api/examples/**"
    )
    .hasAuthority("example:update")

    .requestMatchers(
        HttpMethod.DELETE,
        "/api/examples/**"
    )
    .hasAuthority("example:delete")

    .anyRequest()
    .denyAll()

);
```

The permissions are fictional.

The actual IntraVerse permission matrix
must follow the approved Use Cases.

## 14. Roles and permissions

A role represents a category
of access rights.

A permission represents a
specific authorized operation.

Example:

```text
ADMIN
    ├── example:read
    ├── example:create
    ├── example:update
    └── example:delete

EDITOR
    ├── example:read
    ├── example:create
    └── example:update

READER
    └── example:read
```

Example permission matrix:

| Permission | ADMIN | EDITOR | READER |
|------------|-------|--------|--------|
| Read | Allowed | Allowed | Allowed |
| Create | Allowed | Allowed | Denied |
| Update | Allowed | Allowed | Denied |
| Delete | Allowed | Denied | Denied |

These roles are fictional examples.

They do not define the final
IntraVerse authorization model.

## 15. Role enumeration

An enumeration may represent
a fixed set of application roles.

```java
package com.intraverse.backend.enums;

public enum Role {

    ADMIN,

    EDITOR,

    READER

}
```

This approach is suitable when
roles are fixed in the application.

Database-managed roles may instead
require a dedicated entity.

Do not introduce a Role enum
if the approved database model
requires dynamic roles.

See:

[Enums](../enums/README.md)

## 16. GrantedAuthority

Spring Security represents
granted permissions using:

```java
GrantedAuthority
```

Required imports:

```java
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
```

Example role:

```java
GrantedAuthority authority =
    new SimpleGrantedAuthority(
        "ROLE_ADMIN"
    );
```

Example permission:

```java
GrantedAuthority authority =
    new SimpleGrantedAuthority(
        "example:read"
    );
```

Multiple authorities:

```java
List<GrantedAuthority> authorities =
    List.of(

        new SimpleGrantedAuthority(
            "ROLE_ADMIN"
        ),

        new SimpleGrantedAuthority(
            "example:read"
        ),

        new SimpleGrantedAuthority(
            "example:delete"
        )

    );
```

Required additional import:

```java
import java.util.List;
```

## 17. hasRole vs hasAuthority

```java
.hasRole("ADMIN")
```

Normally checks for:

```text
ROLE_ADMIN
```

The equivalent explicit authority check:

```java
.hasAuthority("ROLE_ADMIN")
```

Permission check:

```java
.hasAuthority("example:read")
```

| Expression | Required authority |
|------------|--------------------|
| hasRole("ADMIN") | ROLE_ADMIN |
| hasAuthority("ROLE_ADMIN") | ROLE_ADMIN |
| hasAuthority("example:read") | example:read |
| hasAuthority("SCOPE_read") | SCOPE_read |

Do not confuse roles,
permissions and OAuth2 scopes.

## 18. Role hierarchy

A role hierarchy can define
inherited authorities.

Required imports:

```java
import org.springframework.security.access.hierarchicalroles.RoleHierarchy;
import org.springframework.security.access.hierarchicalroles.RoleHierarchyImpl;
```

Example:

```java
@Bean
public RoleHierarchy roleHierarchy() {

    return RoleHierarchyImpl
        .fromHierarchy("""
            ROLE_ADMIN > ROLE_EDITOR
            ROLE_EDITOR > ROLE_READER
            """);
}
```

Conceptual hierarchy:

```text
ADMIN
    |
    v
EDITOR
    |
    v
READER
```

The hierarchy must be integrated
with the relevant authorization
mechanisms.

Do not assume that declaring a hierarchy
automatically implements every business
permission or resource ownership rule.

## 19. Password security

Passwords must never be stored
in plain text.

Incorrect:

```text
password = MyPassword123
```

Correct concept:

```text
password_hash = encoded password
```

Passwords should be protected
using a dedicated password hashing
algorithm.

Examples:

- Argon2id.
- BCrypt.
- PBKDF2.
- SCrypt.

Do not use plain SHA-256 or MD5
for password storage.

Password hashing is not encryption.

## 20. PasswordEncoder

Spring Security provides
the PasswordEncoder interface.

Required import:

```java
import org.springframework.security.crypto.password.PasswordEncoder;
```

Main methods:

```java
passwordEncoder.encode(rawPassword);
```

```java
passwordEncoder.matches(
    rawPassword,
    encodedPassword
);
```

The original password cannot
normally be recovered from
its encoded representation.

## 21. Configuring a password encoder

Spring provides a delegating
password encoder.

Required import:

```java
import org.springframework.security.crypto.factory.PasswordEncoderFactories;
```

Example configuration:

```java
@Bean
public PasswordEncoder passwordEncoder() {

    return PasswordEncoderFactories
        .createDelegatingPasswordEncoder();
}
```

A delegating encoder supports
multiple password encoding formats.

Example stored representation:

```text
{bcrypt}$2a$...
```

The algorithm identifier helps
select the correct verification method.

The team must select and configure
an appropriate password hashing policy.

## 22. BCryptPasswordEncoder

Required import:

```java
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
```

Example:

```java
@Bean
public PasswordEncoder passwordEncoder() {

    return new BCryptPasswordEncoder();
}
```

This is an alternative to
the delegating password encoder.

Do not register both examples
as competing PasswordEncoder beans.

The BCrypt work factor should
be selected according to security
requirements and server performance.

## 23. Encoding a password

Example:

```java
String rawPassword =
    "ExamplePassword123!";

String encodedPassword =
    passwordEncoder.encode(rawPassword);
```

Only the encoded password
should be persisted.

```java
user.setPasswordHash(
    encodedPassword
);
```

This example assumes a fictional
User entity with a passwordHash property.

The raw password must not appear
in a response DTO or application log.

## 24. Verifying a password

```java
boolean valid =
    passwordEncoder.matches(

        rawPassword,

        storedPasswordHash

    );
```

Do not compare encoded passwords
by encoding the input again.

Incorrect:

```java
passwordEncoder
    .encode(rawPassword)
    .equals(storedPasswordHash);
```

Password hashing algorithms use salts.

Encoding the same password
may produce different results.

Use matches instead.

## 25. UserDetails

Spring Security provides
the UserDetails interface.

Required import:

```java
import org.springframework.security.core.userdetails.UserDetails;
```

It represents security-related
user information.

Common methods:

```java
getUsername();

getPassword();

getAuthorities();

isAccountNonExpired();

isAccountNonLocked();

isCredentialsNonExpired();

isEnabled();
```

A UserDetails object is not
necessarily a database entity.

Keeping security representations
separate from persistence entities
can improve separation of concerns.

## 26. UserDetailsService

Required import:

```java
import org.springframework.security.core.userdetails.UserDetailsService;
```

The interface defines:

```java
UserDetails loadUserByUsername(
    String username
);
```

The username may represent
an email address if the application
uses email-based authentication.

This service is primarily relevant
to local username/password authentication.

A JWT resource server does not
automatically require UserDetailsService
for every authenticated request.

## 27. CustomUserDetailsService

Illustrative implementation:

```java
package com.intraverse.backend.security.authentication;

import org.springframework.stereotype.Service;

import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;

import com.intraverse.backend.repository.UserRepository;

@Service
public class CustomUserDetailsService
        implements UserDetailsService {

    private final UserRepository userRepository;

    public CustomUserDetailsService(
        UserRepository userRepository
    ) {

        this.userRepository = userRepository;
    }

    @Override
    public UserDetails loadUserByUsername(
        String email
    ) {

        var account = userRepository
            .findByEmail(email)
            .orElseThrow(() ->
                new UsernameNotFoundException(
                    "Invalid credentials"
                )
            );

        return User.builder()

            .username(account.getEmail())

            .password(account.getPasswordHash())

            .authorities(
                account.getRole().name()
                    .startsWith("ROLE_")
                    ? account.getRole().name()
                    : "ROLE_" + account.getRole().name()
            )

            .disabled(!account.isEnabled())

            .build();
    }
}
```

This example assumes:

- A local User entity.
- A findByEmail repository method.
- An encoded password.
- A single enum-based role.
- An account status method.

These assumptions are fictional.

The actual implementation must follow
the approved database model.

The Spring Security User class
is distinct from the application's
persistence entity.

## 28. AuthenticationManager

Spring Security provides
AuthenticationManager.

Required import:

```java
import org.springframework.security.authentication.AuthenticationManager;
```

Its responsibility is to process
authentication requests.

Example authentication token:

```java
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
```

```java
var authenticationRequest =
    UsernamePasswordAuthenticationToken
        .unauthenticated(
            email,
            password
        );
```

Authentication:

```java
Authentication authentication =
    authenticationManager.authenticate(
        authenticationRequest
    );
```

Required import:

```java
import org.springframework.security.core.Authentication;
```

An authentication failure normally
produces an AuthenticationException.

## 29. AuthenticationProvider

An AuthenticationProvider implements
a specific authentication mechanism.

Examples:

- DaoAuthenticationProvider.
- JwtAuthenticationProvider.

DaoAuthenticationProvider can use:

- UserDetailsService.
- PasswordEncoder.

JwtAuthenticationProvider uses:

- JwtDecoder.
- JwtAuthenticationConverter.

Different authentication mechanisms
require different providers.

## 30. Local authentication configuration

For local password authentication,
a possible provider configuration is:

```java
@Bean
public DaoAuthenticationProvider
authenticationProvider(

    UserDetailsService userDetailsService,

    PasswordEncoder passwordEncoder

) {

    DaoAuthenticationProvider provider =
        new DaoAuthenticationProvider(
            userDetailsService
        );

    provider.setPasswordEncoder(
        passwordEncoder
    );

    return provider;
}
```

Required import:

```java
import org.springframework.security.authentication.dao.DaoAuthenticationProvider;
```

An explicit AuthenticationManager:

```java
@Bean
public AuthenticationManager authenticationManager(
    DaoAuthenticationProvider provider
) {

    return new ProviderManager(provider);
}
```

Required import:

```java
import org.springframework.security.authentication.ProviderManager;
```

This configuration is relevant
only if local authentication
is selected.

## 31. Login request DTO

File: `dto/auth/LoginRequest.java`

```java
package com.intraverse.backend.dto.auth;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;

public record LoginRequest(

    @NotBlank
    @Email
    String email,

    @NotBlank
    String password

) {
}
```

Example request:

```json
{
    "email": "user@example.com",
    "password": "ExamplePassword123!"
}
```

The credentials are fictional.

Never log the complete login DTO.

A Java record automatically
generates a toString method,
which may include its fields.

## 32. Login response DTO

File: `dto/auth/LoginResponse.java`

```java
package com.intraverse.backend.dto.auth;

public record LoginResponse(

    String accessToken,

    String tokenType,

    long expiresIn

) {
}
```

Example response:

```json
{
    "accessToken": "<signed-access-token>",
    "tokenType": "Bearer",
    "expiresIn": 900
}
```

The expiration value is illustrative.

The final token lifetime must follow
the agreed security policy.

Do not include passwords or
password hashes in the response.

## 33. JSON Web Token

JWT stands for JSON Web Token.

A signed JWT generally contains
three Base64URL-encoded sections.

```text
HEADER.PAYLOAD.SIGNATURE
```

### 33.1. Header

Example:

```json
{
    "alg": "RS256",
    "typ": "JWT"
}
```

Describes the token format
and signing algorithm.

### 33.2. Payload

Example:

```json
{
    "sub": "123",
    "iss": "https://identity.example.com",
    "aud": ["intraverse-api"],
    "iat": 1796997600,
    "exp": 1796998500,
    "roles": ["EDITOR"]
}
```

Contains token claims.

### 33.3. Signature

The signature allows the receiver
to verify token integrity
and authenticity.

A signed JWT is not encrypted.

Anyone possessing the token may
be able to read its payload.

Never include passwords or
unnecessary sensitive data.

## 34. Standard JWT claims

| Claim | Meaning |
|-------|---------|
| iss | Issuer |
| sub | Subject |
| aud | Audience |
| exp | Expiration time |
| nbf | Not before |
| iat | Issued at |
| jti | JWT identifier |

Additional application claims
may include roles or permissions.

The claims contract must be
defined with the authentication provider.

## 35. JWT signing algorithms

Common signing algorithms:

| Algorithm | Key type |
|-----------|----------|
| HS256 | Shared secret |
| RS256 | RSA key pair |
| ES256 | Elliptic curve key pair |

### 35.1. Symmetric signing

```text
Shared secret
    ├── Sign token
    └── Verify token
```

Both operations use the same secret.

### 35.2. Asymmetric signing

```text
Private key
    └── Sign token

Public key
    └── Verify token
```

The private key must remain
with the trusted token issuer.

The resource server can validate
tokens using the public key.

The signing algorithm must be
explicitly trusted by the verifier.

## 36. OAuth2 Resource Server

The resource server protects
API resources using access tokens.

Example HTTP request:

```http
GET /api/examples/1 HTTP/1.1
Authorization: Bearer <access-token>
```

The resource server validates
the received token.

A resource server does not
automatically implement:

- User registration.
- Password login.
- Token issuance.
- Refresh token issuance.
- Single Sign-On.

These responsibilities belong
to the selected authentication
architecture.

## 37. External issuer configuration

Example application.properties:

```properties
spring.security.oauth2.resourceserver.jwt.issuer-uri=${JWT_ISSUER_URI}

spring.security.oauth2.resourceserver.jwt.audiences=${JWT_AUDIENCE}
```

Example environment variables:

```dotenv
JWT_ISSUER_URI=https://identity.example.com
JWT_AUDIENCE=intraverse-api
```

These values are fictional.

The issuer must correspond to
a configured identity provider.

The audience identifies the
intended API recipient.

Issuer discovery may be used
to retrieve public signing keys.

## 38. JwtDecoder

Required import:

```java
import org.springframework.security.oauth2.jwt.JwtDecoder;
```

JwtDecoder is responsible for
decoding and validating tokens.

Example:

```java
Jwt jwt = jwtDecoder.decode(token);
```

Required import:

```java
import org.springframework.security.oauth2.jwt.Jwt;
```

A secure validation strategy
must verify:

- Token signature.
- Trusted signing algorithm.
- Expiration.
- Not-before time.
- Expected issuer.
- Expected audience.
- Required application claims.

Do not trust a token merely
because its payload can be decoded.

## 39. Public key configuration

A resource server can use
an RSA public key.

Required imports:

```java
import java.security.interfaces.RSAPublicKey;

import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
```

Example decoder construction:

```java
JwtDecoder decoder =
    NimbusJwtDecoder
        .withPublicKey(publicKey)
        .build();
```

The publicKey variable represents
a trusted RSA public key.

A custom decoder must also configure
the required issuer, audience
and other claim validators.

Do not use this minimal fragment
as a complete production configuration.

## 40. Custom JWT validators

Required imports:

```java
import org.springframework.security.oauth2.core.DelegatingOAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2TokenValidatorResult;
import org.springframework.security.oauth2.core.OAuth2Error;

import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtValidators;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
```

Example:

```java
NimbusJwtDecoder decoder =
    NimbusJwtDecoder
        .withPublicKey(publicKey)
        .build();

OAuth2TokenValidator<Jwt> issuerValidator =
    JwtValidators.createDefaultWithIssuer(
        expectedIssuer
    );

OAuth2TokenValidator<Jwt> audienceValidator =
    jwt -> {

        if (
            jwt.getAudience() != null
            && jwt.getAudience()
                .contains(expectedAudience)
        ) {

            return OAuth2TokenValidatorResult
                .success();
        }

        return OAuth2TokenValidatorResult
            .failure(
                new OAuth2Error(
                    "invalid_token",
                    "Invalid token audience",
                    null
                )
            );
    };

decoder.setJwtValidator(

    new DelegatingOAuth2TokenValidator<>(
        issuerValidator,
        audienceValidator
    )

);
```

This example assumes that the trusted
public key, issuer and audience
have already been configured.

Custom validation must preserve
the required standard validations.

## 41. JwtEncoder

Required import:

```java
import org.springframework.security.oauth2.jwt.JwtEncoder;
```

JwtEncoder can generate signed JWTs.

It is relevant when the selected
architecture includes local token issuance.

An encoder requires a properly
configured signing key.

Spring Security's JWT support
does not automatically provide
a complete OAuth2 authorization server.

## 42. JWT claims generation

Required imports:

```java
import java.time.Instant;
import java.util.List;

import org.springframework.security.oauth2.jwt.JwtClaimsSet;
```

Example:

```java
Instant now = Instant.now();

JwtClaimsSet claims =
    JwtClaimsSet.builder()

        .issuer(expectedIssuer)

        .subject("123")

        .audience(
            List.of(expectedAudience)
        )

        .issuedAt(now)

        .expiresAt(
            now.plusSeconds(900)
        )

        .claim(
            "roles",
            List.of("EDITOR")
        )

        .build();
```

The subject should represent
a trusted authenticated identity.

Roles must come from trusted
server-side information.

Never accept roles supplied
by a login request as proof
of authorization.

## 43. JWT encoding

Required imports:

```java
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.security.oauth2.jwt.JwsHeader;

import org.springframework.security.oauth2.jose.jws.SignatureAlgorithm;
```

Example:

```java
JwsHeader header =
    JwsHeader
        .with(SignatureAlgorithm.RS256)
        .build();

String accessToken =
    jwtEncoder.encode(

        JwtEncoderParameters.from(
            header,
            claims
        )

    ).getTokenValue();
```

This example assumes that JwtEncoder
has been configured with an
appropriate RSA signing key.

It is not a complete token issuer.

## 44. Authentication service

Conceptual local login workflow:

```text
LoginRequest
    |
    v
AuthenticationManager
    |
    v
AuthenticationProvider
    |
    v
UserDetailsService
    |
    v
PasswordEncoder.matches()
    |
    v
Authenticated identity
    |
    v
Token issuer
    |
    v
LoginResponse
```

Illustrative service method:

```java
public LoginResponse login(
    LoginRequest request
) {

    Authentication authentication =
        authenticationManager.authenticate(

            UsernamePasswordAuthenticationToken
                .unauthenticated(
                    request.email(),
                    request.password()
                )

        );

    String accessToken =
        jwtService.generateToken(
            authentication
        );

    return new LoginResponse(
        accessToken,
        "Bearer",
        900
    );
}
```

The fictional JwtService must
implement trusted claim generation
and secure token signing.

The token lifetime should come
from configuration rather than
a hard-coded production value.

## 45. Authentication controller

Illustrative local login endpoint:

```java
@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final AuthService authService;

    public AuthController(
        AuthService authService
    ) {

        this.authService = authService;
    }

    @PostMapping("/login")
    public ResponseEntity<LoginResponse> login(

        @Valid
        @RequestBody
        LoginRequest request

    ) {

        return ResponseEntity.ok(
            authService.login(request)
        );
    }
}
```

Required Spring imports:

```java
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import jakarta.validation.Valid;
```

Application-specific DTO and service
imports are also required.

This endpoint is relevant only
if local authentication is selected.

An external identity provider may
handle the login process instead.

## 46. JWT authorities conversion

Spring Security can convert token
claims into granted authorities.

By default, OAuth2 scopes are commonly
mapped to authorities prefixed with SCOPE_.

Example claim:

```json
{
    "scope": "read write"
}
```

Result:

```text
SCOPE_read
SCOPE_write
```

Application roles require an
appropriate mapping when they
are stored in a separate claim.

## 47. Custom role claim conversion

Required imports:

```java
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationConverter;
import org.springframework.security.oauth2.server.resource.authentication.JwtGrantedAuthoritiesConverter;
```

Example:

```java
@Bean
public JwtAuthenticationConverter
jwtAuthenticationConverter() {

    JwtGrantedAuthoritiesConverter roles =
        new JwtGrantedAuthoritiesConverter();

    roles.setAuthoritiesClaimName(
        "roles"
    );

    roles.setAuthorityPrefix(
        "ROLE_"
    );

    JwtAuthenticationConverter converter =
        new JwtAuthenticationConverter();

    converter.setJwtGrantedAuthoritiesConverter(
        roles
    );

    return converter;
}
```

Example JWT claim:

```json
{
    "roles": ["ADMIN", "EDITOR"]
}
```

Result:

```text
ROLE_ADMIN
ROLE_EDITOR
```

This configuration replaces the
default scope converter.

If both scopes and roles are needed,
combine their mappings explicitly.

## 48. Combining roles and scopes

Required additional import:

```java
import org.springframework.security.oauth2.server.resource.authentication.DelegatingJwtGrantedAuthoritiesConverter;
```

Example:

```java
JwtGrantedAuthoritiesConverter scopes =
    new JwtGrantedAuthoritiesConverter();

JwtGrantedAuthoritiesConverter roles =
    new JwtGrantedAuthoritiesConverter();

roles.setAuthoritiesClaimName("roles");

roles.setAuthorityPrefix("ROLE_");

JwtAuthenticationConverter converter =
    new JwtAuthenticationConverter();

converter.setJwtGrantedAuthoritiesConverter(

    new DelegatingJwtGrantedAuthoritiesConverter(
        scopes,
        roles
    )

);
```

Example token:

```json
{
    "scope": "example:read",
    "roles": ["EDITOR"]
}
```

Result:

```text
SCOPE_example:read
ROLE_EDITOR
```

Authorization expressions must match
the actual generated authorities.

## 49. Registering the JWT converter

```java
http.oauth2ResourceServer(oauth2 -> oauth2

    .jwt(jwt -> jwt

        .jwtAuthenticationConverter(
            jwtAuthenticationConverter
        )

    )

);
```

The converter can be injected
into the SecurityFilterChain
bean method.

The claim names and prefixes
must match the token contract.

## 50. SecurityContext

The SecurityContext contains
the current authentication information.

Required imports:

```java
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
```

Example:

```java
Authentication authentication =
    SecurityContextHolder

        .getContext()

        .getAuthentication();
```

Possible operations:

```java
authentication.getName();

authentication.getPrincipal();

authentication.getAuthorities();

authentication.isAuthenticated();
```

The authentication object may be null.

An anonymous authentication object
may also exist.

Do not rely only on a non-null
authentication object to prove
that a real user is authenticated.

## 51. Retrieving the current user

A controller can receive the
Authentication object directly.

```java
@GetMapping("/me")
public ResponseEntity<String> currentUser(
    Authentication authentication
) {

    return ResponseEntity.ok(
        authentication.getName()
    );
}
```

The endpoint must be protected.

For JWT authentication,
getName normally corresponds
to the token subject unless
configured otherwise.

## 52. AuthenticationPrincipal

Required import:

```java
import org.springframework.security.core.annotation.AuthenticationPrincipal;
```

Example JWT principal:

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

Retrieving a claim:

```java
String email =
    jwt.getClaimAsString("email");
```

Only use claims from a token
that has already been validated.

The presence of an email claim
does not automatically establish
that the email has been verified.

## 53. Method-level security

Enable method security:

```java
@Configuration
@EnableMethodSecurity
public class SecurityConfig {

}
```

This annotation can be added
to the existing security configuration.

Do not create a duplicate
SecurityConfig class.

## 54. PreAuthorize

Required import:

```java
import org.springframework.security.access.prepost.PreAuthorize;
```

PreAuthorize checks authorization
before method execution.

Example role:

```java
@PreAuthorize("hasRole('ADMIN')")
public void delete(Long id) {

    // Protected operation.
}
```

Example permission:

```java
@PreAuthorize(
    "hasAuthority('example:read')"
)
public ExampleResponse findById(
    Long id
) {

    // Read operation.
}
```

The method must belong to
a Spring-managed component.

Proxy-based security may not apply
to direct self-invocation within
the same object.

## 55. PostAuthorize

Required import:

```java
import org.springframework.security.access.prepost.PostAuthorize;
```

PostAuthorize checks authorization
after a method returns.

Example:

```java
@PostAuthorize(
    "returnObject.ownerId() == authentication.name"
)
public ExampleResponse findById(
    Long id
) {

    // Read operation.
}
```

This example assumes a fictional
response DTO with an ownerId method
returning the authenticated subject
as a String.

PostAuthorize should not be used
as the primary protection for
operations with side effects.

The operation may already have
executed before access is denied.

## 56. Secured

Required import:

```java
import org.springframework.security.access.annotation.Secured;
```

Enable support:

```java
@EnableMethodSecurity(
    securedEnabled = true
)
```

Example:

```java
@Secured("ROLE_ADMIN")
public void delete(Long id) {

    // Protected operation.
}
```

PreAuthorize is generally more
expressive for complex rules.

## 57. RolesAllowed

Required import:

```java
import jakarta.annotation.security.RolesAllowed;
```

Enable support:

```java
@EnableMethodSecurity(
    jsr250Enabled = true
)
```

Example:

```java
@RolesAllowed("ADMIN")
public void delete(Long id) {

    // Protected operation.
}
```

Use a consistent annotation strategy
across the application.

## 58. Security annotations comparison

| Annotation | Execution |
|------------|-----------|
| PreAuthorize | Before method |
| PostAuthorize | After method |
| PreFilter | Filters method input |
| PostFilter | Filters method output |
| Secured | Role-based method check |
| RolesAllowed | Jakarta role-based check |

Filtering collections in memory
may be inefficient for large datasets.

Prefer database queries that
retrieve only authorized resources
when appropriate.

## 59. Resource ownership

Role-based authorization alone
may not be sufficient.

Example:

```text
User A owns Example 1.

User B owns Example 2.
```

Both users may have permission
to read examples.

However, User A should not
automatically access Example 2.

This requires object-level
authorization.

The application must verify
access to the requested resource.

## 60. Custom authorization service

Example annotation:

```java
@PreAuthorize(
    "@exampleAuthorization.canRead(#id, authentication)"
)
public ExampleResponse findById(
    Long id
) {

    // Read operation.
}
```

Illustrative authorization component:

```java
@Component("exampleAuthorization")
public class ExampleAuthorizationService {

    private final ExampleRepository repository;

    public ExampleAuthorizationService(
        ExampleRepository repository
    ) {

        this.repository = repository;
    }

    public boolean canRead(

        Long id,

        Authentication authentication

    ) {

        boolean administrator =
            authentication.getAuthorities()

                .stream()

                .anyMatch(authority ->
                    authority.getAuthority()
                        .equals("ROLE_ADMIN")
                );

        if (administrator) {

            return true;
        }

        return repository
            .existsByIdAndOwnerId(
                id,
                authentication.getName()
            );
    }
}
```

This example assumes a fictional
ownership relationship and repository method.

It also assumes that method parameter
names are available for the expression.

It is not a proposed change to
the IntraVerse database model.

## 61. Object-level authorization risks

A frontend may hide a button,
but a user can still send an
HTTP request directly.

Example:

```http
GET /api/examples/99
```

The backend must verify that
the authenticated user can access
the requested resource.

Never trust:

- Hidden frontend buttons.
- Client-side role checks.
- User identifiers supplied by the client.
- Client-side permission flags.

Authorization must be enforced
by the backend.

## 62. Session creation policy

Required import:

```java
import org.springframework.security.config.http.SessionCreationPolicy;
```

For a stateless Bearer token API:

```java
http.sessionManagement(session -> session

    .sessionCreationPolicy(
        SessionCreationPolicy.STATELESS
    )

);
```

Possible policies:

| Policy | Meaning |
|--------|---------|
| ALWAYS | Always create a session |
| IF_REQUIRED | Create a session when required |
| NEVER | Do not create a session |
| STATELESS | Do not use a session for the security context |

Stateless authentication does not
mean that the application cannot
use a database or cache.

It describes how authentication
state is managed between requests.

## 63. CORS

CORS stands for Cross-Origin
Resource Sharing.

An origin consists of:

- Protocol.
- Host.
- Port.

Example development origins:

```text
Frontend:
http://localhost:5173

Backend:
http://localhost:8080
```

These are different origins.

Browser requests may therefore
require CORS configuration.

CORS is not an authentication
or authorization mechanism.

## 64. CORS configuration

Required imports:

```java
import java.util.List;

import org.springframework.context.annotation.Bean;

import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;
```

Example:

```java
@Bean
public CorsConfigurationSource
corsConfigurationSource() {

    CorsConfiguration configuration =
        new CorsConfiguration();

    configuration.setAllowedOrigins(
        List.of(
            "http://localhost:5173"
        )
    );

    configuration.setAllowedMethods(
        List.of(
            "GET",
            "POST",
            "PUT",
            "PATCH",
            "DELETE",
            "OPTIONS"
        )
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
        false
    );

    configuration.setMaxAge(
        3600L
    );

    UrlBasedCorsConfigurationSource source =
        new UrlBasedCorsConfigurationSource();

    source.registerCorsConfiguration(
        "/api/**",
        configuration
    );

    return source;
}
```

The frontend port is illustrative.

Allowed origins should be
environment-specific configuration.

Do not allow arbitrary origins
in production without justification.

## 65. Enabling CORS in Spring Security

```java
http.cors(
    Customizer.withDefaults()
);
```

Spring Security can integrate
with the CorsConfigurationSource bean.

CORS preflight requests must be
processed correctly before
authentication requirements.

A preflight request normally
uses the OPTIONS method.

## 66. CSRF

CSRF stands for Cross-Site
Request Forgery.

It concerns unwanted requests
made through an authenticated browser.

Spring Security enables CSRF
protection by default.

CSRF is especially relevant
when browsers automatically
attach authentication credentials.

Examples:

- Session cookies.
- Authentication cookies.
- Certain HTTP authentication mechanisms.

## 67. CSRF and Bearer tokens

For an API that exclusively uses
explicit Authorization Bearer headers,
CSRF protection may not be required.

Example:

```java
http.csrf(csrf -> csrf.disable());
```

Required conditions include:

- Authentication uses explicit Bearer headers.
- No automatically attached authentication
  credentials are accepted.
- No cookie-based authentication endpoint
  is left unprotected.

Do not disable CSRF merely
because the application uses JWT.

JWT authentication stored in cookies
may still require CSRF protection.

## 68. CSRF with cookies

If the application uses
cookie-based authentication,
retain appropriate CSRF protection.

Example:

```java
http.csrf(
    Customizer.withDefaults()
);
```

For JavaScript applications,
Spring Security also provides
CookieCsrfTokenRepository.

The complete SPA integration
must follow the selected Spring
Security version and authentication flow.

Do not treat SameSite cookies
as the only CSRF protection.

## 69. CORS vs CSRF

| CORS | CSRF |
|------|------|
| Browser cross-origin policy | Request forgery protection |
| Controls permitted origins | Verifies request legitimacy |
| Uses origin and headers | Often uses a CSRF token |
| Does not authenticate users | Protects authenticated operations |

CORS and CSRF solve
different security problems.

Neither replaces authorization.

## 70. Illustrative Bearer API configuration

File: `security/SecurityConfig.java`

```java
package com.intraverse.backend.security;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import org.springframework.http.HttpMethod;

import org.springframework.security.config.Customizer;

import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;

import org.springframework.security.config.http.SessionCreationPolicy;

import org.springframework.security.web.SecurityFilterChain;

@Configuration
@EnableWebSecurity
@EnableMethodSecurity
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(
        HttpSecurity http
    ) throws Exception {

        http

            .cors(
                Customizer.withDefaults()
            )

            .csrf(
                csrf -> csrf.disable()
            )

            .sessionManagement(session -> session

                .sessionCreationPolicy(
                    SessionCreationPolicy.STATELESS
                )

            )

            .authorizeHttpRequests(auth -> auth

                .requestMatchers(
                    HttpMethod.GET,
                    "/api/examples/**"
                )
                .hasAuthority(
                    "SCOPE_example:read"
                )

                .requestMatchers(
                    HttpMethod.POST,
                    "/api/examples/**"
                )
                .hasAuthority(
                    "SCOPE_example:create"
                )

                .requestMatchers(
                    HttpMethod.PUT,
                    "/api/examples/**"
                )
                .hasAuthority(
                    "SCOPE_example:update"
                )

                .requestMatchers(
                    HttpMethod.PATCH,
                    "/api/examples/**"
                )
                .hasAuthority(
                    "SCOPE_example:update"
                )

                .requestMatchers(
                    HttpMethod.DELETE,
                    "/api/examples/**"
                )
                .hasAuthority(
                    "SCOPE_example:delete"
                )

                .anyRequest()
                .denyAll()

            )

            .oauth2ResourceServer(oauth2 -> oauth2

                .jwt(
                    Customizer.withDefaults()
                )

            );

        return http.build();
    }
}
```

This example assumes:

- An external token issuer.
- A configured JwtDecoder.
- Bearer-header-only authentication.
- A configured CORS policy.
- OAuth2 scopes matching the endpoint rules.

It intentionally does not expose
a local login endpoint.

This configuration is illustrative,
not a production-ready security policy.

## 71. HTTP security headers

Spring Security provides
default security headers.

Additional policies may include:

- Content-Security-Policy.
- Strict-Transport-Security.
- X-Content-Type-Options.
- Referrer-Policy.
- Frame restrictions.

Example:

```java
http.headers(headers -> headers

    .contentSecurityPolicy(csp -> csp

        .policyDirectives(
            "default-src 'self'; " +
            "object-src 'none'; " +
            "frame-ancestors 'none'"
        )

    )

);
```

Content Security Policy must
match the actual frontend architecture.

When the frontend is hosted separately,
its hosting server must also configure
the relevant browser security headers.

## 72. HTTPS

Production authentication traffic
must use HTTPS.

HTTPS protects credentials
and tokens during transport.

Never transmit production
access tokens through unencrypted HTTP.

Local HTTP development should
remain isolated from production.

## 73. Access token lifetime

Access tokens should have
a limited lifetime.

Example:

```text
Access token lifetime: 15 minutes
```

This is an illustrative value,
not an approved project policy.

Short-lived access tokens reduce
the exposure period of a stolen token.

The final lifetime must balance
security and usability.

## 74. Refresh tokens

Refresh tokens may allow clients
to obtain new access tokens
without repeating the login process.

```text
Authentication
    |
    v
Access token + Refresh token
    |
    v
Access token expires
    |
    v
Refresh token validation
    |
    v
New access token
```

Refresh tokens require
a dedicated security strategy.

Possible requirements:

- Secure storage.
- Expiration.
- Rotation.
- Revocation.
- Reuse detection.
- Session management.

The resource server starter
does not automatically implement
a refresh token endpoint.

## 75. Logout

Logout behavior depends on
the authentication architecture.

Session-based logout may
invalidate the server session.

JWT-based logout may require:

- Removing client-side credentials.
- Revoking refresh tokens.
- Revoking the authentication session.
- Access token revocation strategies.
- Short access token expiration.

Deleting a JWT from the frontend
does not automatically invalidate
every copy of that JWT.

## 76. Token storage in the frontend

Possible storage approaches:

| Storage | Main consideration |
|---------|--------------------|
| In-memory | Lost on page reload |
| localStorage | Accessible to JavaScript |
| sessionStorage | Accessible to JavaScript |
| HttpOnly cookie | Requires cookie security strategy |

Browser storage accessible to
JavaScript is exposed to XSS risks.

HttpOnly cookies prevent direct
JavaScript access to the cookie,
but require appropriate CSRF protection.

Do not select a token storage strategy
without considering the complete
authentication architecture.

## 77. Frontend authenticated request

Example TypeScript request:

```typescript
async function findExample(

    id: number,

    accessToken: string

): Promise<ExampleResponse> {

    const response = await fetch(

        `/api/examples/${id}`,

        {
            headers: {
                Authorization:
                    `Bearer ${accessToken}`,

                Accept:
                    "application/json"
            }
        }

    );

    if (!response.ok) {

        throw new Error(
            `HTTP error ${response.status}`
        );
    }

    return response.json();
}
```

The token must come from
the approved authentication mechanism.

See the exception guide for
structured API error handling.

## 78. Frontend role checks

The frontend may use permissions
to improve the user interface.

Example:

```typescript
const canDelete =
    permissions.includes(
        "example:delete"
    );
```

```typescript
if (canDelete) {

    // Display the delete button.
}
```

This is a user interface rule.

The backend must independently
authorize the DELETE request.

## 79. Authentication errors

Authentication failures normally
produce HTTP 401.

```java
HttpStatus.UNAUTHORIZED
```

Examples:

- Missing access token.
- Invalid token.
- Expired token.
- Invalid credentials.

Login errors should avoid
revealing whether an account exists.

Prefer a generic message:

```text
Invalid credentials
```

## 80. Authorization errors

Authorization failures for
authenticated users normally
produce HTTP 403.

```java
HttpStatus.FORBIDDEN
```

Examples:

- Missing required role.
- Missing permission.
- Resource ownership violation.

Some applications deliberately
return HTTP 404 for protected
resources to avoid revealing
their existence.

The behavior must follow
the approved security policy.

## 81. AuthenticationEntryPoint

Spring Security provides:

```java
AuthenticationEntryPoint
```

Required import:

```java
import org.springframework.security.web.AuthenticationEntryPoint;
```

For Bearer authentication,
Spring Security provides:

```java
import org.springframework.security.oauth2.server.resource.web.BearerTokenAuthenticationEntryPoint;
```

Example:

```java
http.oauth2ResourceServer(oauth2 -> oauth2

    .authenticationEntryPoint(
        new BearerTokenAuthenticationEntryPoint()
    )

    .jwt(
        Customizer.withDefaults()
    )

);
```

This explicitly uses the standard
Bearer authentication entry point.

A custom handler may provide
a structured JSON response.

Custom handlers must preserve
required authentication headers
and Bearer protocol semantics.

## 82. AccessDeniedHandler

Required import:

```java
import org.springframework.security.web.access.AccessDeniedHandler;
```

Bearer-specific implementation:

```java
import org.springframework.security.oauth2.server.resource.web.access.BearerTokenAccessDeniedHandler;
```

Example:

```java
http.oauth2ResourceServer(oauth2 -> oauth2

    .accessDeniedHandler(
        new BearerTokenAccessDeniedHandler()
    )

    .jwt(
        Customizer.withDefaults()
    )

);
```

A custom handler may integrate
with the project's shared
Problem Details error contract.

## 83. Security and global exception handling

```text
HTTP request
    |
    v
Security filters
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
Controller
    |
    v
Service
    |
    +-- Business exception
            -> GlobalExceptionHandler
```

Security filter errors are not
normally handled by RestControllerAdvice.

Method-level security exceptions
must also be handled consistently.

Avoid a generic MVC exception handler
that incorrectly transforms security
exceptions into HTTP 500 responses.

See:

[Global Exception Handling](../exception/README.md)

## 84. Account status management

Local authentication may need
to consider account states.

Examples:

- Active.
- Disabled.
- Locked.
- Pending activation.
- Expired.

These states are illustrative.

The actual account lifecycle
must follow the functional requirements.

An existing JWT may remain valid
after an account is disabled
unless additional revocation
or account-state checks are implemented.

## 85. Password reset

A local password reset mechanism
should use secure reset tokens.

Typical workflow:

```text
Password reset request
    |
    v
Generic confirmation response
    |
    v
Secure reset token delivery
    |
    v
Token validation
    |
    v
Password replacement
    |
    v
Token invalidation
```

Reset tokens should be:

- Generated securely.
- Time-limited.
- Single-use.
- Protected during storage.
- Invalidated after successful use.

Do not send existing passwords
by email.

## 86. Login rate limiting

Authentication endpoints should
be protected against repeated
authentication attempts.

Possible controls:

- Rate limiting.
- Progressive delays.
- Temporary account protection.
- Multi-factor authentication.
- Security monitoring.

Spring Security does not automatically
provide a complete login rate-limiting
policy for custom authentication endpoints.

The implementation must consider
denial-of-service risks and avoid
unnecessary permanent account lockouts.

## 87. Secret management

Never commit production secrets
to the Git repository.

Examples of sensitive configuration:

```text
Database passwords
JWT signing secrets
Private signing keys
OAuth2 client secrets
Refresh tokens
```

Use environment variables
or a dedicated secret manager.

Example configuration:

```properties
app.security.jwt.issuer=${JWT_ISSUER_URI}
app.security.jwt.audience=${JWT_AUDIENCE}
```

These custom properties require
explicit application binding.

They are not automatically recognized
as Spring Security properties.

See:

[Application Configuration](../config/README.md)

## 88. Security logging

Useful security events may include:

- Successful authentication.
- Failed authentication.
- Access denial.
- Account status changes.
- Password changes.
- Token revocation.
- Administrative permission changes.

Never log:

- Raw passwords.
- Password hashes unnecessarily.
- Complete access tokens.
- Refresh tokens.
- Private signing keys.
- Authorization headers.
- Sensitive personal information.

Security logs must have appropriate
access controls and retention policies.

## 89. Security testing dependencies

Spring Security Test integrates
with JUnit and MockMvc.

Common testing tools:

- WithMockUser.
- SecurityMockMvcRequestPostProcessors.
- JWT request post-processors.
- CSRF request post-processors.

Security tests should verify
both allowed and denied operations.

## 90. Testing password encoding

```java
@Test
void shouldEncodeAndVerifyPassword() {

    PasswordEncoder encoder =
        PasswordEncoderFactories
            .createDelegatingPasswordEncoder();

    String rawPassword =
        "ExamplePassword123!";

    String encodedPassword =
        encoder.encode(rawPassword);

    assertNotEquals(
        rawPassword,
        encodedPassword
    );

    assertTrue(
        encoder.matches(
            rawPassword,
            encodedPassword
        )
    );

    assertFalse(
        encoder.matches(
            "IncorrectPassword",
            encodedPassword
        )
    );
}
```

Required JUnit imports:

```java
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;
```

## 91. Testing salted passwords

```java
@Test
void shouldGenerateDifferentHashes() {

    PasswordEncoder encoder =
        new BCryptPasswordEncoder();

    String first =
        encoder.encode("ExamplePassword");

    String second =
        encoder.encode("ExamplePassword");

    assertNotEquals(
        first,
        second
    );

    assertTrue(
        encoder.matches(
            "ExamplePassword",
            first
        )
    );

    assertTrue(
        encoder.matches(
            "ExamplePassword",
            second
        )
    );
}
```

Different encoded values may
represent the same original password.

## 92. Testing protected endpoints

Example:

```java
@Test
void shouldRejectUnauthenticatedRequest()
        throws Exception {

    mockMvc.perform(

        get("/api/examples/1")

    )
        .andExpect(
            status().isUnauthorized()
        );
}
```

The test context must include
the relevant security configuration.

The expected status depends
on the selected authentication strategy.

## 93. WithMockUser

Required import:

```java
import org.springframework.security.test.context.support.WithMockUser;
```

Example:

```java
@Test
@WithMockUser(
    username = "editor@example.com",
    roles = "EDITOR"
)
void shouldAuthenticateMockUser() {

    Authentication authentication =
        SecurityContextHolder

            .getContext()

            .getAuthentication();

    assertEquals(
        "editor@example.com",
        authentication.getName()
    );
}
```

WithMockUser creates a test
authentication context.

It does not validate a real JWT
or verify a real password.

## 94. Testing JWT authentication

Required static import:

```java
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.jwt;
```

Example:

```java
@Test
void shouldAllowAuthorizedJwt()
        throws Exception {

    mockMvc.perform(

        get("/api/examples/1")

            .with(

                jwt()

                    .jwt(token -> token

                        .subject("123")

                    )

                    .authorities(

                        new SimpleGrantedAuthority(
                            "SCOPE_example:read"
                        )

                    )

            )

    )
        .andExpect(
            status().isOk()
        );
}
```

The controller and service must
be configured to return a successful
response for this test.

The JWT post-processor simulates
an authenticated JWT.

It does not test real token signatures.

## 95. Testing insufficient permissions

```java
@Test
void shouldRejectMissingPermission()
        throws Exception {

    mockMvc.perform(

        delete("/api/examples/1")

            .with(

                jwt()

                    .authorities(

                        new SimpleGrantedAuthority(
                            "SCOPE_example:read"
                        )

                    )

            )

    )
        .andExpect(
            status().isForbidden()
        );
}
```

This test assumes the stateless
Bearer API configuration shown
earlier in this guide.

The user has read permission,
but not delete permission.

## 96. Testing CSRF protection

Required static import:

```java
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
```

Example for a CSRF-protected
session-based endpoint:

```java
mockMvc.perform(

    post("/api/examples")

        .with(csrf())

        .contentType(
            MediaType.APPLICATION_JSON
        )

        .content("""
            {
                "name": "Example A"
            }
            """)

);
```

Test both:

- Requests with a valid CSRF token.
- Requests without a required CSRF token.

Authentication and authorization
must also be configured in the test.

## 97. JWT integration testing

Real JWT validation tests
should verify:

- Valid token signature.
- Invalid token signature.
- Expired token.
- Incorrect issuer.
- Incorrect audience.
- Unsupported signing algorithm.
- Missing required claims.
- Invalid token format.

Use dedicated test signing keys.

Never use production private keys
in automated tests.

Mock authentication tests do not
replace cryptographic validation tests.

## 98. Security testing checklist

| Scenario | Expected result |
|----------|-----------------|
| Valid authentication | Allowed |
| Invalid credentials | 401 |
| Missing access token | 401 |
| Expired access token | 401 |
| Invalid token signature | 401 |
| Invalid token issuer | 401 |
| Invalid token audience | 401 |
| Missing permission | 403 |
| Unauthorized resource access | 403 or 404 |
| Valid resource access | Allowed |
| Missing required CSRF token | 403 |
| Disabled account | Authentication denied according to policy |
| Invalid refresh token | Rejected |

Additional checks:

- Passwords are securely encoded.
- Sensitive fields are not serialized.
- Authentication errors are consistent.
- Required security headers are present.
- CORS origins are restricted.
- Tokens are not logged.
- Protected endpoints reject direct access.
- Object-level permissions are enforced.

## 99. Common security mistakes

Avoid:

- Storing passwords in plain text.
- Using MD5 or plain SHA-256 for passwords.
- Trusting client-supplied roles.
- Trusting unverified JWT claims.
- Ignoring token expiration.
- Ignoring token issuer and audience.
- Committing private signing keys.
- Disabling CSRF without analysis.
- Allowing unnecessary CORS origins.
- Using frontend checks as authorization.
- Exposing complete user entities.
- Logging authentication credentials.
- Creating public endpoints accidentally.
- Using long-lived tokens without justification.
- Ignoring account revocation.
- Implementing custom cryptography.

Prefer established security libraries
and reviewed security configurations.

## 100. Development workflow

Before implementing authentication:

1. Review the functional requirements.
2. Confirm the identity provider strategy.
3. Confirm local or external authentication.
4. Define the user identity model.
5. Define account lifecycle rules.
6. Define roles and permissions.
7. Define the permission matrix.
8. Define the token claims contract.
9. Define token expiration and revocation.
10. Define frontend credential storage.
11. Configure Spring Security.
12. Configure authentication providers.
13. Configure token validation.
14. Configure endpoint authorization.
15. Configure method-level authorization.
16. Configure object-level access checks.
17. Configure CORS and CSRF.
18. Integrate security error handling.
19. Write authentication tests.
20. Write authorization tests.
21. Write integration tests.
22. Review the complete security configuration.

Do not implement the final authentication
architecture before the required decisions
have been approved.

## 101. Best practices

- Use established authentication standards.
- Prefer deny-by-default authorization.
- Separate authentication from authorization.
- Separate roles from individual permissions.
- Enforce authorization in the backend.
- Validate access to individual resources.
- Use dedicated password hashing algorithms.
- Keep secrets outside the repository.
- Validate token signatures and claims.
- Use HTTPS in production.
- Define token expiration and revocation.
- Protect authentication endpoints.
- Use consistent error responses.
- Preserve required authentication headers.
- Test both authorized and denied requests.
- Review security dependencies regularly.

## 102. Symfony Security equivalents

Spring Security and Symfony Security
provide comparable security concepts.

Their configuration and execution
models are different.

### 102.1. Security configuration

Symfony:

```yaml
security:
    password_hashers:
        Symfony\Component\Security\Core\User\PasswordAuthenticatedUserInterface: 'auto'

    access_control:
        - { path: ^/api/admin, roles: ROLE_ADMIN }
```

Spring Boot:

```java
http.authorizeHttpRequests(auth -> auth

    .requestMatchers("/api/admin/**")
    .hasRole("ADMIN")

    .anyRequest()
    .denyAll()

);
```

### 102.2. Password hashing

Symfony:

```php
$hashedPassword =
    $passwordHasher->hashPassword(
        $user,
        $plainPassword
    );
```

Spring Boot:

```java
String hashedPassword =
    passwordEncoder.encode(
        rawPassword
    );
```

### 102.3. Password verification

Symfony:

```php
$passwordHasher->isPasswordValid(
    $user,
    $plainPassword
);
```

Spring Boot:

```java
passwordEncoder.matches(
    rawPassword,
    storedPasswordHash
);
```

### 102.4. Controller authorization

Symfony:

```php
#[IsGranted('ROLE_ADMIN')]
public function delete(): Response
{
    // Protected operation.
}
```

Spring Boot:

```java
@PreAuthorize("hasRole('ADMIN')")
public void delete(Long id) {

    // Protected operation.
}
```

### 102.5. Permission verification

Symfony:

```php
$this->denyAccessUnlessGranted(
    'EXAMPLE_EDIT',
    $example
);
```

Spring Boot:

```java
@PreAuthorize(
    "@exampleAuthorization.canEdit(#id, authentication)"
)
public ExampleResponse update(
    Long id,
    ExampleUpdateRequest request
) {

    // Protected operation.
}
```

### 102.6. Retrieving the current user

Symfony:

```php
$user = $this->getUser();
```

Spring Boot:

```java
Authentication authentication =
    SecurityContextHolder

        .getContext()

        .getAuthentication();
```

Or through controller injection:

```java
@AuthenticationPrincipal Jwt jwt
```

### 102.7. Framework comparison

| Spring Security | Symfony Security |
|-----------------|------------------|
| SecurityFilterChain | Firewall / access control |
| AuthenticationManager | Authentication system |
| AuthenticationProvider | Authenticator-related mechanisms |
| UserDetails | UserInterface |
| UserDetailsService | User provider |
| PasswordEncoder | UserPasswordHasherInterface |
| GrantedAuthority | Roles / security attributes |
| RoleHierarchy | role_hierarchy |
| PreAuthorize | IsGranted |
| Custom authorization bean | Voter |
| SecurityContextHolder | Token storage / Security service |
| AuthenticationEntryPoint | Authentication entry point |
| AccessDeniedHandler | Access denied handler |
| JwtDecoder | JWT authentication integration |
| MockMvc | Symfony test client |

Symfony JWT authentication may
use an additional bundle or
another authentication integration.

Spring's OAuth2 Resource Server
provides access token validation
rather than a complete login system.

## 103. C++ equivalents

Standard C++ does not provide
a complete web security framework.

External libraries are required
for HTTP authentication, JWT
processing and cryptography.

Possible libraries include:

- OpenSSL.
- libsodium.
- jwt-cpp.
- Boost.Beast.
- Drogon.

These libraries are not dependencies
of the IntraVerse Java backend.

### 103.1. Role enumeration

C++:

```cpp
enum class Role {

    Admin,

    Editor,

    Reader

};
```

Java:

```java
public enum Role {

    ADMIN,

    EDITOR,

    READER

}
```

### 103.2. Permission verification

C++:

```cpp
#include <string>
#include <unordered_set>

bool hasPermission(

    const std::unordered_set<std::string>& permissions,

    const std::string& permission

) {

    return permissions.contains(
        permission
    );
}
```

This example requires C++20
or a newer standard.

Spring Security equivalent:

```java
@PreAuthorize(
    "hasAuthority('example:read')"
)
```

### 103.3. HTTP status

C++ with Boost.Beast:

```cpp
#include <boost/beast/http.hpp>

namespace http = boost::beast::http;

http::status status =
    http::status::unauthorized;
```

Java:

```java
HttpStatus status =
    HttpStatus.UNAUTHORIZED;
```

### 103.4. Framework comparison

| Java / Spring Security | C++ |
|------------------------|-----|
| SecurityFilterChain | HTTP middleware / filters |
| PasswordEncoder | Dedicated password hashing library |
| JwtDecoder | JWT verification library |
| JwtEncoder | JWT signing library |
| GrantedAuthority | Application permission representation |
| PreAuthorize | Middleware or explicit authorization |
| SecurityContext | Request authentication context |
| AuthenticationEntryPoint | HTTP authentication failure handler |
| AccessDeniedHandler | HTTP authorization failure handler |

Do not implement password hashing
or cryptographic signing algorithms
manually.

## 104. Official documentation

### Spring Security

- [Spring Security](https://docs.spring.io/spring-security/reference/)
- [Servlet Security Architecture](https://docs.spring.io/spring-security/reference/servlet/architecture.html)
- [Authentication](https://docs.spring.io/spring-security/reference/servlet/authentication/index.html)
- [Password Storage](https://docs.spring.io/spring-security/reference/features/authentication/password-storage.html)
- [HTTP Request Authorization](https://docs.spring.io/spring-security/reference/servlet/authorization/authorize-http-requests.html)
- [Method Security](https://docs.spring.io/spring-security/reference/servlet/authorization/method-security.html)
- [OAuth2 Resource Server JWT](https://docs.spring.io/spring-security/reference/servlet/oauth2/resource-server/jwt.html)
- [CORS](https://docs.spring.io/spring-security/reference/servlet/integrations/cors.html)
- [CSRF](https://docs.spring.io/spring-security/reference/servlet/exploits/csrf.html)
- [Security Testing](https://docs.spring.io/spring-security/reference/servlet/test/index.html)

### Security standards

- [JSON Web Token — RFC 7519](https://www.rfc-editor.org/rfc/rfc7519)
- [JSON Web Token Best Current Practices — RFC 8725](https://www.rfc-editor.org/rfc/rfc8725)
- [Bearer Token Usage — RFC 6750](https://www.rfc-editor.org/rfc/rfc6750)
- [OAuth2 Security Best Current Practice — RFC 9700](https://www.rfc-editor.org/rfc/rfc9700)

### OWASP

- [Authentication Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html)
- [Authorization Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authorization_Cheat_Sheet.html)
- [Password Storage Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html)
- [REST Security Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/REST_Security_Cheat_Sheet.html)
- [CSRF Prevention Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Cross-Site_Request_Forgery_Prevention_Cheat_Sheet.html)

### Symfony

- [Symfony Security](https://symfony.com/doc/current/security.html)
- [Symfony Voters](https://symfony.com/doc/current/security/voters.html)

### C++

- [OpenSSL](https://docs.openssl.org/)
- [libsodium](https://doc.libsodium.org/)
- [Boost.Beast](https://www.boost.org/libs/beast/)
- [jwt-cpp](https://github.com/Thalhammer/jwt-cpp)
