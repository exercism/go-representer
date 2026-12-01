FROM golang:1.27.4-alpine3.24@sha256:70bd7ddea8b6cbe5d6943cde279d6b67feb10cc924fb9100d1d8757c1575b280

# Install SSL ca certificates
RUN apk update && apk add git && apk add ca-certificates

# Add a non-root user to run our code as
RUN adduser --disabled-password appuser

# Copy the source code into the container
# and make sure appuser owns all of it
COPY --chown=appuser:appuser . /opt/representer

# Build and run the representer with appuser
USER appuser

# Default is 'go telemetry local' which saves telemetry locally.
# Since data will never be uploaded, turn it off to avoid unnecessary file writes.
RUN go telemetry off

# This populates the build cache with the standard library
# so future compilations are faster
RUN go build std

WORKDIR /opt/representer

# Download dependencies
RUN go mod download

# build
RUN go build --tags=build -o /opt/representer/bin/representer ./cmd/representer

ENTRYPOINT ["sh", "/opt/representer/bin/run.sh"]
