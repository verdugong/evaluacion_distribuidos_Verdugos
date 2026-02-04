# Script de Despliegue Completo

# Se debe ejecutar en el directorio del proyecto con .\deploy.ps1

Write-Host "================================================" -ForegroundColor Cyan
Write-Host "SISTEMA DE MONITOREO IoT - DESPLIEGUE KUBERNETES" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan

Write-Host "`n[1/4] Verificando kubectl..." -ForegroundColor Yellow
try {
    kubectl version --client | Out-Null
    Write-Host "[OK] kubectl disponible" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] kubectl no encontrado. Por favor instale kubectl." -ForegroundColor Red
    exit 1
}

# Desplegar recursos de Kubernetes
Write-Host "`n[2/4] Desplegando recursos de Kubernetes..." -ForegroundColor Yellow

$archivos = @(
    "01-namespace.yaml",
    "02-redis-secret.yaml",
    "03-redis-pvc.yaml",
    "04-redis-deployment.yaml",
    "05-redis-service.yaml",
    "06-productor-configmap.yaml",
    "07-productor-deployment.yaml",
    "08-cliente-deployment.yaml",
    "09-cliente-service.yaml"
)

foreach ($archivo in $archivos) {
    Write-Host "  Aplicando: $archivo" -ForegroundColor Gray
    kubectl apply -f "k8s\$archivo"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ERROR] Fallo al aplicar $archivo" -ForegroundColor Red
        exit 1
    }
}

Write-Host "[OK] Todos los recursos desplegados" -ForegroundColor Green

# Esperar a que los pods estén listos
Write-Host "`n[3/4] Esperando a que los pods estén listos..." -ForegroundColor Yellow
Start-Sleep -Seconds 5

Write-Host "  Esperando Redis..." -ForegroundColor Gray
kubectl wait --for=condition=ready pod -l app=redis -n sistema-monitoreo --timeout=120s

Write-Host "  Esperando Productor..." -ForegroundColor Gray
kubectl wait --for=condition=ready pod -l app=productor -n sistema-monitoreo --timeout=120s

Write-Host "  Esperando Cliente Web..." -ForegroundColor Gray
kubectl wait --for=condition=ready pod -l app=cliente -n sistema-monitoreo --timeout=120s

Write-Host "[OK] Todos los pods están listos" -ForegroundColor Green

# Mostrar información de acceso
Write-Host "`n[4/4] Informacion de acceso:" -ForegroundColor Yellow
Write-Host "================================================" -ForegroundColor Cyan

# obtener la IP del nodo para acceder a Redis Commander
$nodeIP = kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}'
if (-not $nodeIP) {
    $nodeIP = "localhost"
}

Write-Host "  Redis Commander (Visualizacion Web):" -ForegroundColor White
Write-Host "    URL: http://${nodeIP}:30080" -ForegroundColor Green
Write-Host "    Usuario: admin" -ForegroundColor Gray
Write-Host "    Contrasena: admin123" -ForegroundColor Gray

Write-Host "`n  Estado de los Pods:" -ForegroundColor White
kubectl get pods -n sistema-monitoreo

Write-Host "`n  Estado del PVC:" -ForegroundColor White
kubectl get pvc -n sistema-monitoreo

Write-Host "`n================================================" -ForegroundColor Cyan
Write-Host "DESPLIEGUE COMPLETADO EXITOSAMENTE" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Cyan
