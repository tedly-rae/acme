################################################################################
# Virtual Private Cloud
################################################################################

vpcs = [
  # Monitoring Prod VPC
  # {
  #   name     = "acme-ldz-sharedsvc-vpc-monitoring-prod"
  #   cidr     = "10.120.2.0/23"
  #   azs      = ["ap-southeast-1a", "ap-southeast-1b"]
  #   vpc_tags = {}

  #   create_igw = false

  #   private_subnets          = ["10.120.2.0/24", "10.120.3.0/24"]
  #   private_subnet_names     = ["acme-ldz-sharedsvc-private-subnet-monitoring-prod-01", "acme-ldz-sharedsvc-private-subnet-monitoring-prod-02"]
  #   private_subnet_tags      = {}
  #   private_route_table_tags = {}
  # },

  # Monitoring Non-Prod VPC
  {
    name     = "acme-ldz-sharedsvc-vpc-monitoring-non-prod"
    cidr     = "10.120.4.0/23"
    azs      = ["ap-southeast-1a", "ap-southeast-1b"]
    vpc_tags = {}

    create_igw = false

    private_subnets          = ["10.120.4.0/24", "10.120.5.0/24"]
    private_subnet_names     = ["acme-ldz-sharedsvc-private-subnet-monitoring-non-prod-01", "acme-ldz-sharedsvc-private-subnet-monitoring-non-prod-02"]
    private_subnet_tags      = {}
    private_route_table_tags = {}
  }
]