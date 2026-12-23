# mcp-for-spring-petclinic-microservices
Build, integrate, and test Model Context Protocol (MCP) servers and clients with Spring AI, Spring Boot, and Spring PetClinic Microservices. Includes tool discovery, resources, prompts, Ollama integration, and automated client test cases.

## Prequisite: Build & Run [Spring PetClinic Microservices](https://github.com/krishnamanchikalapudi/spring-petclinic-microservices)
 - Install OLLAM on local machine with model 'qwen3.5:2b'
    ```
        curl -fsSL https://ollama.com/install.sh | sh && ollama run qwen3.5:2b
    ```
 - Validate ollama service 'qwen3.5:2b'
    ```
        curl http://localhost:11434/api/chat -d '{"model":"qwen3.5:2b","messages":[{"role":"user","content":"Hello, who are you?"}],"stream":false}'
    ```
 - Update file ./spring-petclinic-genai-service/pom.xml
     ```
    <dependency>
        <groupId>org.springframework.ai</groupId>
        <!-- artifactId>spring-ai-starter-model-openai</artifactId -->
        <artifactId>spring-ai-starter-model-ollama</artifactId>
    </dependency>
     ```
 - Update file ./spring-petclinic-genai-service/src/main/resources/application.yml
     ```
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
 - Spring Pet Clinic Microservices
    - BUILD package
     ```
        ./KRISHNA/run_jars.sh BUILD
     ```
    - RUN App services
     ```
        ./KRISHNA/run_jars.sh START
     ```
    - STOP App services
     ```
        ./KRISHNA/run_jars.sh STOP
     ```
    - HEALTH CHECK App services
     ```
        ./KRISHNA/run_jars.sh CHECK
     ```

## ENABLE SWAGGER for Services
 - Update ./pom.xml
    ```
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
- Update every modules
    - ./spring-petclinic-config-server/pom.yml, ./spring-petclinic-customers-service/pom.yml, ./spring-petclinic-discovery-server/pom.yml, ./spring-petclinic-genai-service/pom.yml, ./spring-petclinic-vets-service/pom.yml, ./spring-petclinic-visits-service/pom.yml
    ```
        <dependency>
            <groupId>org.springdoc</groupId>
            <artifactId>springdoc-openapi-starter-webmvc-ui</artifactId>
        </dependency>
    ```
    - ./spring-petclinic-admin-server/pom.yml, ./spring-petclinic-api-gateway/pom.yml
    ```
        <dependency>
            <groupId>org.springdoc</groupId>
            <artifactId>springdoc-openapi-starter-webflux-ui</artifactId>
        </dependency>
    ```
    
- Update every modules ./spring-petclinic-*/src/main/resources/application.yml
    ```
    spring:
        web:
            resources:
            add-mappings: true

    springdoc:
        show-actuator: false
        api-docs:
            enabled: true
            path: /api-docs
        swagger-ui:
            enabled: true
            path: /swagger-ui.html
    ```



