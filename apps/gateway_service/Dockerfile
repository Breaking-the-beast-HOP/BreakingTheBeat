FROM mcr.microsoft.com/dotnet/aspnet:10.0-noble AS base

WORKDIR /app
EXPOSE 8080
EXPOSE 8081

RUN apt-get update && \
    apt-get upgrade -y && \
    rm -rf /var/lib/apt/lists/*

USER $APP_UID

FROM mcr.microsoft.com/dotnet/sdk:10.0-noble AS build

ARG BUILD_CONFIGURATION=Release
WORKDIR /src

COPY ["apps/gateway_service/src/Gateway/Gateway.csproj", "apps/gateway_service/src/Gateway/"]
COPY ["apps/gateway_service/src/Modules/PodcastCatalog/PodcastCatalog.csproj", "apps/gateway_service/src/Modules/PodcastCatalog/"]
COPY ["apps/gateway_service/src/Modules/MusicCatalog/MusicCatalogContext.csproj", "apps/gateway_service/src/Modules/MusicCatalog/"]
COPY ["apps/gateway_service/src/Modules/MusicQualityControl/MusicQualityControl.csproj", "apps/gateway_service/src/Modules/MusicQualityControl/"]
COPY ["apps/gateway_service/src/Modules/UserManagement/UserManagement.csproj", "apps/gateway_service/src/Modules/UserManagement/"]
COPY ["apps/gateway_service/src/SharedKernel/SharedKernel.csproj", "apps/gateway_service/src/SharedKernel/"]

RUN dotnet restore "./apps/gateway_service/src/Gateway/Gateway.csproj"

COPY . .

WORKDIR "/src/apps/gateway_service/src/Gateway"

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