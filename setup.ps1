# setup.ps1
Write-Host "--- Iniciando setup do projeto ---" -ForegroundColor Cyan

# 1. Instala as dependencias
Write-Host "Instalando dependencias do Composer via Docker..." -ForegroundColor Yellow
docker run --rm -v "${PWD}:/app" -w /app composer install --ignore-platform-reqs

# 2. Configura o ambiente
if (-not (Test-Path .env)) {
    Write-Host "Criando arquivo .env..." -ForegroundColor Yellow
    Copy-Item .env.example .env
}

# 3. Sobe os containers
Write-Host "Subindo os containers (App e Banco)..." -ForegroundColor Yellow
docker-compose up -d --build

# 4. Finaliza a configuracao do Laravel
Write-Host "Aguardando o banco de dados inicializar..." -ForegroundColor Yellow
Start-Sleep -Seconds 8
docker-compose exec app php artisan key:generate
docker-compose exec app php artisan migrate --force

Write-Host "--- TUDO PRONTO! Acesse: http://localhost:8000 ---" -ForegroundColor Green