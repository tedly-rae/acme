################################################################################
# Virtual Private Cloud
################################################################################

vpcs = [
  # DMZ VPC
  {
    name = "acme-ldz-network-vpc-dmz-non-prod"
    cidr = "10.130.2.0/23"
    azs  = ["ap-southeast-1a", "ap-southeast-1b"]
    vpc_tags = {
      "Name" = "acme-ldz-network-vpc-dmz"
    }

    create_igw             = true
    enable_nat_gateway     = true
    single_nat_gateway     = false
    one_nat_gateway_per_az = true

    public_subnets      = ["10.130.2.0/25", "10.130.2.128/25"]
    public_subnet_names = ["acme-ldz-network-public-subnet-dmz-01", "acme-ldz-network-public-subnet-dmz-02"]
    public_subnet_tags  = {}
    public_route_table_tags = {
      "Name" = "acme-ldz-network-public-route-table-dmz"
    }

    private_subnets          = ["10.130.3.0/27", "10.130.3.32/27"]
    private_subnet_names     = ["acme-ldz-network-tgw-subnet-dmz-01", "acme-ldz-network-tgw-subnet-dmz-02"]
    private_subnet_tags      = {}
    private_route_table_tags = {}

    igw_tags = {
      "Name" = "acme-ldz-network-igw-dmz"
    }

    nat_eip_tags     = {}
    nat_gateway_tags = {}

    customer_gateways = {
      Firewall_Fortigate = {
        bgp_asn     = 65000
        ip_address  = "203.0.113.10"
        device_name = "Firewall Fortigate"
      }
    }

    customer_gateway_tags = {
      "Name" = "acme-ldz-network-cgw-dmz"
    }
  },

  # Inspection VPC
  {
    name     = "acme-ldz-network-vpc-inspection"
    cidr     = "10.130.5.0/25"
    azs      = ["ap-southeast-1a", "ap-southeast-1b"]
    vpc_tags = {}

    create_igw = false

    private_subnets          = ["10.130.5.0/27", "10.130.5.32/27", "10.130.5.64/27", "10.130.5.96/27"]
    private_subnet_names     = ["acme-ldz-network-firewall-subnet-inspection-01", "acme-ldz-network-firewall-subnet-inspection-02", "acme-ldz-network-tgw-subnet-inspection-01", "acme-ldz-network-tgw-subnet-inspection-02"]
    private_subnet_tags      = {}
    private_route_table_tags = {}
  }
]