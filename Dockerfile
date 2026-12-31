FROM eclipse-temurin:21-jdk-alpine AS build
WORKDIR /app
ARG SERVICE_DIR=order
COPY ${SERVICE_DIR} .
RUN chmod +x mvnw && ./mvnw -q -DskipTests package

FROM eclipse-temurin:21-jre-alpine AS runtime
WORKDIR /app
COPY --from=build /app/target/*.jar app.jar
USER 1001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
