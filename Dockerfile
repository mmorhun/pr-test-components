# Minimal reproducer for Buildah /run ownership regression
# See KFLUXSPRT-10145 / TRT-3198
#
# Expected: /run should be 1001:0 drwxrwxr-x after build
# Regression: /run becomes 0:0 drwxr-xr-x with Buildah 1.46.1

FROM registry.access.redhat.com/ubi9/ubi-minimal:latest

# Create a non-root user (UID 1001, GID 0) — standard for OpenShift
RUN microdnf install -y findutils && microdnf clean all

# Set ownership and permissions on /run (and a subdirectory for comparison)
RUN mkdir -p /run/test-subdir && \
    chown -R 1001:0 /run && \
    chmod -R ug+rwX /run

# Verify permissions at build time (should always pass)
RUN echo "=== BUILD-TIME CHECK ===" && \
    ls -la / | grep run && \
    ls -la /run/ && \
    stat -c "%u:%g %a %n" /run /run/test-subdir /run/lock 2>/dev/null || true

USER 1001
