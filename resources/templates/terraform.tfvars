aws_region = "ap-south-1"

# -------------------------------------------------------------------
# VPC Configuration
# Single VPC with 3 public subnets + 3 private subnets across 3 AZs
# nat_subnet_key picks which public subnet hosts the NAT Gateway
# -------------------------------------------------------------------
vpcs = {
  stg-mb-vpc01 = {
    cidr_block = "10.100.0.0/16"

    public_subnets = {
      stg-mb-public-subnet01 = { cidr_block = "10.100.0.0/24", availability_zone = "ap-south-1a" }
      stg-mb-public-subnet02 = { cidr_block = "10.100.16.0/24", availability_zone = "ap-south-1b" }
      stg-mb-public-subnet03 = { cidr_block = "10.100.32.0/24", availability_zone = "ap-south-1c" }

    }

    private_subnets = {
      stg-mb-app-subnet01 = { cidr_block = "10.100.48.0/23", availability_zone = "ap-south-1a" }
      stg-mb-app-subnet02 = { cidr_block = "10.100.64.0/23", availability_zone = "ap-south-1b" }
      stg-mb-app-subnet03 = { cidr_block = "10.100.80.0/23", availability_zone = "ap-south-1c" }
    }

    database_subnets = {
      stg-mb-database-subnet01 = { cidr_block = "10.100.96.0/24", availability_zone = "ap-south-1a" }
      stg-mb-database-subnet02 = { cidr_block = "10.100.112.0/24", availability_zone = "ap-south-1b" }
      stg-mb-database-subnet03 = { cidr_block = "10.100.128.0/24", availability_zone = "ap-south-1c" }
    }

    nat_subnet_key = "stg-mb-public-subnet01"

    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "lawyered"
      Service     = "vpc"
    }
  }
}
# vpc_key    : references a key in var.vpcs above
# subnet_key : references a key in that VPC's private_subnets map
# Subnet ID is resolved dynamically in main.tf — no hardcoded IDs
# -------------------------------------------------------------------
ec2_instances = {
  eks-bastion-jumpbox = {
    ami_id              = "ami-0f11fb0f6d8b520d4" # Ubuntu 24.04 ap-south-1
    instance_type       = "t3a.medium"
    vpc_key             = "stg-mb-vpc01"
    subnet_key          = "stg-mb-app-subnet01"
    key_name            = "stg-mb-eks-bastion"
    security_group_ids  = []
    associate_public_ip = false
    root_volume_size    = 30
    root_volume_type    = "gp3"
    additional_policy_arns = [
      "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy",
      "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
    ]
    inline_policy_json = null
    tags = {
      Environment = "stage"
      Project     = "lawyered"
      Purpose     = "eks-administration"
    }
  }
}
# -------------------------------------------------------------------
# EKS Cluster Configuration - 1 Cluster
# vpc_key     : references a key in var.vpcs
# subnet_keys : private subnet keys (control plane + node groups run in private subnets)
# node_groups : inner map — each entry becomes an aws_eks_node_group via for_each
# -------------------------------------------------------------------
eks_clusters = {
  eks-cluster-np = {
    kubernetes_version      = "1.35"
    vpc_key                 = "stg-mb-vpc01"
    subnet_keys             = ["stg-mb-app-subnet01", "stg-mb-app-subnet02", "stg-mb-app-subnet03"]
    endpoint_private_access = true
    endpoint_public_access  = true

    cluster_log_types = ["api", "audit", "authenticator", "controllerManager", "scheduler"]

    node_groups = {
      eks-nodegroup-np = {
        desired_size   = 3
        min_size       = 1
        max_size       = 10
        instance_types = ["m6a.large"]
        capacity_type  = "ON_DEMAND"
        disk_size      = 50

        tags = {
          Name        = "eks-node-1"
          Environment = "stage"
          Project     = "lawyered"
          Service     = "eks"
        }
      }
    }
  }

}

# -------------------------------------------------------------------
# S3 Bucket Configurations
# kms_key references a key in kms_keys above for SSE-KMS encryption
# Bucket names must be globally unique — update with your account prefix
# -------------------------------------------------------------------
s3_buckets = {
  stg-mb-vpc01-flow-logs = {
    bucket_name        = "stg-mb-vpc01-flow-logs"
    force_destroy      = true
    versioning_enabled = false
    kms_key            = null
    lifecycle_rules    = {}
    tags = {
      Environment = "stage"
      Role        = "flow-logs"
      Owner       = "infra-team"
      Project     = "lawyered"
    }
  }
}

# -------------------------------------------------------------------
# ECR Repository Configurations
# -------------------------------------------------------------------
ecr_repositories = {

  lawyered-in-website = {
    name                 = "lawyered-in-website"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "lawyered"
    }
  }
  lots247-in = {
    name                 = "lots247-in"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "lawyered"
    }
  }
  partners-portal-fe = {
    name                 = "partners-portal-fe"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "lawyered"
    }
  }

  admin-lawyered-fe = {
    name                 = "admin-lawyered-fe"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "lawyered"
    }
  }

  api-challans = {
    name                 = "api-challans"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "lawyered"
    }
  }
  challan-screening = {
    name                 = "challan-screening"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "lawyered"
    }
  }
  qr-api = {
    name                 = "qr-api"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "lawyered"
    }
  }
  prosper-be = {
    name                 = "prosper-be"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "prosper-wealth"
    }
  }
  prosper-fe = {
    name                 = "prosper-fe"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "prosper-wealth"
    }
  }
  finvica-web = {
    name                 = "finvica-web"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "prosper-wealth"
    }
  }

  # ------------------------------------------------------------------
  # subscriber-fe
  # ECR Repository for the Subscriber Frontend application.
  # ------------------------------------------------------------------
  subscriber-fe = {
    name                 = "subscriber-fe"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "lawyered"
    }
  }
  # ------------------------------------------------------------------
  # lawyered-be
  # ECR Repository for the Lawyered Backend application.
  # ------------------------------------------------------------------
  lawyered-be = {
    name                 = "lawyered-be"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "lawyered"
    }
  }
  # ------------------------------------------------------------------
  # laravel-api
  # ECR Repository for the Laravel API application.
  # ------------------------------------------------------------------
  laravel-api = {
    name                 = "laravel-api"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "lawyered"
    }
  }
  # ------------------------------------------------------------------
  # challanpay-react
  # ECR Repository for the ChallanPay React SPA application.
  # ------------------------------------------------------------------
  challanpay-react = {
    name                 = "challanpay-react"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "lawyered"
    }
  }
  # ------------------------------------------------------------------
  # challanpay-times
  # ECR Repository for the ChallanPay Times Next.js application.
  # ------------------------------------------------------------------
  challanpay-times = {
    name                 = "challanpay-times"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "challanpay"
    }
  }
  # ------------------------------------------------------------------
  # lots247-website
  # ECR Repository for the LOTS247 website Next.js application.
  # ------------------------------------------------------------------
  lots247-website = {
    name                 = "lots247-website"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "lawyered"
    }
  }
  # ------------------------------------------------------------------
  # lots247-chatbot
  # ECR Repository for the LOTS247 AI Chatbot (Next.js 15 standalone).
  # ------------------------------------------------------------------
  lots247-chatbot = {
    name                 = "lots247-chatbot"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "lawyered"
    }
  }
  # ------------------------------------------------------------------
  # expert-app
  # ECR Repository for the Lawyered Experts web app (Expo static export
  # served by nginx-unprivileged). Source: Lawyered-in/new-expert-app.
  # ------------------------------------------------------------------
  expert-app = {
    name                 = "expert-app"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "lawyered"
    }
  }
  # ------------------------------------------------------------------
  # prosper-be-pdf-worker
  # ECR Repository for the dedicated PDF-extraction worker.
  # Built from the `worker-pdf` Docker target in prosper-wealth/prosper-be.
  # ------------------------------------------------------------------
  prosper-be-pdf-worker = {
    name                 = "prosper-be-pdf-worker"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "prosper-wealth"
    }
  }
  # ------------------------------------------------------------------
  # faas-fe
  # ECR Repository for the FaaS frontend SPA (Vite/React, served by Nginx).
  # Runtime env vars are injected at container start via entrypoint envsubst.
  # ------------------------------------------------------------------
  faas-fe = {
    name                 = "faas-fe"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "prosper-wealth"
    }
  }
  # ------------------------------------------------------------------
  # faas-be
  # ECR Repository for the FaaS backend (NestJS + Drizzle ORM + BullMQ).
  # Includes Chromium for PDF rendering via Puppeteer.
  # ------------------------------------------------------------------
  faas-be = {
    name                 = "faas-be"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "prosper-wealth"
    }
  }
  # ------------------------------------------------------------------
  # roadwise-partner
  # ECR Repository for the Roadwise Partner frontend SPA (Vite/React,
  # served by Nginx on Wolfi). Source: Lawyered-in/roadwise-website.
  # ------------------------------------------------------------------
  roadwise-partner = {
    name                 = "roadwise-partner"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "lawyered"
    }
  }
  # ------------------------------------------------------------------
  # roadsmart-react
  # ECR Repository for the Roadsmart React SPA (Vite/React 19 with SSR
  # prerendering, served by Nginx 1.30.9-alpine-slim).
  # Source: Lawyered-in/roadsmart-react.
  # ------------------------------------------------------------------
  roadsmart-react = {
    name                 = "roadsmart-react"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "lawyered"
    }
  }
  # ------------------------------------------------------------------
  # policy-users-fe
  # ECR Repository for the Policy Users Frontend SPA (Vite 7 / React 19,
  # served by Nginx 1.27-alpine on port 80).
  # Source: Lawyered-in/policy-users-fe.
  # ------------------------------------------------------------------
  policy-users-fe = {
    name                 = "policy-users-fe"
    image_tag_mutability = "MUTABLE"
    scan_on_push         = true
    tags = {
      Environment = "stage"
      Owner       = "infra-team"
      Project     = "lawyered"
    }
  }
}
# -------------------------------------------------------------------
# Aurora Cluster Configurations
# -------------------------------------------------------------------
aurora_clusters = {}

# -------------------------------------------------------------------
# RDS Instance Configurations
rds_instances = {

  finvica = {
    engine                      = "postgres"
    engine_version              = "18.3"
    instance_class              = "db.t4g.medium"
    allocated_storage           = 30
    max_allocated_storage       = 100
    db_name                     = "finvica"
    username                    = "dbadmin"
    password                    = "F1nvic4-Stg-2026-S3cur3#"
    vpc_key                     = "stg-mb-vpc01"
    subnet_keys                 = ["stg-mb-public-subnet01", "stg-mb-public-subnet02"]
    backup_retention_period     = 7
    deletion_protection         = true
    publicly_accessible         = true
    db_subnet_group_name        = "finvica-pub-subnet-group"
    parameter_group_name        = null
    parameter_group_family      = null
    allow_major_version_upgrade = false
    tags = {
      Environment = "staging"
      Project     = "finvica"
      Role        = "database-rds"
    }
  }

  lawyered-backend-new = {
    engine                      = "postgres"
    engine_version              = "18.3"
    instance_class              = "db.t4g.medium"
    allocated_storage           = 30
    max_allocated_storage       = 100
    db_name                     = "lawyered_backend_new"
    username                    = "dbadmin"
    password                    = "Lawyered-Backend-2026-Secure#91^"
    vpc_key                     = "stg-mb-vpc01"
    subnet_keys                 = ["stg-mb-public-subnet01", "stg-mb-public-subnet02"]
    backup_retention_period     = 7
    deletion_protection         = true
    publicly_accessible         = true
    db_subnet_group_name        = "lawyered-backend-new-pub-subnet-group"
    parameter_group_name        = null
    parameter_group_family      = null
    allow_major_version_upgrade = false
    tags = {
      Environment = "staging"
      Project     = "lawyered"
      Role        = "database-rds"
    }
  }
}

github_connection_arn = "arn:aws:codeconnections:ap-south-1:344367180480:connection/fb1ad737-1c8d-445b-8eff-dce63db9ef3d"

codepipelines = {
  admin-lawyered-fe = {
    repository_id        = "Lawyered-in/admin-lawyered-fe"
    branch_name          = "staging"
    ecr_key              = "admin-lawyered-fe"
    prefetch_images      = ["node:20-alpine"]
    manifest_file_path   = "deployments/stg-admin-lawyered-fe"
    build_image          = "aws/codebuild/amazonlinux-x86_64-standard:5.0"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    build_args = {
      VITE_API_URL                       = "https://staging.lawyered.in/api/v3/admin"
      VITE_METABASE_DASHBOARD_ID         = "79"
      VITE_METABASE_SECRET_KEY           = "4a875a120d779fdc5f1a9b740a3b21fa28a0c21694371ad23de0fa4cbb59f502"
      VITE_METABASE_SITE_URL             = "https://analytics.lawyered.in"
      VITE_METABASE_TOKEN_EXPIRY_SECONDS = "600"
      VITE_API_NEW_URL                   = "https://staging-be.lawyered.in/api/v1"
      VITE_RSP_COMMISSION_URL            = "http://staging.lawyered.in/api/admin/partners/rsp-commission"
      VITE_DATADOG_APP_ID                = "f7125ff3-f1c8-48c3-84a7-045797b6d34f"
      VITE_DATADOG_CLIENT_TOKEN          = "pubcf63804121a41fd6d485ba37248f3aab"
      VITE_DATADOG_SITE                  = "us5.datadoghq.com"
      VITE_DATADOG_SERVICE               = "admin-lawyered-fe"
      VITE_DATADOG_ENV                   = "development"
      VITE_DATADOG_VERSION               = "1.0.0"
    }
    custom_build_commands = [
      "echo Build started on `date`",
      "echo Building the Docker image...",
      "docker build --build-arg VITE_API_URL=$${VITE_API_URL} --build-arg VITE_METABASE_DASHBOARD_ID=$${VITE_METABASE_DASHBOARD_ID} --build-arg VITE_METABASE_SECRET_KEY=$${VITE_METABASE_SECRET_KEY} --build-arg VITE_METABASE_SITE_URL=$${VITE_METABASE_SITE_URL} --build-arg VITE_METABASE_TOKEN_EXPIRY_SECONDS=$${VITE_METABASE_TOKEN_EXPIRY_SECONDS} --build-arg VITE_API_NEW_URL=$${VITE_API_NEW_URL} --build-arg VITE_NEW_API_URL=$${VITE_API_NEW_URL} --build-arg VITE_RSP_COMMISSION_URL=$${VITE_RSP_COMMISSION_URL} --build-arg VITE_DATADOG_APP_ID=$${VITE_DATADOG_APP_ID} --build-arg VITE_DATADOG_CLIENT_TOKEN=$${VITE_DATADOG_CLIENT_TOKEN} --build-arg VITE_DATADOG_SITE=$${VITE_DATADOG_SITE} --build-arg VITE_DATADOG_SERVICE=$${VITE_DATADOG_SERVICE} --build-arg VITE_DATADOG_ENV=$${VITE_DATADOG_ENV} --build-arg VITE_DATADOG_VERSION=$${VITE_DATADOG_VERSION} -t $REPOS_URL:latest .",
      "docker tag $REPOS_URL:latest $REPOS_URL:$IMAGE_TAG"
    ]
    custom_post_build_commands = [
      "echo Build completed on `date`",
      "echo Pushing the Docker images...",
      "docker push $REPOS_URL:latest",
      "docker push $REPOS_URL:$IMAGE_TAG",
      "echo Writing image definitions file...",
      "printf '[{\"name\":\"container-name\",\"imageUri\":\"%s\"}]' $REPOS_URL:$IMAGE_TAG > imagedefinitions.json"
    ]
    custom_deploy_commands = [
      "echo Deploying $REPOS_URL:$IMAGE_TAG for admin-lawyered-fe...",
      "mkdir -p ~/.ssh",
      "aws secretsmanager get-secret-value --secret-id $GITHUB_TOKEN_SECRET_NAME --query SecretString --output text > ~/.ssh/id_rsa",
      "chmod 600 ~/.ssh/id_rsa",
      "ssh-keyscan github.com >> ~/.ssh/known_hosts",
      "echo Cloning k8s-manifest repo...",
      "git clone git@github.com:Lawyered-in/k8s-manifest.git /tmp/k8s-manifest",
      "cd /tmp/k8s-manifest && git checkout staging",
      "cd /tmp/k8s-manifest && sed -i \"s|image: .*$(basename $REPOS_URL):.*|image: $REPOS_URL:$IMAGE_TAG|g\" deployments/stg-admin-lawyered-fe/deployment.yaml",
      "cd /tmp/k8s-manifest && git config user.email 'ci@lawyered.in' && git config user.name 'CodeBuild CI'",
      "cd /tmp/k8s-manifest && git add deployments/stg-admin-lawyered-fe/deployment.yaml",
      "cd /tmp/k8s-manifest && (git diff --cached --quiet || git commit -m 'New Build id Update for Manifest via CI/CD')",
      "cd /tmp/k8s-manifest && git push origin staging"
    ]
    tags = {
      Environment = "stage"
      Project     = "lawyered"
      Service     = "pipeline"
    }
  }
  lots247-in = {
    repository_id        = "Lawyered-in/lots247.com-website"
    branch_name          = "staging"
    ecr_key              = "lots247-in"
    prefetch_images      = ["node:22-alpine"]
    manifest_file_path   = "deployments/stg-lots247-in.yaml"
    build_image          = "aws/codebuild/amazonlinux-x86_64-standard:5.0"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    build_args = {
      VITE_REGISTER_BASE_URL      = "https://staging-dashboard.lots247.in/register"
      VITE_QR_REDIRECTS           = "sarathi|https://pages.razorpay.com/pl_TAYfPHbjTTlXax/view?product=SARATHI_QR_REGISTRATION"
      MOENGAGE_API_KEY            = "JzBkatmnc6da7Qbx9FOLHcBU"
      MOENGAGE_BASE_URL           = "https://api-03.moengage.com"
      VITE_MOENGAGE_API_KEY       = "JzBkatmnc6da7Qbx9FOLHcBU"
      VITE_MOENGAGE_BASE_URL      = "https://api-03.moengage.com"
      VITE_MOENGAGE_CLUSTER       = "DC_3"
      VITE_DATADOG_APPLICATION_ID = "47b1cb89-6fb9-49d2-8418-74f278cee79c"
      VITE_DATADOG_CLIENT_TOKEN   = "puba2d4a609a74d1a803adca77ced5dd3d3"
      VITE_DATADOG_SITE           = "us5.datadoghq.com"
      VITE_DATADOG_ENV            = "production"
      VITE_GA4_MEASUREMENT_ID     = "G-DNDWWVFWG9"
      VITE_META_PIXEL_ID          = "1131279109198514"
      VITE_CLARITY_PROJECT_ID     = "unaw091dft"
      VITE_GTM_ID                 = "GTM-PNZZHFT6"
      VITE_CMS_API_BASE_URL       = "https://staging-be.lawyered.in"
      VITE_APP_BASE_PATH          =  "/sarathi"
      VITE_LOTS247_ORIGIN          = "https://staging.lots247.in"
      VITE_DASHBOARD_LOGIN_URL     = "https://staging-dashboard.lots247.in/login"
      VITE_REGISTER_BASE_URL       = "https://staging-dashboard.lots247.in/register"
      VITE_CMS_API_BASE_URL        = "https://staging-be.lawyered.in"
    }
    custom_build_commands = [
      "echo Build started on `date`",
      "echo Building the Docker image with VITE_* build args...",
      "docker build --build-arg VITE_REGISTER_BASE_URL=$${VITE_REGISTER_BASE_URL} --build-arg VITE_QR_REDIRECTS=$${VITE_QR_REDIRECTS} --build-arg MOENGAGE_API_KEY=$${MOENGAGE_API_KEY} --build-arg MOENGAGE_BASE_URL=$${MOENGAGE_BASE_URL} --build-arg VITE_MOENGAGE_API_KEY=$${VITE_MOENGAGE_API_KEY} --build-arg VITE_MOENGAGE_BASE_URL=$${VITE_MOENGAGE_BASE_URL} --build-arg VITE_MOENGAGE_CLUSTER=$${VITE_MOENGAGE_CLUSTER} --build-arg VITE_DATADOG_APPLICATION_ID=$${VITE_DATADOG_APPLICATION_ID} --build-arg VITE_DATADOG_CLIENT_TOKEN=$${VITE_DATADOG_CLIENT_TOKEN} --build-arg VITE_DATADOG_SITE=$${VITE_DATADOG_SITE} --build-arg VITE_DATADOG_ENV=$${VITE_DATADOG_ENV} --build-arg VITE_GA4_MEASUREMENT_ID=$${VITE_GA4_MEASUREMENT_ID} --build-arg VITE_META_PIXEL_ID=$${VITE_META_PIXEL_ID} --build-arg VITE_CLARITY_PROJECT_ID=$${VITE_CLARITY_PROJECT_ID} --build-arg VITE_GTM_ID=$${VITE_GTM_ID} --build-arg VITE_CMS_API_BASE_URL=$${VITE_CMS_API_BASE_URL} --build-arg VITE_APP_BASE_PATH=$${VITE_APP_BASE_PATH} --build-arg VITE_LOTS247_ORIGIN=$${VITE_LOTS247_ORIGIN} --build-arg VITE_DASHBOARD_LOGIN_URL=$${VITE_DASHBOARD_LOGIN_URL} --build-arg VITE_REGISTER_BASE_URL=$${VITE_REGISTER_BASE_URL} --build-arg VITE_CMS_API_BASE_URL=$${VITE_CMS_API_BASE_URL} -t $REPOS_URL:latest .",
      "docker tag $REPOS_URL:latest $REPOS_URL:$IMAGE_TAG"
    ]
    tags = {
      Environment = "stage"
      Project     = "lawyered"
      Service     = "pipeline"
    }
  }

  lawyered-in-website = {
    repository_id        = "Lawyered-in/lawyered.in-website"
    branch_name          = "staging"
    ecr_key              = "lawyered-in-website"
    prefetch_images      = ["node:20-alpine"]
    manifest_file_path   = "deployments/stg-lawyered-in-website"
    build_image          = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    build_args = {
      NEXT_PUBLIC_R2_STORAGE_URL  = "https://pub-ac446d6e98cd462ba35be4f49108d1b8.r2.dev/lawyered-website-assets"
      NEXT_PUBLIC_LAWYERED_BE_URL = "https://staging-be.lawyered.in"
    }
    tags = {
      Environment = "stage"
      Project     = "lawyered"
      Service     = "pipeline"
    }
  }
  partners-portal-fe = {
    repository_id        = "Lawyered-in/partners-portal-fe"
    branch_name          = "staging"
    ecr_key              = "partners-portal-fe"
    prefetch_images      = ["node:20-alpine"]
    manifest_file_path   = "deployments/stg-partners-portal-fe"
    build_image          = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    build_args = {
      VITE_API_BASE_URL           = "https://staging-be.lawyered.in/api/v1"
      VITE_API_STATE_CITY         = "https://lawyered.in"
      VITE_DATADOG_APPLICATION_ID = "be478f15-601d-49eb-9568-3d4529e800b9"
      VITE_DATADOG_CLIENT_TOKEN   = "pub3581edb97eb8bdd70a25888e52aabaf6"
      VITE_DATADOG_SITE           = "us5.datadoghq.com"
      VITE_MOENGAGE_APP_ID        = "QXZHRWGDAYS9LWCRKWXTV52D"
      VITE_OVERVIEW_BASE_URL      = "https://lawyered.in/uploads/location-files"
      VITE_QR_LOGO_URL            = "https://pub-ac446d6e98cd462ba35be4f49108d1b8.r2.dev/qr-logo.svg"
    }
    custom_build_commands = [
      "echo Build started on `date`",
      "echo Building the Docker image with VITE_* build args...",
      "docker build --build-arg VITE_API_BASE_URL=$${VITE_API_BASE_URL} --build-arg VITE_API_STATE_CITY=$${VITE_API_STATE_CITY} --build-arg VITE_DATADOG_APPLICATION_ID=$${VITE_DATADOG_APPLICATION_ID} --build-arg VITE_DATADOG_CLIENT_TOKEN=$${VITE_DATADOG_CLIENT_TOKEN} --build-arg VITE_DATADOG_SITE=$${VITE_DATADOG_SITE} --build-arg VITE_MOENGAGE_APP_ID=$${VITE_MOENGAGE_APP_ID} --build-arg VITE_OVERVIEW_BASE_URL=$${VITE_OVERVIEW_BASE_URL} --build-arg VITE_QR_LOGO_URL=$${VITE_QR_LOGO_URL} -t $REPOS_URL:latest .",
      "docker tag $REPOS_URL:latest $REPOS_URL:$IMAGE_TAG"
    ]
    tags = {
      Environment = "stage"
      Project     = "lawyered"
      Service     = "pipeline"
    }
  }

  api-challans = {
    repository_id        = "Lawyered-in/api-challans"
    branch_name          = "staging"
    ecr_key              = "api-challans"
    prefetch_images      = ["node:20-alpine"]
    manifest_file_path   = "deployments/stg-api-challans"
    build_image          = "aws/codebuild/amazonlinux-x86_64-standard:5.0"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    custom_post_build_commands = [
      "echo Build completed on `date`",
      "echo Pushing the Docker images...",
      "docker push $REPOS_URL:latest",
      "docker push $REPOS_URL:$IMAGE_TAG",
      "echo Writing image definitions file...",
      "printf '[{\"name\":\"container-name\",\"imageUri\":\"%s\"}]' $REPOS_URL:$IMAGE_TAG > imagedefinitions.json"
    ]
    custom_deploy_commands = [
      "echo Deploying $REPOS_URL:$IMAGE_TAG for api-challans...",
      "mkdir -p ~/.ssh",
      "aws secretsmanager get-secret-value --secret-id $GITHUB_TOKEN_SECRET_NAME --query SecretString --output text > ~/.ssh/id_rsa",
      "chmod 600 ~/.ssh/id_rsa",
      "ssh-keyscan github.com >> ~/.ssh/known_hosts",
      "echo Cloning k8s-manifest repo...",
      "git clone git@github.com:Lawyered-in/k8s-manifest.git /tmp/k8s-manifest",
      "cd /tmp/k8s-manifest && git checkout staging",
      "cd /tmp/k8s-manifest && sed -i \"s|image: .*$(basename $REPOS_URL):.*|image: $REPOS_URL:$IMAGE_TAG|g\" deployments/stg-api-challans/deployment.yaml",
      "cd /tmp/k8s-manifest && git config user.email 'ci@lawyered.in' && git config user.name 'CodeBuild CI'",
      "cd /tmp/k8s-manifest && git add deployments/stg-api-challans/deployment.yaml",
      "cd /tmp/k8s-manifest && (git diff --cached --quiet || git commit -m 'New Build id Update for Manifest via CI/CD')",
      "cd /tmp/k8s-manifest && git push origin staging"
    ]
    tags = {
      Environment = "stage"
      Project     = "lawyered"
      Service     = "pipeline"
    }
  }
  challan-screening = {
    repository_id        = "Lawyered-in/challan-screening"
    branch_name          = "staging"
    ecr_key              = "challan-screening"
    prefetch_images      = ["python:3.10-slim"]
    manifest_file_path   = "deployments/stg-challan-screening"
    build_image          = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    tags = {
      Environment = "stage"
      Project     = "lawyered"
      Service     = "pipeline"
    }
  }
  qr-api = {
    repository_id        = "Lawyered-in/qr-api"
    branch_name          = "staging"
    ecr_key              = "qr-api"
    prefetch_images      = ["node:20-alpine"]
    manifest_file_path   = "deployments/stg-qr-api"
    build_image          = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    tags = {
      Environment = "stage"
      Project     = "lawyered"
      Service     = "pipeline"
    }
  }
  # ------------------------------------------------------------------
  # faas-be
  # GitHub Org : prosper-wealth
  # Branch     : staging
  # NestJS backend — includes Chromium/Puppeteer, BullMQ worker, Drizzle ORM.
  # Has a separate worker entrypoint (dist/worker.js) in the same image.
  # Migration job runs node dist/scripts/migrate.js as ArgoCD PreSync hook.
  # ------------------------------------------------------------------
  faas-be = {
    repository_id = "prosper-wealth/faas-be"
    branch_name   = "staging"
    ecr_key       = "faas-be"
    # node:22-trixie-slim is the base for all stages (build, prod-deps, runtime).
    # Chromium and apt packages are installed at runtime stage — no extra prefetch needed.
    prefetch_images      = ["node:22-trixie-slim"]
    manifest_file_path   = "deployments/stg-faas-be"
    build_image          = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    connection_arn       = "arn:aws:codeconnections:ap-south-1:344367180480:connection/c262ed12-f5b1-493e-b971-52d70e33bfca"
    build_args           = {}
    custom_build_commands = [
      "echo Build started on `date`",
      "echo Building the faas-be Docker image...",
      "docker build -t $REPOS_URL:latest .",
      "docker tag $REPOS_URL:latest $REPOS_URL:$IMAGE_TAG"
    ]
    custom_post_build_commands = [
      "echo Build completed on `date`",
      "echo Pushing the Docker images...",
      "docker push $REPOS_URL:latest",
      "docker push $REPOS_URL:$IMAGE_TAG",
      "echo Writing image definitions file...",
      "printf '[{\"name\":\"container-name\",\"imageUri\":\"%s\"}]' $REPOS_URL:$IMAGE_TAG > imagedefinitions.json"
    ]
    custom_deploy_commands = [
      "echo Deploying $REPOS_URL:$IMAGE_TAG for faas-be...",
      "mkdir -p ~/.ssh",
      "aws secretsmanager get-secret-value --secret-id $GITHUB_TOKEN_SECRET_NAME --query SecretString --output text > ~/.ssh/id_rsa",
      "chmod 600 ~/.ssh/id_rsa",
      "ssh-keyscan github.com >> ~/.ssh/known_hosts",
      "echo Cloning k8s-manifest repo...",
      "git clone git@github.com:Lawyered-in/k8s-manifest.git /tmp/k8s-manifest",
      "cd /tmp/k8s-manifest && git checkout staging",
      "cd /tmp/k8s-manifest && sed -i \"s|image: .*faas-be:.*|image: $REPOS_URL:$IMAGE_TAG|g\" deployments/stg-faas-be/deployment.yaml",
      "cd /tmp/k8s-manifest && sed -i \"s|image: .*faas-be:.*|image: $REPOS_URL:$IMAGE_TAG|g\" deployments/stg-faas-be/migration-job.yaml",
      "cd /tmp/k8s-manifest && sed -i \"s|name: faas-be-migrate-.*|name: faas-be-migrate-$IMAGE_TAG|g\" deployments/stg-faas-be/migration-job.yaml",
      "cd /tmp/k8s-manifest && git config user.email 'ci@lawyered.in' && git config user.name 'CodeBuild CI'",
      "cd /tmp/k8s-manifest && git add deployments/stg-faas-be/deployment.yaml deployments/stg-faas-be/migration-job.yaml",
      "cd /tmp/k8s-manifest && (git diff --cached --quiet || git commit -m 'New Build id Update for Manifest via CI/CD')",
      "cd /tmp/k8s-manifest && git push origin staging"
    ]
    tags = {
      Environment = "stage"
      Project     = "prosper-wealth"
      Service     = "pipeline"
    }
  }
  # ------------------------------------------------------------------
  # prosper-be
  # GitHub Org : prosper-wealth
  # Branch     : staging
  # ------------------------------------------------------------------
  prosper-be = {
    repository_id        = "prosper-wealth/prosper-be"
    branch_name          = "staging"
    ecr_key              = "prosper-be"
    prefetch_images      = ["node:22-alpine"]
    manifest_file_path   = "deployments/stg-prosper-be"
    build_image          = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    connection_arn       = "arn:aws:codeconnections:ap-south-1:344367180480:connection/c262ed12-f5b1-493e-b971-52d70e33bfca"
    # Explicit --target REQUIRED. Without it, docker build defaults to the
    # LAST stage in the Dockerfile — which used to be `production` but is now
    # `worker-pdf` (added for the PDF-extraction feature). An untargeted build
    # here silently builds the PDF worker instead of the API/worker image, and
    # additionally fails outright: worker-pdf needs debian:bookworm-slim and
    # node:22-bookworm-slim from Docker Hub, neither covered by this
    # pipeline's prefetch_images, so it 429s. See prosper-be-pdf-worker below
    # for the equivalent explicit target on that image.
    custom_build_commands = [
      "echo Build started on `date`",
      "echo Building the production Docker target...",
      "docker build --target production -t $REPOS_URL:latest .",
      "docker tag $REPOS_URL:latest $REPOS_URL:$IMAGE_TAG"
    ]
    custom_post_build_commands = [
      "echo Build completed on `date`",
      "echo Pushing the Docker images...",
      "docker push $REPOS_URL:latest",
      "docker push $REPOS_URL:$IMAGE_TAG",
      "echo Writing image definitions file...",
      "printf '[{\"name\":\"container-name\",\"imageUri\":\"%s\"}]' $REPOS_URL:$IMAGE_TAG > imagedefinitions.json"
    ]
    custom_deploy_commands = [
      "echo Deploying $REPOS_URL:$IMAGE_TAG for prosper-be...",
      "mkdir -p ~/.ssh",
      "aws secretsmanager get-secret-value --secret-id $GITHUB_TOKEN_SECRET_NAME --query SecretString --output text > ~/.ssh/id_rsa",
      "chmod 600 ~/.ssh/id_rsa",
      "ssh-keyscan github.com >> ~/.ssh/known_hosts",
      "echo Cloning k8s-manifest repo...",
      "git clone git@github.com:Lawyered-in/k8s-manifest.git /tmp/k8s-manifest",
      "cd /tmp/k8s-manifest && git checkout staging",
      "cd /tmp/k8s-manifest && sed -i \"s|image: .*$(basename $REPOS_URL):.*|image: $REPOS_URL:$IMAGE_TAG|g\" deployments/stg-prosper-be/deployment.yaml",
      "cd /tmp/k8s-manifest && sed -i \"s|image: .*$(basename $REPOS_URL):.*|image: $REPOS_URL:$IMAGE_TAG|g\" deployments/stg-prosper-be/migration-job.yaml",
      "cd /tmp/k8s-manifest && sed -i \"s|name: prosper-be-migrate-.*|name: prosper-be-migrate-$IMAGE_TAG|g\" deployments/stg-prosper-be/migration-job.yaml",
      "cd /tmp/k8s-manifest && git config user.email 'ci@lawyered.in' && git config user.name 'CodeBuild CI'",
      "cd /tmp/k8s-manifest && git add deployments/stg-prosper-be/deployment.yaml deployments/stg-prosper-be/migration-job.yaml",
      "cd /tmp/k8s-manifest && (git diff --cached --quiet || git commit -m 'New Build id Update for Manifest via CI/CD')",
      "cd /tmp/k8s-manifest && git push origin staging"
    ]
    tags = {
      Environment = "stage"
      Project     = "prosper-wealth"
      Service     = "pipeline"
    }
  }

  # ------------------------------------------------------------------
  # prosper-fe
  # GitHub Org : prosper-wealth
  # Branch     : staging
  # ------------------------------------------------------------------
  prosper-fe = {
    repository_id        = "prosper-wealth/prosper-fe"
    branch_name          = "staging"
    ecr_key              = "prosper-fe"
    prefetch_images      = ["node:20-alpine"]
    manifest_file_path   = "deployments/stg-prosper-fe"
    build_image          = "aws/codebuild/amazonlinux-x86_64-standard:5.0"
    build_compute_type   = "BUILD_GENERAL1_MEDIUM"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    connection_arn       = "arn:aws:codeconnections:ap-south-1:344367180480:connection/c262ed12-f5b1-493e-b971-52d70e33bfca"
    build_args = {
      VITE_API_URL = "https://staging-api.finvica.com/api/v1"
    }
    tags = {
      Environment = "stage"
      Project     = "prosper-wealth"
      Service     = "pipeline"
    }
  }

  # ------------------------------------------------------------------
  # finvica-web
  # GitHub Org : prosper-wealth
  # Branch     : staging
  # ------------------------------------------------------------------
  finvica-web = {
    repository_id        = "prosper-wealth/finvica-web"
    branch_name          = "staging"
    ecr_key              = "finvica-web"
    prefetch_images      = ["node:24-alpine"]
    manifest_file_path   = "deployments/stg-finvica-web"
    build_image          = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    connection_arn       = "arn:aws:codeconnections:ap-south-1:344367180480:connection/c262ed12-f5b1-493e-b971-52d70e33bfca"
    tags = {
      Environment = "stage"
      Project     = "prosper-wealth"
      Service     = "pipeline"
    }
  }

  # ------------------------------------------------------------------
  # subscriber-fe Pipeline
  # Manages CI/CD for subscriber-fe.
  # Source: Lawyered-in/subscriber-fe (staging branch)
  # Destination: ECR (subscriber-fe) & k8s-manifests (deployments/stg-subscriber-fe)
  # ------------------------------------------------------------------
  subscriber-fe = {
    repository_id        = "Lawyered-in/subscriber-fe"
    branch_name          = "staging"
    ecr_key              = "subscriber-fe"
    prefetch_images      = ["node:20-alpine"]
    manifest_file_path   = "deployments/stg-subscriber-fe"
    build_image          = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    build_args = {
      VITE_API_URL                       = "https://staging-be.lawyered.in/api/v1"
      VITE_RAZORPAY_KEY                  = "rzp_test_StsoJuLzSQ0KRb"
      VITE_DATADOG_APPLICATION_ID        = "9d432da4-f593-4b7e-931a-1b0ee31c855c"
      VITE_DATADOG_CLIENT_TOKEN          = "pubea15557b6c45656c024f32591cb6c6c3"
      VITE_DATADOG_SITE                  = "us5.datadoghq.com"
      VITE_DATADOG_SERVICE               = "subscriber-dashboard-lots247"
      VITE_DATADOG_ENV                   = "development"
      VITE_GTM_ID                        = "GTM-PNZZHFT6"
      VITE_METABASE_SITE_URL             = "https://analytics.lawyered.in"
      VITE_METABASE_DASHBOARD_ID         = "70"
      VITE_METABASE_SECRET_KEY           = "4a875a120d779fdc5f1a9b740a3b21fa28a0c21694371ad23de0fa4cbb59f502"
      VITE_METABASE_TOKEN_EXPIRY_SECONDS = "600"
      VITE_MEDIA_CDN_URL                 = "https://pub-ac446d6e98cd462ba35be4f49108d1b8.r2.dev"
    }

    tags = {
      Environment = "stage"
      Project     = "lawyered"
      Service     = "pipeline"
    }
  }

  # ------------------------------------------------------------------
  # lawyered-be Pipeline
  # Manages CI/CD for lawyered-be.
  # Source: Lawyered-in/lawyered-be (staging branch)
  # Destination: ECR (lawyered-be) & k8s-manifests (deployments/stg-lawyered-be)
  # ------------------------------------------------------------------
  lawyered-be = {
    repository_id        = "Lawyered-in/lawyered-be"
    branch_name          = "staging"
    ecr_key              = "lawyered-be"
    prefetch_images      = ["node:20-alpine"]
    manifest_file_path   = "deployments/stg-lawyered-be"
    build_image          = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    custom_post_build_commands = [
      "echo Build completed on `date`",
      "echo Pushing the Docker images...",
      "docker push $REPOS_URL:latest",
      "docker push $REPOS_URL:$IMAGE_TAG",
      "echo Writing image definitions file...",
      "printf '[{\"name\":\"container-name\",\"imageUri\":\"%s\"}]' $REPOS_URL:$IMAGE_TAG > imagedefinitions.json"
    ]
    custom_deploy_commands = [
      "echo Deploying $REPOS_URL:$IMAGE_TAG for lawyered-be...",
      "mkdir -p ~/.ssh",
      "aws secretsmanager get-secret-value --secret-id $GITHUB_TOKEN_SECRET_NAME --query SecretString --output text > ~/.ssh/id_rsa",
      "chmod 600 ~/.ssh/id_rsa",
      "ssh-keyscan github.com >> ~/.ssh/known_hosts",
      "echo Cloning k8s-manifest repo...",
      "git clone git@github.com:Lawyered-in/k8s-manifest.git /tmp/k8s-manifest",
      "cd /tmp/k8s-manifest && git checkout staging",
      "cd /tmp/k8s-manifest && sed -i \"s|image: .*$(basename $REPOS_URL):.*|image: $REPOS_URL:$IMAGE_TAG|g\" deployments/stg-lawyered-be/deployment.yaml",
      "cd /tmp/k8s-manifest && sed -i \"s|image: .*$(basename $REPOS_URL):.*|image: $REPOS_URL:$IMAGE_TAG|g\" deployments/stg-lawyered-be/migration-job.yaml",
      "cd /tmp/k8s-manifest && sed -i \"s|name: lawyered-be-migrate-.*|name: lawyered-be-migrate-$IMAGE_TAG|g\" deployments/stg-lawyered-be/migration-job.yaml",
      "cd /tmp/k8s-manifest && git config user.email 'ci@lawyered.in' && git config user.name 'CodeBuild CI'",
      "cd /tmp/k8s-manifest && git add deployments/stg-lawyered-be/deployment.yaml deployments/stg-lawyered-be/migration-job.yaml",
      "cd /tmp/k8s-manifest && (git diff --cached --quiet || git commit -m 'New Build id Update for Manifest via CI/CD')",
      "cd /tmp/k8s-manifest && git push origin staging"
    ]
    tags = {
      Environment = "stage"
      Project     = "lawyered"
      Service     = "pipeline"
    }
  }

  # ------------------------------------------------------------------
  # laravel-api Pipeline
  # Manages CI/CD for laravel-api.
  # Source: Lawyered-in/laravel-api (staging branch)
  # Destination: ECR (laravel-api) & k8s-manifests (deployments/stg-laravel-api)
  # ------------------------------------------------------------------
  laravel-api = {
    repository_id        = "Lawyered-in/laravel-api"
    branch_name          = "staging"
    ecr_key              = "laravel-api"
    prefetch_images      = ["node:18-alpine", "php:8.1-cli-alpine"]
    manifest_file_path   = "deployments/stg-laravel-api"
    build_image          = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    custom_post_build_commands = [
      "echo Build completed on `date`",
      "echo Pushing the Docker images...",
      "docker push $REPOS_URL:latest",
      "docker push $REPOS_URL:$IMAGE_TAG",
      "echo Writing image definitions file...",
      "printf '[{\"name\":\"container-name\",\"imageUri\":\"%s\"}]' $REPOS_URL:$IMAGE_TAG > imagedefinitions.json"
    ]
    custom_deploy_commands = [
      "echo Deploying $REPOS_URL:$IMAGE_TAG for laravel-api...",
      "mkdir -p ~/.ssh",
      "aws secretsmanager get-secret-value --secret-id $GITHUB_TOKEN_SECRET_NAME --query SecretString --output text > ~/.ssh/id_rsa",
      "chmod 600 ~/.ssh/id_rsa",
      "ssh-keyscan github.com >> ~/.ssh/known_hosts",
      "echo Cloning k8s-manifest repo...",
      "git clone git@github.com:Lawyered-in/k8s-manifest.git /tmp/k8s-manifest",
      "cd /tmp/k8s-manifest && git checkout staging",
      "cd /tmp/k8s-manifest && sed -i \"s|image: .*$(basename $REPOS_URL):.*|image: $REPOS_URL:$IMAGE_TAG|g\" deployments/stg-laravel-api/deployment.yaml",
      "cd /tmp/k8s-manifest && sed -i \"s|image: .*$(basename $REPOS_URL):.*|image: $REPOS_URL:$IMAGE_TAG|g\" deployments/stg-laravel-api/migration-job.yaml",
      "cd /tmp/k8s-manifest && sed -i \"s|name: laravel-api-migrate-.*|name: laravel-api-migrate-$IMAGE_TAG|g\" deployments/stg-laravel-api/migration-job.yaml",
      "cd /tmp/k8s-manifest && git config user.email 'ci@lawyered.in' && git config user.name 'CodeBuild CI'",
      "cd /tmp/k8s-manifest && git add deployments/stg-laravel-api/deployment.yaml deployments/stg-laravel-api/migration-job.yaml",
      "cd /tmp/k8s-manifest && (git diff --cached --quiet || git commit -m 'New Build id Update for Manifest via CI/CD')",
      "cd /tmp/k8s-manifest && git push origin staging"
    ]
    tags = {
      Environment = "stage"
      Project     = "lawyered"
      Service     = "pipeline"
    }
  }

  # ------------------------------------------------------------------
  # challanpay-react Pipeline
  # Manages CI/CD for challanpay-react (Vite React SPA served by Nginx).
  # Source: Lawyered-in/challanpay-react (staging branch)
  # Destination: ECR (challanpay-react) & k8s-manifests (deployments/stg-challanpay-react)
  # VITE_* vars are baked into the JS bundle at Docker build time.
  # ------------------------------------------------------------------
  challanpay-react = {
    repository_id        = "Lawyered-in/challanpay-react"
    branch_name          = "staging"
    ecr_key              = "challanpay-react"
    prefetch_images      = ["node:22-alpine", "nginx:1.27-alpine"]
    manifest_file_path   = "deployments/stg-challanpay-react"
    build_image          = "aws/codebuild/amazonlinux-x86_64-standard:5.0"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    build_args = {
      VITE_API_BASE_URL           = "https://staging-be.lawyered.in/api/v1"
      BACKEND_BASE_URL            = "https://staging-be.lawyered.in/api/v1"
      VITE_RAZORPAY_KEY           = "rzp_test_StsoJuLzSQ0KRb"
      VITE_MOENGAGE_APP_ID        = "QXZHRWGDAYS9LWCRKWXTV52D"
      VITE_MOENGAGE_API_KEY       = "JzBkatmnc6da7Qbx9FOLHcBU"
      VITE_MOENGAGE_BASE_URL      = "https://api-03.moengage.com"
      VITE_MOENGAGE_CLUSTER       = "DC_3"
      VITE_SENTRY_DSN             = "https://8f3c2d7a91b84e6ab5d2f7c9e1a4b6d@o123456.ingest.sentry.io/9876543"
      VITE_DATADOG_APPLICATION_ID = "47b1cb89-6fb9-49d2-8418-74f278cee79c"
      VITE_DATADOG_CLIENT_TOKEN   = "puba2d4a609a74d1a803adca77ced5dd3d3"
      VITE_DATADOG_SITE           = "us5.datadoghq.com"
      VITE_DATADOG_ENV            = "staging"
      VITE_GA4_MEASUREMENT_ID     = "G-2YKF6J30Z1"
      VITE_META_PIXEL_ID          = "1131279109198514"
      VITE_CLARITY_PROJECT_ID     = "unaw091dft"
      LAWYERED_CHALLAN_TOKEN      = "jGyrVfzf2XSFvCA9jNg9sItzctEHjhjqNX3g98JwfYxqIQI7E3plnG9xIcX1QsKLbK2mjTYOeBzN83j9qbZepjWM35Ei4Eu9v6MX"
      RAZORPAY_ORDER_ORIGIN       = "https://staging.lawyered.in"
      VITE_PAYMENT_HISTORY_PATH   = "payment-history"
      VITE_GA4_RSP_MEASUREMENT_ID = "G-D6G4GWDGL9"
      VITE_CDN_BASE_URL            = "https://pub-ac446d6e98cd462ba35be4f49108d1b8.r2.dev/challanpay-website-assets"
      VITE_SUPPORT_CHAT_SCRIPT_URL = "https://staging-chatbot.lawyered.in/widget.js"
      VITE_SUPPORT_CHAT_URL        = "https://staging-chatbot.lawyered.in"
      VITE_SUPPORT_CHAT_ENABLED    = "true"
      VITE_ASHNA_BOT_URL           = "https://staging.challanpay.in/ashna-bot"
    }
    tags = {
      Environment = "stage"
      Project     = "lawyered"
      Service     = "pipeline"
    }
  }

  # ------------------------------------------------------------------
  # challanpay-times Pipeline
  # CI/CD for ChallanPay Times (Next.js 16 standalone application).
  # Source  : Lawyered-in/challanpay-times (staging branch)
  # Build   : multi-stage Docker build (node:22-alpine base)
  # Args    : NEXT_PUBLIC_API_BASE_URL, NEXT_PUBLIC_CHALLAN_CHECK_URL
  # Scan    : Trivy container vulnerability scan
  # Deploy  : patches deployments/stg-challanpay-times/deployment.yaml
  #           in k8s-manifest repo -> ArgoCD auto-syncs to EKS cluster.
  # ------------------------------------------------------------------
  challanpay-times = {
    repository_id        = "Lawyered-in/challanpay-times"
    branch_name          = "staging"
    ecr_key              = "challanpay-times"
    prefetch_images      = ["node:22-alpine"]
    manifest_file_path   = "deployments/stg-challanpay-times"
    build_image          = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    build_args = {
      NEXT_PUBLIC_API_BASE_URL      = "https://staging-be.lawyered.in/api/v1"
      NEXT_PUBLIC_CHALLAN_CHECK_URL = "https://staging.challanpay.in"
      CHALLAN_TIMES_REVALIDATE_SECRET = "hdfdkjhfdhkjhdsfaoeirukjdhfksdjf"
    }
    tags = {
      Environment = "stage"
      Project     = "challantimes"
      Service     = "pipeline"
    }
  }

  # ------------------------------------------------------------------
  # lots247-website Pipeline
  # CI/CD for the LOTS247 website (Next.js 16 standalone application).
  # Source  : Lawyered-in/lots247-website (staging branch)
  # Build   : multi-stage Docker build (node:26-alpine base)
  # Args    : NEXT_PUBLIC_* are inlined at build time. The Dockerfile defaults
  #           them to production, so both must be set here for staging.
  # Scan    : Trivy container vulnerability scan
  # Deploy  : patches deployments/stg-lots247-website/deployment.yaml
  #           in k8s-manifest repo -> ArgoCD auto-syncs to EKS cluster.
  # ------------------------------------------------------------------
  lots247-website = {
    repository_id        = "Lawyered-in/lots247-website"
    branch_name          = "staging"
    ecr_key              = "lots247-website"
    prefetch_images      = ["node:26-alpine"]
    manifest_file_path   = "deployments/stg-lots247-website"
    build_image          = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    build_args = {
      NEXT_PUBLIC_CMS_API_BASE_URL = "https://staging-be.lawyered.in/api/v1"
      NEXT_PUBLIC_LOTS_SITE_URL    = "https://staging.lots247.in"
    }
    tags = {
      Environment = "stage"
      Project     = "lawyered"
      Service     = "pipeline"
    }
  }

  # ------------------------------------------------------------------
  # lots247-chatbot Pipeline
  # CI/CD for the LOTS247 AI Chatbot (Next.js 15 standalone + Mastra + CopilotKit).
  # Source  : Lawyered-in/lots247-chatbot (staging branch)
  # Build   : multi-stage Docker build (node:22-alpine base)
  # Scan    : Semgrep + Grype + Syft (shared devsecops role)
  # Deploy  : patches deployments/stg-lots247-chatbot/deployment.yaml
  #           in k8s-manifest repo -> ArgoCD auto-syncs to EKS cluster.
  # ------------------------------------------------------------------
  lots247-chatbot = {
    repository_id        = "Lawyered-in/lots247-chatbot"
    branch_name          = "staging"
    ecr_key              = "lots247-chatbot"
    prefetch_images      = ["node:22-alpine"]
    manifest_file_path   = "deployments/stg-lots247-chatbot"
    build_image          = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    tags = {
      Environment = "stage"
      Project     = "lawyered"
      Service     = "pipeline"
    }
  }

  # ------------------------------------------------------------------
  # expert-app Pipeline
  # CI/CD for the Lawyered Experts web app (Expo Router static web export).
  # Native iOS/Android builds go through EAS and are NOT part of this pipeline.
  # Source  : Lawyered-in/new-expert-app (staging branch)
  # Build   : node:22.21.1-bookworm-slim -> `expo export --platform web`
  #           -> nginxinc/nginx-unprivileged:1.28.0-alpine (port 8080)
  # Args    : EXPO_PUBLIC_API_URL is inlined into the JS bundle at build
  #           time; the Dockerfile fails the build if it is missing.
  # Scan    : Trivy container vulnerability scan
  # Deploy  : patches deployments/stg-expert-app/deployment.yaml
  #           in k8s-manifest repo -> ArgoCD auto-syncs to EKS cluster.
  #
  # Why custom pre_build / build commands:
  #   1. The default prefetch loop only mirrors Docker Hub *official* images
  #      (public.ecr.aws/docker/library/*). The runtime base is
  #      nginxinc/nginx-unprivileged, which lives at public.ecr.aws/nginx/,
  #      so it is pulled and re-tagged explicitly here.
  #   2. The Dockerfile uses `RUN --mount=type=cache`, which requires
  #      BuildKit. DOCKER_BUILDKIT=1 is set explicitly so the build fails
  #      loudly instead of silently falling back to the legacy builder.
  # ------------------------------------------------------------------
  expert-app = {
    repository_id        = "Lawyered-in/new-expert-app"
    branch_name          = "staging"
    ecr_key              = "expert-app"
    manifest_file_path   = "deployments/stg-expert-app"
    build_image          = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    build_compute_type   = "BUILD_GENERAL1_MEDIUM" # Metro bundling OOMs on SMALL (3 GB)
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    build_args = {
      EXPO_PUBLIC_API_URL = "https://staging-be.lawyered.in/api/v1"
    }
    custom_pre_build_commands = [
      "echo Logging in to Amazon ECR...",
      "aws ecr get-login-password --region $AWS_DEFAULT_REGION | docker login --username AWS --password-stdin $ECR_REPOSITORY_URL",
      "echo Pre-fetching base images from ECR Public to avoid Docker Hub rate limits...",
      "docker pull public.ecr.aws/docker/library/node:22.21.1-bookworm-slim",
      "docker tag public.ecr.aws/docker/library/node:22.21.1-bookworm-slim node:22.21.1-bookworm-slim",
      "docker pull public.ecr.aws/nginx/nginx-unprivileged:1.28.0-alpine",
      "docker tag public.ecr.aws/nginx/nginx-unprivileged:1.28.0-alpine nginxinc/nginx-unprivileged:1.28.0-alpine",
      "REPOS_URL=$ECR_REPOSITORY_URL",
      "COMMIT_HASH=$(echo $CODEBUILD_RESOLVED_SOURCE_VERSION | cut -c 1-7)",
      "IMAGE_TAG=$${COMMIT_HASH:=latest}"
    ]
    custom_build_commands = [
      "echo Build started on `date`",
      "echo Building the Expo web image with BuildKit...",
      "DOCKER_BUILDKIT=1 docker build --target runtime --build-arg EXPO_PUBLIC_API_URL=$${EXPO_PUBLIC_API_URL} -t $REPOS_URL:latest .",
      "docker tag $REPOS_URL:latest $REPOS_URL:$IMAGE_TAG"
    ]
    tags = {
      Environment = "stage"
      Project     = "lawyered"
      Service     = "pipeline"
    }
  }

  # ------------------------------------------------------------------
  # prosper-be-pdf-worker Pipeline
  # Dedicated CI/CD for the PDF-extraction worker.
  # Source  : prosper-wealth/prosper-be (staging branch)
  # Build   : docker build --target worker-pdf (multi-stage Dockerfile)
  # Scan    : Semgrep + Grype + Syft (shared devsecops role)
  # Deploy  : patches deployments/stg-prosper-be-pdf-worker/deployment.yaml
  #           in k8s-manifest repo → ArgoCD auto-syncs to cluster.
  # ------------------------------------------------------------------
  prosper-be-pdf-worker = {
    repository_id = "prosper-wealth/prosper-be"
    branch_name   = "staging"
    ecr_key       = "prosper-be-pdf-worker"
    # node:22-alpine is a dependency of `build` (which worker-pdf COPYs
    # --from=), node:22-bookworm-slim is worker-pdf's own base plus
    # prod-deps-glibc, and debian:bookworm-slim is pdf-venv's base. All three
    # are actually in worker-pdf's dependency graph and would otherwise be
    # resolved from Docker Hub directly and risk the same 429 that broke the
    # prosper-be pipeline. python:3.11-slim was never referenced by any
    # Dockerfile stage (pdf-venv installs python3 via apt on debian:bookworm-slim).
    prefetch_images      = ["node:22-alpine", "node:22-bookworm-slim", "debian:bookworm-slim"]
    manifest_file_path   = "deployments/stg-prosper-be-pdf-worker"
    build_image          = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    build_compute_type   = "BUILD_GENERAL1_MEDIUM"
    connection_arn       = "arn:aws:codeconnections:ap-south-1:344367180480:connection/c262ed12-f5b1-493e-b971-52d70e33bfca"
    build_args           = {}
    custom_build_commands = [
      "echo Build started on `date`",
      "echo Building the worker-pdf Docker target...",
      "docker build --target worker-pdf -t $REPOS_URL:latest .",
      "docker tag $REPOS_URL:latest $REPOS_URL:$IMAGE_TAG"
    ]
    custom_post_build_commands = [
      "echo Build completed on `date`",
      "echo Pushing the Docker images...",
      "docker push $REPOS_URL:latest",
      "docker push $REPOS_URL:$IMAGE_TAG",
      "echo Writing image definitions file...",
      "printf '[{\"name\":\"container-name\",\"imageUri\":\"%s\"}]' $REPOS_URL:$IMAGE_TAG > imagedefinitions.json"
    ]
    custom_deploy_commands = [
      "echo Deploying $REPOS_URL:$IMAGE_TAG for prosper-be-pdf-worker...",
      "mkdir -p ~/.ssh",
      "aws secretsmanager get-secret-value --secret-id $GITHUB_TOKEN_SECRET_NAME --query SecretString --output text > ~/.ssh/id_rsa",
      "chmod 600 ~/.ssh/id_rsa",
      "ssh-keyscan github.com >> ~/.ssh/known_hosts",
      "echo Cloning k8s-manifest repo...",
      "git clone git@github.com:Lawyered-in/k8s-manifest.git /tmp/k8s-manifest",
      "cd /tmp/k8s-manifest && git checkout staging",
      "cd /tmp/k8s-manifest && sed -i \"s|image: .*prosper-be-pdf-worker:.*|image: $REPOS_URL:$IMAGE_TAG|g\" deployments/stg-prosper-be-pdf-worker/deployment.yaml",
      "cd /tmp/k8s-manifest && git config user.email 'ci@lawyered.in' && git config user.name 'CodeBuild CI'",
      "cd /tmp/k8s-manifest && git add deployments/stg-prosper-be-pdf-worker/deployment.yaml",
      "cd /tmp/k8s-manifest && (git diff --cached --quiet || git commit -m 'New Build id Update for Manifest via CI/CD')",
      "cd /tmp/k8s-manifest && git push origin staging"
    ]
    tags = {
      Environment = "stage"
      Project     = "prosper-wealth"
      Service     = "pipeline"
    }
  }

  # ------------------------------------------------------------------
  # faas-fe Pipeline
  # Manages CI/CD for faas-fe (Vite/React SPA served by Nginx on port 3000).
  # Source  : prosper-wealth/faas-fe (staging branch)
  # Build   : docker build (multi-stage: node:24-alpine build → nginx:1.30-alpine runtime)
  # Env     : ARGs are declared in the runtime stage and baked as ENV vars into the image.
  #           docker-entrypoint.sh then uses envsubst on runtime-config.template.js at
  #           container start — so the JS bundle itself is env-agnostic, but the image is not.
  # Scan    : Semgrep + Grype + Syft (shared devsecops role)
  # Deploy  : patches deployments/stg-faas-fe/deployment.yaml
  #           in k8s-manifest repo → ArgoCD auto-syncs to cluster.
  # ------------------------------------------------------------------
  faas-fe = {
    repository_id = "prosper-wealth/faas-fe"
    branch_name   = "staging"
    ecr_key       = "faas-fe"
    # node:24-alpine is the build stage base; nginx:1.30-alpine is the runtime base.
    # Prefetching prevents Docker Hub 429 rate-limit errors during CodeBuild.
    prefetch_images      = ["node:24-alpine", "nginx:1.30-alpine"]
    manifest_file_path   = "deployments/stg-faas-fe"
    build_image          = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    build_compute_type   = "BUILD_GENERAL1_SMALL"
    connection_arn       = "arn:aws:codeconnections:ap-south-1:344367180480:connection/c262ed12-f5b1-493e-b971-52d70e33bfca"
    # All 8 ARGs declared in the Dockerfile runtime stage.
    # These are passed via --build-arg and baked as ENV vars into the nginx image.
    # The entrypoint (docker-entrypoint.sh) uses envsubst to write them into
    # runtime-config.js at container start.
    build_args = {
      VITE_API_URL             = "https://staging-be.prosperwealth.ai/api/v1"
      VITE_APP_NAME            = "FaaS"
      VITE_NODE_ENV            = "staging"
      VITE_ENABLE_DEVTOOLS     = "false"
      VITE_TENANT_BASE_DOMAIN  = "staging.finvica.com"
      VITE_DEFAULT_TENANT_SLUG = "finvolve"
      VITE_TENANT_ID           = ""
      API_UPSTREAM             = ""
    }
    custom_build_commands = [
      "echo Build started on `date`",
      "echo Building the faas-fe Docker image with runtime ARGs...",
      "docker build --build-arg VITE_API_URL=$${VITE_API_URL} --build-arg VITE_APP_NAME=$${VITE_APP_NAME} --build-arg VITE_NODE_ENV=$${VITE_NODE_ENV} --build-arg VITE_ENABLE_DEVTOOLS=$${VITE_ENABLE_DEVTOOLS} --build-arg VITE_TENANT_BASE_DOMAIN=$${VITE_TENANT_BASE_DOMAIN} --build-arg VITE_DEFAULT_TENANT_SLUG=$${VITE_DEFAULT_TENANT_SLUG} --build-arg VITE_TENANT_ID=$${VITE_TENANT_ID} --build-arg API_UPSTREAM=$${API_UPSTREAM} -t $REPOS_URL:latest .",
      "docker tag $REPOS_URL:latest $REPOS_URL:$IMAGE_TAG"
    ]
    custom_post_build_commands = [
      "echo Build completed on `date`",
      "echo Pushing the Docker images...",
      "docker push $REPOS_URL:latest",
      "docker push $REPOS_URL:$IMAGE_TAG",
      "echo Writing image definitions file...",
      "printf '[{\"name\":\"container-name\",\"imageUri\":\"%s\"}]' $REPOS_URL:$IMAGE_TAG > imagedefinitions.json"
    ]
    custom_deploy_commands = [
      "echo Deploying $REPOS_URL:$IMAGE_TAG for faas-fe...",
      "mkdir -p ~/.ssh",
      "aws secretsmanager get-secret-value --secret-id $GITHUB_TOKEN_SECRET_NAME --query SecretString --output text > ~/.ssh/id_rsa",
      "chmod 600 ~/.ssh/id_rsa",
      "ssh-keyscan github.com >> ~/.ssh/known_hosts",
      "echo Cloning k8s-manifest repo...",
      "git clone git@github.com:Lawyered-in/k8s-manifest.git /tmp/k8s-manifest",
      "cd /tmp/k8s-manifest && git checkout staging",
      "cd /tmp/k8s-manifest && sed -i \"s|image: .*faas-fe:.*|image: $REPOS_URL:$IMAGE_TAG|g\" deployments/stg-faas-fe/deployment.yaml",
      "cd /tmp/k8s-manifest && git config user.email 'ci@lawyered.in' && git config user.name 'CodeBuild CI'",
      "cd /tmp/k8s-manifest && git add deployments/stg-faas-fe/deployment.yaml",
      "cd /tmp/k8s-manifest && (git diff --cached --quiet || git commit -m 'New Build id Update for Manifest via CI/CD')",
      "cd /tmp/k8s-manifest && git push origin staging"
    ]
    tags = {
      Environment = "stage"
      Project     = "prosper-wealth"
      Service     = "pipeline"
    }
  }

  # ------------------------------------------------------------------
  # roadwise-partner Pipeline
  # Manages CI/CD for roadwise-partner (Vite React 19 SPA served by Nginx on Wolfi).
  # Source  : Lawyered-in/roadwise-website (staging branch)
  # Build   : multi-stage Docker build (public.ecr.aws/docker/library/node:22-bookworm-slim
  #           -> cgr.dev/chainguard/wolfi-base:latest + nginx-mainline).
  # Args    : VITE_ROADWISE_API_BASE_URL is baked into the static bundle at build time.
  # Scan    : Semgrep + Syft + Grype (shared devsecops role)
  # Deploy  : patches deployments/stg-roadwise-partner/deployment.yaml
  #           in k8s-manifest repo -> ArgoCD auto-syncs to EKS cluster.
  # ------------------------------------------------------------------
  roadwise-partner = {
    repository_id        = "Lawyered-in/roadwise-website"
    branch_name          = "staging"
    ecr_key              = "roadwise-partner"
    prefetch_images      = ["node:22-bookworm-slim"]
    manifest_file_path   = "deployments/stg-roadwise-partner"
    build_image          = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    build_args = {
      VITE_ROADWISE_API_BASE_URL = "https://staging-be.lawyered.in/api/v1"
    }
    tags = {
      Environment = "stage"
      Project     = "lawyered"
      Service     = "pipeline"
    }
  }

  # ------------------------------------------------------------------
  # roadsmart-react Pipeline
  # Manages CI/CD for roadsmart-react (Vite React 19 SPA + SSR prerendering
  # served by Nginx 1.30.9-alpine-slim).
  # Source  : Lawyered-in/roadsmart-react (staging branch)
  # Build   : multi-stage Docker build (public.ecr.aws/docker/library/node:22-alpine
  #           -> public.ecr.aws/docker/library/nginx:1.30.9-alpine-slim).
  #           Both base images already reference ECR Public directly.
  # Args    : All 18 VITE_* args are baked at build time; VITE_API_BASE_URL
  #           must be reachable during `npm run prerender` in Stage 2.
  # Scan    : Semgrep + Syft + Grype (shared devsecops role)
  # Deploy  : patches deployments/stg-roadsmart-react/deployment.yaml
  #           in k8s-manifest repo -> ArgoCD auto-syncs to EKS cluster.
  # ------------------------------------------------------------------
  roadsmart-react = {
    repository_id        = "Lawyered-in/roadsmart-react"
    branch_name          = "staging"
    ecr_key              = "roadsmart-react"
    prefetch_images      = []
    manifest_file_path   = "deployments/stg-roadsmart-react"
    build_image          = "aws/codebuild/amazonlinux-x86_64-standard:5.0"
    build_compute_type   = "BUILD_GENERAL1_MEDIUM" # tsc + Vite client/SSR build + prerender
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    build_args = {
      VITE_API_BASE_URL            = "https://staging-be.lawyered.in/api/v1"
      VITE_RAZORPAY_KEY            = "rzp_test_StsoJuLzSQ0KRb"
      VITE_CDN_BASE_URL            = "https://pub-ac446d6e98cd462ba35be4f49108d1b8.r2.dev/challanpay-website-assets"
      VITE_GTM_CONTAINER_ID        = "GTM-PNZZHFT6"
      VITE_MOENGAGE_APP_ID         = "QXZHRWGDAYS9LWCRKWXTV52D"
      VITE_MOENGAGE_CLUSTER        = "DC_3"
      VITE_DATADOG_APPLICATION_ID  = "47b1cb89-6fb9-49d2-8418-74f278cee79c"
      VITE_DATADOG_CLIENT_TOKEN    = "puba2d4a609a74d1a803adca77ced5dd3d3"
      VITE_DATADOG_SITE            = "us5.datadoghq.com"
      VITE_DATADOG_ENV             = "staging"
      VITE_GA4_MEASUREMENT_ID      = "G-2YKF6J30Z1"
      VITE_GA4_RSP_MEASUREMENT_ID  = "G-D6G4GWDGL9"
      VITE_META_PIXEL_ID           = "1131279109198514"
      VITE_CLARITY_PROJECT_ID      = "unaw091dft"
      VITE_SUPPORT_CHAT_SCRIPT_URL = "https://staging-chatbot.lawyered.in/widget.js"
      VITE_SUPPORT_CHAT_URL        = "https://staging-chatbot.lawyered.in"
      VITE_SUPPORT_CHAT_ENABLED    = "true"
      VITE_ASHNA_BOT_URL           = "https://staging.challanpay.in/ashna-bot"
    }
    tags = {
      Environment = "stage"
      Project     = "lawyered"
      Service     = "pipeline"
    }
  }

  # ------------------------------------------------------------------
  # policy-users-fe Pipeline
  # Manages CI/CD for policy-users-fe (Vite 7 + React 19 SPA served by
  # Nginx 1.27-alpine on port 80 with /health endpoint).
  # Source  : Lawyered-in/policy-users-fe (staging branch)
  # Build   : multi-stage Docker build (node:22-alpine -> nginx:1.27-alpine)
  # Args    : VITE_API_URL and VITE_RAZORPAY_KEY_ID are baked at build time.
  # Scan    : Semgrep + Syft + Grype (shared devsecops role)
  # Deploy  : patches deployments/stg-policy-users-fe/deployment.yaml
  #           in k8s-manifest repo -> ArgoCD auto-syncs to EKS cluster.
  # ------------------------------------------------------------------
  policy-users-fe = {
    repository_id        = "Lawyered-in/policy-users-fe"
    branch_name          = "staging"
    ecr_key              = "policy-users-fe"
    prefetch_images      = ["node:22-alpine", "nginx:1.27-alpine"]
    manifest_file_path   = "deployments/stg-policy-users-fe"
    build_image          = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    build_namespace      = "StagingBuildNamespace"
    exported_variables   = ["IMAGE_TAG", "REPOS_URL"]
    enable_security_scan = true
    enable_gated_deploy  = true
    build_args = {
      VITE_API_URL         = "https://staging-be.lawyered.in/api/v1"
      VITE_RAZORPAY_KEY_ID = "rzp_test_StsoJuLzSQ0KRb"
    }
    tags = {
      Environment = "stage"
      Project     = "lawyered"
      Service     = "pipeline"
    }
  }
}

# -------------------------------------------------------------------
# AWS Bedrock Service Configuration
# -------------------------------------------------------------------
bedrock_model_id        = "minimax.minimax-m2.5"
create_bedrock_iam_user = true

