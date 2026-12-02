FROM mcr.microsoft.com/dotnet/aspnet:9.0-bookworm-slim AS base

WORKDIR /app
EXPOSE 8080
EXPOSE 8081

RUN apt-get update && \
    apt-get upgrade -y && \
    rm -rf /var/lib/apt/lists/*

USER $APP_UID

FROM mcr.microsoft.com/dotnet/sdk:9.0-bookworm-slim AS build

ARG BUILD_CONFIGURATION=Release
WORKDIR /src

COPY ["apps/Gateway/Gateway.csproj", "apps/Gateway/"]
COPY ["src/Modules/PodcastCatalog/PodcastCatalog.csproj", "src/Modules/PodcastCatalog/"]
COPY ["src/Modules/MusicCatalog/MusicCatalogContext.csproj", "src/Modules/MusicCatalog/"]
COPY ["src/Modules/MusicQualityControl/MusicQualityControl.csproj", "src/Modules/MusicQualityControl/"]
COPY ["src/Modules/UserManagement/UserManagement.csproj", "src/Modules/UserManagement/"]
COPY ["src/SharedKernel/SharedKernel.csproj", "src/SharedKernel/"]

RUN dotnet restore "./apps/Gateway/Gateway.csproj"

COPY . .

WORKDIR "/src/apps/Gateway"

RUN dotnet build "./Gateway.csproj" \
    -c $BUILD_CONFIGURATION \
    -o /app/build

FROM build AS publish

ARG BUILD_CONFIGURATION=Release

RUN dotnet publish "./Gateway.csproj" \
    -c $BUILD_CONFIGURATION \
    -o /app/publish \
    /p:UseAppHost=false

FROM base AS final

WORKDIR /app

COPY --from=publish /app/publish .

ENTRYPOINT ["dotnet", "Gateway.dll"]