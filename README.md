# Floci AWS Networking Lab

A series of hands-on labs to understand **AWS networking** (VPC, subnets, routing, internet access and network security), built with **Terraform** on top of [Floci](https://hub.docker.com/r/floci/floci), a local AWS emulator that runs on **Docker Compose**. Everything runs locally at no cost.

The goal is to document the learning process: what each lab builds, which AWS concept it illustrates and the design decisions behind it.

## Stack

| Tool | Purpose |
|---|---|
| Docker Compose | Runs Floci (AWS API on `:4566`) and its web dashboard (`:4500`) |
| Terraform (AWS provider) | Defines the network infrastructure as code |
| AWS CLI | Verifies the resources that were created |

## Labs

| # | Lab | Concepts | Status |
|---|---|---|---|
| 01 | [VPC and subnets](terraform/01-vpc-subnets) | CIDR, public and private subnets, Internet Gateway, route tables | Done |
| 02 | NAT Gateway | Outbound internet access from a private subnet | Planned |
| 03 | Security Groups and Network ACLs | Stateful vs. stateless filtering | Planned |
| 04 | VPC Peering and VPC Endpoints | Connectivity between VPCs and private access to services | Planned |

### Lab 01: VPC and subnets

A VPC with one public and one private subnet, an Internet Gateway and one route table per subnet.

```
VPC 10.0.0.0/16
├── Public subnet   10.0.1.0/24 ── public route table  ──► 0.0.0.0/0 → Internet Gateway
└── Private subnet  10.0.2.0/24 ── private route table ──► local route only
```

Key ideas covered:

- **What makes a subnet public.** It is not a property of the subnet itself: it is a route table with a `0.0.0.0/0` route to an Internet Gateway. `map_public_ip_on_launch` only decides whether instances receive a public IP.
- **Sizing with CIDR.** A `/16` provides 65,536 addresses and a `/24` provides 256. AWS reserves 5 per subnet, leaving 251 usable.
- **Subnet scope.** Each subnet lives in a single Availability Zone.
- **Local route.** Every route table includes the implicit `local` route, which enables communication inside the VPC.

More on addressing in [docs/ip-addressing-and-cidr.md](docs/ip-addressing-and-cidr.md).

## Repository structure

```
.
├── docker-compose.yml        # Floci + dashboard
├── docs/
│   └── ip-addressing-and-cidr.md   # notes on CIDR and IP planning
└── terraform/
    └── 01-vpc-subnets/       # providers, variables, main and outputs
```

## Running it

Requirements: Docker, Terraform 1.5 or later and, optionally, AWS CLI v2.

Start the environment:

```powershell
docker compose up -d
```

| Service | URL |
|---|---|
| AWS API (Floci) | http://localhost:4566 |
| Dashboard | http://localhost:4500 |

Deploy a lab, for example lab 01:

```powershell
cd terraform/01-vpc-subnets
terraform init
terraform apply
```

Inspect the resources with the CLI:

```powershell
aws --endpoint-url http://localhost:4566 ec2 describe-route-tables --output table
```

Use `terraform destroy` to tear down the infrastructure and `docker compose down` to stop the containers.

## Technical notes

- **Endpoint.** Port `4566` is the AWS API; `4500` is only the web UI. Terraform and the CLI target `4566`.
- **Provider against Floci.** `providers.tf` redirects the EC2 and STS endpoints to Floci and disables the checks that would query real AWS (`skip_credentials_validation`, `skip_requesting_account_id`, among others).
- **Credentials.** They are dummy values (`test`/`test`) and only work against the emulator.
- **Persistence.** Floci stores its state in `./data`, which is excluded from the repository along with Terraform state (see `.gitignore`).
- **Emulator scope.** Floci implements the AWS API, not the data plane: routes and rules can be created and queried, but no real packets are routed. It is useful for practicing the model and infrastructure as code, not for testing connectivity.
- **Common issues.** A `404` or "invalid XML received" means port 4500 is being used instead of 4566. If Docker does not respond, Docker Desktop is usually not running.
