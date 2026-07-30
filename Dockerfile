# --- Build stage ---
FROM maven:3.9-eclipse-temurin-21 AS build
# search maven official image on dockerhub
WORKDIR /app
# creates a directory app
COPY pom.xml .
# copies pom.xml to app directory
RUN mvn dependency:go-offline -B
# downloads dependency before copying code so that this layer is independent and dependencies aren't downloaded everytime there is code change
COPY src ./src
# copies the code to app/src
RUN mvn clean package -DskipTests
# skip tests because CI will handle the tests

# --- Run stage ---
FROM eclipse-temurin:21-jre-alpine
# contains only the JRE to run the jar - clean and minimal
WORKDIR /app
COPY --from=build /app/target/*.jar app.jar
# copies the built jar file from previous stage into this one

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
# The command that runs when the container starts: java -jar app.jar. Written as a JSON array ("exec form") rather than a plain string so Java runs as PID 1 directly, without an intermediate shell — this matters for correctly receiving shutdown signals (e.g. SIGTERM from docker stop), letting Spring Boot shut down gracefully instead of being killed abruptly.
