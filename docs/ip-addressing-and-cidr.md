# IP addressing, CIDR and address planning in AWS

## What `/16` or `/24` means

An IPv4 address is 32 bits. The `/N` suffix says how many leading bits identify the network; the rest are for hosts.
Total IPs = `2^(32 - N)`.

| CIDR | Total IPs | Usable in AWS (-5) |
|------|-----------|--------------------|
| /16  | 65,536    | largest VPC size |
| /24  | 256       | 251 |
| /28  | 16        | 11 (smallest subnet size) |

## Private ranges (RFC 1918)

| Range | IPs | Typical use |
|-------|-----|-------------|
| `10.0.0.0/8` | 16.7 M | Companies, cloud |
| `172.16.0.0/12` | 1 M | AWS default VPC (`172.31.0.0/16`) |
| `192.168.0.0/16` | 65 K | Home networks |

## The 5 addresses AWS reserves in every subnet

Example with `10.0.1.0/24`:

- `10.0.1.0`: network address
- `10.0.1.1`: VPC router
- `10.0.1.2`: AWS DNS
- `10.0.1.3`: reserved for future use
- `10.0.1.255`: broadcast (not supported, but reserved)

## When each address is assigned

- **Private:** when the network interface is created; AWS picks the first free address in the subnet.
- **Public:** only if the subnet assigns one at launch or an Elastic IP is used. Without an Elastic IP it changes on restart.
- You define the **ranges**; AWS hands out the individual addresses.

## Production best practices

1. The primary CIDR of a VPC **cannot be changed** later, so plan it with headroom.
2. **Never overlap** CIDRs of networks that will be connected (peering, Transit Gateway, VPN).
3. Keep a central registry of ranges (a spreadsheet or AWS VPC IPAM).
4. One block per environment, for example: prod `10.0.0.0/16`, staging `10.1.0.0/16`, dev `10.2.0.0/16`.
5. Subnets by role (public, application, data) and by Availability Zone.
