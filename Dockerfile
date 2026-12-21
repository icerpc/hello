FROM mcr.microsoft.com/dotnet/sdk:11.0.101-resolute@sha256:2a660309f71c98a08ed4f643fa97af262918c1ceb692121c05b08ad9b5e36e01 AS build

# Copy the source code
WORKDIR /app
COPY . .

# Build the hello application
RUN dotnet build -c Release

FROM mcr.microsoft.com/dotnet/runtime:11.0.1-resolute@sha256:2fc7f5d84632998be6127d62c7dc5ce1957153f2a2ef2ad005bee59143c5d41a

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
