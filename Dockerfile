# Build stage: compile and package WAR with Maven + Java 17
FROM maven:3.9.9-eclipse-temurin-17 AS build

WORKDIR /app
COPY pom.xml .
RUN mvn -B -q dependency:go-offline

COPY src ./src
RUN mvn -B clean package -DskipTests

# Runtime stage: Apache Tomcat 10.1 (Jakarta Servlet 6.0) + Java 17
FROM tomcat:10.1-jdk17-temurin

# Remove default Tomcat sample webapps and deploy our WAR as ROOT (serves at /)
RUN rm -rf /usr/local/tomcat/webapps/*
COPY --from=build /app/target/ctf-prank.war /usr/local/tomcat/webapps/ROOT.war

# Entrypoint dynamically binds Tomcat to the cloud platform's $PORT env var
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

# Ensure UTF-8 encoding (Tamil text & emojis) and low memory footprint for free tiers
ENV PORT=8080
ENV CATALINA_OPTS="-Dfile.encoding=UTF-8 -Dsun.jnu.encoding=UTF-8 -Xms64m -Xmx256m"

EXPOSE 8080

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
