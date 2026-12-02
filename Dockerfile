# syntax=docker/dockerfile:1

FROM maven:3.9.15-eclipse-temurin-25 AS build

WORKDIR /workspace

# Copy only POM files first so dependency resolution can be cached.
# Regenerate this block with: ./scripts/update-dockerfile-pom-copy.sh
# BEGIN auto-pom-copy
COPY dietwise-architecture/dietwise-model-json/pom.xml dietwise-architecture/dietwise-model-json/pom.xml
COPY dietwise-architecture/dietwise-model/pom.xml dietwise-architecture/dietwise-model/pom.xml
COPY dietwise-architecture/dietwise-service-interfaces/pom.xml dietwise-architecture/dietwise-service-interfaces/pom.xml
COPY dietwise-architecture/pom.xml dietwise-architecture/pom.xml
COPY dietwise-common/dietwise-common-dao-reactive-hibernate/pom.xml dietwise-common/dietwise-common-dao-reactive-hibernate/pom.xml
COPY dietwise-common/dietwise-common-dao-reactive/pom.xml dietwise-common/dietwise-common-dao-reactive/pom.xml
COPY dietwise-common/dietwise-common-testutils/pom.xml dietwise-common/dietwise-common-testutils/pom.xml
COPY dietwise-common/dietwise-common-types/pom.xml dietwise-common/dietwise-common-types/pom.xml
COPY dietwise-common/dietwise-common-utils/pom.xml dietwise-common/dietwise-common-utils/pom.xml
COPY dietwise-common/pom.xml dietwise-common/pom.xml
COPY dietwise-container/dietwise-dao-hibernate-reactive/pom.xml dietwise-container/dietwise-dao-hibernate-reactive/pom.xml
COPY dietwise-container/dietwise-dao/pom.xml dietwise-container/dietwise-dao/pom.xml
COPY dietwise-container/dietwise-jaxrs/pom.xml dietwise-container/dietwise-jaxrs/pom.xml
COPY dietwise-container/dietwise/pom.xml dietwise-container/dietwise/pom.xml
COPY dietwise-container/dietwise-services-model/pom.xml dietwise-container/dietwise-services-model/pom.xml
COPY dietwise-container/dietwise-services/pom.xml dietwise-container/dietwise-services/pom.xml
COPY dietwise-container/pom.xml dietwise-container/pom.xml
COPY dietwise-docker/dietwise-docker-keycloak/pom.xml dietwise-docker/dietwise-docker-keycloak/pom.xml
COPY dietwise-docker/dietwise-docker-postgres/pom.xml dietwise-docker/dietwise-docker-postgres/pom.xml
COPY dietwise-docker/pom.xml dietwise-docker/pom.xml
COPY dietwise-tools/dietwise-publish/pom.xml dietwise-tools/dietwise-publish/pom.xml
COPY dietwise-tools/pom.xml dietwise-tools/pom.xml
COPY pom.xml pom.xml
# END auto-pom-copy

RUN --mount=type=cache,target=/root/.m2 mvn -B -ntp -DskipTests dependency:go-offline

COPY . .

# The Quarkus Langchain4j model configurations (see https://docs.quarkiverse.io/quarkus-langchain4j/dev/ollama-chat-model.html#quarkus-langchain4j-ollama_quarkus-langchain4j-ollama-model-name-chat-model-model-id)
# are build time; since we want to be able to parameterize them per deployment env, we accept them as build args.
# Quarkus reads them from the environment during the Maven build below; a build arg that is not given keeps the value
# from application.properties. They are declared here, right before their use, so that changing them does not
# invalidate the cached layers above.
ARG QUARKUS_LANGCHAIN4J_OLLAMA_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_EXTRACT_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_EXTRACTNL_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_EXTRACTEL_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_EXTRACTLT_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_FILTER_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_FILTERNL_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_FILTEREL_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_FILTERLT_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_ROLEORTECHNIQUE_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_ROLEORTECHNIQUENL_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_ROLEORTECHNIQUEEL_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_ROLEORTECHNIQUELT_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_TRIGGERINGREDIENT_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_TRIGGERINGREDIENTNL_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_TRIGGERINGREDIENTEL_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_TRIGGERINGREDIENTLT_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_INGREDIENTMATCHINRECOMMENDATIONS_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_INGREDIENTMATCHINRECOMMENDATIONSNL_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_INGREDIENTMATCHINRECOMMENDATIONSEL_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_INGREDIENTMATCHINRECOMMENDATIONSLT_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_FINDBESTRULE_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_FINDBESTRULENL_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_FINDBESTRULEEL_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_FINDBESTRULELT_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_SUGGESTALTERNATIVES_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_SUGGESTALTERNATIVESNL_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_SUGGESTALTERNATIVESEL_CHAT_MODEL_MODEL_ID
ARG QUARKUS_LANGCHAIN4J_OLLAMA_SUGGESTALTERNATIVESLT_CHAT_MODEL_MODEL_ID

# Build the full multi-module project and skip test execution.
RUN --mount=type=cache,target=/root/.m2 mvn -B -ntp clean package -DskipTests

FROM eclipse-temurin:25-jre
WORKDIR /opt/quarkus

COPY --from=build /workspace/dietwise-container/dietwise/target/quarkus-app/lib/ ./lib/
COPY --from=build /workspace/dietwise-container/dietwise/target/quarkus-app/*.jar ./
COPY --from=build /workspace/dietwise-container/dietwise/target/quarkus-app/app/ ./app/
COPY --from=build /workspace/dietwise-container/dietwise/target/quarkus-app/quarkus/ ./quarkus/

EXPOSE 8180

ENTRYPOINT ["java", "-jar", "/opt/quarkus/quarkus-run.jar"]
