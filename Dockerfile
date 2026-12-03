# =============================================================================
# DOCKERFILE MULTI-STAGE BUILD PARA API PRARTYS (.NET 10.0 + ANGULAR 21)
# =============================================================================

# =============================================================================
# FASE 0: BUILD DO FRONTEND (ANGULAR)
# =============================================================================
# Compila o Angular e grava o resultado em /src/wwwroot
# (o destino vem do "outputPath" configurado em client/angular.json)
FROM node:24-alpine AS frontend

WORKDIR /src/client

# Copia apenas os manifests para aproveitar o cache de camadas do npm
COPY client/package.json client/package-lock.json ./

# Instala as dependências exatamente como no package-lock.json
RUN npm ci

# Copia o código-fonte do Angular
COPY client/ ./

# Gera o build de produção em /src/wwwroot
RUN npm run build

# =============================================================================
# FASE 1: BUILD
# =============================================================================
# Esta fase compila o projeto .NET e cria o executável
# Resultado: /app/publish contendo o binário pronto para produção
FROM mcr.microsoft.com/dotnet/sdk:10.0-alpine AS build

# Define o diretório de trabalho para as operações de build
# Todo comando seguinte será executado dentro deste diretório
WORKDIR /src

# Copia apenas o arquivo .csproj para restaurar dependências
# Isso economiza tempo de rede e rede porque o cache do Docker é otimizado
# pelo fato de que API-PRARTYS.csproj raramente muda
COPY api-prartys.csproj ./

# Restaura todos os pacotes NuGet do projeto
# Isso baixa todas as dependências listadas no csproj para o cache do Docker
RUN dotnet restore

# Copia todo o código-fonte do projeto
# Isso inclui todos os arquivos .cs, CSS, JS, configurações, etc.
COPY . .

# Copia o build do Angular gerado na fase 0 para dentro do wwwroot da API
COPY --from=frontend /src/wwwroot ./wwwroot

# Compila o projeto em modo Release (otimiza o código)
# --configuration Release: Usa otimizações de produção
# --no-restore: Ignora restauração já feita antes (acelera)
# -o /app/build: Salva a saída na pasta build
RUN dotnet build --configuration Release --no-restore -o /app/build

# Publica o projeto criando o executável standalone
# -c Release: Configuração de release
# -o /app/publish: Salva os arquivos publicados nesta pasta
# --no-restore: Não restaura pacotes novamente (restore já foi feito acima)
RUN dotnet publish -c Release -o /app/publish --no-restore

# =============================================================================
# FASE 2: RUNTIME
# =============================================================================
# Esta fase é a que será usada no produto final - muito mais leve e segura
FROM mcr.microsoft.com/dotnet/aspnet:10.0-alpine AS final

# Adiciona pacotes compatíveis do Alpine Linux
# .NET no Alpine precisa do libc6-compat para funcionar corretamente
# Isso permite que o .NET use as bibliotecas C oficiais do Alpine
RUN apk add --no-cache libc6-compat

# Define o diretório de trabalho onde o app executará
# O binário estará dentro deste diretório após o COPY
WORKDIR /app

# Copia APENAS os arquivos publicados da fase 1
# --from=build: Indica que está copiando da fase chamada 'build'
# /app/publish: Pasta onde o executável foi gerado na fase 1
COPY --from=build /app/publish .

# Expose a porta 8080 HTTP
# Isso documenta que a aplicação escuta na porta 8080
# Não ativa a porta no host, apenas informa aos usuários
EXPOSE 8080

# Define variáveis de ambiente para configurar o runtime .NET
# ASPNETCORE_ENVIRONMENT=Production: Configura o app para produção (menos logs, otimizações)
# ASPNETCORE_URLS=http://+:8080: Define que a aplicação escuta na porta 8080
ENV ASPNETCORE_ENVIRONMENT=Production \
    ASPNETCORE_URLS=http://+:8080

# Define o ponto de entrada da imagem
# Quando a container inicia, este comando será executado primeiro
# "dotnet api-prartys.dll": Inicia o executável do .NET
ENTRYPOINT ["dotnet", "api-prartys.dll"]
