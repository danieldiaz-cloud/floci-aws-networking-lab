# IPs, CIDR y planificacion de direcciones en AWS

## Que significa `/16` o `/24`

Una IPv4 son 32 bits. El `/N` indica cuantos bits iniciales identifican la red; el resto son para hosts.
Total de IPs = `2^(32 - N)`.

| CIDR | IPs totales | Utilizables en AWS (-5) |
|------|-------------|-------------------------|
| /16  | 65.536      | tamano maximo de una VPC |
| /24  | 256         | 251 |
| /28  | 16          | 11 (tamano minimo de una subred) |

## Rangos privados (RFC 1918)

| Rango | IPs | Uso tipico |
|-------|-----|------------|
| `10.0.0.0/8` | 16,7 M | Empresas, nube |
| `172.16.0.0/12` | 1 M | VPC por defecto de AWS (`172.31.0.0/16`) |
| `192.168.0.0/16` | 65 K | Redes domesticas |

## Las 5 IPs que AWS reserva en cada subred

Ejemplo con `10.0.1.0/24`:

- `10.0.1.0`: direccion de red
- `10.0.1.1`: router de la VPC
- `10.0.1.2`: DNS de AWS
- `10.0.1.3`: reservada para uso futuro
- `10.0.1.255`: broadcast (no se usa)

## Cuando se asigna cada IP

- **Privada:** al crear la interfaz de red; AWS toma la primera libre de la subred.
- **Publica:** solo si la subred la asigna al lanzar o si se usa una Elastic IP. Sin Elastic IP cambia al reiniciar.
- Tu defines los **rangos**; AWS reparte las IPs individuales.

## Buenas practicas en produccion

1. El CIDR principal de una VPC **no se puede cambiar** despues: planificalo con margen.
2. **Nunca solapes** CIDRs de redes que vayan a conectarse (peering, Transit Gateway, VPN).
3. Mantener un registro central de rangos (hoja de calculo o AWS VPC IPAM).
4. Un bloque por entorno, por ejemplo: prod `10.0.0.0/16`, staging `10.1.0.0/16`, dev `10.2.0.0/16`.
5. Subredes por rol (publica, aplicacion, datos) y por Availability Zone.
