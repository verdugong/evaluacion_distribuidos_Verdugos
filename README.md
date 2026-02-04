# Sistema de Monitoreo en Tiempo Real para Almacenes Automatizados

## Requisitos Previos

- **Kubernetes** (Minikube, Docker Desktop con K8s, o cluster real)
- **kubectl** configurado y conectado al cluster
- **Acceso a Docker Hub** para descargar imágenes

## Instrucciones de Despliegue

### Ejecutar Script

**Windows (PowerShell):**
```powershell
.\deploy.ps1
```

## Acceso al Sistema

### Interfaz Web (Redis Commander)

- **URL:** `http://localhost:30080` (o `http://<IP-NODO>:30080`)
- **Usuario:** `admin`
- **Contraseña:** `admin123`

## Formato de Datos Generados

El sensor produce datos en el siguiente formato JSON cada 3 segundos:

```json
{
    "sensor_id": "rbt-01",
    "valor": 45.67,
    "timestamp": "2024-01-15 10:30:45"
}
```

Los datos se almacenan en:
- **Lista `lecturas_sensores`**: Historial de las últimas 1000 lecturas
- **Clave `ultimo_dato:rbt-01`**: Última lectura del sensor


