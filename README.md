# Floci AWS Networking Lab

Serie de laboratorios prácticos para entender el **networking de AWS** (VPC, subredes, enrutamiento, acceso a internet y seguridad de red), construidos con **Terraform** sobre [Floci](https://hub.docker.com/r/floci/floci), un emulador local de AWS que corre en **Docker Compose**. Todo se ejecuta en local y sin costo.

El objetivo es documentar el proceso de aprendizaje: qué se construye en cada laboratorio, qué concepto de AWS ilustra y qué decisiones de diseño hay detrás.

## Stack

| Herramienta | Uso |
|---|---|
| Docker Compose | Levanta Floci (API de AWS en `:4566`) y su dashboard web (`:4500`) |
| Terraform (AWS provider) | Define la infraestructura de red como código |
| AWS CLI | Verificación de los recursos creados |

## Laboratorios

| # | Laboratorio | Conceptos | Estado |
|---|---|---|---|
| 01 | [VPC y subredes](terraform/01-vpc-subredes) | CIDR, subredes públicas y privadas, Internet Gateway, route tables | Completado |
| 02 | NAT Gateway | Salida a internet desde una subred privada | Pendiente |
| 03 | Security Groups y Network ACLs | Filtrado *stateful* frente a *stateless* | Pendiente |
| 04 | VPC Peering y VPC Endpoints | Conectividad entre VPCs y acceso privado a servicios | Pendiente |

### Laboratorio 01: VPC y subredes

Una VPC con una subred pública y una privada, un Internet Gateway y una route table por subred.

```
VPC 10.0.0.0/16
├── Subred pública  10.0.1.0/24 ── route table pública ──► 0.0.0.0/0 → Internet Gateway
└── Subred privada  10.0.2.0/24 ── route table privada ──► solo ruta local
```

Ideas principales que cubre:

- **Qué hace pública a una subred.** No es una propiedad de la subred: es una route table con una ruta `0.0.0.0/0` hacia un Internet Gateway. `map_public_ip_on_launch` solo decide si las instancias reciben IP pública.
- **Dimensionado con CIDR.** Una `/16` ofrece 65.536 direcciones y una `/24`, 256. AWS reserva 5 por subred, de modo que quedan 251 utilizables.
- **Ámbito de las subredes.** Cada subred pertenece a una única Availability Zone.
- **Ruta local.** Toda route table incluye la ruta implícita `local`, que permite la comunicación dentro de la VPC.

Más detalle sobre direccionamiento en [docs/ips-y-cidr.md](docs/ips-y-cidr.md).

## Estructura del repositorio

```
.
├── docker-compose.yml        # Floci + dashboard
├── docs/
│   └── ips-y-cidr.md         # notas sobre CIDR y planificación de IPs
└── terraform/
    └── 01-vpc-subredes/      # providers, variables, main y outputs
```

## Ejecución

Requisitos: Docker, Terraform 1.5 o superior y, opcionalmente, AWS CLI v2.

Levantar el entorno:

```powershell
docker compose up -d
```

| Servicio | URL |
|---|---|
| API de AWS (Floci) | http://localhost:4566 |
| Dashboard | http://localhost:4500 |

Desplegar un laboratorio, por ejemplo el 01:

```powershell
cd terraform/01-vpc-subredes
terraform init
terraform apply
```

Consultar los recursos con la CLI:

```powershell
aws --endpoint-url http://localhost:4566 ec2 describe-route-tables --output table
```

Para destruir la infraestructura se usa `terraform destroy`, y `docker compose down` baja los contenedores.

## Notas técnicas

- **Endpoint.** El puerto `4566` es la API de AWS; el `4500` es solo la interfaz web. Terraform y la CLI apuntan al `4566`.
- **Provider contra Floci.** `providers.tf` redirige los endpoints de EC2 y STS a Floci y desactiva las validaciones que consultarían AWS real (`skip_credentials_validation`, `skip_requesting_account_id`, entre otras).
- **Credenciales.** Son ficticias (`test`/`test`) y solo tienen efecto contra el emulador.
- **Persistencia.** Floci guarda su estado en `./data`, que queda fuera del repositorio junto con el estado de Terraform (ver `.gitignore`).
- **Alcance del emulador.** Floci implementa la API de AWS, no el plano de datos: las rutas y reglas se crean y se pueden consultar, pero no se enrutan paquetes reales. Sirve para practicar el modelo y la infraestructura como código, no para probar conectividad.
- **Solución de problemas habitual.** Un `404` o "invalid XML received" indica que se está usando el puerto 4500 en lugar del 4566. Si Docker no responde, normalmente es que Docker Desktop no está iniciado.
