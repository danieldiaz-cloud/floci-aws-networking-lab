# Floci AWS Networking Lab

Laboratorio para practicar **networking en AWS** (VPC, subredes, route tables, Internet Gateway, Security Groups) sin coste, usando [Floci](https://hub.docker.com/r/floci/floci) como emulador local de AWS, **Docker Compose** para levantarlo e **Infraestructura como Codigo con Terraform** para desplegar la red.

> Floci emula la **API** de AWS (crear, consultar y asociar recursos). No enruta paquetes reales, asi que sirve para aprender el modelo y la configuracion, no para probar conectividad de red.

## Contenido

| Ruta | Descripcion |
|------|-------------|
| `docker-compose.yml` | Floci (API en `:4566`) y su dashboard web (`:4500`) |
| `terraform/01-vpc-subredes/` | VPC, subred publica y privada, Internet Gateway y route tables |
| `docs/ips-y-cidr.md` | Notas sobre CIDR, rangos privados y planificacion de IPs |

## Requisitos

- Docker Desktop (o Docker Engine con Compose v2)
- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5
- [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) (opcional, para inspeccionar)

## Puesta en marcha

```powershell
git clone https://github.com/<TU-USUARIO>/floci-aws-networking-lab.git
cd floci-aws-networking-lab
docker compose up -d
```

| Servicio | URL |
|----------|-----|
| API de AWS (Floci) | http://localhost:4566 |
| Dashboard | http://localhost:4500 |

Atencion: el puerto **4500 es solo la interfaz web**. Terraform y la AWS CLI deben apuntar al **4566**.

Comprobar que la API responde:

```powershell
$env:AWS_ACCESS_KEY_ID='test'; $env:AWS_SECRET_ACCESS_KEY='test'; $env:AWS_DEFAULT_REGION='us-east-1'
aws --endpoint-url http://localhost:4566 sts get-caller-identity
```

## Desplegar el ejercicio 1

```powershell
cd terraform/01-vpc-subredes
terraform init
terraform plan
terraform apply
```

Se crean 8 recursos: 1 VPC (`10.0.0.0/16`), 2 subredes, 1 Internet Gateway, 2 route tables y 2 asociaciones.

Verificar las rutas:

```powershell
aws --endpoint-url http://localhost:4566 ec2 describe-route-tables `
  --query "RouteTables[].{Name:Tags[?Key=='Name']|[0].Value,Rutas:Routes[].[DestinationCidrBlock,GatewayId]}" `
  --output json
```

Resultado esperado: la route table `lab-public-rt` tiene una ruta `0.0.0.0/0` hacia el Internet Gateway; la privada solo tiene la ruta `local`. **Esa ruta es lo que hace "publica" a una subred.**

## Operacion

| Tarea | Comando |
|-------|---------|
| Ver logs de Floci | `docker compose logs -f floci` |
| Parar sin perder datos | `docker compose stop` |
| Volver a arrancar | `docker compose start` |
| Destruir la infraestructura | `terraform destroy` (en la carpeta del ejercicio) |
| Bajar los contenedores | `docker compose down` |
| Reiniciar Floci de cero | `docker compose down` y borrar la carpeta `data/` |

El estado de Floci se guarda en `./data` (persistente) y **no se versiona**. El estado de Terraform (`terraform.tfstate`) tampoco.

## Solucion de problemas

- **`404 Not Found` / "invalid XML received"**: estas usando el puerto 4500. Usa `http://localhost:4566`.
- **`failed to connect to the docker API`**: Docker Desktop esta apagado; inicialo y repite.
- **Terraform intenta validar credenciales o consultar AWS real**: revisa `providers.tf`; los `skip_*` y los `endpoints` deben apuntar a Floci.
- **Puerto ocupado (4566 o 4500)**: cambia el puerto de la izquierda en `docker-compose.yml`, por ejemplo `"4567:4566"`, y ajusta `floci_endpoint`.

## Seguridad

Las credenciales `test`/`test` son ficticias y solo funcionan contra Floci. No uses credenciales reales de AWS en este laboratorio.

## Hoja de ruta

- [x] Ejercicio 1: VPC, subredes, IGW y route tables
- [ ] Ejercicio 2: NAT Gateway y salida a internet desde la subred privada
- [ ] Ejercicio 3: Security Groups frente a Network ACLs
- [ ] Ejercicio 4: VPC Peering y VPC Endpoints
