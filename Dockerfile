# Built from backend/action (mvn -pl action -am package); copy target/ruletrail-action.jar here.
# engines/ holds the ast-grep release zips the release script fetched and checked against
# deploy/action/engines/ast-grep.lock (docs/21): nothing is downloaded while this image builds.
FROM eclipse-temurin:25-jre-alpine AS engines
COPY engines/ /engines/
RUN apk add --no-cache libgcc && unzip -p "/engines/ast-grep-$(uname -m)-unknown-linux-musl.zip" ast-grep > /ast-grep \
 && chmod 755 /ast-grep && /ast-grep --version

FROM eclipse-temurin:25-jre-alpine
# libgcc: the musl build of ast-grep links libgcc_s for unwinding.
RUN apk add --no-cache git libgcc && addgroup -S ruletrail && adduser -S ruletrail -G ruletrail
COPY --from=engines /ast-grep /opt/ruletrail/ast-grep
ENV RULETRAIL_AST_GREP=/opt/ruletrail/ast-grep
COPY ruletrail-action.jar /opt/ruletrail/ruletrail-action.jar
# GitHub mounts the workspace owned by another user; git must be allowed to read it.
RUN git config --system --add safe.directory '*'
USER ruletrail
# Half of the runner's memory at most: the Java of both commits is parsed and held at once, and 512 MB
# was too little for about 1,000 files (ADR-0122).
ENTRYPOINT ["java", "-XX:+UseSerialGC", "-XX:MaxRAMPercentage=50", "-jar", "/opt/ruletrail/ruletrail-action.jar"]
