FROM mcr.microsoft.com/dotnet/sdk:11.0.101-resolute@sha256:6a14ece77c00a311b43289dd63ba7ae5aec70242374648fb9c32e629a1434f7d AS build

# Copy the source code
WORKDIR /app
COPY . .

# Build the hello application
RUN dotnet build -c Release

FROM mcr.microsoft.com/dotnet/runtime:11.0.1-resolute@sha256:2aab48e9619381d996363a9cdfc23d7f3b3c33a4d86f79e8c5c5b9be716ed7ab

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
