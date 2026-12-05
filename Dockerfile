FROM node:20 AS web
RUN apt-get update && apt-get install -y --no-install-recommends curl unzip ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /src
RUN curl -fsSL -o s.zip "https://github.com/mohamedahmed2026-eng/elnile-app-apk/releases/download/v1.1.5/ElNileEx-site-dashboard-complete-source-v20z28.zip" && unzip -q s.zip
WORKDIR /src/ElNileEx-site-dashboard-source-v20z28/frontend
RUN npm ci --no-audit --no-fund && npx vite build
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
RUN apt-get update && apt-get install -y --no-install-recommends curl unzip ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /src
RUN curl -fsSL -o s.zip "https://github.com/mohamedahmed2026-eng/elnile-app-apk/releases/download/v1.1.5/ElNileEx-site-dashboard-complete-source-v20z28.zip" && unzip -q s.zip
WORKDIR /src/ElNileEx-site-dashboard-source-v20z28/ElNileEx.Api
COPY patch.cs.txt /patch.cs.txt
RUN sed -i '/Seeder.SeedAsync/r /patch.cs.txt' Program.cs && grep -c adminPw Program.cs
RUN dotnet publish ElNileEx.Api.csproj -c Release -o /out
COPY --from=web /src/ElNileEx-site-dashboard-source-v20z28/frontend/dist /out/wwwroot
FROM mcr.microsoft.com/dotnet/aspnet:8.0
WORKDIR /app
COPY --from=build /out .
ENV ASPNETCORE_ENVIRONMENT=Production
ENV Database__Provider=Sqlite
ENV ConnectionStrings__Default="Data Source=/app/elnileex.db"
ENV Seed__DemoAccounts=false
EXPOSE 8080
CMD ["sh","-c","ASPNETCORE_URLS=http://0.0.0.0:${PORT:-8080} dotnet ElNileEx.Api.dll"]
