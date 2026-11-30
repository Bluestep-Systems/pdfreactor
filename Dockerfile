# The fixed Temurin 17 JRE, swapped in below. A stage of its own so Dependabot, which reads only
# FROM lines, tracks it; .github/dependabot.yml holds it to Java 17.
FROM eclipse-temurin:17.0.21.1_2-jre AS temurin-jre

FROM realobjects/pdfreactor:11.6.12
LABEL org.opencontainers.image.source=https://github.com/Bluestep-Systems/pdfreactor
LABEL org.opencontainers.image.description="PDF Reactor throttled"

HEALTHCHECK NONE

USER root
RUN microdnf install -y util-linux curl && microdnf clean all

# PDFreactor 11.6.12 is the last 11.x and bundles Temurin 17.0.11 (2024), which is open to
# CVE-2026-114938 (Java4Shell, RCE in the intrinsic Base64 decoder) and later JDK fixes. Replace
# it with the fixed Temurin 17 JRE: same Java major, same path, so start.sh's `java` on PATH and
# the chart's jvmSecurity.javaHome (/opt/java/openjdk) are unchanged. rm first so no file from the
# old JDK survives beside the new one. Drop this once the base image bundles a fixed JDK, and only
# if that JDK's lib/security/blocked.certs still has the eMudhra intermediates (CVE-2026-91403): the
# chart's jvmSecurity.blockedCerts is empty because this JRE already blocks them.
RUN rm -rf /opt/java/openjdk
COPY --from=temurin-jre /opt/java/openjdk /opt/java/openjdk

USER pdfreactor
ENV CORES="0-3"
ENTRYPOINT ["/entrypoint.sh"]

COPY entrypoint.sh /entrypoint.sh
