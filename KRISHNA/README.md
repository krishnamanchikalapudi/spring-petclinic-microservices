# mcp-for-spring-petclinic-microservices
Build, integrate, and test Model Context Protocol (MCP) servers and clients with Spring AI, Spring Boot, and Spring PetClinic Microservices. Includes tool discovery, resources, prompts, Ollama integration, and automated client test cases.

## Prerequisite: Build & Run [Spring PetClinic Microservices](https://github.com/krishnamanchikalapudi/spring-petclinic-microservices)
 - Install Ollama on local machine with model `qwen3.5:2b`
    ```bash
    curl -fsSL https://ollama.com/install.sh | sh && ollama run qwen3.5:2b
    ```
 - Validate Ollama service `qwen3.5:2b`
    ```bash
    curl http://localhost:11434/api/chat -d '{"model":"qwen3.5:2b","messages":[{"role":"user","content":"Hello, who are you?"}],"stream":false}'
    ```
 - Update file `./spring-petclinic-genai-service/pom.xml`
    ```xml
    <dependency>
        <groupId>org.springframework.ai</groupId>
        <!-- artifactId>spring-ai-starter-model-openai</artifactId -->
        <artifactId>spring-ai-starter-model-ollama</artifactId>
    </dependency>
    ```
 - Update file `./spring-petclinic-genai-service/src/main/resources/application.yml` (under `spring.ai`)
    ```yaml
    # openai:
    #   api-key: ${OPENAI_API_KEY:demo}
    #   # Uncomment the following properties when using Azure OpenAI / Microsoft Foundry:
    #   # base-url: ${AZURE_OPENAI_ENDPOINT}
    #   # microsoft-foundry: true
    #   chat:
    #     temperature: 0.7
    #     model: gpt-4o-mini
    #     # microsoft-deployment-name: gpt-4o
    ## OLLAMA
    ollama:
      base-url: http://localhost:11434
      chat:
        options:
          model: qwen3.5:2b
          temperature: 0.99
    ```
 - Spring PetClinic Microservices
    - BUILD package
    ```bash
    ./KRISHNA/run_jars.sh BUILD
    ```
    - RUN App services
    ```bash
    ./KRISHNA/run_jars.sh START
    ```
    - STOP App services
    ```bash
    ./KRISHNA/run_jars.sh STOP
    ```
    - HEALTH, API DOCS, and SWAGGER CHECK App services
    ```bash
    ./KRISHNA/run_jars.sh CHECK
    ```
    - Individual checks (`HEALTH`, `APIDOCS`, `SWAGGER`)
    ```bash
    ./KRISHNA/run_jars.sh HEALTH
    ./KRISHNA/run_jars.sh APIDOCS
    ./KRISHNA/run_jars.sh SWAGGER
    ```

## ENABLE SWAGGER for Services
 - Update `./pom.xml`
    - Under `<properties>`:
    ```xml
    <springdoc.version>3.3.0</springdoc.version>
    ```
    - Under `<dependencyManagement><dependencies>`:
    ```xml
    <dependency>
        <groupId>org.springdoc</groupId>
        <artifactId>springdoc-openapi-starter-webmvc-ui</artifactId>
        <version>${springdoc.version}</version>
    </dependency>
    <dependency>
        <groupId>org.springdoc</groupId>
        <artifactId>springdoc-openapi-starter-webflux-ui</artifactId>
        <version>${springdoc.version}</version>
    </dependency>
    ```
 - Update every module's `pom.xml`
    - WebMVC modules: `./spring-petclinic-config-server/pom.xml`, `./spring-petclinic-customers-service/pom.xml`, `./spring-petclinic-discovery-server/pom.xml`, `./spring-petclinic-genai-service/pom.xml`, `./spring-petclinic-vets-service/pom.xml`, `./spring-petclinic-visits-service/pom.xml`
    ```xml
    <dependency>
        <groupId>org.springdoc</groupId>
        <artifactId>springdoc-openapi-starter-webmvc-ui</artifactId>
    </dependency>
    ```
    - WebFlux modules: `./spring-petclinic-admin-server/pom.xml`, `./spring-petclinic-api-gateway/pom.xml`
    ```xml
    <dependency>
        <groupId>org.springdoc</groupId>
        <artifactId>springdoc-openapi-starter-webflux-ui</artifactId>
    </dependency>
    ```
 - Update every module's `./spring-petclinic-*/src/main/resources/application.yml`
    ```yaml
    spring:
      web:
        resources:
          add-mappings: true
    ---
    springdoc:
      show-actuator: false
      api-docs:
        enabled: true
        path: /api-docs
      swagger-ui:
        enabled: true
        path: /swagger-ui.html
    ```
 - Update `./spring-petclinic-api-gateway/src/main/java/org/springframework/samples/petclinic/api/ApiGatewayApplication.java` so the Vue SPA fallback does not intercept browser requests to API docs or Swagger UI
    ```java
            .and(RequestPredicates.path("/fallback").negate())
            .and(RequestPredicates.path("/api-docs").negate())
            .and(RequestPredicates.path("/api-docs/**").negate())
            .and(RequestPredicates.path("/swagger-ui.html").negate())
            .and(RequestPredicates.path("/swagger-ui/**").negate());
    ```
 - Update `./spring-petclinic-api-gateway/src/test/java/org/springframework/samples/petclinic/api/ApiGatewayApplicationRouterTest.java` to verify those paths are excluded from the Vue SPA router
    ```java
    @Test
    void doesNotServeTheVueApplicationForSwaggerAndApiDocs() {
        for (String path : new String[]{"/swagger-ui/index.html", "/swagger-ui.html", "/api-docs"}) {
            client.get()
                .uri(path)
                .accept(MediaType.TEXT_HTML)
                .exchange()
                .expectStatus().isNotFound();
        }
    }
    ```
 - Update `./spring-petclinic-config-server/src/main/java/org/springframework/samples/petclinic/config/ConfigServerApplication.java` to register `/swagger-ui*` and `/webjars*` ahead of Config Server's `EnvironmentController` (order `-1`)
    ```java
    @Bean
    HandlerMapping swaggerUiHandlerMapping(
            @Qualifier("resourceHandlerMapping") HandlerMapping resourceHandlerMapping) {
        Map<String, Object> urlMap = new LinkedHashMap<>();
        SimpleUrlHandlerMapping mapping = new SimpleUrlHandlerMapping();
        mapping.setOrder(-1);
        if (resourceHandlerMapping instanceof SimpleUrlHandlerMapping simple) {
            mapping.setPatternParser(simple.getPatternParser());
            simple.getUrlMap().forEach((pattern, handler) -> {
                if (pattern.startsWith("/swagger-ui") || pattern.startsWith("/webjars")) {
                    urlMap.put(pattern, handler);
                }
            });
        }
        mapping.setUrlMap(urlMap);
        return mapping;
    }
    ```

## References
 - <a href="https://repo.maven.apache.org/maven2/" target="_new">Apache Maven repository</a>
 - <a href="https://repository.mulesoft.org/nexus/service/rest/repository/browse/releases/" target="_new">Mulesoft Maven repository</a>
 - <a href="https://repo1.maven.org/maven2/" target="_new">Maven Central repository</a>
