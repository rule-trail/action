# Built from backend/action (mvn -pl action -am package); copy target/ruletrail-action.jar here.
FROM eclipse-temurin:25-jre-alpine
RUN apk add --no-cache git && addgroup -S ruletrail && adduser -S ruletrail -G ruletrail
COPY ruletrail-action.jar /opt/ruletrail/ruletrail-action.jar
# GitHub mounts the workspace owned by another user; git must be allowed to read it.
RUN git config --system --add safe.directory '*'
USER ruletrail
ENTRYPOINT ["java", "-XX:+UseSerialGC", "-Xmx512m", "-jar", "/opt/ruletrail/ruletrail-action.jar"]
