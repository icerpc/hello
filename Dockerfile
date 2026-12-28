FROM mcr.microsoft.com/dotnet/sdk:11.0.101-resolute@sha256:d50f6bd1a60bcc7a16eb0ea542e5663a7ddba5308a35f106c53e5c4465873831 AS build

# Copy the source code
WORKDIR /app
COPY . .

# Build the hello application
RUN dotnet build -c Release

FROM mcr.microsoft.com/dotnet/runtime:11.0.1-resolute@sha256:1799541dc189be2b0f17890bfa9900572769342657518de4d0fc2ceba36e76c1

# Install libmsquic, which the QUIC transport requires, from the Microsoft package feed
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        wget \
    && wget https://packages.microsoft.com/config/ubuntu/26.04/packages-microsoft-prod.deb -O packages-microsoft-prod.deb \
    && dpkg -i packages-microsoft-prod.deb \
    && rm packages-microsoft-prod.deb \
    && apt-get update \
    && apt-get install -y --no-install-recommends libmsquic \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Copy the built application from the build stage
WORKDIR /app
COPY --from=build /app/src/Hello/bin/Release/net11.0/ .

# Expose the port for the TCP and QUIC transports
EXPOSE 4062/tcp
EXPOSE 4062/udp

# Run the hello application
ENTRYPOINT [ "./Hello" ]
